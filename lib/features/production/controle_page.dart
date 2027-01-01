part of 'etapes_pages.dart';

// Contrôle : contrôle final, contrôles en cours de fabrication, rejet / retouche / dérogation.
// ======================================================================= Contrôle
class ControlePage extends ConsumerWidget {
  const ControlePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final ok = peutConfirmer(ref, EtapeCode.controle);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (ok) const _ControlesAtelier(),
        Expanded(
          child: PageEtape(
            etape: EtapeCode.controle,
            vide: l.aucunControle,
            aide: l.aideControle,
            infos: (_, _, p) =>
                Text(l.faiteAcceptee(p.piece.quantiteFaite, p.piece.quantiteAcceptee), style: const TextStyle(fontSize: 12)),
            actions: (context, ref, p) => [
              if (ok)
                FilledButton.tonalIcon(
                  key: Key('controler-${p.piece.id}'),
                  onPressed: () => showDialog<void>(
                    context: context,
                    builder: (_) => ControleDialog(p: p),
                  ),
                  icon: const Icon(Icons.fact_check_outlined),
                  label: Text(l.controler),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// En haut de Contrôle : 1ères pièces à valider et contrôles après une opération
/// (la machine ou l'opération suivante attend la décision).
class _ControlesAtelier extends ConsumerWidget {
  const _ControlesAtelier();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final premieres = ref.watch(premieresEnAttenteProvider).value ?? const <TravailEnFile>[];
    final inter = ref.watch(controlesIntermediairesProvider).value ?? const <ControleIntermediaireAFaire>[];
    if (premieres.isEmpty && inter.isEmpty) return const SizedBox.shrink();
    final repo = ref.read(atelierRepoProvider);
    final acteur = ref.read(acteurProvider);
    return Card(
      key: const Key('controles-atelier'),
      color: AppColors.infoFond,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (premieres.isNotEmpty) ...[
              Text(
                '${l.premieresAValider} (${premieres.length})',
                style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.bleuNuit),
              ),
              for (final t in premieres)
                ListTile(
                  dense: true,
                  onTap: () => ouvrirFicheParId(context, ref, t.pieceId),
                  leading: const Icon(Icons.fact_check_outlined, color: AppColors.bleuAcier),
                  title: Text('${t.numero} · ${t.designation}', style: const TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: Text('${t.operation} · ${t.machineNom} · ${t.ouvrierNom ?? '—'}'),
                  trailing: Wrap(
                    spacing: 8,
                    children: [
                      OutlinedButton.icon(
                        key: Key('premiere-refuser-${t.affectation.id}'),
                        style: OutlinedButton.styleFrom(foregroundColor: AppColors.rouge),
                        onPressed: () async {
                          final m = await choisirMotif(context, type: TypeMotif.rejet, titre: l.motifRejet);
                          if (m == null || !context.mounted) return;
                          await executer(
                            context,
                            () => repo.validerPremiere(
                              t.affectation.id,
                              conforme: false,
                              motifId: m.motifId,
                              motifTexte: m.texte,
                              acteur: acteur,
                            ),
                            succes: l.premiereRefuseeMsg,
                          );
                        },
                        icon: const Icon(Icons.close),
                        label: Text(l.refuser),
                      ),
                      FilledButton.icon(
                        key: Key('premiere-valider-${t.affectation.id}'),
                        style: FilledButton.styleFrom(backgroundColor: AppColors.vert),
                        onPressed: () => executer(
                          context,
                          () => repo.validerPremiere(t.affectation.id, conforme: true, acteur: acteur),
                          succes: l.premiereValideeMsg,
                        ),
                        icon: const Icon(Icons.check),
                        label: Text(l.valider),
                      ),
                    ],
                  ),
                ),
            ],
            if (inter.isNotEmpty) ...[
              if (premieres.isNotEmpty) const Divider(),
              Text(
                '${l.controlesIntermediaires} (${inter.length})',
                style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.bleuNuit),
              ),
              for (final c in inter)
                ListTile(
                  dense: true,
                  onTap: () => ouvrirFicheParId(context, ref, c.operation.pieceId),
                  leading: const Icon(Icons.rule, color: AppColors.bleuAcier),
                  title: Text('${c.numero} · ${c.designation}', style: const TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: Text(l.controleApresOp('${c.rang}. ${c.operation.description}')),
                  trailing: FilledButton.tonalIcon(
                    key: Key('controle-inter-${c.operation.id}'),
                    onPressed: () => showDialog<void>(
                      context: context,
                      builder: (_) => ControleDialog.intermediaire(c: c),
                    ),
                    icon: const Icon(Icons.fact_check_outlined),
                    label: Text(l.controler),
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Décision sur les pièces rejetées.
enum _Decision { retouche, rebut, refaire, derogation }

class ControleDialog extends ConsumerStatefulWidget {
  const ControleDialog({super.key, required PieceSuivi this.p}) : c = null;
  const ControleDialog.intermediaire({super.key, required ControleIntermediaireAFaire this.c}) : p = null;
  final PieceSuivi? p;

  /// Contrôle après une opération (avant la suivante).
  final ControleIntermediaireAFaire? c;

  @override
  ConsumerState<ControleDialog> createState() => _ControleDialogState();
}

class _ControleDialogState extends ConsumerState<ControleDialog> {
  late final _controlee = TextEditingController(text: '${_restant()}');
  final _rejetee = TextEditingController(text: '0');
  final _texte = TextEditingController();
  final _accord = TextEditingController();
  late String _mode = widget.p?.piece.modeControle == 'echantillon' ? 'echantillon' : '100';
  String? _motif;
  _Decision _decision = _Decision.retouche;

  int _restant() {
    if (widget.c != null) return widget.c!.quantite;
    final p = widget.p!.piece;
    final r = p.quantite - p.quantiteAcceptee;
    return r > 0 ? r : p.quantite;
  }

  @override
  void dispose() {
    for (final c in [_controlee, _rejetee, _texte, _accord]) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final rejet = lireEntier(_rejetee.text) ?? 0;
    final motifs = ref.watch(motifsActifsProvider(TypeMotif.rejet)).value ?? const <Motif>[];
    final chiffres = saisieEntier;
    final p = widget.p;
    final c = widget.c;
    final controlee = lireEntier(_controlee.text) ?? 0;
    final trop = controlee > _restant(), tropRejet = rejet > controlee;
    // Une partie seulement : dire ce qui reste ici, sinon la pièce semble bloquée au Contrôle.
    final reste = c == null && controlee > 0 ? _restant() - controlee : 0;
    final decisions = [_Decision.retouche, if (c == null) _Decision.rebut, _Decision.refaire, _Decision.derogation];
    return AlertDialog(
      title: Text(
        p != null
            ? '${l.controler} · ${p.numero} ${p.piece.designation}'
            : '${l.controleApresOp(c!.operation.description)} · ${c.numero} ${c.designation}',
      ),
      content: SizedBox(
        width: 560,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (p != null) ...[
                Text(
                  l.faiteAcceptee(p.piece.quantiteFaite, p.piece.quantiteAcceptee),
                  style: const TextStyle(color: AppColors.texteSecondaire),
                ),
                const SizedBox(height: 12),
                SegmentedButton<String>(
                  segments: [
                    ButtonSegment(value: '100', label: Text(l.controle100)),
                    ButtonSegment(value: 'echantillon', label: Text(l.controleEchantillon)),
                  ],
                  selected: {_mode},
                  onSelectionChanged: (s) => setState(() => _mode = s.first),
                ),
                // Échantillon avec un défaut : le reste du lot passe en contrôle 100 %.
                if (_mode == 'echantillon' && rejet > 0)
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: TextButton.icon(
                      key: const Key('passer-100'),
                      onPressed: () async {
                        final ok = await executer(
                          context,
                          () => ref.read(fluxRepoProvider).passerEn100(p.piece.id, acteur: ref.read(acteurProvider)),
                        );
                        if (ok) setState(() => _mode = '100');
                      },
                      icon: const Icon(Icons.zoom_in),
                      label: Text(l.passerEn100),
                    ),
                  ),
                const SizedBox(height: 12),
              ],
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      key: const Key('controle-quantite'),
                      controller: _controlee,
                      inputFormatters: chiffres,
                      decoration: InputDecoration(labelText: l.quantiteControlee, errorText: trop ? l.auMaximum(_restant()) : null),
                      onChanged: (_) => setState(() {}),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      key: const Key('controle-rejet'),
                      controller: _rejetee,
                      inputFormatters: chiffres,
                      decoration: InputDecoration(labelText: l.quantiteRejetee, errorText: tropRejet ? l.auMaximum(controlee) : null),
                      onChanged: (_) => setState(() {}),
                    ),
                  ),
                ],
              ),
              if (reste > 0 && rejet == 0) ...[const SizedBox(height: 10), Bandeau(l.controleReste(controlee, reste))],
              if (rejet > 0 && !tropRejet) ...[
                const SizedBox(height: 14),
                Text(
                  l.motifRejet,
                  style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.rouge),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final m in motifs)
                      ChoiceChip(
                        key: Key('rejet-${m.id}'),
                        label: Text(l.libelleMotif(m)),
                        selected: _motif == m.id,
                        onSelected: (v) => setState(() => _motif = v ? m.id : null),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _texte,
                  decoration: InputDecoration(labelText: l.precision, isDense: true),
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: 10),
                Wrap(
                  key: const Key('controle-decision'),
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final d in decisions)
                      ChoiceChip(
                        key: Key('decision-${d.name}'),
                        showCheckmark: false,
                        avatar: Icon(switch (d) {
                          _Decision.retouche => Icons.build_outlined,
                          _Decision.rebut => Icons.delete_outline,
                          _Decision.refaire => Icons.replay,
                          _Decision.derogation => Icons.handshake_outlined,
                        }, size: 18),
                        label: Text(switch (d) {
                          _Decision.retouche => l.decisionRetouche,
                          _Decision.rebut => l.decisionRebut,
                          _Decision.refaire => l.decisionRefaire,
                          _Decision.derogation => l.decisionDerogation,
                        }),
                        selected: _decision == d,
                        onSelected: (_) => setState(() => _decision = d),
                      ),
                  ],
                ),
                if (_decision == _Decision.derogation) ...[
                  const SizedBox(height: 8),
                  TextField(
                    key: const Key('derogation-accord'),
                    controller: _accord,
                    decoration: InputDecoration(labelText: l.derogationAccord, isDense: true),
                    onChanged: (_) => setState(() {}),
                  ),
                ],
                const SizedBox(height: 8),
                Bandeau.alerte(switch (_decision) {
                  _Decision.rebut => l.rejetRebutAide(rejet, controlee - rejet),
                  _Decision.refaire => l.rejetRefaireAide(rejet),
                  _Decision.derogation => l.derogationAide(rejet),
                  _Decision.retouche =>
                    c != null ? l.controleIntermediaireRetoucheAide(rejet) : l.rejetRetoucheAide(rejet, controlee - rejet),
                }),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l.actionAnnuler)),
        FilledButton(
          key: const Key('controle-valider'),
          style: rejet > 0 && _decision != _Decision.derogation ? FilledButton.styleFrom(backgroundColor: AppColors.rouge) : null,
          onPressed: trop || tropRejet || controlee == 0
              ? null
              : () async {
                  final perdu = rejet > 0 && (_decision == _Decision.rebut || _decision == _Decision.refaire);
                  final accord = rejet > 0 && _decision == _Decision.derogation ? _accord.text : null;
                  final flux = ref.read(fluxRepoProvider);
                  final acteur = ref.read(acteurProvider);
                  final ok = await executer(
                    context,
                    () => c != null
                        ? flux.enregistrerControleIntermediaire(
                            c.operation.id,
                            quantiteControlee: controlee,
                            quantiteRejetee: rejet,
                            motifId: rejet > 0 ? _motif : null,
                            motifTexte: rejet > 0 ? _texte.text : null,
                            rebut: perdu,
                            derogationAccord: accord,
                            acteur: acteur,
                          )
                        : flux.enregistrerControle(
                            p!.piece.id,
                            quantiteControlee: controlee,
                            quantiteRejetee: rejet,
                            motifId: rejet > 0 ? _motif : null,
                            motifTexte: rejet > 0 ? _texte.text : null,
                            mode: _mode,
                            rebut: perdu,
                            refaire: rejet > 0 && _decision == _Decision.refaire,
                            derogationAccord: accord,
                            acteur: acteur,
                          ),
                    succes: c != null
                        ? l.controleFait
                        : rejet == 0 || _decision == _Decision.derogation
                        ? (reste > 0 ? l.controleReste(controlee, reste) : l.controleConforme)
                        : (perdu ? l.controleRebut(rejet) : l.controleRejete),
                  );
                  if (ok && context.mounted) Navigator.of(context).pop();
                },
          child: Text(rejet > 0 && _decision != _Decision.derogation ? l.rejeter : l.valider),
        ),
      ],
    );
  }
}
