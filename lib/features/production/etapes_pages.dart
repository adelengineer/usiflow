import 'dart:math' show max;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' show NumberFormat;
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../data/db/database.dart';
import '../../data/repositories/listes_repository.dart';
import '../../data/repositories/suivi_repository.dart';
import '../../data/repositories/tarification_repository.dart';
import '../../domain/achat_propose.dart';
import '../../domain/dimension_matiere.dart';
import '../../domain/natures_operation.dart';
import '../../domain/etapes.dart';
import '../../domain/permissions.dart';
import '../../l10n/l10n.dart';
import '../../providers.dart';
import '../commun/cible.dart';
import '../commun/filtres.dart';
import '../commun/widgets.dart';
import '../settings/machines_tab.dart';
import '../shell/sections.dart';
import 'aller_a.dart';
import 'commandes_page.dart';
import '../../data/repositories/stock_repository.dart';
import 'commun_production.dart';
import 'messages_atelier.dart';
import '../../data/repositories/atelier_repository.dart' show TravailEnFile, CasReelsAtelier;
import '../../data/repositories/flux_repository.dart' show ControleIntermediaireAFaire, OptionsOperation;
import 'stock_page.dart';
import 'journee_page.dart' show formatDuree;
import 'plan_widgets.dart';
import 'achats_suivi.dart';
import '../commun/disposition.dart';
import '../commun/saisie_nombres.dart';

part 'preparation_page.dart';
part 'achats_page.dart';
part 'controle_page.dart';
part 'tarification_page.dart';

/// Pièces actuellement à une étape (les plus urgentes d'abord).
final piecesEtapeProvider = StreamProvider.family<List<PieceSuivi>, String>(
  (ref, etape) => ref.watch(suiviRepoProvider).surveiller(etape: etape, inclureArchives: etape == EtapeCode.archive.name),
);

/// Pièces d'une étape, filtrées en SQL (recherche sur toute la base), [limite] lignes au plus.
/// Archive : les dernières archivées d'abord.
typedef RequeteEtape = ({String etape, FiltreListe filtre, int limite});
final piecesEtapeFiltreesProvider = StreamProvider.family<List<PieceSuivi>, RequeteEtape>((ref, q) {
  final archive = q.etape == EtapeCode.archive.name;
  return ref
      .watch(suiviRepoProvider)
      .surveiller(
        etape: q.etape,
        filtre: q.filtre.texte,
        clientId: q.filtre.clientId,
        enRetard: q.filtre.enRetard,
        inclureArchives: archive,
        limite: q.limite,
        recentesDAbord: archive,
        periode: q.filtre.periode,
        parClient: ref.watch(voitClientsProvider),
      );
});

/// Clients présents à une étape (filtre « Client »).
final clientsEtapeProvider = StreamProvider.family<Map<String, String>, String>(
  (ref, etape) => ref.watch(suiviRepoProvider).surveillerClients(etape: etape, inclureArchives: etape == EtapeCode.archive.name),
);

/// Filtre de chaque écran d'étape, gardé quand on change d'écran puis revient.
class FiltresEtapes extends Notifier<Map<String, FiltreListe>> {
  @override
  Map<String, FiltreListe> build() => const {};
  void definir(String etape, FiltreListe f) => state = {...state, etape: f};
}

final filtresEtapesProvider = NotifierProvider<FiltresEtapes, Map<String, FiltreListe>>(FiltresEtapes.new);

Section sectionEtape(EtapeCode e) => switch (e) {
  EtapeCode.commande => Section.commandes,
  EtapeCode.ingenieur => Section.preparation,
  EtapeCode.achats => Section.achats,
  EtapeCode.fabrication => Section.affectation,
  EtapeCode.controle => Section.controle,
  EtapeCode.tarification => Section.tarification,
  EtapeCode.livraison || EtapeCode.paiement => Section.livraison,
  EtapeCode.archive => Section.archive,
};

/// Taille d'une page de l'écran d'étape (« Afficher plus » charge la suivante).
const taillePageEtape = 200;

final matieresActivesProvider = StreamProvider<List<Matiere>>((ref) => ref.watch(matieresRepoProvider).surveiller());

/// Retour arrière : le droit « Retour arrière », et seulement depuis ses propres étapes
/// (celles qu'on confirme), pas depuis toutes celles qu'on voit.
bool peutReculer(WidgetRef ref, String etape) {
  final e = EtapeCode.depuisCode(etape);
  return e != null && (ref.watch(sessionProvider)?.permissions.peutReculer(e) ?? false);
}

/// Squelette commun des écrans d'étape : liste filtrable + actions par pièce.
class PageEtape extends ConsumerStatefulWidget {
  const PageEtape({super.key, required this.etape, required this.vide, required this.actions, this.aide, this.infos});
  final EtapeCode etape;
  final String vide;
  final String? aide;
  final List<Widget> Function(BuildContext context, WidgetRef ref, PieceSuivi p) actions;
  final Widget? Function(BuildContext context, WidgetRef ref, PieceSuivi p)? infos;

  @override
  ConsumerState<PageEtape> createState() => _PageEtapeState();
}

class _PageEtapeState extends ConsumerState<PageEtape> {
  int _limite = taillePageEtape;
  int? _jetonCible;

  /// Dernier filtre qui montrait au moins une pièce.
  FiltreListe? _filtreVu;

  void _filtrer(FiltreListe f) {
    setState(() => _limite = taillePageEtape);
    ref.read(filtresEtapesProvider.notifier).definir(widget.etape.name, f);
  }

  /// « Aller à la pièce » : les filtres ne doivent pas la cacher ; dans une liste très
  /// longue (Archive), on cherche directement son numéro.
  void _suivreCible(Cible? c, List<PieceSuivi>? pieces, FiltreListe filtre) {
    if (c == null || pieces == null || c.jeton == _jetonCible) return;
    if (pieces.any((p) => p.piece.id == c.id)) {
      _jetonCible = c.jeton;
      return;
    }
    // D'abord sans filtre ; toujours absente : au-delà des lignes chargées.
    final suivant = filtre.actif ? FiltreListe.vide : FiltreListe(texte: c.numero);
    if (!filtre.actif) _jetonCible = c.jeton;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _filtrer(suivant);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final filtre = ref.watch(filtresEtapesProvider)[widget.etape.name] ?? FiltreListe.vide;
    final section = sectionEtape(widget.etape);
    final liste = ref.watch(piecesEtapeFiltreesProvider((etape: widget.etape.name, filtre: filtre, limite: _limite)));
    _suivreCible(ciblePour(ref.watch(cibleProvider), section), liste.isLoading ? null : liste.value, filtre);
    final recul = widget.etape != EtapeCode.archive && peutReculer(ref, widget.etape.name);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BarreOnglet(
          aide: widget.aide,
          actions: [
            BarreFiltres(
              cleChamp: const Key('etape-recherche'),
              filtre: filtre,
              onChange: _filtrer,
              attente: const Duration(milliseconds: 300),
              clients: ref.watch(clientsEtapeProvider(widget.etape.name)).value ?? const {},
              libelleDate: widget.etape == EtapeCode.archive ? l.dateLivraison : null,
              maintenant: ref.watch(horlogeProvider).maintenant(),
              avecRetard: !const {EtapeCode.livraison, EtapeCode.paiement, EtapeCode.archive}.contains(widget.etape),
            ),
          ],
        ),
        Expanded(
          child: liste.when(
            skipLoadingOnReload: true,
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Bandeau.erreur(l.erreurInattendue('$e')),
            data: (pieces) {
              if (pieces.isNotEmpty) {
                _filtreVu = filtre;
              } else if (filtre.actif && identical(filtre, _filtreVu) && !liste.isLoading) {
                // La pièce cherchée vient de passer à l'étape suivante : la liste entière
                // revient, au lieu d'un écran vide « Aucun résultat ».
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (mounted) _filtrer(FiltreListe.vide);
                });
              }
              if (pieces.isEmpty) return filtre.actif ? AucunResultat(onEffacer: () => _filtrer(FiltreListe.vide)) : ListeVide(widget.vide);
              final plus = pieces.length >= _limite;
              return Card(
                child: ListeCiblable(
                  section: section,
                  ids: [for (final p in pieces) p.piece.id],
                  pied: !plus
                      ? null
                      : Padding(
                          padding: const EdgeInsets.all(12),
                          child: Center(
                            child: OutlinedButton.icon(
                              key: const Key('etape-afficher-plus'),
                              onPressed: () => setState(() => _limite += taillePageEtape),
                              icon: const Icon(Icons.expand_more),
                              label: Text(l.afficherPlus(pieces.length)),
                            ),
                          ),
                        ),
                  itemBuilder: (context, i) {
                    final p = pieces[i];
                    return LignePiece(
                      p: p,
                      sousTitre: widget.infos?.call(context, ref, p),
                      actions: [
                        ...widget.actions(context, ref, p),
                        if (recul) BoutonRetour(pieceId: p.piece.id),
                      ],
                    );
                  },
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

Widget _boutonAvancer(BuildContext context, WidgetRef ref, PieceSuivi p, {String? libelle}) {
  final l = context.l10n;
  return FilledButton.tonalIcon(
    key: Key('avancer-${p.piece.id}'),
    onPressed: () => executerAvance(
      context,
      ref,
      () => ref.read(fluxRepoProvider).avancer(p.piece.id, depuis: p.piece.etapeActuelle, acteur: ref.read(acteurProvider)),
      pieceId: p.piece.id,
      numero: p.numero,
    ),
    icon: const Icon(Icons.arrow_forward),
    label: Text(libelle ?? l.etapeSuivante),
  );
}

// ======================================================================= Archive
class ArchivePage extends ConsumerWidget {
  const ArchivePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final prix = aLeDroit(ref, Droit.voirPrix);
    return PageEtape(
      etape: EtapeCode.archive,
      vide: l.aucuneArchive,
      infos: (context, _, p) => Wrap(
        spacing: 10,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(
            p.livreeLe == null ? l.archiveeLe(dateCourte(context, p.piece.updatedAt)) : l.livreeLe(dateCourte(context, p.livreeLe!)),
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.vert),
          ),
          if (prix && p.piece.prixFinal != null)
            Text('${montantDa(context, p.piece.prixFinal!)} / ${l.unitePiece}', style: const TextStyle(fontSize: 12)),
        ],
      ),
      actions: (_, _, _) => const [],
    );
  }
}
