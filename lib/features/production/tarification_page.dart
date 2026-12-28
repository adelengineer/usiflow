part of 'etapes_pages.dart';

// Tarification : prix proposé à partir des temps réels, prix final.
// ======================================================================= Tarification
final tempsPieceProvider = FutureProvider.family<double, String>((ref, id) => ref.watch(fluxRepoProvider).tempsReelMinutes(id));

class TarificationPage extends ConsumerWidget {
  const TarificationPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final ok = peutConfirmer(ref, EtapeCode.tarification) && aLeDroit(ref, Droit.voirPrix);
    return PageEtape(
      etape: EtapeCode.tarification,
      vide: l.aucunePieceEtape,
      aide: l.aideTarification,
      infos: (context, ref, p) {
        final t = ref.watch(tempsPieceProvider(p.piece.id)).value;
        if (t == null) return null;
        // « 11 h 19 · 7,4 min/pièce » plutôt que « 679 min ».
        final parPiece = p.piece.quantite > 0
            ? ' · ${NumberFormat('#0.0', Localizations.localeOf(context).languageCode).format(t / p.piece.quantite)} ${l.minParPiece}'
            : '';
        return Text('${l.tempsReel} : ${formatDuree(Duration(minutes: t.round()))}$parPiece', style: const TextStyle(fontSize: 12));
      },
      actions: (context, ref, p) => [
        if (ok)
          FilledButton.tonalIcon(
            key: Key('prix-${p.piece.id}'),
            onPressed: () => showDialog<void>(
              context: context,
              builder: (_) => PrixDialog(p: p),
            ),
            icon: const Icon(Icons.sell_outlined),
            label: Text(l.fixerPrix),
          ),
      ],
    );
  }
}

/// Clé : pièce, retouche facturée (R2), frais divers (R4) encodés « libellé\tmontant » par ligne.
final _propositionProvider = FutureProvider.family<PropositionPrix?, (String, bool, String)>(
  (ref, k) => ref
      .watch(tarificationRepoProvider)
      .proposer(
        k.$1,
        facturerRetouche: k.$2,
        fraisDivers: [
          for (final x in k.$3.split('\n'))
            if (x.contains('\t')) (libelle: x.split('\t').first, montant: double.tryParse(x.split('\t').last) ?? 0),
        ],
      ),
);

/// Prix par pièce : proposé par la méthode de l'atelier (détail affiché), décidé par une personne.
class PrixDialog extends ConsumerStatefulWidget {
  const PrixDialog({super.key, required this.p});
  final PieceSuivi p;

  @override
  ConsumerState<PrixDialog> createState() => _PrixDialogState();
}

class _PrixDialogState extends ConsumerState<PrixDialog> {
  final _prix = TextEditingController();
  bool _prerempli = false;
  bool _retouche = false;
  String? _dernierPropose;
  final _frais = <(TextEditingController, TextEditingController)>[];

  @override
  void dispose() {
    _prix.dispose();
    for (final (a, b) in _frais) {
      a.dispose();
      b.dispose();
    }
    super.dispose();
  }

  String get _cleFrais => [
    for (final (a, b) in _frais)
      if ((double.tryParse(b.text.trim().replaceAll(',', '.')) ?? 0) > 0)
        '${a.text.trim().isEmpty ? '—' : a.text.trim().replaceAll('\t', ' ').replaceAll('\n', ' ')}\t${double.parse(b.text.trim().replaceAll(',', '.'))}',
  ].join('\n');

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final prop = ref.watch(_propositionProvider((widget.p.piece.id, _retouche, _cleFrais)));
    final temps = ref.watch(tempsPieceProvider(widget.p.piece.id)).value;
    final pr = prop.value ?? prop.unwrapPrevious().value;
    final convenu = widget.p.piece.prixConvenu;
    if (!_prerempli && prop.hasValue) {
      _prerempli = true;
      // D4 / R3 : le prix convenu (devis accepté, prix fixe) passe avant le calcul.
      if (convenu != null) {
        _prix.text = convenu.toStringAsFixed(2);
      } else if (pr != null && pr.cout + pr.totalFraisDivers > 0) {
        _prix.text = _dernierPropose = pr.unitaire.toStringAsFixed(2);
      }
    } else if (prop.hasValue && convenu == null && pr != null && _dernierPropose != null && _prix.text == _dernierPropose) {
      // Retouche facturée / frais divers changés : le prix proposé suit (s'il n'a pas été retapé).
      final n = pr.unitaire.toStringAsFixed(2);
      if (n != _dernierPropose) _prix.text = _dernierPropose = n;
    }
    Widget ligne(String a, String b, {bool gras = false}) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Expanded(
            child: Text(a, style: TextStyle(fontWeight: gras ? FontWeight.w700 : null)),
          ),
          Text(b, style: TextStyle(fontWeight: gras ? FontWeight.w700 : FontWeight.w600)),
        ],
      ),
    );
    return AlertDialog(
      title: Text('${l.prixUnitaire} · ${widget.p.numero} ${widget.p.piece.designation}'),
      content: SizedBox(
        width: 500,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (temps != null) ligne(l.tempsReel, l.minutes(temps.toStringAsFixed(0))),
            if (prop.isLoading) const LinearProgressIndicator(),
            if (pr == null && prop.hasValue)
              Text(l.aucuneMethodeTarif, style: const TextStyle(fontSize: 12, color: AppColors.texteSecondaire)),
            if (pr != null) ...[
              const Divider(),
              ligne(l.elementTemps, montantDa(context, pr.coutTemps)),
              for (final t in pr.temps)
                Padding(
                  padding: const EdgeInsetsDirectional.only(start: 12),
                  child: Text(
                    '${t.machine} : ${l.minutes(t.minutes.toStringAsFixed(0))} × ${t.tauxHoraire == null ? l.tauxNonSaisi : l.tauxParHeure(t.tauxHoraire!.toStringAsFixed(0))}',
                    style: const TextStyle(fontSize: 12, color: AppColors.texteSecondaire),
                  ),
                ),
              if (pr.minutesRetouche > 0)
                SwitchListTile(
                  key: const Key('facturer-retouche'),
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  value: _retouche,
                  onChanged: (v) => setState(() => _retouche = v),
                  title: Text(l.facturerRetouche(pr.minutesRetouche.toStringAsFixed(0))),
                  subtitle: Text(l.facturerRetoucheAide, style: const TextStyle(fontSize: 11)),
                ),
              ligne(l.elementMatiere, montantDa(context, pr.coutMatiere)),
              ligne(l.elementExterieur, montantDa(context, pr.fraisExterieurs)),
              ligne(l.margeLibelle(pr.margePct.toStringAsFixed(1)), montantDa(context, pr.total - pr.cout - pr.totalFraisDivers)),
              for (final (i, (a, b)) in _frais.indexed)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          key: Key('frais-libelle-$i'),
                          controller: a,
                          decoration: InputDecoration(isDense: true, labelText: l.fraisDiversLibelle),
                          onChanged: (_) => setState(() {}),
                        ),
                      ),
                      const SizedBox(width: 8),
                      SizedBox(
                        width: 120,
                        child: TextField(
                          key: Key('frais-montant-$i'),
                          controller: b,
                          inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))],
                          decoration: const InputDecoration(isDense: true, suffixText: 'DA'),
                          onChanged: (_) => setState(() {}),
                        ),
                      ),
                      IconButton(
                        tooltip: l.actionSupprimer,
                        icon: const Icon(Icons.close, size: 18),
                        onPressed: () => setState(() {
                          final x = _frais.removeAt(i);
                          x.$1.dispose();
                          x.$2.dispose();
                        }),
                      ),
                    ],
                  ),
                ),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton.icon(
                  key: const Key('ajouter-frais'),
                  onPressed: () => setState(() => _frais.add((TextEditingController(), TextEditingController()))),
                  icon: const Icon(Icons.add, size: 18),
                  label: Text(l.ajouterFraisDivers),
                ),
              ),
              ligne(l.totalPieces(pr.quantite), montantDa(context, pr.total), gras: true),
              ligne(l.prixPropose, montantDa(context, pr.unitaire), gras: true),
              for (final m in pr.manques)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Bandeau.alerte(switch (m) {
                    ManqueTarif.tauxMachine => l.manqueTaux,
                    ManqueTarif.tempsNonSaisi => l.manqueTemps,
                    ManqueTarif.prixMatiere => l.manquePrixMatiere,
                  }),
                ),
            ],
            if (convenu != null) ...[
              const Divider(),
              ligne(l.prixConvenu, montantDa(context, convenu), gras: true),
              if (pr != null && pr.cout > 0 && pr.quantite > 0)
                Builder(
                  builder: (context) {
                    final coutUnitaire = pr.cout / pr.quantite;
                    final ecart = convenu - coutUnitaire;
                    return Padding(
                      key: const Key('ecart-prix-convenu'),
                      padding: const EdgeInsets.only(top: 6),
                      child: ecart >= 0
                          ? Bandeau.succes(l.prixConvenuGain(montantDa(context, coutUnitaire), montantDa(context, ecart)))
                          : Bandeau.erreur(l.prixConvenuPerte(montantDa(context, coutUnitaire), montantDa(context, -ecart))),
                    );
                  },
                ),
            ],
            const SizedBox(height: 14),
            TextField(
              key: const Key('prix-saisie'),
              controller: _prix,
              autofocus: true,
              inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))],
              decoration: InputDecoration(labelText: l.prixUnitaireDa, helperText: l.prixUnitaireAide, suffixText: 'DA'),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l.actionAnnuler)),
        FilledButton(
          key: const Key('prix-valider'),
          onPressed: () async {
            final prix = double.tryParse(_prix.text.trim().replaceAll(',', '.'));
            if (prix == null) {
              afficherMessage(context, l.erreurNombre, erreur: true);
              return;
            }
            final m = pr == null ? null : await ref.read(tarificationRepoProvider).methodeActive();
            if (!context.mounted) return;
            final ok = await executerAvance(
              context,
              ref,
              () => ref
                  .read(fluxRepoProvider)
                  .fixerPrix(
                    widget.p.piece.id,
                    prixUnitaire: prix,
                    prixPropose: pr?.unitaire,
                    methodeId: m?.id,
                    methodeVersion: m?.version,
                    detail: pr?.toJson(),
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
