part of 'etapes_pages.dart';

// Préparation : gamme (opérations, machines, temps estimés), plan, matière.
// ======================================================================= Préparation
class PreparationPage extends ConsumerWidget {
  const PreparationPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final ok = peutConfirmer(ref, EtapeCode.ingenieur);
    return PageEtape(
      etape: EtapeCode.ingenieur,
      vide: l.aucunePieceEtape,
      aide: l.aidePreparation,
      infos: (_, _, p) => p.piece.brut == null ? null : Text('${l.brut} : ${ltr(p.piece.brut!)}', style: const TextStyle(fontSize: 12)),
      actions: (context, ref, p) => [
        BoutonPlan(pieceId: p.piece.id, ajout: true),
        const SizedBox(width: 8),
        if (ok)
          IconButton(
            key: Key('outillage-${p.piece.id}'),
            tooltip: l.besoinAAcheter,
            onPressed: () => showDialog<void>(
              context: context,
              builder: (_) => BesoinDialog(piece: p),
            ),
            icon: const Icon(Icons.add_shopping_cart),
          ),
        if (ok)
          OutlinedButton.icon(
            key: Key('preparer-${p.piece.id}'),
            onPressed: () => showDialog<void>(
              context: context,
              builder: (_) => GammeDialog(p: p),
            ),
            icon: const Icon(Icons.architecture, size: 18),
            label: Text(l.gamme),
          ),
        const SizedBox(width: 8),
        if (ok) _boutonAvancer(context, ref, p),
      ],
    );
  }
}

class _LigneOp {
  _LigneOp([
    String d = '',
    this.type,
    double? minutes,
    this.premiere = false,
    this.controleApres = false,
    this.nature = 'usinage',
    this.externe = false,
    String? fournisseur,
  ]) : description = TextEditingController(text: d),
       minutes = TextEditingController(text: minutes == null ? '' : _texteMinutes(minutes)),
       fournisseur = TextEditingController(text: fournisseur ?? '');
  final TextEditingController description;

  /// Temps estimé par pièce (minutes, décimales acceptées : 2,5).
  final TextEditingController minutes;
  String? type;

  /// Contrôle de la 1ère pièce avant la série / contrôle après l'opération.
  bool premiere;
  bool controleApres;

  /// Type d'opération et où elle est faite (atelier / sous-traitant).
  String nature;
  bool externe;
  final TextEditingController fournisseur;

  double? get minutesValeur => double.tryParse(minutes.text.trim().replaceAll(',', '.'));
  void dispose() {
    description.dispose();
    minutes.dispose();
    fournisseur.dispose();
  }

  static String _texteMinutes(double m) => m == m.roundToDouble() ? '${m.round()}' : '$m';
}

/// Gamme : opérations dans l'ordre + type de machine conseillé, brut et matière.
class GammeDialog extends ConsumerStatefulWidget {
  const GammeDialog({super.key, required this.p});
  final PieceSuivi p;

  @override
  ConsumerState<GammeDialog> createState() => _GammeDialogState();
}

class _GammeDialogState extends ConsumerState<GammeDialog> {
  late final _brut = TextEditingController(text: widget.p.piece.brut ?? '');
  late String? _matiere = widget.p.piece.matiereId;
  final _ops = <_LigneOp>[];
  final _verrouillees = <Operation>[];
  bool _charge = false;
  late final DateTime _ouverteA = ref.read(horlogeProvider).maintenant();

  @override
  void initState() {
    super.initState();
    ref.read(fluxRepoProvider).operations(widget.p.piece.id).then((ops) {
      if (!mounted) return;
      setState(() {
        _verrouillees.addAll(ops.where((o) => o.statut != 'a_faire'));
        _ops.addAll([
          for (final o in ops.where((o) => o.statut == 'a_faire'))
            _LigneOp(
              o.description,
              o.typeMachine,
              o.minutesEstimees,
              o.controlePremiere,
              o.controleApres,
              o.nature,
              o.externe,
              o.fournisseur,
            ),
        ]);
        if (_ops.isEmpty && _verrouillees.isEmpty) _ops.add(_LigneOp());
        _charge = true;
      });
    });
  }

  @override
  void dispose() {
    _brut.dispose();
    for (final o in _ops) {
      o.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final types = {for (final m in ref.watch(machinesActivesProvider).value ?? const []) m.machine.type}.toList()..sort();
    final matieres = ref.watch(matieresActivesProvider).value ?? const <Matiere>[];
    final natures = ref.watch(naturesOperationProvider).value ?? NaturesOperation.depuisJson(null);
    return AlertDialog(
      title: Text('${l.gamme} · ${widget.p.numero} ${widget.p.piece.designation}'),
      content: SizedBox(
        width: 720,
        child: !_charge
            ? const SizedBox(height: 120, child: Center(child: CircularProgressIndicator()))
            : SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Haut aligné : le texte d'aide sous « Brut » ne décale plus « Matière ».
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: TextField(
                            key: const Key('gamme-brut'),
                            controller: _brut,
                            decoration: InputDecoration(labelText: l.brut, helperText: l.brutAide),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: DropdownButtonFormField<String?>(
                            initialValue: matieres.any((m) => m.id == _matiere) ? _matiere : null,
                            decoration: InputDecoration(labelText: l.matiere),
                            items: [
                              DropdownMenuItem(value: null, child: Text(l.aucune)),
                              for (final m in matieres) DropdownMenuItem(value: m.id, child: Text(m.nom)),
                            ],
                            onChanged: (v) => setState(() => _matiere = v),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      l.operations,
                      style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.bleuNuit),
                    ),
                    Text(
                      '${l.operationsAide} ${l.minParPieceAide}',
                      style: const TextStyle(fontSize: 12, color: AppColors.texteSecondaire),
                    ),
                    const SizedBox(height: 8),
                    for (final o in _verrouillees)
                      ListTile(
                        dense: true,
                        leading: const Icon(Icons.lock_outline, size: 18),
                        title: Text(o.description),
                        subtitle: Text(o.statut == 'terminee' ? l.operationTerminee : l.operationEnCours),
                      ),
                    for (var i = 0; i < _ops.length; i++)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              children: [
                                SizedBox(
                                  width: 28,
                                  child: Text('${_verrouillees.length + i + 1}.', style: const TextStyle(fontWeight: FontWeight.w700)),
                                ),
                                Expanded(
                                  flex: 3,
                                  child: TextField(
                                    key: Key('gamme-op-$i'),
                                    controller: _ops[i].description,
                                    decoration: InputDecoration(hintText: l.operationExemple, isDense: true),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  flex: 2,
                                  child: DropdownButtonFormField<String?>(
                                    initialValue: types.contains(_ops[i].type) ? _ops[i].type : null,
                                    isDense: true,
                                    isExpanded: true,
                                    decoration: InputDecoration(hintText: l.typeMachine, isDense: true),
                                    items: [
                                      DropdownMenuItem(value: null, child: Text(l.indifferent)),
                                      for (final t in types) DropdownMenuItem(value: t, child: Text(t)),
                                    ],
                                    onChanged: (v) => setState(() => _ops[i].type = v),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                SizedBox(
                                  width: 128,
                                  child: TextField(
                                    key: Key('gamme-min-$i'),
                                    controller: _ops[i].minutes,
                                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                    inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))],
                                    decoration: InputDecoration(labelText: l.minParPiece, isDense: true),
                                  ),
                                ),
                                IconButton(
                                  key: Key('gamme-premiere-$i'),
                                  tooltip: '${l.optPremiere} : ${l.optPremiereAide}',
                                  isSelected: _ops[i].premiere,
                                  color: AppColors.texteSecondaire,
                                  selectedIcon: const Icon(Icons.looks_one, color: AppColors.bleuAcier),
                                  onPressed: () => setState(() => _ops[i].premiere = !_ops[i].premiere),
                                  icon: const Icon(Icons.looks_one_outlined),
                                ),
                                IconButton(
                                  key: Key('gamme-controle-apres-$i'),
                                  tooltip: '${l.optControleApres} : ${l.optControleApresAide}',
                                  isSelected: _ops[i].controleApres,
                                  color: AppColors.texteSecondaire,
                                  selectedIcon: const Icon(Icons.rule, color: AppColors.bleuAcier),
                                  onPressed: () => setState(() => _ops[i].controleApres = !_ops[i].controleApres),
                                  icon: const Icon(Icons.rule_outlined),
                                ),
                                IconButton(
                                  tooltip: l.actionSupprimer,
                                  onPressed: () => setState(() => _ops.removeAt(i).dispose()),
                                  icon: const Icon(Icons.close, size: 18),
                                ),
                              ],
                            ),
                            // Type d'opération + où elle est faite (atelier ou sous-traitant).
                            Padding(
                              padding: const EdgeInsetsDirectional.only(start: 28, top: 6),
                              child: Row(
                                children: [
                                  SizedBox(
                                    width: 220,
                                    child: DropdownButtonFormField<String>(
                                      key: Key('gamme-nature-$i'),
                                      initialValue: natures.any((n) => n.code == _ops[i].nature)
                                          ? _ops[i].nature
                                          : NaturesOperation.usinage,
                                      isDense: true,
                                      isExpanded: true,
                                      decoration: InputDecoration(labelText: l.natureLabel, isDense: true),
                                      items: [
                                        for (final n in natures.where((n) => n.actif || n.code == _ops[i].nature))
                                          DropdownMenuItem(
                                            value: n.code,
                                            child: Text(libelleNature(l, n.code, natures), overflow: TextOverflow.ellipsis),
                                          ),
                                      ],
                                      onChanged: (v) => setState(() {
                                        final ancienne = natures.where((n) => n.code == _ops[i].nature).firstOrNull;
                                        final n = natures.firstWhere((x) => x.code == v);
                                        final o = _ops[i];
                                        // Description vide ou égale à l'ancien type : on met le nouveau.
                                        if (o.description.text.trim().isEmpty ||
                                            (ancienne != null && o.description.text.trim() == libelleNature(l, ancienne.code, natures))) {
                                          o.description.text = n.code == NaturesOperation.usinage ? '' : libelleNature(l, n.code, natures);
                                        }
                                        o.nature = n.code;
                                        o.externe = n.externe;
                                        if (n.externe && o.fournisseur.text.trim().isEmpty) o.fournisseur.text = n.fournisseur ?? '';
                                      }),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  SegmentedButton<bool>(
                                    key: Key('gamme-externe-$i'),
                                    showSelectedIcon: false,
                                    style: const ButtonStyle(visualDensity: VisualDensity.compact),
                                    segments: [
                                      ButtonSegment(
                                        value: false,
                                        icon: const Icon(Icons.home_work_outlined, size: 18),
                                        label: Text(l.dansAtelier),
                                      ),
                                      ButtonSegment(
                                        value: true,
                                        icon: const Icon(Icons.local_shipping_outlined, size: 18),
                                        label: Text(l.chezSousTraitant),
                                      ),
                                    ],
                                    selected: {_ops[i].externe},
                                    onSelectionChanged: (v) => setState(() => _ops[i].externe = v.first),
                                  ),
                                  if (_ops[i].externe) ...[
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: TextField(
                                        key: Key('gamme-fournisseur-$i'),
                                        controller: _ops[i].fournisseur,
                                        decoration: InputDecoration(labelText: l.sousTraitantLabel, isDense: true),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: TextButton.icon(
                        key: const Key('gamme-ajouter'),
                        onPressed: () => setState(() => _ops.add(_LigneOp())),
                        icon: const Icon(Icons.add),
                        label: Text(l.ajouterOperation),
                      ),
                    ),
                  ],
                ),
              ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l.actionAnnuler)),
        FilledButton(
          key: const Key('gamme-enregistrer'),
          onPressed: !_charge
              ? null
              : () async {
                  if (!await verifierModifConcurrente(context, ref, pieceIds: [widget.p.piece.id], ouverteA: _ouverteA)) return;
                  if (!context.mounted) return;
                  final ok = await executer(
                    context,
                    () => ref
                        .read(fluxRepoProvider)
                        .definirPreparation(
                          widget.p.piece.id,
                          operations: [for (final o in _ops) (description: o.description.text, typeMachine: o.type)],
                          minutesEstimees: [for (final o in _ops) o.minutesValeur],
                          options: [
                            for (final o in _ops)
                              OptionsOperation(
                                controlePremiere: o.premiere,
                                controleApres: o.controleApres,
                                nature: o.nature,
                                externe: o.externe,
                                fournisseur: o.fournisseur.text,
                              ),
                          ],
                          brut: _brut.text,
                          matiereId: _matiere,
                          acteur: ref.read(acteurProvider),
                        ),
                    succes: l.gammeEnregistree,
                  );
                  if (ok && context.mounted) Navigator.of(context).pop();
                },
          child: Text(l.actionEnregistrer),
        ),
      ],
    );
  }
}
