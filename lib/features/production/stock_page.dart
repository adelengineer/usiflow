import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../data/db/database.dart';
import '../../data/repositories/stock_repository.dart';
import '../../domain/etapes.dart';
import '../../l10n/l10n.dart';
import '../../providers.dart';
import '../commun/widgets.dart';
import 'commandes_page.dart' show peutConfirmer;
import 'commun_production.dart';
import 'etapes_pages.dart' show matieresActivesProvider, formaterQuantiteAchat;

final articlesStockProvider = StreamProvider.family<List<ArticleStockDetail>, bool>(
  (ref, inactifs) => ref.watch(stockRepoProvider).surveiller(inclureInactifs: inactifs),
);
final _mouvementsProvider = StreamProvider.family<List<MouvementDetail>, String>(
  (ref, id) => ref.watch(stockRepoProvider).surveillerMouvements(id),
);

String libelleUnite(AppLocalizations l, String u) => switch (u) {
  'kg' => l.uniteKg,
  'm' => l.uniteM,
  'piece' => l.unitePiece,
  _ => u,
};

String quantiteStock(AppLocalizations l, double q, String unite) => '${formaterQuantiteAchat(q)} ${libelleUnite(l, unite)}';

String libelleOrigine(AppLocalizations l, String o) => switch (o) {
  'initial' => l.origineInitial,
  'reste' => l.origineReste,
  'achat' => l.origineAchat,
  'piece' => l.originePiece,
  'inventaire' => l.origineInventaire,
  'annulation' => l.origineAnnulation,
  _ => l.origineManuel,
};

// ======================================================================= Écran Stock
/// Magasin matière : articles (matière + dimension), disponible, entrées / sorties / inventaire.
class StockPage extends ConsumerStatefulWidget {
  const StockPage({super.key});

  @override
  ConsumerState<StockPage> createState() => _StockPageState();
}

class _StockPageState extends ConsumerState<StockPage> {
  final _recherche = TextEditingController();
  bool _inactifs = false;

  @override
  void dispose() {
    _recherche.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final modifiable = peutConfirmer(ref, EtapeCode.achats);
    final articles = ref.watch(articlesStockProvider(_inactifs));
    final t = _recherche.text.trim().toLowerCase();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 12,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            SizedBox(
              width: 320,
              child: TextField(
                key: const Key('stock-recherche'),
                controller: _recherche,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(prefixIcon: const Icon(Icons.search), hintText: l.rechercherStock, isDense: true),
              ),
            ),
            FilterChip(
              key: const Key('stock-inactifs'),
              label: Text(l.afficherInactifs),
              selected: _inactifs,
              onSelected: (v) => setState(() => _inactifs = v),
            ),
            if (modifiable)
              FilledButton.icon(
                key: const Key('stock-nouvel-article'),
                onPressed: () => showDialog<void>(context: context, builder: (_) => const ArticleStockDialog()),
                icon: const Icon(Icons.add),
                label: Text(l.nouvelArticle),
              ),
          ],
        ),
        const SizedBox(height: 12),
        Expanded(
          child: articles.when(
            skipLoadingOnReload: true,
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Bandeau.erreur(l.erreurInattendue('$e')),
            data: (tous) {
              final liste = t.isEmpty
                  ? tous
                  : tous
                        .where((a) => '${a.libelle} ${a.article.emplacement ?? ''} ${a.article.note ?? ''}'.toLowerCase().contains(t))
                        .toList();
              if (liste.isEmpty) return ListeVide(l.aucunArticleStock, icone: Icons.warehouse_outlined);
              return Card(
                child: ListView.separated(
                  itemCount: liste.length,
                  separatorBuilder: (_, _) => const Divider(),
                  itemBuilder: (context, i) => _LigneArticle(a: liste[i], modifiable: modifiable),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _LigneArticle extends ConsumerWidget {
  const _LigneArticle({required this.a, required this.modifiable});
  final ArticleStockDetail a;
  final bool modifiable;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final vide = a.disponible <= 0;
    Future<void> ouvrir(Widget w) => showDialog<void>(context: context, builder: (_) => w);
    return ListTile(
      key: Key('article-${a.article.id}'),
      enabled: a.article.actif,
      leading: Icon(Icons.inventory_2_outlined, color: vide ? AppColors.texteSecondaire : AppColors.bleuAcier),
      title: Text(ltr(a.libelle), style: const TextStyle(fontWeight: FontWeight.w700)),
      subtitle: Text(
        [
          if (a.article.emplacement != null) '${l.emplacement} : ${a.article.emplacement}',
          if (a.article.note != null) a.article.note!,
          if (!a.article.actif) l.motifDesactive,
        ].join(' · '),
      ),
      onTap: () => ouvrir(MouvementsArticleDialog(a: a)),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(l.disponible, style: const TextStyle(fontSize: 11, color: AppColors.texteSecondaire)),
              Text(
                ltr(quantiteStock(l, a.disponible, a.article.unite)),
                key: Key('article-dispo-${a.article.id}'),
                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: vide ? AppColors.rouge : AppColors.bleuNuit),
              ),
            ],
          ),
          const SizedBox(width: 12),
          if (modifiable && a.article.actif) ...[
            IconButton(
              key: Key('article-entree-${a.article.id}'),
              tooltip: l.stockEntree,
              onPressed: () => ouvrir(MouvementStockDialog(a: a, sens: SensMouvement.entree)),
              icon: const Icon(Icons.add_box_outlined, color: AppColors.vert),
            ),
            IconButton(
              key: Key('article-sortie-${a.article.id}'),
              tooltip: l.stockSortie,
              onPressed: vide ? null : () => ouvrir(MouvementStockDialog(a: a, sens: SensMouvement.sortie)),
              icon: const Icon(Icons.indeterminate_check_box_outlined, color: AppColors.orange),
            ),
            IconButton(
              key: Key('article-inventaire-${a.article.id}'),
              tooltip: l.stockInventaire,
              onPressed: () => ouvrir(MouvementStockDialog(a: a, sens: SensMouvement.inventaire)),
              icon: const Icon(Icons.fact_check_outlined),
            ),
          ],
          if (modifiable)
            PopupMenuButton<String>(
              onSelected: (v) {
                switch (v) {
                  case 'modifier':
                    ouvrir(ArticleStockDialog(article: a.article));
                  case 'actif':
                    executer(
                      context,
                      () => ref.read(stockRepoProvider).definirActif(a.article.id, !a.article.actif, acteur: ref.read(acteurProvider)),
                    );
                }
              },
              itemBuilder: (_) => [
                PopupMenuItem(value: 'modifier', child: Text(l.actionModifier)),
                PopupMenuItem(value: 'actif', child: Text(a.article.actif ? l.actionDesactiver : l.actionReactiver)),
              ],
            ),
        ],
      ),
    );
  }
}

// ======================================================================= Article
class ArticleStockDialog extends ConsumerStatefulWidget {
  const ArticleStockDialog({super.key, this.article, this.matiereInitiale});
  final ArticleStock? article;
  final String? matiereInitiale;

  @override
  ConsumerState<ArticleStockDialog> createState() => _ArticleStockDialogState();
}

class _ArticleStockDialogState extends ConsumerState<ArticleStockDialog> {
  late String? _matiere = widget.article?.matiereId ?? widget.matiereInitiale;
  late final _dimension = TextEditingController(text: widget.article?.dimension ?? '');
  late final _emplacement = TextEditingController(text: widget.article?.emplacement ?? '');
  late final _note = TextEditingController(text: widget.article?.note ?? '');
  late String _unite = widget.article?.unite ?? 'm';
  final _quantite = TextEditingController();
  String _origine = 'initial';

  @override
  void dispose() {
    for (final c in [_dimension, _emplacement, _note, _quantite]) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final matieres = ref.watch(matieresActivesProvider).value ?? const <Matiere>[];
    final nouveau = widget.article == null;
    return AlertDialog(
      title: Text(nouveau ? l.nouvelArticle : l.modifierArticle),
      content: SizedBox(
        width: 480,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              DropdownButtonFormField<String?>(
                key: const Key('article-matiere'),
                initialValue: matieres.any((m) => m.id == _matiere) ? _matiere : null,
                decoration: InputDecoration(labelText: l.matiere),
                items: [
                  const DropdownMenuItem<String?>(value: null, child: Text('—')),
                  for (final m in matieres)
                    DropdownMenuItem<String?>(value: m.id, child: Text(m.forme == null ? m.nom : '${m.nom} (${m.forme})')),
                ],
                onChanged: (v) => setState(() => _matiere = v),
              ),
              const SizedBox(height: 12),
              TextField(
                key: const Key('article-dimension'),
                controller: _dimension,
                autofocus: true,
                decoration: InputDecoration(labelText: '${l.dimension} *', helperText: l.dimensionAide),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Text(l.unite, style: const TextStyle(fontSize: 12, color: AppColors.texteSecondaire)),
                  const SizedBox(width: 12),
                  SegmentedButton<String>(
                    segments: [
                      ButtonSegment(value: 'm', label: Text(l.uniteM)),
                      ButtonSegment(value: 'kg', label: Text(l.uniteKg)),
                      ButtonSegment(value: 'piece', label: Text(l.unitePiece)),
                    ],
                    selected: {_unite},
                    onSelectionChanged: (s) => setState(() => _unite = s.first),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _emplacement,
                decoration: InputDecoration(labelText: l.emplacement),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _note,
                decoration: InputDecoration(labelText: l.note),
              ),
              if (nouveau) ...[
                const SizedBox(height: 16),
                const Divider(),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        key: const Key('article-quantite'),
                        controller: _quantite,
                        inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))],
                        decoration: InputDecoration(labelText: l.quantite, suffixText: libelleUnite(l, _unite)),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _ChoixOrigine(valeur: _origine, onChanged: (v) => setState(() => _origine = v)),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l.actionAnnuler)),
        FilledButton(
          key: const Key('article-enregistrer'),
          onPressed: () async {
            final repo = ref.read(stockRepoProvider);
            final acteur = ref.read(acteurProvider);
            final q = double.tryParse(_quantite.text.replaceAll(',', '.'));
            final ok = await executer(context, () async {
              final id = await repo.enregistrer(
                id: widget.article?.id,
                matiereId: _matiere,
                dimension: _dimension.text,
                unite: _unite,
                emplacement: _emplacement.text,
                note: _note.text,
                acteur: acteur,
              );
              if (nouveau && q != null && q > 0) await repo.entree(id, quantite: q, origine: _origine, acteur: acteur);
            });
            if (ok && context.mounted) Navigator.of(context).pop();
          },
          child: Text(l.actionEnregistrer),
        ),
      ],
    );
  }
}

class _ChoixOrigine extends StatelessWidget {
  const _ChoixOrigine({required this.valeur, required this.onChanged});
  final String valeur;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return DropdownButtonFormField<String>(
      key: const Key('mouvement-origine'),
      initialValue: valeur,
      isExpanded: true,
      decoration: InputDecoration(labelText: l.origine),
      items: [
        for (final o in const ['initial', 'reste', 'achat', 'manuel'])
          DropdownMenuItem(
            value: o,
            child: Text(libelleOrigine(l, o), overflow: TextOverflow.ellipsis),
          ),
      ],
      onChanged: (v) => onChanged(v ?? valeur),
    );
  }
}

// ======================================================================= Mouvements
/// Entrée, sortie ou inventaire.
enum SensMouvement { entree, sortie, inventaire }

/// Entrée, sortie ou inventaire d'un article. [pieceId] : reste d'une pièce (Fiche pièce).
class MouvementStockDialog extends ConsumerStatefulWidget {
  const MouvementStockDialog({super.key, required this.a, required this.sens});
  final ArticleStockDetail a;
  final SensMouvement sens;

  @override
  ConsumerState<MouvementStockDialog> createState() => _MouvementStockDialogState();
}

class _MouvementStockDialogState extends ConsumerState<MouvementStockDialog> {
  final _quantite = TextEditingController();
  final _note = TextEditingController();
  String _origine = 'reste';

  @override
  void dispose() {
    _quantite.dispose();
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final a = widget.a;
    final titre = switch (widget.sens) {
      SensMouvement.entree => l.stockEntree,
      SensMouvement.sortie => l.stockSortie,
      SensMouvement.inventaire => l.stockInventaire,
    };
    return AlertDialog(
      title: Text('$titre · ${a.libelle}'),
      content: SizedBox(
        width: 440,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l.disponibleStock(quantiteStock(l, a.disponible, a.article.unite)), style: const TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 12),
            TextField(
              key: const Key('mouvement-quantite'),
              controller: _quantite,
              autofocus: true,
              inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))],
              decoration: InputDecoration(
                labelText: widget.sens == SensMouvement.inventaire ? l.quantiteComptee : l.quantite,
                suffixText: libelleUnite(l, a.article.unite),
              ),
            ),
            if (widget.sens == SensMouvement.entree) ...[
              const SizedBox(height: 12),
              _ChoixOrigine(valeur: _origine, onChanged: (v) => setState(() => _origine = v)),
            ],
            const SizedBox(height: 12),
            TextField(
              key: const Key('mouvement-note'),
              controller: _note,
              decoration: InputDecoration(labelText: l.note),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l.actionAnnuler)),
        FilledButton(
          key: const Key('mouvement-valider'),
          onPressed: () async {
            final q = double.tryParse(_quantite.text.replaceAll(',', '.')) ?? -1;
            final repo = ref.read(stockRepoProvider);
            final acteur = ref.read(acteurProvider);
            double? ecart;
            final ok = await executer(context, () async {
              switch (widget.sens) {
                case SensMouvement.entree:
                  await repo.entree(a.article.id, quantite: q, origine: _origine, note: _note.text, acteur: acteur);
                case SensMouvement.sortie:
                  await repo.sortie(a.article.id, quantite: q, note: _note.text, acteur: acteur);
                case SensMouvement.inventaire:
                  ecart = await repo.inventaire(a.article.id, quantiteComptee: q, note: _note.text, acteur: acteur);
              }
            });
            if (!ok || !context.mounted) return;
            if (ecart != null) {
              afficherMessage(
                context,
                ecart == 0 ? l.aucunEcart : l.ecartInventaire('${ecart! > 0 ? '+' : ''}${quantiteStock(l, ecart!, a.article.unite)}'),
              );
            }
            Navigator.of(context).pop();
          },
          child: Text(l.actionConfirmer),
        ),
      ],
    );
  }
}

/// Historique d'un article : qui, quand, combien, d'où / pour quelle pièce.
class MouvementsArticleDialog extends ConsumerWidget {
  const MouvementsArticleDialog({super.key, required this.a});
  final ArticleStockDetail a;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final mvts = ref.watch(_mouvementsProvider(a.article.id)).value ?? const <MouvementDetail>[];
    final format = DateFormat.yMMMd(Localizations.localeOf(context).languageCode).add_Hm();
    return AlertDialog(
      title: Text('${l.stockMouvements} · ${a.libelle}'),
      content: SizedBox(
        width: 620,
        height: 460,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l.disponibleStock(quantiteStock(l, a.disponible, a.article.unite)), style: const TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 10),
            Expanded(
              child: Card(
                child: ListView.separated(
                  itemCount: mvts.length,
                  separatorBuilder: (_, _) => const Divider(),
                  itemBuilder: (_, i) {
                    final m = mvts[i].mouvement;
                    final entree = m.quantite >= 0;
                    return ListTile(
                      dense: true,
                      leading: Icon(
                        entree ? Icons.add_circle_outline : Icons.remove_circle_outline,
                        color: entree ? AppColors.vert : AppColors.orange,
                      ),
                      title: Text(
                        [
                          libelleOrigine(l, m.origine),
                          if (mvts[i].pieceNumero != null) mvts[i].pieceNumero!,
                          if (m.note != null) m.note!,
                        ].join(' · '),
                      ),
                      subtitle: Text('${format.format(m.date.toLocal())} · ${mvts[i].auteur ?? l.systeme}'),
                      trailing: Text(
                        ltr('${entree ? '+' : '−'}${quantiteStock(l, m.quantite.abs(), a.article.unite)}'),
                        style: TextStyle(fontWeight: FontWeight.w800, color: entree ? AppColors.vert : AppColors.orange),
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
      actions: [TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l.actionFermer))],
    );
  }
}

/// « Reste → stock » depuis la fiche d'une pièce : la barre achetée trop longue, la
/// chute réutilisable… entre au magasin avec la pièce d'origine.
class ResteEnStockDialog extends ConsumerStatefulWidget {
  const ResteEnStockDialog({super.key, required this.pieceId, required this.numero, this.matiereId});
  final String pieceId;
  final String numero;
  final String? matiereId;

  @override
  ConsumerState<ResteEnStockDialog> createState() => _ResteEnStockDialogState();
}

class _ResteEnStockDialogState extends ConsumerState<ResteEnStockDialog> {
  String? _article;
  final _quantite = TextEditingController();
  final _note = TextEditingController();

  @override
  void dispose() {
    _quantite.dispose();
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final articles = [...ref.watch(articlesStockProvider(false)).value ?? const <ArticleStockDetail>[]]
      ..sort((a, b) => (a.article.matiereId == widget.matiereId ? 0 : 1) - (b.article.matiereId == widget.matiereId ? 0 : 1));
    final choisi = articles.where((a) => a.article.id == _article).firstOrNull;
    return AlertDialog(
      title: Text(l.resteDeLaPiece(widget.numero)),
      content: SizedBox(
        width: 460,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    key: const Key('reste-article'),
                    initialValue: _article,
                    isExpanded: true,
                    decoration: InputDecoration(labelText: l.articleExistantOuNouveau),
                    items: [
                      for (final a in articles)
                        DropdownMenuItem(
                          value: a.article.id,
                          child: Text('${a.libelle} · ${quantiteStock(l, a.disponible, a.article.unite)}', overflow: TextOverflow.ellipsis),
                        ),
                    ],
                    onChanged: (v) => setState(() => _article = v),
                  ),
                ),
                IconButton(
                  key: const Key('reste-nouvel-article'),
                  tooltip: l.nouvelArticle,
                  onPressed: () => showDialog<void>(
                    context: context,
                    builder: (_) => ArticleStockDialog(matiereInitiale: widget.matiereId),
                  ),
                  icon: const Icon(Icons.add),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              key: const Key('reste-quantite'),
              controller: _quantite,
              inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))],
              decoration: InputDecoration(
                labelText: '${l.quantite} *',
                suffixText: choisi == null ? null : libelleUnite(l, choisi.article.unite),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _note,
              decoration: InputDecoration(labelText: l.note),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l.actionAnnuler)),
        FilledButton(
          key: const Key('reste-valider'),
          onPressed: _article == null
              ? null
              : () async {
                  final q = double.tryParse(_quantite.text.replaceAll(',', '.')) ?? -1;
                  final ok = await executer(
                    context,
                    () => ref
                        .read(stockRepoProvider)
                        .entree(
                          _article!,
                          quantite: q,
                          origine: 'reste',
                          pieceId: widget.pieceId,
                          note: _note.text,
                          acteur: ref.read(acteurProvider),
                        ),
                    succes: l.actionStockEntree,
                  );
                  if (ok && context.mounted) Navigator.of(context).pop();
                },
          child: Text(l.actionConfirmer),
        ),
      ],
    );
  }
}
