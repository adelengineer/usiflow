import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../data/repositories/clients_repository.dart';
import '../../data/repositories/devis_repository.dart';
import '../../l10n/l10n.dart';
import '../../providers.dart';
import '../commun/widgets.dart';
import '../impression/impression.dart';
import 'commun_production.dart';

final devisListeProvider = StreamProvider<List<DevisDetail>>((ref) => ref.watch(devisRepoProvider).surveiller());
final _clientsDevisProvider = StreamProvider<List<ClientDetail>>((ref) => ref.watch(clientsRepoProvider).surveiller());

/// Devis à partir des temps réels : liste, nouveau devis, PDF, statut, conversion en commande.
class DevisPage extends ConsumerWidget {
  const DevisPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final liste = ref.watch(devisListeProvider).value ?? const <DevisDetail>[];
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Row(children: [
        Expanded(child: Text(l.devisAide, style: const TextStyle(fontSize: 12, color: AppColors.texteSecondaire))),
        const SizedBox(width: 12),
        FilledButton.icon(
          key: const Key('nouveau-devis'),
          onPressed: ref.watch(lectureSeuleProvider) ? null : () => showDialog<void>(context: context, builder: (_) => const DevisDialog()),
          icon: const Icon(Icons.add),
          label: Text(l.nouveauDevis),
        ),
      ]),
      const SizedBox(height: 12),
      Expanded(
        child: liste.isEmpty
            ? ListeVide(l.aucunDevis, icone: Icons.request_quote_outlined)
            : Card(
                child: ListView.separated(
                  itemCount: liste.length,
                  separatorBuilder: (_, _) => const Divider(),
                  itemBuilder: (context, i) => _LigneDevis(d: liste[i]),
                ),
              ),
      ),
    ]);
  }
}

class _LigneDevis extends ConsumerWidget {
  const _LigneDevis({required this.d});
  final DevisDetail d;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final (libelle, couleur, fond) = switch (d.devis.statut) {
      'envoye' => (l.devisEnvoye, AppColors.statutPause, AppColors.statutPauseFond),
      'accepte' => (l.devisAccepte, AppColors.statutEnCours, AppColors.statutEnCoursFond),
      'refuse' => (l.devisRefuse, AppColors.statutRetard, AppColors.statutRetardFond),
      _ => (l.devisBrouillon, AppColors.statutPasCommence, AppColors.statutPasCommenceFond),
    };
    final repo = ref.read(devisRepoProvider);
    final acteur = ref.read(acteurProvider);
    final lectureSeule = ref.watch(lectureSeuleProvider);
    return ListTile(
      key: Key('devis-${d.devis.id}'),
      title: Wrap(spacing: 10, crossAxisAlignment: WrapCrossAlignment.center, children: [
        Text(d.numeroAffiche, style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.bleuNuit)),
        Text(d.societe, style: const TextStyle(fontWeight: FontWeight.w600)),
        Etiquette(libelle, fond: fond, couleur: couleur),
      ]),
      subtitle: Text('${dateCourte(context, d.devis.date)} · ${d.lignes.map((x) => '${x.designation} × ${x.quantite}').join(', ')}',
          maxLines: 1, overflow: TextOverflow.ellipsis),
      trailing: Row(mainAxisSize: MainAxisSize.min, children: [
        Text(montantDa(context, d.totalHt), style: const TextStyle(fontWeight: FontWeight.w700)),
        IconButton(
          key: Key('devis-pdf-${d.devis.id}'),
          tooltip: l.imprimer,
          onPressed: () => imprimerDevis(context, ref, d),
          icon: const Icon(Icons.print_outlined),
        ),
        PopupMenuButton<String>(
          key: Key('devis-menu-${d.devis.id}'),
          onSelected: (a) async {
            if (a == 'commande') {
              final delai = await showDatePicker(
                context: context,
                helpText: l.delai,
                initialDate: DateTime.now().add(const Duration(days: 14)),
                firstDate: DateTime.now(),
                lastDate: DateTime(2100),
              );
              if (delai == null || !context.mounted) return;
              await executer(
                context,
                () => repo.convertirEnCommande(d.devis.id,
                    delai: DateTime(delai.year, delai.month, delai.day, 17).toUtc(), surServeur: ref.read(estServeurProvider), acteur: acteur),
                succes: l.devisConverti,
              );
            } else {
              await executer(context, () => repo.changerStatut(d.devis.id, a, acteur: acteur));
            }
          },
          itemBuilder: (_) => [
            PopupMenuItem(value: 'envoye', child: Text(l.devisMarquerEnvoye)),
            PopupMenuItem(value: 'accepte', child: Text(l.devisMarquerAccepte)),
            PopupMenuItem(value: 'refuse', child: Text(l.devisMarquerRefuse)),
            if (d.devis.commandeId == null) PopupMenuItem(value: 'commande', enabled: !lectureSeule, child: Text(l.devisVersCommande)),
          ],
        ),
      ]),
    );
  }
}

class _LigneSaisie {
  final designation = TextEditingController();
  final quantite = TextEditingController(text: '1');
  final prix = TextEditingController();
  SuggestionDevis? suggestion;
  bool calcul = false;
  void dispose() {
    designation.dispose();
    quantite.dispose();
    prix.dispose();
  }
}

/// Nouveau devis : client, lignes ; « Calculer » propose le prix depuis les temps réels.
class DevisDialog extends ConsumerStatefulWidget {
  const DevisDialog({super.key});
  @override
  ConsumerState<DevisDialog> createState() => _DevisDialogState();
}

class _DevisDialogState extends ConsumerState<DevisDialog> {
  String? _client;
  final _lignes = [_LigneSaisie()];
  final _validite = TextEditingController(text: '30');
  final _note = TextEditingController();

  @override
  void dispose() {
    for (final x in _lignes) {
      x.dispose();
    }
    _validite.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _calculer(_LigneSaisie x) async {
    if (_client == null || x.designation.text.trim().isEmpty) return;
    setState(() => x.calcul = true);
    final s = await ref.read(devisRepoProvider).suggerer(x.designation.text, clientId: _client!);
    if (!mounted) return;
    setState(() {
      x.calcul = false;
      x.suggestion = s;
      if (s.prixUnitaire != null) x.prix.text = s.prixUnitaire!.toStringAsFixed(2);
    });
  }

  double? _prix(_LigneSaisie x) => double.tryParse(x.prix.text.trim().replaceAll(',', '.').replaceAll(' ', ''));

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final clients = ref.watch(_clientsDevisProvider).value ?? const <ClientDetail>[];
    final total = _lignes.fold<double>(0, (t, x) => t + (_prix(x) ?? 0) * (int.tryParse(x.quantite.text) ?? 0));
    return AlertDialog(
      title: Text(l.nouveauDevis),
      content: SizedBox(
        width: 820,
        child: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            // Liste avec recherche (comme Nouvelle commande).
            DropdownMenu<String>(
              key: const Key('devis-client'),
              initialSelection: _client,
              expandedInsets: EdgeInsets.zero,
              enableFilter: true,
              requestFocusOnTap: true,
              menuHeight: 320,
              leadingIcon: const Icon(Icons.search, size: 20),
              label: Text(l.client),
              dropdownMenuEntries: [for (final c in clients) DropdownMenuEntry(value: c.client.id, label: c.client.societe)],
              onSelected: (v) => setState(() {
                _client = v;
                for (final x in _lignes) {
                  x.suggestion = null;
                }
              }),
            ),
            const SizedBox(height: 14),
            for (var i = 0; i < _lignes.length; i++) _ligne(i, l),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton.icon(
                key: const Key('devis-ajouter-ligne'),
                onPressed: () => setState(() => _lignes.add(_LigneSaisie())),
                icon: const Icon(Icons.add),
                label: Text(l.ajouterLigne),
              ),
            ),
            const SizedBox(height: 8),
            Row(children: [
              SizedBox(
                width: 160,
                child: TextField(
                  controller: _validite,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: InputDecoration(labelText: l.devisValidite, suffixText: l.jours),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(child: TextField(controller: _note, decoration: InputDecoration(labelText: l.note))),
            ]),
            const SizedBox(height: 12),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: Text('${l.totalHt} : ${montantDa(context, total)}',
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.bleuNuit)),
            ),
          ]),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l.actionAnnuler)),
        FilledButton(
          key: const Key('devis-enregistrer'),
          onPressed: _client == null
              ? null
              : () async {
                  final lignes = [
                    for (final x in _lignes)
                      if (x.designation.text.trim().isNotEmpty)
                        SaisieLigneDevis(
                          designation: x.designation.text,
                          quantite: int.tryParse(x.quantite.text) ?? 0,
                          prixUnitaire: _prix(x) ?? -1,
                          minutesParPiece: x.suggestion?.minutesParPiece,
                          coutTempsParPiece: x.suggestion?.coutTempsParPiece,
                          matiereParPiece: x.suggestion?.matiereParPiece,
                          margePct: x.suggestion?.margePct,
                        ),
                  ];
                  final ok = await executer(
                    context,
                    () => ref.read(devisRepoProvider).creer(
                          clientId: _client!,
                          lignes: lignes,
                          validiteJours: int.tryParse(_validite.text) ?? 30,
                          note: _note.text,
                          surServeur: ref.read(estServeurProvider),
                          acteur: ref.read(acteurProvider),
                        ),
                    succes: l.devisEnregistre,
                  );
                  if (ok && context.mounted) Navigator.of(context).pop();
                },
          child: Text(l.actionEnregistrer),
        ),
      ],
    );
  }

  Widget _ligne(int i, AppLocalizations l) {
    final x = _lignes[i];
    final s = x.suggestion;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          Expanded(
            flex: 4,
            child: TextField(
              key: Key('devis-designation-$i'),
              controller: x.designation,
              decoration: InputDecoration(labelText: l.designation, isDense: true),
              onSubmitted: (_) => _calculer(x),
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 104,
            child: TextField(
              key: Key('devis-quantite-$i'),
              controller: x.quantite,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(labelText: l.quantite, isDense: true),
            ),
          ),
          const SizedBox(width: 8),
          OutlinedButton.icon(
            key: Key('devis-calculer-$i'),
            onPressed: _client == null || x.calcul ? null : () => _calculer(x),
            icon: x.calcul
                ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                : const Icon(Icons.calculate_outlined),
            label: Text(l.calculer),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 130,
            child: TextField(
              key: Key('devis-prix-$i'),
              controller: x.prix,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9., ]'))],
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(labelText: l.prixUnitaire, suffixText: 'DA', isDense: true),
            ),
          ),
          if (_lignes.length > 1)
            IconButton(tooltip: context.l10n.actionSupprimer, onPressed: () => setState(() => _lignes.removeAt(i).dispose()), icon: const Icon(Icons.close, size: 18)),
        ]),
        if (s != null)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              s.references.isEmpty
                  ? l.devisAucuneReference
                  : '${l.devisBase(s.references.length)} : '
                      '${s.minutesParPiece!.toStringAsFixed(1)} min/pièce · '
                      '${l.devisCoutTemps} ${montantDa(context, s.coutTempsParPiece!)} · '
                      '${l.matiere} ${montantDa(context, s.matiereParPiece ?? 0)} · '
                      '${l.marge} ${s.margePct.toStringAsFixed(0)} %'
                      '${s.references.any((r) => r.tauxManquant) ? ' · ${l.devisTauxManquant}' : ''}',
              style: TextStyle(fontSize: 12, color: s.references.isEmpty ? AppColors.alerteTexte : AppColors.texteSecondaire),
            ),
          ),
      ]),
    );
  }
}
