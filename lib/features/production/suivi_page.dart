import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../data/db/database.dart';
import '../../data/repositories/suivi_repository.dart';
import '../../domain/etapes.dart';
import '../../l10n/l10n.dart';
import '../../providers.dart';
import '../commun/widgets.dart';
import '../settings/etapes_motifs_tabs.dart';
import 'commun_production.dart';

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

class _Filtre extends Notifier<String> {
  @override
  String build() => '';
  void definir(String v) => state = v;
}

final _filtreSuiviProvider = NotifierProvider<_Filtre, String>(_Filtre.new);
final piecesSuiviProvider =
    StreamProvider<List<PieceSuivi>>((ref) => ref.watch(suiviRepoProvider).surveiller(filtre: ref.watch(_filtreSuiviProvider)));

class SuiviPage extends ConsumerWidget {
  const SuiviPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final vue = ref.watch(vueSuiviProvider);
    final permissions = ref.watch(sessionProvider)?.permissions;
    final etapes = (ref.watch(etapesProvider).value ?? const <Etape>[])
        .where((e) => e.visible && e.code != EtapeCode.archive.name)
        .where((e) {
      final c = EtapeCode.depuisCode(e.code);
      return c != null && (permissions?.voit(c) ?? false);
    }).toList();
    final pieces = ref.watch(piecesSuiviProvider);
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      BarreOnglet(actions: [
        SegmentedButton<VueSuivi>(
          key: const Key('vue-suivi'),
          segments: [
            ButtonSegment(value: VueSuivi.kanban, icon: const Icon(Icons.view_kanban_outlined), label: Text(l.vueKanban)),
            ButtonSegment(value: VueSuivi.tableau, icon: const Icon(Icons.table_rows_outlined), label: Text(l.vueTableau)),
          ],
          selected: {vue},
          onSelectionChanged: (s) => ref.read(vueSuiviProvider.notifier).choisir(s.first),
        ),
        SizedBox(
          width: 300,
          child: TextField(
            decoration: InputDecoration(prefixIcon: const Icon(Icons.search), hintText: l.rechercherPiece, isDense: true),
            onChanged: ref.read(_filtreSuiviProvider.notifier).definir,
          ),
        ),
      ]),
      Expanded(
        child: pieces.when(
          skipLoadingOnReload: true,
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Bandeau.erreur(l.erreurInattendue('$e')),
          data: (ps) {
            final codes = etapes.map((e) => e.code).toSet();
            final visibles = ps.where((p) => codes.contains(p.piece.etapeActuelle)).toList();
            if (visibles.isEmpty) return ListeVide(l.aucunePieceActive, icone: Icons.view_kanban_outlined);
            return vue == VueSuivi.kanban ? _Kanban(etapes: etapes, pieces: visibles) : _Tableau(pieces: visibles);
          },
        ),
      ),
    ]);
  }
}

class _Kanban extends StatelessWidget {
  const _Kanban({required this.etapes, required this.pieces});
  final List<Etape> etapes;
  final List<PieceSuivi> pieces;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return ListView(scrollDirection: Axis.horizontal, children: [
      for (final e in etapes)
        Builder(builder: (context) {
          final col = pieces.where((p) => p.piece.etapeActuelle == e.code).toList();
          return SizedBox(
            width: 260,
            child: Card(
              key: Key('kanban-${e.code}'),
              color: AppColors.fond,
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
                  child: Row(children: [
                    Expanded(child: Text(l.libelleEtape(e), style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.bleuNuit))),
                    Pastille(col.length, couleur: AppColors.bleuAcier),
                  ]),
                ),
                Expanded(
                  child: ListView(padding: const EdgeInsets.fromLTRB(8, 0, 8, 8), children: [
                    for (final p in col) _CartePiece(p: p),
                  ]),
                ),
              ]),
            ),
          );
        }),
    ]);
  }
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
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(child: Text(p.numero, style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.bleuNuit, fontSize: 12))),
              if (p.piece.priorite != 'normale') EtiquettePriorite(p.piece.priorite),
            ]),
            const SizedBox(height: 4),
            Text(p.piece.designation, style: const TextStyle(fontWeight: FontWeight.w600)),
            Text('${p.societe} · × ${p.piece.quantite}', style: const TextStyle(fontSize: 12, color: AppColors.texteSecondaire)),
            const SizedBox(height: 4),
            TexteDelai(p.delai),
          ]),
        ),
      ),
    );
  }
}

class _Tableau extends StatelessWidget {
  const _Tableau({required this.pieces});
  final List<PieceSuivi> pieces;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Card(
      child: SingleChildScrollView(
        child: SizedBox(
          width: double.infinity,
          child: DataTable(
            showCheckboxColumn: false,
            columns: [
              DataColumn(label: Text(l.numero)),
              DataColumn(label: Text(l.designation)),
              DataColumn(label: Text(l.societe)),
              DataColumn(label: Text(l.quantite), numeric: true),
              DataColumn(label: Text(l.colonneEtape)),
              DataColumn(label: Text(l.delai)),
              DataColumn(label: Text(l.prioriteLibelle)),
            ],
            rows: [
              for (final p in pieces)
                DataRow(
                  onSelectChanged: (_) => ouvrirFichePiece(context, p),
                  cells: [
                    DataCell(Text(p.numero, style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.bleuNuit))),
                    DataCell(Text(p.piece.designation)),
                    DataCell(Text(p.societe)),
                    DataCell(Text('${p.piece.quantite}')),
                    DataCell(EtiquetteEtape(p.piece.etapeActuelle)),
                    DataCell(TexteDelai(p.delai)),
                    DataCell(EtiquettePriorite(p.piece.priorite)),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}
