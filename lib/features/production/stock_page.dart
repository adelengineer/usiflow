import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../data/db/database.dart';
import '../../data/repositories/stock_repository.dart';
import '../../domain/dimension_matiere.dart';
import '../../domain/etapes.dart';
import '../../domain/permissions.dart' show Droit;
import '../../l10n/l10n.dart';
import '../../providers.dart';
import '../commun/filtres.dart';
import '../commun/widgets.dart';
import 'commandes_page.dart' show peutConfirmer;
import 'commun_production.dart';
import 'etapes_pages.dart' show matieresActivesProvider, formaterQuantiteAchat;
import '../commun/saisie_nombres.dart';
import '../settings/atelier_tabs.dart' show MatiereDialog;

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

String libelleForme(AppLocalizations l, FormeMatiere f) => switch (f) {
  FormeMatiere.rond => l.formeRond,
  FormeMatiere.carre => l.formeCarre,
  FormeMatiere.hexagone => l.formeHexagone,
  FormeMatiere.plat => l.formePlat,
  FormeMatiere.tube => l.formeTube,
  FormeMatiere.tole => l.formeTole,
  FormeMatiere.autre => l.formeAutre,
};

/// Noms des cotes à saisir pour une forme.
List<String> libellesCotes(AppLocalizations l, FormeMatiere f) => switch (f) {
  FormeMatiere.rond => [l.coteDiametre],
  FormeMatiere.carre => [l.coteCote],
  FormeMatiere.hexagone => [l.coteEntrePlats],
  FormeMatiere.plat => [l.coteLargeur, l.coteEpaisseur],
  FormeMatiere.tube => [l.coteDiametreExt, l.coteEpaisseur],
  FormeMatiere.tole => [l.coteEpaisseur],
  FormeMatiere.autre => const [],
};

// ======================================================================= Écran Stock
/// Magasin matière : pour chaque matière, ses diamètres / dimensions, disponible, entrées / sorties / inventaire.
class StockPage extends ConsumerStatefulWidget {
  const StockPage({super.key});

  @override
  ConsumerState<StockPage> createState() => _StockPageState();
}

class _StockPageState extends ConsumerState<StockPage> {
  String _recherche = '';
  bool _inactifs = false;
  String? _forme;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final modifiable = peutConfirmer(ref, EtapeCode.achats);
    final articles = ref.watch(articlesStockProvider(_inactifs));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 12,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            ChampRechercheListe(
              cleChamp: const Key('stock-recherche'),
              largeur: 320,
              valeur: _recherche,
              aide: l.rechercherStock,
              onChange: (v) => setState(() => _recherche = v),
            ),
            FiltreChoix(
              key: const Key('stock-forme'),
              libelle: l.formeStock,
              icone: Icons.category_outlined,
              choix: {for (final f in FormeMatiere.values) f.name: libelleForme(l, f)},
              valeur: _forme,
              onChange: (v) => setState(() => _forme = v),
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
              final liste = [
                for (final a in tous)
                  if ((_forme == null || a.dimension.forme.name == _forme) &&
                      correspond(_recherche, [a.libelle, libelleForme(l, a.dimension.forme), a.article.emplacement, a.article.note]))
                    a,
              ];
              if (liste.isEmpty && tous.isNotEmpty) {
                return AucunResultat(
                  onEffacer: () => setState(() {
                    _recherche = '';
                    _forme = null;
                  }),
                );
              }
              if (liste.isEmpty) return ListeVide(l.aucunArticleStock, icone: Icons.warehouse_outlined);
              // Une matière, puis chacun de ses diamètres / dimensions.
              final groupes = <String?, List<ArticleStockDetail>>{};
              for (final a in liste) {
                (groupes[a.matiereNom] ??= []).add(a);
              }
              final lignes = <Widget Function()>[
                for (final g in groupes.entries) ...[
                  () => _TitreMatiere(nom: g.key, articles: g.value),
                  for (final a in g.value) () => _LigneArticle(a: a, modifiable: modifiable),
                ],
              ];
              return Card(
                clipBehavior: Clip.antiAlias,
                child: ListView.separated(
                  padding: AppSizes.basDeListe,
                  itemCount: lignes.length,
                  separatorBuilder: (_, _) => const Divider(),
                  itemBuilder: (context, i) => lignes[i](),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

/// En-tête d'une matière : nombre de dimensions et total disponible, par unité.
class _TitreMatiere extends StatelessWidget {
  const _TitreMatiere({required this.nom, required this.articles});
  final String? nom;
  final List<ArticleStockDetail> articles;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final totaux = <String, double>{};
    for (final a in articles) {
      totaux[a.article.unite] = (totaux[a.article.unite] ?? 0) + a.disponible;
    }
    return Container(
      key: Key('stock-matiere-${nom ?? ''}'),
      color: AppColors.neutreFond,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          Expanded(
            child: Text(
              nom == null ? l.sansMatiere : ltr(nom!),
              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15, color: AppColors.bleuNuit),
            ),
          ),
          Text(
            [l.nombreDimensions(articles.length), for (final t in totaux.entries) ltr(quantiteStock(l, t.value, t.key))].join(' · '),
            style: const TextStyle(fontWeight: FontWeight.w600, color: AppColors.texteSecondaire),
          ),
        ],
      ),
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
      contentPadding: const EdgeInsetsDirectional.only(start: 32, end: 16),
      title: Text(ltr(a.dimension.libelle), style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
      subtitle: Text(
        [
          libelleForme(l, a.dimension.forme),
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
  late final _initiale = widget.article == null
      ? const DimensionMatiere(FormeMatiere.rond)
      : DimensionMatiere.lire(widget.article!.dimension);
  late FormeMatiere _forme = _initiale.forme;
  late final _libre = TextEditingController(text: _initiale.texte);
  late final _cotes = [
    for (var i = 0; i < 2; i++) TextEditingController(text: i < _initiale.cotes.length ? DimensionMatiere.cote(_initiale.cotes[i]) : ''),
  ];
  bool _incomplete = false;

  /// Matière ajoutée depuis cette fenêtre.
  String? _creee;

  DimensionMatiere get _dimension =>
      DimensionMatiere(_forme, texte: _libre.text, cotes: [for (var i = 0; i < _forme.nombreCotes; i++) lireNombre(_cotes[i].text) ?? 0]);
  late final _emplacement = TextEditingController(text: widget.article?.emplacement ?? '');
  late final _note = TextEditingController(text: widget.article?.note ?? '');
  late String _unite = widget.article?.unite ?? 'm';
  final _quantite = TextEditingController();
  String _origine = 'initial';

  @override
  void dispose() {
    for (final c in [_libre, ..._cotes, _emplacement, _note, _quantite]) {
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
              Row(
                children: [
                  Expanded(
                    child: KeyedSubtree(
                      // Le champ ne lit sa valeur qu'à la création : recréé quand la matière ajoutée arrive.
                      key: ValueKey(matieres.any((m) => m.id == _creee) ? _creee : null),
                      child: DropdownButtonFormField<String?>(
                        key: const Key('article-matiere'),
                        initialValue: matieres.any((m) => m.id == _matiere) ? _matiere : null,
                        isExpanded: true,
                        decoration: InputDecoration(labelText: l.matiere),
                        items: [
                          const DropdownMenuItem<String?>(value: null, child: Text('—')),
                          for (final m in matieres)
                            DropdownMenuItem<String?>(value: m.id, child: Text(m.forme == null ? m.nom : '${m.nom} (${m.forme})')),
                        ],
                        onChanged: (v) => setState(() => _matiere = v),
                      ),
                    ),
                  ),
                  // Atelier neuf : aucune matière à choisir, on l'ajoute sans quitter le Stock.
                  if (ref.watch(peutModifierReferentielProvider) &&
                      (ref.watch(sessionProvider)?.permissions.a(Droit.parametres) ?? false)) ...[
                    const SizedBox(width: 8),
                    TextButton.icon(
                      key: const Key('article-nouvelle-matiere'),
                      onPressed: () async {
                        final id = await showDialog<String>(context: context, builder: (_) => const MatiereDialog());
                        if (id != null && mounted) setState(() => _matiere = _creee = id);
                      },
                      icon: const Icon(Icons.add, size: 18),
                      label: Text(l.nouvelleMatiere),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 12),
              // La forme d'abord, puis seulement les cotes de cette forme.
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: DropdownButtonFormField<FormeMatiere>(
                      key: const Key('article-forme'),
                      initialValue: _forme,
                      isExpanded: true,
                      decoration: InputDecoration(labelText: l.formeStock),
                      items: [for (final f in FormeMatiere.values) DropdownMenuItem(value: f, child: Text(libelleForme(l, f)))],
                      onChanged: (v) => setState(() => _forme = v ?? _forme),
                    ),
                  ),
                  for (final (i, nom) in libellesCotes(l, _forme).indexed) ...[
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextField(
                        key: Key('article-cote-$i'),
                        controller: _cotes[i],
                        autofocus: i == 0,
                        inputFormatters: saisieNombre,
                        onChanged: (_) => setState(() => _incomplete = false),
                        decoration: InputDecoration(labelText: '$nom *'),
                      ),
                    ),
                  ],
                ],
              ),
              if (_forme == FormeMatiere.autre) ...[
                const SizedBox(height: 12),
                TextField(
                  key: const Key('article-dimension'),
                  controller: _libre,
                  onChanged: (_) => setState(() => _incomplete = false),
                  decoration: InputDecoration(labelText: '${l.dimensionLibre} *', helperText: l.dimensionLibreAide),
                ),
              ],
              if (_incomplete) ...[const SizedBox(height: 8), Bandeau.erreur(l.erreurStockDimension)],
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
                        inputFormatters: saisieNombre,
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
            if (!_dimension.complete) return setState(() => _incomplete = true);
            final repo = ref.read(stockRepoProvider);
            final acteur = ref.read(acteurProvider);
            final q = lireNombre(_quantite.text);
            final ok = await executer(context, () async {
              final id = await repo.enregistrer(
                id: widget.article?.id,
                matiereId: _matiere,
                dimension: _dimension.libelle,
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
              inputFormatters: saisieNombre,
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
            final q = lireNombre(_quantite.text) ?? -1;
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
              inputFormatters: saisieNombre,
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
                  final q = lireNombre(_quantite.text) ?? -1;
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
