import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../core/util/delais.dart';
import '../../data/db/database.dart';
import '../../data/repositories/changements_commande_repository.dart';
import '../../data/repositories/commandes_repository.dart';
import '../../data/repositories/suivi_repository.dart' show PieceSuivi;
import '../../domain/etapes.dart';
import '../../l10n/l10n.dart';
import '../../providers.dart';
import '../commun/filtres.dart' show nomClient;
import '../commun/widgets.dart';
import 'commun_production.dart';

/// Menu d'une commande : modifier les lignes, N° BC client, ajouter une tranche, annuler.
class MenuCommande extends ConsumerWidget {
  const MenuCommande({super.key, required this.c});
  final CommandeResume c;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final annulee = c.commande.statut == 'annulee';
    return MenuAnchor(
      menuChildren: [
        MenuItemButton(
          key: Key('modifier-commande-${c.commande.id}'),
          leadingIcon: const Icon(Icons.edit_outlined),
          onPressed: annulee || c.terminee
              ? null
              : () => showDialog<void>(
                  context: context,
                  builder: (_) => ModifierCommandeDialog(c: c),
                ),
          child: Text(l.modifierCommande),
        ),
        MenuItemButton(
          key: Key('bc-client-${c.commande.id}'),
          leadingIcon: const Icon(Icons.description_outlined),
          onPressed: () => showDialog<void>(
            context: context,
            builder: (_) => BcClientDialog(commande: c.commande),
          ),
          child: Text(l.bcClient),
        ),
        if (c.commande.bcClientFichier != null)
          MenuItemButton(
            leadingIcon: const Icon(Icons.open_in_new),
            onPressed: () => _ouvrirBc(ref, c.commande.bcClientFichier!),
            child: Text(l.ouvrirBcClient),
          ),
        MenuItemButton(
          key: Key('ajouter-tranche-${c.commande.id}'),
          leadingIcon: const Icon(Icons.playlist_add),
          onPressed: annulee
              ? null
              : () => showDialog<void>(
                  context: context,
                  builder: (_) => AjouterTrancheDialog(c: c),
                ),
          child: Text(l.ajouterTranche),
        ),
        const Divider(),
        MenuItemButton(
          key: Key('annuler-commande-${c.commande.id}'),
          leadingIcon: const Icon(Icons.cancel_outlined, color: AppColors.rouge),
          onPressed: annulee || c.terminee
              ? null
              : () => showDialog<void>(
                  context: context,
                  builder: (_) => AnnulerCommandeDialog(c: c),
                ),
          child: Text(l.annulerCommande, style: const TextStyle(color: AppColors.rouge)),
        ),
      ],
      builder: (context, menu, _) => IconButton(
        key: Key('menu-commande-${c.commande.id}'),
        tooltip: l.plusDActions,
        onPressed: () => menu.isOpen ? menu.close() : menu.open(),
        icon: const Icon(Icons.more_vert),
      ),
    );
  }
}

void _ouvrirBc(WidgetRef ref, String relatif) {
  final dossier = ref.read(dossierPlansProvider);
  if (dossier == null) return;
  final f = File('${dossier.path}${Platform.pathSeparator}$relatif');
  if (Platform.isWindows && f.existsSync()) Process.run('explorer.exe', [f.path]);
}

/// Pièces d'une commande avec ce qui est déjà fait (pour les dialogues).
final _piecesCommandeProvider = FutureProvider.autoDispose.family<List<(Piece, EngagementPiece)>, String>((ref, id) async {
  final pieces = await ref.read(commandesRepoProvider).pieces(id);
  final ch = ref.read(changementsCommandeRepoProvider);
  return [
    for (final p in pieces)
      if (p.statut == 'active') (p, await ch.engagement(p.id)),
  ];
});

class _LigneModif {
  _LigneModif(this.p, this.e)
    : quantite = TextEditingController(text: '${p.quantite}'),
      prix = TextEditingController(text: p.prixConvenu == null ? '' : p.prixConvenu!.toStringAsFixed(2)),
      delai = p.delai;
  final Piece p;
  final EngagementPiece e;
  final TextEditingController quantite;
  final TextEditingController prix;
  DateTime? delai;
  void dispose() {
    quantite.dispose();
    prix.dispose();
  }
}

/// C1 / C4 / R3 — Modifier quantité, délai, prix convenu des lignes (motif obligatoire).
class ModifierCommandeDialog extends ConsumerStatefulWidget {
  const ModifierCommandeDialog({super.key, required this.c});
  final CommandeResume c;
  @override
  ConsumerState<ModifierCommandeDialog> createState() => _ModifierCommandeDialogState();
}

class _ModifierCommandeDialogState extends ConsumerState<ModifierCommandeDialog> {
  final _motif = TextEditingController();
  List<_LigneModif>? _lignes;
  late DateTime _delai = widget.c.commande.delai;
  late final DateTime _ouverteA = ref.read(horlogeProvider).maintenant();

  @override
  void dispose() {
    _motif.dispose();
    for (final x in _lignes ?? const <_LigneModif>[]) {
      x.dispose();
    }
    super.dispose();
  }

  Future<DateTime?> _choisirDate(DateTime initiale) {
    final now = ref.read(horlogeProvider).maintenant();
    return showDatePicker(
      context: context,
      initialDate: initiale.toLocal(),
      firstDate: DateTime(now.year - 1),
      lastDate: now.add(const Duration(days: 730)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final donnees = ref.watch(_piecesCommandeProvider(widget.c.commande.id));
    if (_lignes == null && donnees.hasValue) _lignes = [for (final (p, e) in donnees.value!) _LigneModif(p, e)];
    final lignes = _lignes ?? const <_LigneModif>[];
    double? lirePrix(String s) => s.trim().isEmpty ? null : double.tryParse(s.trim().replaceAll(',', '.'));
    final erreurs = [
      for (final x in lignes)
        if ((int.tryParse(x.quantite.text) ?? 0) < (x.e.minimum == 0 ? 1 : x.e.minimum) ||
            (x.prix.text.trim().isNotEmpty && lirePrix(x.prix.text) == null))
          x.p.id,
    ];
    return AlertDialog(
      title: Text('${l.modifierCommande} · ${widget.c.numeroAffiche}'),
      scrollable: true,
      content: SizedBox(
        width: 860,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (donnees.isLoading) const LinearProgressIndicator(),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    key: const Key('modif-delai-commande'),
                    onPressed: () async {
                      final d = await _choisirDate(_delai);
                      if (d != null) setState(() => _delai = delaiDuJour(d));
                    },
                    icon: const Icon(Icons.event),
                    label: Text('${l.delaiCommande} : ${dateCourte(context, _delai)}'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            for (final x in lignes)
              Padding(
                key: Key('modif-ligne-${x.p.id}'),
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 3,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('${x.p.numero ?? '—'} · ${x.p.designation}', style: const TextStyle(fontWeight: FontWeight.w600)),
                          Text(
                            [
                              switch (EtapeCode.depuisCode(x.p.etapeActuelle)) {
                                final e? => l.etape(e),
                                null => x.p.etapeActuelle,
                              },
                              if (x.e.minimum > 0) l.dejaFaitOuEnCours(x.e.minimum),
                            ].join(' · '),
                            style: const TextStyle(fontSize: 12, color: AppColors.texteSecondaire),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(
                      width: 110,
                      child: TextField(
                        key: Key('modif-quantite-${x.p.id}'),
                        controller: x.quantite,
                        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                        onChanged: (_) => setState(() {}),
                        decoration: InputDecoration(
                          labelText: l.quantite,
                          isDense: true,
                          errorText: (int.tryParse(x.quantite.text) ?? 0) < (x.e.minimum == 0 ? 1 : x.e.minimum)
                              ? '≥ ${x.e.minimum == 0 ? 1 : x.e.minimum}'
                              : null,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    SizedBox(
                      width: 210,
                      child: OutlinedButton.icon(
                        key: Key('modif-delai-${x.p.id}'),
                        onPressed: () async {
                          final d = await _choisirDate(x.delai ?? _delai);
                          if (d != null) setState(() => x.delai = delaiDuJour(d));
                        },
                        onLongPress: () => setState(() => x.delai = null),
                        icon: const Icon(Icons.event, size: 18),
                        label: Text(x.delai == null ? l.delaiDeLaCommande : dateCourte(context, x.delai!), overflow: TextOverflow.ellipsis),
                      ),
                    ),
                    if (x.delai != null)
                      IconButton(
                        tooltip: l.delaiDeLaCommande,
                        onPressed: () => setState(() => x.delai = null),
                        icon: const Icon(Icons.close, size: 18),
                      ),
                    const SizedBox(width: 8),
                    SizedBox(
                      width: 210,
                      child: TextField(
                        key: Key('modif-prix-${x.p.id}'),
                        controller: x.prix,
                        inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))],
                        onChanged: (_) => setState(() {}),
                        decoration: InputDecoration(labelText: l.prixConvenu, isDense: true, suffixText: 'DA'),
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 4),
            Text(l.modifierCommandeAide, style: const TextStyle(fontSize: 12, color: AppColors.texteSecondaire)),
            const SizedBox(height: 12),
            TextField(
              key: const Key('modif-motif'),
              controller: _motif,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(labelText: '${l.motifSaisie} *', hintText: l.modifierCommandeExemple),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l.actionAnnuler)),
        FilledButton(
          key: const Key('modif-valider'),
          onPressed: _motif.text.trim().isEmpty || erreurs.isNotEmpty || _lignes == null
              ? null
              : () async {
                  if (!await verifierModifConcurrente(
                    context,
                    ref,
                    pieceIds: [for (final x in lignes) x.p.id],
                    entiteId: widget.c.commande.id,
                    ouverteA: _ouverteA,
                  )) {
                    return;
                  }
                  if (!context.mounted) return;
                  final ch = ref.read(changementsCommandeRepoProvider);
                  final acteur = ref.read(acteurProvider);
                  final ok = await executer(context, () async {
                    if (_delai != widget.c.commande.delai) {
                      await ch.modifierDelaiCommande(widget.c.commande.id, _delai, motif: _motif.text, acteur: acteur);
                    }
                    for (final x in lignes) {
                      final q = int.parse(x.quantite.text);
                      final prix = lirePrix(x.prix.text);
                      final changeDelai = x.delai != x.p.delai;
                      final changePrix = prix != x.p.prixConvenu;
                      if (q == x.p.quantite && !changeDelai && !changePrix) continue;
                      await ch.modifierPiece(
                        x.p.id,
                        quantite: q == x.p.quantite ? null : q,
                        delai: x.delai,
                        changerDelai: changeDelai,
                        prixConvenu: prix,
                        changerPrix: changePrix,
                        motif: _motif.text,
                        acteur: acteur,
                      );
                    }
                  }, succes: l.commandeModifiee);
                  if (ok && context.mounted) Navigator.of(context).pop();
                },
          child: Text(l.actionEnregistrer),
        ),
      ],
    );
  }
}

/// C2 — Annuler la commande : motif, et pour les pièces déjà faites : livrer / magasin / rebut.
class AnnulerCommandeDialog extends ConsumerStatefulWidget {
  const AnnulerCommandeDialog({super.key, required this.c});
  final CommandeResume c;
  @override
  ConsumerState<AnnulerCommandeDialog> createState() => _AnnulerCommandeDialogState();
}

class _AnnulerCommandeDialogState extends ConsumerState<AnnulerCommandeDialog> {
  final _motif = TextEditingController();
  final _sorts = <String, SortAnnulation>{};

  @override
  void dispose() {
    _motif.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final donnees = ref.watch(_piecesCommandeProvider(widget.c.commande.id)).value ?? const [];
    final faites = [
      for (final (p, e) in donnees)
        if (e.finies > 0 || e.minimum > 0) (p, e),
    ];
    final enCours = donnees.any((x) => x.$2.enCours);
    return AlertDialog(
      title: Text('${l.annulerCommande} · ${widget.c.numeroAffiche}'),
      scrollable: true,
      content: SizedBox(
        width: 620,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l.annulerCommandeAide, style: const TextStyle(fontSize: 12, color: AppColors.texteSecondaire)),
            if (enCours) Padding(padding: const EdgeInsets.only(top: 8), child: Bandeau.erreur(l.erreurTravailEnCours)),
            if (faites.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Text(l.annulerCommandeFaites, style: const TextStyle(fontSize: 12, color: AppColors.texteSecondaire)),
              ),
            for (final (p, e) in faites) ...[
              const SizedBox(height: 12),
              Text(
                '${p.numero ?? '—'} · ${p.designation} · ${l.piecesFinies(e.finies)}',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 6),
              SegmentedButton<SortAnnulation>(
                key: Key('sort-${p.id}'),
                segments: [
                  ButtonSegment(
                    value: SortAnnulation.livrer,
                    label: Text(l.sortLivrer),
                    icon: const Icon(Icons.local_shipping_outlined),
                    enabled: e.finies > 0,
                  ),
                  ButtonSegment(
                    value: SortAnnulation.stock,
                    label: Text(l.sortStock),
                    icon: const Icon(Icons.inventory_2_outlined),
                    enabled: e.finies > 0,
                  ),
                  ButtonSegment(value: SortAnnulation.rebut, label: Text(l.sortRebut), icon: const Icon(Icons.delete_outline)),
                ],
                selected: {_sorts[p.id] ?? (e.finies > 0 ? SortAnnulation.livrer : SortAnnulation.rebut)},
                onSelectionChanged: (s) => setState(() => _sorts[p.id] = s.first),
              ),
            ],
            const SizedBox(height: 12),
            TextField(
              key: const Key('annulation-motif'),
              controller: _motif,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(labelText: '${l.motifSaisie} *'),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l.actionFermer)),
        FilledButton(
          key: const Key('annulation-valider'),
          style: FilledButton.styleFrom(backgroundColor: AppColors.rouge),
          onPressed: _motif.text.trim().isEmpty || enCours
              ? null
              : () async {
                  final sorts = {
                    for (final (p, e) in faites) p.id: _sorts[p.id] ?? (e.finies > 0 ? SortAnnulation.livrer : SortAnnulation.rebut),
                  };
                  final ok = await executer(
                    context,
                    () => ref
                        .read(changementsCommandeRepoProvider)
                        .annulerCommande(widget.c.commande.id, motif: _motif.text, sorts: sorts, acteur: ref.read(acteurProvider)),
                    succes: l.commandeAnnulee,
                  );
                  if (ok && context.mounted) Navigator.of(context).pop();
                },
          child: Text(l.annulerCommande),
        ),
      ],
    );
  }
}

/// C3 — N° du BC client et son fichier (PDF / photo).
class BcClientDialog extends ConsumerStatefulWidget {
  const BcClientDialog({super.key, required this.commande});
  final Commande commande;
  @override
  ConsumerState<BcClientDialog> createState() => _BcClientDialogState();
}

class _BcClientDialogState extends ConsumerState<BcClientDialog> {
  late final _numero = TextEditingController(text: widget.commande.bcClient ?? '');
  String? _fichier;

  @override
  void dispose() {
    _numero.dispose();
    super.dispose();
  }

  Future<void> _joindre() async {
    final l = context.l10n;
    final dossier = ref.read(dossierPlansProvider);
    final f = await FilePicker.pickFile(
      dialogTitle: l.bcClient,
      type: FileType.custom,
      allowedExtensions: const ['pdf', 'png', 'jpg', 'jpeg'],
    );
    if (f == null || dossier == null) return;
    final nom = '${widget.commande.id}-${f.name.replaceAll(RegExp(r'[^A-Za-z0-9._-]'), '_')}';
    final bc = Directory('${dossier.path}${Platform.pathSeparator}BC');
    await bc.create(recursive: true);
    await File('${bc.path}${Platform.pathSeparator}$nom').writeAsBytes(await f.xFile.readAsBytes());
    setState(() => _fichier = 'BC${Platform.pathSeparator}$nom');
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final joint = _fichier ?? widget.commande.bcClientFichier;
    return AlertDialog(
      title: Text(l.bcClient),
      content: SizedBox(
        width: 420,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              key: const Key('bc-numero'),
              controller: _numero,
              autofocus: true,
              decoration: InputDecoration(labelText: l.bcClientNumero, helperText: l.bcClientAide),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: _joindre,
              icon: Icon(joint == null ? Icons.attach_file : Icons.check_circle_outline, color: joint == null ? null : AppColors.vert),
              label: Text(joint == null ? l.joindreBcClient : l.bcClientJoint),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l.actionAnnuler)),
        FilledButton(
          key: const Key('bc-valider'),
          onPressed: () async {
            final ok = await executer(
              context,
              () => ref
                  .read(changementsCommandeRepoProvider)
                  .definirBcClient(widget.commande.id, numero: _numero.text, fichier: _fichier, acteur: ref.read(acteurProvider)),
            );
            if (ok && context.mounted) Navigator.of(context).pop();
          },
          child: Text(l.actionEnregistrer),
        ),
      ],
    );
  }
}

/// C8 — Nouvelle tranche (ou ligne) d'une commande, avec son délai ; reprend une ligne existante.
class AjouterTrancheDialog extends ConsumerStatefulWidget {
  const AjouterTrancheDialog({super.key, required this.c});
  final CommandeResume c;
  @override
  ConsumerState<AjouterTrancheDialog> createState() => _AjouterTrancheDialogState();
}

class _AjouterTrancheDialogState extends ConsumerState<AjouterTrancheDialog> {
  final _designation = TextEditingController();
  final _quantite = TextEditingController();
  String? _modele;
  DateTime? _delai;

  @override
  void dispose() {
    _designation.dispose();
    _quantite.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final pieces = [
      for (final (p, _) in ref.watch(_piecesCommandeProvider(widget.c.commande.id)).value ?? const <(Piece, EngagementPiece)>[]) p,
    ];
    final q = int.tryParse(_quantite.text) ?? 0;
    return AlertDialog(
      title: Text('${l.ajouterTranche} · ${widget.c.numeroAffiche}'),
      content: SizedBox(
        width: 480,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (pieces.isNotEmpty)
              DropdownButtonFormField<String>(
                initialValue: _modele,
                decoration: InputDecoration(labelText: l.reprendreLigne),
                items: [for (final p in pieces) DropdownMenuItem(value: p.id, child: Text('${p.numero ?? '—'} · ${p.designation}'))],
                onChanged: (v) => setState(() {
                  _modele = v;
                  final p = pieces.firstWhere((x) => x.id == v);
                  _designation.text = p.designation;
                }),
              ),
            const SizedBox(height: 12),
            TextField(
              key: const Key('tranche-designation'),
              controller: _designation,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(labelText: '${l.designation} *'),
            ),
            const SizedBox(height: 12),
            TextField(
              key: const Key('tranche-quantite'),
              controller: _quantite,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(labelText: '${l.quantite} *'),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              key: const Key('tranche-delai'),
              onPressed: () async {
                final now = ref.read(horlogeProvider).maintenant();
                final d = await showDatePicker(
                  context: context,
                  initialDate: _delai ?? now.add(const Duration(days: 30)),
                  firstDate: DateTime(now.year, now.month, now.day),
                  lastDate: now.add(const Duration(days: 730)),
                );
                if (d != null) setState(() => _delai = delaiDuJour(d));
              },
              icon: const Icon(Icons.event),
              label: Text(_delai == null ? l.delaiDeLaCommande : '${l.delai} : ${dateCourte(context, _delai!)}'),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l.actionAnnuler)),
        FilledButton(
          key: const Key('tranche-valider'),
          onPressed: q <= 0 || _designation.text.trim().isEmpty
              ? null
              : () async {
                  final ok = await executer(
                    context,
                    () => ref
                        .read(changementsCommandeRepoProvider)
                        .ajouterLigne(
                          widget.c.commande.id,
                          designation: _designation.text,
                          quantite: q,
                          delai: _delai,
                          modelePieceId: _modele,
                          acteur: ref.read(acteurProvider),
                        ),
                    succes: l.trancheAjoutee,
                  );
                  if (ok && context.mounted) Navigator.of(context).pop();
                },
          child: Text(l.ajouterTranche),
        ),
      ],
    );
  }
}

/// Peut changer un délai : celui qui valide les commandes, tant que la pièce n'est pas archivée.
bool peutChangerDelai(WidgetRef ref, Piece p) =>
    p.statut == 'active' &&
    !ref.watch(lectureSeuleProvider) &&
    (ref.watch(sessionProvider)?.permissions.confirme(EtapeCode.commande) ?? false);

/// « Changer le délai » d'une pièce, à n'importe quelle étape (fiche, Alertes de délai…).
class BoutonDelai extends ConsumerWidget {
  const BoutonDelai({super.key, required this.p, this.texte = false});
  final PieceSuivi p;
  final bool texte;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!peutChangerDelai(ref, p.piece)) return const SizedBox.shrink();
    final l = context.l10n;
    void ouvrir() => showDialog<void>(
      context: context,
      builder: (_) => ChangerDelaiDialog(p: p),
    );
    return texte
        ? TextButton.icon(
            key: Key('changer-delai-${p.piece.id}'),
            onPressed: ouvrir,
            icon: const Icon(Icons.edit_calendar_outlined, size: 18),
            label: Text(l.changerDelai),
          )
        : IconButton(
            key: Key('changer-delai-${p.piece.id}'),
            tooltip: l.changerDelai,
            onPressed: ouvrir,
            icon: const Icon(Icons.edit_calendar_outlined),
          );
  }
}

/// Le client change la date de livraison : cette pièce seulement, ou toute la commande.
class ChangerDelaiDialog extends ConsumerStatefulWidget {
  const ChangerDelaiDialog({super.key, required this.p});
  final PieceSuivi p;
  @override
  ConsumerState<ChangerDelaiDialog> createState() => _ChangerDelaiDialogState();
}

class _ChangerDelaiDialogState extends ConsumerState<ChangerDelaiDialog> {
  DateTime? _delai;
  bool _commande = false;
  bool _aussiPropres = false;
  int _raison = 0;
  final _precision = TextEditingController();

  @override
  void dispose() {
    _precision.dispose();
    super.dispose();
  }

  Future<void> _choisir() async {
    final now = ref.read(horlogeProvider).maintenant().toLocal();
    final actuel = (_delai ?? widget.p.delai).toLocal();
    final d = await showDatePicker(
      context: context,
      initialDate: actuel.isBefore(now) ? now : actuel,
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: DateTime(now.year + 5),
    );
    if (d != null) setState(() => _delai = delaiDuJour(d));
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final p = widget.p;
    final pieces = [
      for (final (x, _) in ref.watch(_piecesCommandeProvider(p.piece.commandeId)).value ?? const <(Piece, EngagementPiece)>[]) x,
    ];
    final propres = pieces.where((x) => x.delai != null && x.id != p.piece.id).toList();
    final raisons = [l.raisonDelaiClient, l.raisonDelaiMatiere, l.raisonDelaiAtelier];
    final motif = [raisons[_raison], if (_precision.text.trim().isNotEmpty) _precision.text.trim()].join(' · ');
    return AlertDialog(
      title: Text('${l.changerDelai} · ${p.numero}'),
      scrollable: true,
      content: SizedBox(
        width: 500,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('${p.piece.designation} · ${nomClient(context, p.societe)}', style: const TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 12),
            Row(
              children: [
                Text(l.delaiActuel(dateCourte(context, p.delai))),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton.tonalIcon(
                    key: const Key('delai-date'),
                    onPressed: _choisir,
                    icon: const Icon(Icons.event),
                    label: Text(_delai == null ? l.choisirNouvelleDate : l.nouveauDelai(dateCourte(context, _delai!))),
                  ),
                ),
              ],
            ),
            if (pieces.length > 1) ...[
              const SizedBox(height: 14),
              SegmentedButton<bool>(
                key: const Key('delai-portee'),
                segments: [
                  ButtonSegment(value: false, label: Text(l.delaiCettePiece)),
                  ButtonSegment(value: true, label: Text(l.delaiTouteCommande(pieces.length))),
                ],
                selected: {_commande},
                onSelectionChanged: (s) => setState(() => _commande = s.first),
              ),
              if (_commande && propres.isNotEmpty)
                CheckboxListTile(
                  key: const Key('delai-aussi-propres'),
                  contentPadding: EdgeInsets.zero,
                  controlAffinity: ListTileControlAffinity.leading,
                  value: _aussiPropres,
                  onChanged: (v) => setState(() => _aussiPropres = v ?? false),
                  title: Text(l.delaiAussiPropres(propres.length)),
                ),
            ],
            const SizedBox(height: 14),
            Text(l.pourquoi, style: const TextStyle(fontSize: 12, color: AppColors.texteSecondaire)),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final (i, r) in raisons.indexed)
                  ChoiceChip(
                    key: Key('delai-raison-$i'),
                    label: Text(r),
                    selected: _raison == i,
                    onSelected: (_) => setState(() => _raison = i),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            TextField(
              key: const Key('delai-precision'),
              controller: _precision,
              decoration: InputDecoration(labelText: l.precision, isDense: true),
              onChanged: (_) => setState(() {}),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l.actionAnnuler)),
        FilledButton(
          key: const Key('delai-valider'),
          onPressed: _delai == null
              ? null
              : () async {
                  final ch = ref.read(changementsCommandeRepoProvider);
                  final acteur = ref.read(acteurProvider);
                  final ok = await executer(
                    context,
                    // Une seule pièce : le délai de la commande change avec elle.
                    () => _commande || pieces.length == 1
                        ? ch.modifierDelaiCommande(
                            p.piece.commandeId,
                            _delai!,
                            aussi: {
                              p.piece.id,
                              if (_aussiPropres)
                                for (final x in propres) x.id,
                            },
                            motif: motif,
                            acteur: acteur,
                          )
                        : ch.modifierPiece(p.piece.id, delai: _delai, changerDelai: true, motif: motif, acteur: acteur),
                    succes: l.delaiChange(p.numero, dateCourte(context, _delai!)),
                  );
                  if (ok && context.mounted) Navigator.of(context).pop();
                },
          child: Text(l.actionEnregistrer),
        ),
      ],
    );
  }
}
