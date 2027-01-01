import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../data/repositories/achats_repository.dart';
import '../../data/repositories/suivi_repository.dart';
import '../../l10n/l10n.dart';
import '../../providers.dart';
import '../commun/filtres.dart';
import '../commun/widgets.dart';
import '../impression/impression.dart';
import '../impression/modele_impression.dart';
import '../../domain/etapes.dart';
import 'aller_a.dart';
import 'commandes_page.dart' show peutConfirmer;
import 'commun_production.dart';
import 'etapes_pages.dart' show formaterQuantiteAchat;
import 'stock_page.dart' show libelleUnite;

/// Achats au-delà de « matière prête » : besoins, commandes fournisseur en cours,
/// réceptions, bon de commande fournisseur (BCF), manque matière à la machine.
final achatsEnCoursProvider = StreamProvider<List<AchatEnCours>>((ref) => ref.watch(achatsRepoProvider).surveillerEnCours());
final manquesMatiereProvider = StreamProvider<List<ManqueMatiere>>((ref) => ref.watch(achatsRepoProvider).surveillerManquesMatiere());
final _fournisseursProvider = FutureProvider<List<String>>((ref) {
  ref.watch(achatsEnCoursProvider);
  return ref.watch(fluxRepoProvider).fournisseursConnus();
});

double? _lire(String s) => double.tryParse(s.trim().replaceAll(',', '.'));
final _nombres = [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))];

/// Panneau « Commandes fournisseur en cours » (à droite de l'écran Achats).
class PanneauAchatsEnCours extends ConsumerStatefulWidget {
  const PanneauAchatsEnCours({super.key});
  @override
  ConsumerState<PanneauAchatsEnCours> createState() => _PanneauAchatsEnCoursState();
}

class _PanneauAchatsEnCoursState extends ConsumerState<PanneauAchatsEnCours> {
  final _selection = <String>{};
  String _recherche = '';

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final toutes = ref.watch(achatsEnCoursProvider).value ?? const <AchatEnCours>[];
    final lignes = [
      for (final x in toutes)
        if (correspond(_recherche, [x.achat.designation, x.designationPiece, x.numero, x.achat.fournisseur, x.bcf])) x,
    ];
    final manques = ref.watch(manquesMatiereProvider).value ?? const <ManqueMatiere>[];
    final maintenant = ref.watch(horlogeProvider).maintenant();
    final jour = DateFormat('dd/MM', Localizations.localeOf(context).languageCode);
    final heure = DateFormat.Hm();
    final ok = peutConfirmer(ref, EtapeCode.achats);
    // On ne garde que des lignes encore sélectionnables (commandées, sans BCF).
    final selectionnables = {
      for (final x in toutes)
        if (x.achat.statut == 'commande' && x.bcf == null) x.achat.id,
    };
    _selection.removeWhere((id) => !selectionnables.contains(id));
    final fournisseursChoisis = {
      for (final x in toutes)
        if (_selection.contains(x.achat.id)) (x.achat.fournisseur ?? '').trim().toLowerCase(),
    };
    return Card(
      key: const Key('achats-en-cours'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 8, 6),
            // Panneau étroit : les boutons passent sous le titre.
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              children: [
                Text(
                  l.commandesFournisseurTitre(toutes.length),
                  style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.bleuNuit),
                ),
                if (ok)
                  IconButton(
                    key: const Key('nouveau-besoin'),
                    tooltip: l.besoinAAcheter,
                    onPressed: () => showDialog<void>(context: context, builder: (_) => const BesoinDialog()),
                    icon: const Icon(Icons.add_shopping_cart),
                  ),
                if (ok)
                  Tooltip(
                    message: fournisseursChoisis.length > 1 ? l.bcfUnSeulFournisseur : l.bcfAide,
                    child: FilledButton.tonalIcon(
                      key: const Key('creer-bcf'),
                      onPressed: _selection.isEmpty || fournisseursChoisis.length != 1
                          ? null
                          : () async {
                              String? id;
                              final fait = await executer(
                                context,
                                () async => id = await ref
                                    .read(achatsRepoProvider)
                                    .creerBonCommande(_selection.toList(), acteur: ref.read(acteurProvider)),
                                succes: l.bcfCree,
                              );
                              if (!fait || !context.mounted) return;
                              setState(_selection.clear);
                              await imprimerBonCommandeFournisseur(context, ref, id!);
                            },
                      icon: const Icon(Icons.receipt_long_outlined),
                      label: Text(l.bcfBouton(_selection.length)),
                    ),
                  ),
              ],
            ),
          ),
          if (toutes.length > 1 || _recherche.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
              child: ChampRechercheListe(
                cleChamp: const Key('achats-recherche'),
                largeur: null,
                valeur: _recherche,
                aide: l.rechercherAchat,
                onChange: (v) => setState(() => _recherche = v),
              ),
            ),
          for (final m in manques)
            Padding(
              key: Key('manque-${m.pieceId}'),
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 6),
              child: InkWell(
                onTap: () => ouvrirFicheParId(context, ref, m.pieceId),
                child: Bandeau.erreur(
                  l.manqueMatiereTexte(m.numero, m.designation, m.machine, m.ouvrier, ltr(heure.format(m.depuis.toLocal()))),
                ),
              ),
            ),
          const Divider(),
          Expanded(
            child: lignes.isEmpty && toutes.isNotEmpty
                ? AucunResultat(onEffacer: () => setState(() => _recherche = ''))
                : lignes.isEmpty
                ? ListeVide(l.aucuneCommandeFournisseur, icone: Icons.local_shipping_outlined)
                : ListView.separated(
                    padding: AppSizes.basDeListe,
                    itemCount: lignes.length,
                    separatorBuilder: (_, _) => const Divider(),
                    itemBuilder: (context, i) {
                      final x = lignes[i];
                      final a = x.achat;
                      final retard = x.enRetard(maintenant);
                      final besoin = a.statut == 'besoin';
                      final qte = '${formaterQuantiteAchat(a.quantite)} ${libelleUnite(l, a.unite)}';
                      final titre = [
                        a.designation ?? x.designationPiece ?? '—',
                        if (x.numero != null) x.numero!,
                        if (a.nature == 'outillage') l.outillage,
                      ].join(' · ');
                      final details = besoin
                          ? [l.aCommander, qte]
                          : [
                              a.fournisseur ?? '',
                              qte,
                              if (a.quantiteRecue > 0) l.recuSur(formaterQuantiteAchat(a.quantiteRecue)),
                              if (a.dateLivraisonPrevue != null) l.prevuLe(ltr(jour.format(a.dateLivraisonPrevue!.toLocal()))),
                              if (retard) l.livraisonEnRetard,
                              if (a.quantiteNonConforme > 0)
                                l.nonConformeTexte(formaterQuantiteAchat(a.quantiteNonConforme), a.motifNonConforme ?? ''),
                              if (x.bcf != null) x.bcf!,
                            ];
                      return ListTile(
                        key: Key('achat-${a.id}'),
                        onTap: a.pieceId == null ? null : () => ouvrirFicheParId(context, ref, a.pieceId!),
                        leading: selectionnables.contains(a.id) && ok
                            ? Checkbox(
                                key: Key('choisir-${a.id}'),
                                value: _selection.contains(a.id),
                                onChanged: (v) => setState(() => v! ? _selection.add(a.id) : _selection.remove(a.id)),
                              )
                            : Icon(
                                besoin ? Icons.playlist_add : (retard ? Icons.warning_amber_rounded : Icons.local_shipping_outlined),
                                color: retard ? AppColors.rouge : AppColors.bleuAcier,
                              ),
                        title: Text(titre, style: const TextStyle(fontWeight: FontWeight.w600)),
                        subtitle: Text(
                          details.where((t) => t.isNotEmpty).join(' · '),
                          style: TextStyle(color: retard ? AppColors.rouge : null),
                        ),
                        trailing: !ok
                            ? null
                            : Wrap(
                                spacing: 4,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  if (a.commandeFournisseurId != null)
                                    IconButton(
                                      tooltip: l.imprimerBcf,
                                      onPressed: () => imprimerBonCommandeFournisseur(context, ref, a.commandeFournisseurId!),
                                      icon: const Icon(Icons.print_outlined),
                                    ),
                                  IconButton(
                                    key: Key('annuler-achat-${a.id}'),
                                    tooltip: l.annulerAchat,
                                    onPressed: () async {
                                      final m = await demanderTexte(context, titre: l.annulerAchat, aide: l.motifObligatoireAide);
                                      if (m == null || !context.mounted) return;
                                      await executer(
                                        context,
                                        () => ref.read(achatsRepoProvider).annuler(a.id, motif: m, acteur: ref.read(acteurProvider)),
                                        succes: l.achatAnnule,
                                      );
                                    },
                                    icon: const Icon(Icons.close),
                                  ),
                                  if (besoin)
                                    FilledButton.tonalIcon(
                                      key: Key('commander-besoin-${a.id}'),
                                      onPressed: () => showDialog<void>(
                                        context: context,
                                        builder: (_) => CommanderDialog(besoin: x),
                                      ),
                                      icon: const Icon(Icons.shopping_cart_outlined),
                                      label: Text(l.commander),
                                    )
                                  else
                                    FilledButton.icon(
                                      key: Key('recevoir-achat-${a.id}'),
                                      onPressed: () => showDialog<void>(
                                        context: context,
                                        builder: (_) => ReceptionAchatDialog(ligne: x),
                                      ),
                                      icon: const Icon(Icons.move_to_inbox_outlined),
                                      label: Text(l.reception),
                                    ),
                                ],
                              ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

/// Aperçu / impression du bon de commande fournisseur.
Future<void> imprimerBonCommandeFournisseur(BuildContext context, WidgetRef ref, String id) async {
  final l = context.l10n;
  try {
    final (bc, lignes) = await ref.read(achatsRepoProvider).bonCommande(id);
    final docs = await documentsPdf(ref.read(parametresRepoProvider), l, TypeDocument.devis);
    final octets = await docs.bonCommandeFournisseur(
      bc,
      lignes,
      designation: (x) => [x.achat.designation ?? x.designationPiece ?? '', if (x.numero != null) '(${x.numero})'].join(' '),
    );
    if (context.mounted) await apercuPdf(context, octets, bc.numero);
  } catch (e) {
    if (context.mounted) afficherMessage(context, l.erreurImpression('$e'), erreur: true);
  }
}

/// Choix de l'unité (kg / m / pièce).
class _ChoixUnite extends StatelessWidget {
  const _ChoixUnite({required this.valeur, required this.onChanged});
  final String valeur;
  final ValueChanged<String> onChanged;
  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Row(
      children: [
        Text(l.unite, style: const TextStyle(fontSize: 12, color: AppColors.texteSecondaire)),
        const SizedBox(width: 12),
        SegmentedButton<String>(
          segments: [
            ButtonSegment(value: 'kg', label: Text(l.uniteKg)),
            ButtonSegment(value: 'm', label: Text(l.uniteM)),
            ButtonSegment(value: 'piece', label: Text(l.unitePiece)),
          ],
          selected: {valeur},
          onSelectionChanged: (s) => onChanged(s.first),
        ),
      ],
    );
  }
}

/// Commande au fournisseur : d'une pièce aux Achats, ou d'un besoin déjà noté.
class CommanderDialog extends ConsumerStatefulWidget {
  const CommanderDialog({super.key, this.piece, this.besoin});
  final PieceSuivi? piece;
  final AchatEnCours? besoin;
  @override
  ConsumerState<CommanderDialog> createState() => _CommanderDialogState();
}

class _CommanderDialogState extends ConsumerState<CommanderDialog> {
  late final _qte = TextEditingController(text: widget.besoin == null ? '' : formaterQuantiteAchat(widget.besoin!.achat.quantite));
  final _fournisseur = TextEditingController();
  final _prix = TextEditingController();
  late String _unite = widget.besoin?.achat.unite ?? 'kg';
  DateTime? _prevue;

  @override
  void dispose() {
    for (final c in [_qte, _fournisseur, _prix]) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final connus = ref.watch(_fournisseursProvider).value ?? const <String>[];
    final locale = Localizations.localeOf(context).languageCode;
    final q = _lire(_qte.text) ?? 0;
    final valide = q > 0 && _fournisseur.text.trim().isNotEmpty && (_prix.text.trim().isEmpty || _lire(_prix.text) != null);
    final quoi = widget.besoin == null
        ? '${widget.piece!.numero} · ${widget.piece!.piece.designation}'
        : [widget.besoin!.achat.designation ?? '', if (widget.besoin!.numero != null) widget.besoin!.numero!].join(' · ');
    return AlertDialog(
      title: Text(l.commanderTitre),
      scrollable: true,
      content: SizedBox(
        width: 460,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(quoi, style: const TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 12),
            _ChoixUnite(valeur: _unite, onChanged: (u) => setState(() => _unite = u)),
            const SizedBox(height: 12),
            TextField(
              key: const Key('commande-quantite'),
              controller: _qte,
              inputFormatters: _nombres,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(labelText: l.quantiteCommandee),
            ),
            const SizedBox(height: 12),
            Autocomplete<String>(
              optionsBuilder: (v) => connus.where((f) => f.toLowerCase().contains(v.text.toLowerCase())),
              onSelected: (f) => setState(() => _fournisseur.text = f),
              fieldViewBuilder: (context, c, focus, _) => TextField(
                key: const Key('commande-fournisseur'),
                controller: c,
                focusNode: focus,
                onChanged: (v) => setState(() => _fournisseur.text = v),
                decoration: InputDecoration(labelText: l.fournisseur),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              key: const Key('commande-prix'),
              controller: _prix,
              inputFormatters: _nombres,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(labelText: l.prixAchatTotal, helperText: l.prixAchatAide),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              key: const Key('commande-date'),
              onPressed: () async {
                final now = DateTime.now();
                final d = await showDatePicker(
                  context: context,
                  initialDate: _prevue ?? now.add(const Duration(days: 3)),
                  firstDate: DateTime(now.year - 1),
                  lastDate: now.add(const Duration(days: 365)),
                );
                if (d != null) setState(() => _prevue = d);
              },
              icon: const Icon(Icons.event),
              label: Text(
                _prevue == null ? l.dateLivraisonPrevue : '${l.dateLivraisonPrevue} : ${DateFormat.yMMMEd(locale).format(_prevue!)}',
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l.actionAnnuler)),
        FilledButton(
          key: const Key('commande-valider'),
          onPressed: !valide
              ? null
              : () async {
                  final ok = await executer(
                    context,
                    () => ref
                        .read(achatsRepoProvider)
                        .commander(
                          besoinId: widget.besoin?.achat.id,
                          pieceId: widget.piece?.piece.id,
                          quantite: q,
                          unite: _unite,
                          fournisseur: _fournisseur.text,
                          prix: _lire(_prix.text),
                          // Midi local : « en retard » seulement le lendemain de la date promise.
                          dateLivraisonPrevue: _prevue == null ? null : DateTime(_prevue!.year, _prevue!.month, _prevue!.day, 12).toUtc(),
                          acteur: ref.read(acteurProvider),
                        ),
                    succes: l.commandeEnvoyee,
                  );
                  if (ok && context.mounted) Navigator.of(context).pop();
                },
          child: Text(l.commander),
        ),
      ],
    );
  }
}

/// Réception d'une ligne commandée : conforme / non conforme (motif), coulée, certificat.
class ReceptionAchatDialog extends ConsumerStatefulWidget {
  const ReceptionAchatDialog({super.key, required this.ligne});
  final AchatEnCours ligne;
  @override
  ConsumerState<ReceptionAchatDialog> createState() => _ReceptionAchatDialogState();
}

class _ReceptionAchatDialogState extends ConsumerState<ReceptionAchatDialog> {
  late final _conforme = TextEditingController(text: formaterQuantiteAchat(widget.ligne.resteARecevoir));
  final _nonConforme = TextEditingController(text: '0');
  final _motif = TextEditingController();
  late final _coulee = TextEditingController(text: widget.ligne.achat.numeroCoulee ?? '');
  late final _certificat = TextEditingController(text: widget.ligne.achat.numeroCertificat ?? '');
  late final _prix = TextEditingController(text: widget.ligne.achat.prix == null ? '' : formaterQuantiteAchat(widget.ligne.achat.prix!));

  @override
  void dispose() {
    for (final c in [_conforme, _nonConforme, _motif, _coulee, _certificat, _prix]) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final x = widget.ligne;
    final c = _lire(_conforme.text) ?? -1;
    final n = _lire(_nonConforme.text.isEmpty ? '0' : _nonConforme.text) ?? -1;
    final unite = libelleUnite(l, x.achat.unite);
    final valide = c >= 0 && n >= 0 && c + n > 0 && (n == 0 || _motif.text.trim().isNotEmpty);
    final reste = x.resteARecevoir - (c < 0 ? 0 : c);
    return AlertDialog(
      title: Text('${l.receptionFournisseurTitre} · ${x.achat.fournisseur ?? ''}'),
      scrollable: true,
      content: SizedBox(
        width: 480,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              [
                x.achat.designation ?? x.designationPiece ?? '',
                if (x.numero != null) x.numero!,
                l.resteARecevoir('${formaterQuantiteAchat(x.resteARecevoir)} $unite'),
              ].join(' · '),
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    key: const Key('recu-conforme'),
                    controller: _conforme,
                    inputFormatters: _nombres,
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(labelText: '${l.recuConforme} ($unite)'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    key: const Key('recu-non-conforme'),
                    controller: _nonConforme,
                    inputFormatters: _nombres,
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(labelText: '${l.recuNonConforme} ($unite)'),
                  ),
                ),
              ],
            ),
            if (n > 0) ...[
              const SizedBox(height: 12),
              TextField(
                key: const Key('recu-motif'),
                controller: _motif,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(labelText: l.defautConstate, helperText: l.nonConformeAide),
              ),
            ],
            if (c >= 0 && reste > 1e-9)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Bandeau.alerte(l.resteAttendu('${formaterQuantiteAchat(reste)} $unite')),
              ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    key: const Key('recu-coulee'),
                    controller: _coulee,
                    decoration: InputDecoration(labelText: l.numeroCoulee),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    key: const Key('recu-certificat'),
                    controller: _certificat,
                    decoration: InputDecoration(labelText: l.numeroCertificat),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _prix,
              inputFormatters: _nombres,
              decoration: InputDecoration(labelText: l.prixAchatTotal, helperText: l.prixAchatAide),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l.actionAnnuler)),
        FilledButton(
          key: const Key('recu-valider'),
          onPressed: !valide
              ? null
              : () async {
                  final ok = await executer(
                    context,
                    () => ref
                        .read(achatsRepoProvider)
                        .recevoir(
                          x.achat.id,
                          conforme: c,
                          nonConforme: n,
                          motifNonConforme: _motif.text,
                          numeroCoulee: _coulee.text,
                          numeroCertificat: _certificat.text,
                          prix: _lire(_prix.text),
                          acteur: ref.read(acteurProvider),
                        ),
                    succes: l.receptionFaite,
                  );
                  if (ok && context.mounted) Navigator.of(context).pop();
                },
          child: Text(l.reception),
        ),
      ],
    );
  }
}

/// Besoin à acheter : outillage (plaquettes, foret spécial…) ou autre, lié ou non à une pièce.
class BesoinDialog extends ConsumerStatefulWidget {
  const BesoinDialog({super.key, this.piece});
  final PieceSuivi? piece;
  @override
  ConsumerState<BesoinDialog> createState() => _BesoinDialogState();
}

class _BesoinDialogState extends ConsumerState<BesoinDialog> {
  final _designation = TextEditingController();
  final _qte = TextEditingController(text: '1');
  String _unite = 'piece';
  String _nature = 'outillage';

  @override
  void dispose() {
    _designation.dispose();
    _qte.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final q = _lire(_qte.text) ?? 0;
    return AlertDialog(
      title: Text(l.besoinAAcheter),
      scrollable: true,
      content: SizedBox(
        width: 440,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (widget.piece != null) Text('${widget.piece!.numero} · ${widget.piece!.piece.designation}'),
            const SizedBox(height: 12),
            SegmentedButton<String>(
              segments: [
                ButtonSegment(value: 'outillage', label: Text(l.outillage), icon: const Icon(Icons.build_outlined)),
                ButtonSegment(value: 'matiere', label: Text(l.matiere), icon: const Icon(Icons.view_in_ar_outlined)),
              ],
              selected: {_nature},
              onSelectionChanged: (s) => setState(() => _nature = s.first),
            ),
            const SizedBox(height: 12),
            TextField(
              key: const Key('besoin-designation'),
              controller: _designation,
              autofocus: true,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(labelText: l.designation, hintText: l.besoinExemple),
            ),
            const SizedBox(height: 12),
            _ChoixUnite(valeur: _unite, onChanged: (u) => setState(() => _unite = u)),
            const SizedBox(height: 12),
            TextField(
              key: const Key('besoin-quantite'),
              controller: _qte,
              inputFormatters: _nombres,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(labelText: l.quantite),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l.actionAnnuler)),
        FilledButton(
          key: const Key('besoin-valider'),
          onPressed: q <= 0 || _designation.text.trim().isEmpty
              ? null
              : () async {
                  final ok = await executer(
                    context,
                    () => ref
                        .read(achatsRepoProvider)
                        .creerBesoin(
                          pieceId: widget.piece?.piece.id,
                          nature: _nature,
                          designation: _designation.text,
                          quantite: q,
                          unite: _unite,
                          acteur: ref.read(acteurProvider),
                        ),
                    succes: l.besoinNote,
                  );
                  if (ok && context.mounted) Navigator.of(context).pop();
                },
          child: Text(l.actionEnregistrer),
        ),
      ],
    );
  }
}

/// A3 : lancer la fabrication avec une partie seulement de la matière.
class LancerPartielDialog extends ConsumerStatefulWidget {
  const LancerPartielDialog({super.key, required this.piece});
  final PieceSuivi piece;
  @override
  ConsumerState<LancerPartielDialog> createState() => _LancerPartielDialogState();
}

class _LancerPartielDialogState extends ConsumerState<LancerPartielDialog> {
  final _qte = TextEditingController();

  @override
  void dispose() {
    _qte.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final total = widget.piece.piece.quantite;
    final q = int.tryParse(_qte.text) ?? 0;
    return AlertDialog(
      title: Text(l.lancerPartielTitre),
      content: SizedBox(
        width: 420,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('${widget.piece.numero} · ${widget.piece.piece.designation} · × $total'),
            const SizedBox(height: 8),
            Text(l.lancerPartielAide, style: const TextStyle(fontSize: 12, color: AppColors.texteSecondaire)),
            const SizedBox(height: 12),
            TextField(
              key: const Key('lancer-quantite'),
              controller: _qte,
              autofocus: true,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                labelText: l.piecesALancer,
                errorText: q >= total ? '< $total' : null,
                helperText: q > 0 && q < total ? l.piecesEnAttenteMatiere(total - q) : null,
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l.actionAnnuler)),
        FilledButton(
          key: const Key('lancer-valider'),
          onPressed: q <= 0 || q >= total
              ? null
              : () async {
                  final ok = await executerAvance(
                    context,
                    ref,
                    () => ref.read(achatsRepoProvider).lancerPartiel(widget.piece.piece.id, quantite: q, acteur: ref.read(acteurProvider)),
                    pieceId: widget.piece.piece.id,
                    numero: widget.piece.numero,
                  );
                  if (ok && context.mounted) Navigator.of(context).pop();
                },
          child: Text(l.lancer),
        ),
      ],
    );
  }
}
