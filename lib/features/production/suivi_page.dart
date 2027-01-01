import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../data/db/database.dart';
import '../../data/repositories/listes_repository.dart';
import '../../data/repositories/suivi_repository.dart';
import '../../domain/etapes.dart';
import '../../l10n/l10n.dart';
import '../../providers.dart';
import '../commun/disposition.dart';
import '../commun/filtres.dart';
import '../commun/widgets.dart';
import '../settings/etapes_motifs_tabs.dart';
import 'commun_production.dart';
import '../../core/util/delais.dart';

enum VueSuivi { kanban, tableau }

/// Vue Kanban ou Tableau, retenue PAR UTILISATEUR (décision d'Adel, § 12).
class _Vue extends Notifier<VueSuivi> {
  static const cle = 'vue_suivi';

  @override
  VueSuivi build() {
    final id = ref.watch(sessionProvider)?.id;
    if (id != null) {
      ref.read(suiviRepoProvider).preference(id, cle).then((v) {
        if (v == VueSuivi.tableau.name) state = VueSuivi.tableau;
      });
    }
    return VueSuivi.kanban;
  }

  void choisir(VueSuivi v) {
    state = v;
    final id = ref.read(sessionProvider)?.id;
    if (id != null) {
      ref.read(suiviRepoProvider).definirPreference(id, cle, v.name, appareilId: ref.read(configAppareilProvider).appareilId);
    }
  }
}

final vueSuiviProvider = NotifierProvider<_Vue, VueSuivi>(_Vue.new);

class FiltreSuivi extends Notifier<FiltreListe> {
  @override
  FiltreListe build() => FiltreListe.vide;
  void definir(FiltreListe v) => state = v;
}

final filtreSuiviProvider = NotifierProvider<FiltreSuivi, FiltreListe>(FiltreSuivi.new);

/// Nombre de pièces chargées au plus (les plus urgentes) ; au-delà, la recherche les trouve.
const limiteSuivi = 500;
final piecesSuiviProvider = StreamProvider<List<PieceSuivi>>((ref) {
  final f = ref.watch(filtreSuiviProvider);
  return ref
      .watch(suiviRepoProvider)
      .surveiller(
        filtre: f.texte,
        clientId: f.clientId,
        enRetard: f.enRetard,
        limite: limiteSuivi,
        parClient: ref.watch(voitClientsProvider),
      );
});
final _clientsSuiviProvider = StreamProvider<Map<String, String>>((ref) => ref.watch(suiviRepoProvider).surveillerClients());

class SuiviPage extends ConsumerWidget {
  const SuiviPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final vue = ref.watch(vueSuiviProvider);
    final permissions = ref.watch(sessionProvider)?.permissions;
    final etapes = (ref.watch(etapesProvider).value ?? const <Etape>[]).where((e) => e.visible && e.code != EtapeCode.archive.name).where((
      e,
    ) {
      final c = EtapeCode.depuisCode(e.code);
      return c != null && (permissions?.voit(c) ?? false);
    }).toList();
    final pieces = ref.watch(piecesSuiviProvider);
    final filtre = ref.watch(filtreSuiviProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BarreOnglet(
          actions: [
            SegmentedButton<VueSuivi>(
              key: const Key('vue-suivi'),
              segments: [
                ButtonSegment(value: VueSuivi.kanban, icon: const Icon(Icons.view_kanban_outlined), label: Text(l.vueKanban)),
                ButtonSegment(value: VueSuivi.tableau, icon: const Icon(Icons.table_rows_outlined), label: Text(l.vueTableau)),
              ],
              selected: {vue},
              onSelectionChanged: (s) => ref.read(vueSuiviProvider.notifier).choisir(s.first),
            ),
            if (vue == VueSuivi.kanban)
              MenuColonnes(cle: 'suivi.masquees', colonnes: {for (final e in etapes) e.code: l.libelleEtape(e)})
            else
              MenuColonnes(cle: 'tableau.masquees', colonnes: colonnesTableau(l)),
            BarreFiltres(
              cleChamp: const Key('suivi-recherche'),
              filtre: filtre,
              onChange: ref.read(filtreSuiviProvider.notifier).definir,
              attente: const Duration(milliseconds: 300),
              clients: ref.watch(_clientsSuiviProvider).value ?? const {},
            ),
          ],
        ),
        Expanded(
          child: pieces.when(
            skipLoadingOnReload: true,
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Bandeau.erreur(l.erreurInattendue('$e')),
            data: (ps) {
              final codes = etapes.map((e) => e.code).toSet();
              final visibles = ps.where((p) => codes.contains(p.piece.etapeActuelle)).toList();
              if (visibles.isEmpty) {
                return filtre.actif
                    ? AucunResultat(onEffacer: () => ref.read(filtreSuiviProvider.notifier).definir(FiltreListe.vide))
                    : ListeVide(l.aucunePieceActive, icone: Icons.view_kanban_outlined);
              }
              final contenu = vue == VueSuivi.kanban ? _Kanban(etapes: etapes, pieces: visibles) : _Tableau(pieces: visibles);
              if (ps.length < limiteSuivi) return contenu;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Bandeau(l.suiviLimite(limiteSuivi)),
                  const SizedBox(height: 8),
                  Expanded(child: contenu),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}

/// Kanban : glisser une carte vers la colonne SUIVANTE = avancer (mêmes contrôles
/// qu'avec le bouton), vers la colonne PRÉCÉDENTE = retour arrière (motif demandé).
class _Kanban extends ConsumerWidget {
  const _Kanban({required this.etapes, required this.pieces});
  final List<Etape> etapes;
  final List<PieceSuivi> pieces;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final permissions = ref.watch(sessionProvider)?.permissions;
    final codes = [for (final e in etapes) e.code];
    bool peutDeplacer(PieceSuivi p, String vers) {
      final i = codes.indexOf(p.piece.etapeActuelle);
      final j = codes.indexOf(vers);
      final c = EtapeCode.depuisCode(p.piece.etapeActuelle);
      if (i < 0 || c == null || permissions == null || !permissions.confirme(c)) return false;
      return j == i + 1 || (j == i - 1 && permissions.peutReculer(c));
    }

    Future<void> deposer(PieceSuivi p, String vers) async {
      final flux = ref.read(fluxRepoProvider);
      final acteur = ref.read(acteurProvider);
      HapticFeedback.mediumImpact();
      if (codes.indexOf(vers) > codes.indexOf(p.piece.etapeActuelle)) {
        await executerAvance(
          context,
          ref,
          () => flux.avancer(p.piece.id, depuis: p.piece.etapeActuelle, acteur: acteur),
          pieceId: p.piece.id,
          numero: p.numero,
        );
      } else {
        final m = await choisirMotif(context, type: TypeMotif.retour, titre: l.retourArriere);
        if (m == null || !context.mounted) return;
        await reculerPiece(context, ref, p.piece.id, m);
      }
    }

    final masquees = ref.watch(dispositionProvider.notifier).ensemble('suivi.masquees');
    ref.watch(dispositionProvider);
    return DefilementHorizontal(
      children: [
        for (final e in etapes)
          if (!masquees.contains(e.code))
            Builder(
              builder: (context) {
                final col = pieces.where((p) => p.piece.etapeActuelle == e.code).toList();
                final couleur = couleurEtape(e.code);
                final cleLargeur = 'suivi.colonne.${e.code}';
                return Row(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    DragTarget<PieceSuivi>(
                      onWillAcceptWithDetails: (d) => peutDeplacer(d.data, e.code),
                      onAcceptWithDetails: (d) => deposer(d.data, e.code),
                      builder: (context, candidats, _) => SizedBox(
                        width: largeurDisposition(ref, cleLargeur, defaut: 260, min: 190, max: 520),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 150),
                          margin: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: candidats.isNotEmpty ? couleur.withValues(alpha: 0.10) : AppColors.fond,
                            borderRadius: BorderRadius.circular(AppSizes.rayonCarte),
                            border: Border.all(
                              color: candidats.isNotEmpty ? couleur : AppColors.bordure,
                              width: candidats.isNotEmpty ? 2 : 1,
                            ),
                          ),
                          key: Key('kanban-${e.code}'),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Container(
                                padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
                                decoration: BoxDecoration(
                                  border: Border(top: BorderSide(color: couleur, width: 4)),
                                  borderRadius: const BorderRadius.vertical(top: Radius.circular(AppSizes.rayonCarte)),
                                ),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        l.libelleEtape(e),
                                        style: TextStyle(fontWeight: FontWeight.w700, color: couleur),
                                      ),
                                    ),
                                    Pastille(col.length, couleur: couleur),
                                  ],
                                ),
                              ),
                              Expanded(
                                child: ListView(
                                  padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
                                  children: [
                                    for (final p in col)
                                      Draggable<PieceSuivi>(
                                        key: ValueKey(p.piece.id),
                                        data: p,
                                        feedback: SizedBox(
                                          width: 240,
                                          child: Material(
                                            elevation: 10,
                                            borderRadius: BorderRadius.circular(AppSizes.rayon),
                                            child: Transform.rotate(angle: -0.03, child: _CartePiece(p: p)),
                                          ),
                                        ),
                                        childWhenDragging: Opacity(opacity: 0.3, child: _CartePiece(p: p)),
                                        child: _ApparitionDouce(child: _CartePiece(p: p)),
                                      ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    PoigneeLargeur(cle: cleLargeur, defaut: 260, min: 190, max: 520, epaisseur: 8, visible: false),
                  ],
                );
              },
            ),
      ],
    );
  }
}

/// Une carte qui arrive dans une colonne apparaît en fondu.
class _ApparitionDouce extends StatelessWidget {
  const _ApparitionDouce({required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: 0, end: 1),
    duration: const Duration(milliseconds: 260),
    curve: Curves.easeOut,
    builder: (_, v, c) => Opacity(
      opacity: v,
      child: Transform.translate(offset: Offset(0, 8 * (1 - v)), child: c),
    ),
    child: child,
  );
}

class _CartePiece extends ConsumerWidget {
  const _CartePiece({required this.p});
  final PieceSuivi p;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final retard = ref.watch(suiviRepoProvider).enRetard(p);
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSizes.rayon),
        side: BorderSide(color: retard ? AppColors.rouge : AppColors.bordure, width: retard ? 1.5 : 1),
      ),
      child: InkWell(
        onTap: () => ouvrirFichePiece(context, p),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      p.numero,
                      style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.bleuNuit, fontSize: 12),
                    ),
                  ),
                  if (p.piece.priorite != 'normale' && delaiSuivi(statut: p.piece.statut, etape: p.piece.etapeActuelle))
                    EtiquettePriorite(p.piece.priorite),
                ],
              ),
              const SizedBox(height: 4),
              Text(p.piece.designation, style: const TextStyle(fontWeight: FontWeight.w600)),
              Text(
                '${nomClient(context, p.societe)} · × ${p.piece.quantite}',
                style: const TextStyle(fontSize: 12, color: AppColors.texteSecondaire),
              ),
              const SizedBox(height: 4),
              TexteDelai(
                p.delai,
                actif: delaiSuivi(statut: p.piece.statut, etape: p.piece.etapeActuelle),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Colonnes du tableau de suivi (code → libellé), masquables par utilisateur.
Map<String, String> colonnesTableau(AppLocalizations l) => {
  'numero': l.numero,
  'designation': l.designation,
  'societe': l.societe,
  'quantite': l.quantite,
  'etape': l.colonneEtape,
  'delai': l.delai,
  'priorite': l.prioriteLibelle,
};

class _Tableau extends ConsumerWidget {
  const _Tableau({required this.pieces});
  final List<PieceSuivi> pieces;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    ref.watch(dispositionProvider);
    final masquees = ref.read(dispositionProvider.notifier).ensemble('tableau.masquees');
    bool v(String c) => !masquees.contains(c);
    return Card(
      child: SingleChildScrollView(
        child: SizedBox(
          width: double.infinity,
          child: DataTable(
            showCheckboxColumn: false,
            columns: [
              if (v('numero')) DataColumn(label: Text(l.numero)),
              if (v('designation')) DataColumn(label: Text(l.designation)),
              if (v('societe')) DataColumn(label: Text(l.societe)),
              if (v('quantite')) DataColumn(label: Text(l.quantite), numeric: true),
              if (v('etape')) DataColumn(label: Text(l.colonneEtape)),
              if (v('delai')) DataColumn(label: Text(l.delai)),
              if (v('priorite')) DataColumn(label: Text(l.prioriteLibelle)),
            ],
            rows: [
              for (final p in pieces)
                DataRow(
                  onSelectChanged: (_) => ouvrirFichePiece(context, p),
                  cells: [
                    if (v('numero'))
                      DataCell(
                        Text(
                          p.numero,
                          style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.bleuNuit),
                        ),
                      ),
                    if (v('designation')) DataCell(Text(p.piece.designation)),
                    if (v('societe')) DataCell(Text(nomClient(context, p.societe))),
                    if (v('quantite')) DataCell(Text('${p.piece.quantite}')),
                    if (v('etape')) DataCell(EtiquetteEtape(p.piece.etapeActuelle)),
                    if (v('delai'))
                      DataCell(
                        TexteDelai(
                          p.delai,
                          actif: delaiSuivi(statut: p.piece.statut, etape: p.piece.etapeActuelle),
                        ),
                      ),
                    if (v('priorite')) DataCell(EtiquettePriorite(p.piece.priorite)),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}
