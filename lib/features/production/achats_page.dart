part of 'etapes_pages.dart';

// Achats : matière achetée / prise du stock, quantités proposées.
// ======================================================================= Achats
class AchatsPage extends ConsumerWidget {
  const AchatsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final ok = peutConfirmer(ref, EtapeCode.achats);
    return PanneauxRedimensionnables(
      cle: 'achats.pieces',
      defaut: 640,
      max: 1100,
      premier: PageEtape(
        etape: EtapeCode.achats,
        vide: l.aucunAchat,
        aide: l.aideAchats,
        infos: (_, _, p) => _InfosMatiere(p: p),
        actions: (context, ref, p) => [
          if (ok)
            MenuAnchor(
              menuChildren: [
                MenuItemButton(
                  key: Key('commander-${p.piece.id}'),
                  leadingIcon: const Icon(Icons.shopping_cart_outlined),
                  onPressed: () => showDialog<void>(
                    context: context,
                    builder: (_) => CommanderDialog(piece: p),
                  ),
                  child: Text(l.commanderAuFournisseur),
                ),
                MenuItemButton(
                  key: Key('lancer-partiel-${p.piece.id}'),
                  leadingIcon: const Icon(Icons.call_split),
                  onPressed: p.piece.quantite < 2
                      ? null
                      : () => showDialog<void>(
                          context: context,
                          builder: (_) => LancerPartielDialog(piece: p),
                        ),
                  child: Text(l.lancerPartielTitre),
                ),
                MenuItemButton(
                  key: Key('besoin-${p.piece.id}'),
                  leadingIcon: const Icon(Icons.build_outlined),
                  onPressed: () => showDialog<void>(
                    context: context,
                    builder: (_) => BesoinDialog(piece: p),
                  ),
                  child: Text(l.besoinAAcheter),
                ),
              ],
              builder: (context, menu, _) => IconButton(
                key: Key('menu-achat-${p.piece.id}'),
                tooltip: l.plusDActions,
                onPressed: () => menu.isOpen ? menu.close() : menu.open(),
                icon: const Icon(Icons.more_vert),
              ),
            ),
          if (ok)
            FilledButton.tonalIcon(
              key: Key('acheter-${p.piece.id}'),
              onPressed: () => showDialog<void>(
                context: context,
                builder: (_) => AchatDialog(p: p),
              ),
              icon: const Icon(Icons.shopping_cart_checkout),
              label: Text(l.matierePrete),
            ),
        ],
      ),
      second: const PanneauAchatsEnCours(),
    );
  }
}

/// Matière choisie en Préparation (nom, forme) et brut, affichés aux Achats.
final _matieresParIdProvider = StreamProvider<Map<String, Matiere>>(
  (ref) => ref.watch(matieresRepoProvider).surveiller(inclureInactives: true).map((ms) => {for (final m in ms) m.id: m}),
);

class _InfosMatiere extends ConsumerWidget {
  const _InfosMatiere({required this.p});
  final PieceSuivi p;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final m = p.piece.matiereId == null ? null : ref.watch(_matieresParIdProvider).value?[p.piece.matiereId];
    final morceaux = [
      if (m != null) '${l.matiere} : ${ltr('${m.nom}${m.forme == null || m.forme!.isEmpty ? '' : ' (${m.forme})'}')}',
      if (p.piece.brut != null) '${l.brut} : ${ltr(p.piece.brut!)}',
    ];
    if (morceaux.isEmpty) return const SizedBox.shrink();
    return Text(
      morceaux.join('  ·  '),
      key: Key('achat-matiere-${p.piece.id}'),
      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
    );
  }
}

/// 0,6 → « 0,6 » ; 18 → « 18 » (virgule décimale, 3 décimales au plus).
String formaterQuantiteAchat(double v) {
  final t = v.toStringAsFixed(3).replaceFirst(RegExp(r'\.?0+$'), '');
  return t.replaceAll('.', ',');
}

/// Provenance de la matière aux Achats.
enum ProvenanceMatiere { achat, stock, lesDeux }

class AchatDialog extends ConsumerStatefulWidget {
  const AchatDialog({super.key, required this.p});
  final PieceSuivi p;

  @override
  ConsumerState<AchatDialog> createState() => _AchatDialogState();
}

class _AchatDialogState extends ConsumerState<AchatDialog> {
  final _form = GlobalKey<FormState>();
  final _qte = TextEditingController();
  final _qteStock = TextEditingController();
  final _fournisseur = TextEditingController();
  final _prix = TextEditingController();
  final _prixStock = TextEditingController();
  final _focusFournisseur = FocusNode();
  late String _unite = AchatPropose.longueurDuBrut(widget.p.piece.brut) != null ? 'm' : 'kg';
  var _provenance = ProvenanceMatiere.achat;

  /// Article du magasin d'où sort la matière (null = non suivi au magasin).
  String? _article;
  bool _articleChoisi = false;
  List<String> _fournisseurs = const [];

  bool get _avecAchat => _provenance != ProvenanceMatiere.stock;
  bool get _avecStock => _provenance != ProvenanceMatiere.achat;

  @override
  void initState() {
    super.initState();
    ref.read(fluxRepoProvider).fournisseursConnus().then((f) {
      if (mounted) setState(() => _fournisseurs = f);
    });
  }

  @override
  void dispose() {
    for (final c in [_qte, _qteStock, _fournisseur, _prix, _prixStock]) {
      c.dispose();
    }
    _focusFournisseur.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final nombres = [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))];
    double? lire(String s) => double.tryParse(s.replaceAll(',', '.'));
    String? quantiteObligatoire(String? v) => (lire(v ?? '') ?? 0) > 0 ? null : l.erreurQuantite;
    String? nombreOptionnel(String? v) => (v ?? '').trim().isEmpty || lire(v!) != null ? null : l.erreurNombre;
    final pr = AchatPropose.calculer(quantitePieces: widget.p.piece.quantite, unite: _unite, brut: widget.p.piece.brut);
    // Proposition : la quantité totale nécessaire ; « stock + achat » → ce qui reste à acheter.
    Widget proposition() {
      if (pr == null) return const SizedBox(height: 12);
      final q = formaterQuantiteAchat(pr.quantite);
      final calcul = pr.longueurMm == null
          ? '${widget.p.piece.quantite} = $q'
          : '${widget.p.piece.quantite} × ${formaterQuantiteAchat(pr.longueurMm!)} mm = $q m';
      final stock = lire(_qteStock.text) ?? 0;
      final resteAAcheter = pr.quantite - stock;
      final mixte = _provenance == ProvenanceMatiere.lesDeux && stock > 0 && resteAAcheter > 0;
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            const Icon(Icons.lightbulb_outline, size: 18, color: AppColors.ambre),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                mixte
                    ? '${l.quantiteProposee(calcul)}\n${l.resteAAcheter('$q − ${formaterQuantiteAchat(stock)} = ${formaterQuantiteAchat(resteAAcheter)}')}'
                    : l.quantiteProposee(calcul),
                key: const Key('achat-propose'),
                style: const TextStyle(fontSize: 13),
              ),
            ),
            TextButton(
              key: const Key('achat-utiliser'),
              onPressed: () => setState(() {
                switch (_provenance) {
                  case ProvenanceMatiere.achat:
                    _qte.text = q;
                  case ProvenanceMatiere.stock:
                    _qteStock.text = q;
                  case ProvenanceMatiere.lesDeux:
                    if (mixte) {
                      _qte.text = formaterQuantiteAchat(resteAAcheter);
                    } else {
                      _qteStock.text = q;
                    }
                }
              }),
              child: Text(l.utiliser),
            ),
          ],
        ),
      );
    }

    // Articles du magasin : même matière et même diamètre que le brut d'abord ; le premier qui en
    // a est proposé. Un autre diamètre reste au choix, il n'est jamais proposé tout seul.
    final voulue = DimensionMatiere.duBrut(widget.p.piece.brut);
    bool autreTaille(ArticleStockDetail x) => voulue != null && x.dimension.forme != FormeMatiere.autre && x.dimension != voulue;
    final articles = [...ref.watch(articlesStockProvider(false)).value ?? const <ArticleStockDetail>[]]
      ..sort((a, b) {
        int rang(ArticleStockDetail x) =>
            (x.article.matiereId == widget.p.piece.matiereId ? 0 : 4) + (x.dimension == voulue ? 0 : 2) + (x.disponible > 0 ? 0 : 1);
        final r = rang(a) - rang(b);
        return r != 0 ? r : a.dimension.compareTo(b.dimension);
      });
    if (!_articleChoisi && articles.isNotEmpty) {
      final propose = articles.first;
      if (propose.disponible > 0 &&
          !autreTaille(propose) &&
          (widget.p.piece.matiereId == null || propose.article.matiereId == widget.p.piece.matiereId)) {
        _article = propose.article.id;
      }
      _articleChoisi = true;
    }
    final article = articles.where((a) => a.article.id == _article).firstOrNull;
    final choixArticle = Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: DropdownButtonFormField<String?>(
        key: const Key('achat-article-stock'),
        initialValue: _article,
        isExpanded: true,
        decoration: InputDecoration(labelText: l.articleStock, prefixIcon: const Icon(Icons.warehouse_outlined, size: 20)),
        items: [
          DropdownMenuItem<String?>(value: null, child: Text(l.articleNonSuivi)),
          for (final a in articles)
            DropdownMenuItem<String?>(
              value: a.article.id,
              enabled: a.disponible > 0,
              child: Text(
                '${a.libelle} · ${l.disponibleStock(quantiteStock(l, a.disponible, a.article.unite))}',
                overflow: TextOverflow.ellipsis,
              ),
            ),
        ],
        onChanged: (v) => setState(() {
          _article = v;
          _articleChoisi = true;
        }),
      ),
    );
    final champStock = Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Expanded(
            child: TextFormField(
              key: const Key('achat-quantite-stock'),
              controller: _qteStock,
              inputFormatters: nombres,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                labelText: '${l.quantiteStock} *',
                prefixIcon: const Icon(Icons.inventory_2_outlined, size: 20),
                suffixText: article == null ? null : libelleUnite(l, article.article.unite),
              ),
              validator: (v) {
                final e = quantiteObligatoire(v);
                if (e != null || article == null) return e;
                return lire(v!)! > article.disponible + 1e-9 ? l.erreurStockInsuffisant : null;
              },
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: TextFormField(
              key: const Key('achat-prix-stock'),
              controller: _prixStock,
              inputFormatters: nombres,
              decoration: InputDecoration(labelText: l.valeurStock, suffixText: 'DA', helperText: l.valeurStockAide, helperMaxLines: 2),
              validator: nombreOptionnel,
            ),
          ),
        ],
      ),
    );
    final champAchat = TextFormField(
      key: const Key('achat-quantite'),
      controller: _qte,
      autofocus: true,
      inputFormatters: nombres,
      decoration: InputDecoration(labelText: '${l.quantiteAchetee} *', prefixIcon: const Icon(Icons.shopping_cart_outlined, size: 20)),
      validator: quantiteObligatoire,
    );
    return AlertDialog(
      title: Text('${l.matierePrete} · ${widget.p.numero}'),
      content: SizedBox(
        width: 500,
        child: Form(
          key: _form,
          // Une erreur affichée s'efface dès que la valeur est corrigée.
          autovalidateMode: AutovalidateMode.onUserInteractionIfError,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _InfosMatiere(p: widget.p),
                const SizedBox(height: 14),
                Text(l.provenanceMatiere, style: const TextStyle(fontSize: 12, color: AppColors.texteSecondaire)),
                const SizedBox(height: 6),
                SegmentedButton<ProvenanceMatiere>(
                  key: const Key('achat-provenance'),
                  segments: [
                    ButtonSegment(
                      value: ProvenanceMatiere.achat,
                      icon: const Icon(Icons.shopping_cart_outlined, size: 18),
                      label: Text(l.provenanceAchat),
                    ),
                    ButtonSegment(
                      value: ProvenanceMatiere.stock,
                      icon: const Icon(Icons.inventory_2_outlined, size: 18),
                      label: Text(l.provenanceStock),
                    ),
                    ButtonSegment(
                      value: ProvenanceMatiere.lesDeux,
                      icon: const Icon(Icons.call_merge, size: 18),
                      label: Text(l.provenanceLesDeux),
                    ),
                  ],
                  selected: {_provenance},
                  onSelectionChanged: (s) => setState(() => _provenance = s.first),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Text(l.unite, style: const TextStyle(fontSize: 12, color: AppColors.texteSecondaire)),
                    const SizedBox(width: 12),
                    SegmentedButton<String>(
                      segments: [
                        ButtonSegment(value: 'kg', label: Text(l.uniteKg)),
                        ButtonSegment(value: 'm', label: Text(l.uniteM)),
                        ButtonSegment(value: 'piece', label: Text(l.unitePiece)),
                      ],
                      selected: {_unite},
                      onSelectionChanged: (s) => setState(() => _unite = s.first),
                    ),
                  ],
                ),
                proposition(),
                if (_avecStock) ...[choixArticle, champStock],
                if (_avecAchat) ...[
                  champAchat,
                  const SizedBox(height: 12),
                  RawAutocomplete<String>(
                    textEditingController: _fournisseur,
                    focusNode: _focusFournisseur,
                    optionsBuilder: (v) {
                      final t = v.text.trim().toLowerCase();
                      return _fournisseurs.where((f) => t.isEmpty || f.toLowerCase().contains(t)).take(12);
                    },
                    fieldViewBuilder: (context, c, f, _) => TextFormField(
                      key: const Key('achat-fournisseur'),
                      controller: c,
                      focusNode: f,
                      decoration: InputDecoration(
                        labelText: l.fournisseur,
                        helperText: _fournisseurs.isEmpty ? null : l.fournisseursConnus,
                        suffixIcon: _fournisseurs.isEmpty ? null : const Icon(Icons.arrow_drop_down),
                      ),
                    ),
                    optionsViewBuilder: (context, choisir, options) => Align(
                      alignment: AlignmentDirectional.topStart,
                      child: Material(
                        elevation: 6,
                        borderRadius: BorderRadius.circular(8),
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 476, maxHeight: 260),
                          child: ListView(
                            shrinkWrap: true,
                            padding: EdgeInsets.zero,
                            children: [for (final o in options) ListTile(dense: true, title: Text(o), onTap: () => choisir(o))],
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _prix,
                    inputFormatters: nombres,
                    decoration: InputDecoration(labelText: l.prixAchatTotal, suffixText: 'DA', helperText: l.prixAchatAide),
                    validator: nombreOptionnel,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l.actionAnnuler)),
        FilledButton(
          key: const Key('achat-valider'),
          onPressed: () async {
            if (!_form.currentState!.validate()) return;
            final ok = await executerAvance(
              context,
              ref,
              () => ref
                  .read(fluxRepoProvider)
                  .confirmerAchat(
                    widget.p.piece.id,
                    quantite: _avecAchat ? lire(_qte.text)! : 0,
                    quantiteStock: _avecStock ? lire(_qteStock.text)! : 0,
                    unite: _unite,
                    fournisseur: _avecAchat ? _fournisseur.text : null,
                    prix: _avecAchat ? lire(_prix.text) : null,
                    prixStock: _avecStock ? lire(_prixStock.text) : null,
                    articleStockId: _avecStock ? _article : null,
                    acteur: ref.read(acteurProvider),
                  ),
              pieceId: widget.p.piece.id,
              numero: widget.p.numero,
            );
            if (ok && context.mounted) Navigator.of(context).pop();
          },
          child: Text(l.actionConfirmer),
        ),
      ],
    );
  }
}
