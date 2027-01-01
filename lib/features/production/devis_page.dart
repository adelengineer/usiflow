import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' show NumberFormat;
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../core/util/periode.dart';
import '../../data/repositories/clients_repository.dart';
import '../../data/repositories/devis_repository.dart';
import '../../l10n/l10n.dart';
import '../../providers.dart';
import '../commun/filtres.dart';
import '../commun/widgets.dart';
import '../impression/impression.dart';
import 'commun_production.dart';

final devisListeProvider = StreamProvider<List<DevisDetail>>((ref) => ref.watch(devisRepoProvider).surveiller());

/// Devis d'une période (tous, même anciens).
final _devisPeriodeProvider = StreamProvider.family<List<DevisDetail>, Periode>(
  (ref, p) => ref.watch(devisRepoProvider).surveiller(limite: 5000, periode: p),
);
final _clientsDevisProvider = StreamProvider<List<ClientDetail>>((ref) => ref.watch(clientsRepoProvider).surveiller());

/// Devis à partir des temps réels : liste, nouveau devis, PDF, statut, conversion en commande.
class DevisPage extends ConsumerStatefulWidget {
  const DevisPage({super.key});

  @override
  ConsumerState<DevisPage> createState() => _DevisPageState();
}

class _DevisPageState extends ConsumerState<DevisPage> {
  FiltreListe _filtre = FiltreListe.vide;
  bool _aRelancer = false;

  void _effacer() => setState(() {
    _filtre = FiltreListe.vide;
    _aRelancer = false;
  });

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final periode = _filtre.periode;
    final tous =
        (periode == null ? ref.watch(devisListeProvider) : ref.watch(_devisPeriodeProvider(periode))).value ?? const <DevisDetail>[];
    final maintenant = ref.watch(horlogeProvider).maintenant();
    final jours = ref.watch(joursRelanceDevisProvider).value ?? DevisRepository.joursRelanceDefaut;
    final nbRelances = tous.where((d) => d.aRelancer(maintenant, jours)).length;
    final liste = [
      for (final d in tous)
        if ((_filtre.clientId == null || d.devis.clientId == _filtre.clientId) &&
            (!_aRelancer || d.aRelancer(maintenant, jours)) &&
            _filtre.contient([d.numeroAffiche, nomClient(context, d.societe), for (final x in d.lignes) x.designation]))
          d,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(l.devisAide, style: const TextStyle(fontSize: 12, color: AppColors.texteSecondaire)),
            ),
            const SizedBox(width: 12),
            FilledButton.icon(
              key: const Key('nouveau-devis'),
              onPressed: ref.watch(lectureSeuleProvider)
                  ? null
                  : () => showDialog<void>(context: context, builder: (_) => const DevisDialog()),
              icon: const Icon(Icons.add),
              label: Text(l.nouveauDevis),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            BarreFiltres(
              cleChamp: const Key('devis-recherche'),
              filtre: _filtre,
              onChange: (f) => setState(() => _filtre = f),
              aide: l.rechercherDevis,
              avecRetard: false,
              libelleDate: l.dateDuDevis,
              maintenant: maintenant,
              clients: {for (final d in tous) d.devis.clientId: d.societe},
            ),
            if (nbRelances > 0 || _aRelancer)
              FilterChip(
                key: const Key('devis-filtre-relancer'),
                avatar: _aRelancer ? null : const Icon(Icons.phone_callback_outlined, size: 18, color: AppColors.orange),
                label: Text('${l.devisARelancer} ($nbRelances)'),
                selected: _aRelancer,
                onSelected: (v) => setState(() => _aRelancer = v),
              ),
          ],
        ),
        const SizedBox(height: 12),
        Expanded(
          child: liste.isEmpty && (tous.isNotEmpty || periode != null)
              ? AucunResultat(onEffacer: _effacer)
              : liste.isEmpty
              ? ListeVide(l.aucunDevis, icone: Icons.request_quote_outlined)
              : Card(
                  child: ListView.separated(
                    padding: AppSizes.basDeListe,
                    itemCount: liste.length,
                    separatorBuilder: (_, _) => const Divider(),
                    itemBuilder: (context, i) => _LigneDevis(d: liste[i]),
                  ),
                ),
        ),
      ],
    );
  }
}

/// Jours sans réponse avant de proposer « Relancer » (D2).
final joursRelanceDevisProvider = StreamProvider<int>(
  (ref) => ref
      .watch(parametresRepoProvider)
      .surveiller<Object>(DevisRepository.cleJoursRelance)
      .map((v) => v is int ? v : (v is num ? v.toInt() : DevisRepository.joursRelanceDefaut)),
);

String libelleMotifRefus(AppLocalizations l, String m) => switch (m) {
  'prix' => l.refusPrix,
  'delai' => l.refusDelai,
  'concurrent' => l.refusConcurrent,
  'projet_annule' => l.refusProjetAnnule,
  'sans_reponse' => l.refusSansReponse,
  _ => l.refusAutre,
};

class _LigneDevis extends ConsumerWidget {
  const _LigneDevis({required this.d});
  final DevisDetail d;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final maintenant = ref.watch(horlogeProvider).maintenant();
    final jours = ref.watch(joursRelanceDevisProvider).value ?? DevisRepository.joursRelanceDefaut;
    final expire = d.expire(maintenant);
    final (libelle, couleur, fond) = switch (d.devis.statut) {
      'envoye' when expire => (l.devisExpire, AppColors.statutRetard, AppColors.statutRetardFond),
      'envoye' => (l.devisEnvoye, AppColors.statutPause, AppColors.statutPauseFond),
      'accepte' => (l.devisAccepte, AppColors.statutEnCours, AppColors.statutEnCoursFond),
      'refuse' => (l.devisRefuse, AppColors.statutRetard, AppColors.statutRetardFond),
      'remplace' => (l.devisRemplace, AppColors.neutreTexte, AppColors.neutreFond),
      _ => (l.devisBrouillon, AppColors.statutPasCommence, AppColors.statutPasCommenceFond),
    };
    final repo = ref.read(devisRepoProvider);
    final acteur = ref.read(acteurProvider);
    final lectureSeule = ref.watch(lectureSeuleProvider);
    final aRelancer = d.aRelancer(maintenant, jours);
    final modifiable = d.devis.commandeId == null && d.devis.statut != 'remplace';
    return ListTile(
      key: Key('devis-${d.devis.id}'),
      // Un clic ouvre le devis : ses lignes tant qu'il est en brouillon, sinon le document.
      onTap: () => d.devis.statut == 'brouillon' && !lectureSeule
          ? showDialog<void>(
              context: context,
              builder: (_) => LignesDevisDialog(d: d),
            )
          : imprimerDevis(context, ref, d),
      title: Wrap(
        spacing: 10,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(
            d.numeroAffiche,
            style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.bleuNuit),
          ),
          Text(nomClient(context, d.societe), style: const TextStyle(fontWeight: FontWeight.w600)),
          Etiquette(libelle, fond: fond, couleur: couleur),
          if (aRelancer)
            Etiquette(l.devisARelancer, icone: Icons.phone_callback_outlined, fond: AppColors.alerteFond, couleur: AppColors.alerteTexte),
          if (d.devis.statut == 'refuse' && d.devis.motifRefus != null)
            Text(
              [libelleMotifRefus(l, d.devis.motifRefus!), if (d.devis.motifRefusTexte != null) d.devis.motifRefusTexte!].join(' · '),
              style: const TextStyle(fontSize: 12, color: AppColors.texteSecondaire),
            ),
        ],
      ),
      subtitle: Text(
        '${dateCourte(context, d.devis.date)} · ${d.lignes.map((x) => '${x.designation} × ${x.quantite}').join(', ')}',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(montantDa(context, d.totalHt), style: const TextStyle(fontWeight: FontWeight.w700)),
          if (aRelancer && !lectureSeule)
            IconButton(
              key: Key('devis-relancer-${d.devis.id}'),
              tooltip: l.devisRelance,
              onPressed: () => executer(context, () => repo.relancer(d.devis.id, acteur: acteur), succes: l.devisRelanceFaite),
              icon: const Icon(Icons.phone_callback_outlined, color: AppColors.orange),
            ),
          IconButton(
            key: Key('devis-pdf-${d.devis.id}'),
            tooltip: l.imprimer,
            onPressed: () => imprimerDevis(context, ref, d),
            icon: const Icon(Icons.print_outlined),
          ),
          PopupMenuButton<String>(
            key: Key('devis-menu-${d.devis.id}'),
            onSelected: (a) async {
              switch (a) {
                case 'commande':
                  await showDialog<void>(
                    context: context,
                    builder: (_) => ConversionDevisDialog(d: d),
                  );
                case 'refuse':
                  await showDialog<void>(
                    context: context,
                    builder: (_) => RefusDevisDialog(d: d),
                  );
                case 'version':
                  await executer(context, () => repo.nouvelleVersion(d.devis.id, acteur: acteur), succes: l.devisNouvelleVersionFaite);
                case 'supprimer':
                  final oui = await confirmerDanger(
                    context,
                    titre: l.devisSupprimerTitre(d.numeroAffiche),
                    texte: l.devisSupprimerTexte,
                    bouton: l.actionSupprimer,
                  );
                  if (oui && context.mounted) {
                    await executer(context, () => repo.supprimer(d.devis.id, acteur: acteur), succes: l.devisSupprime);
                  }
                case 'lignes':
                  await showDialog<void>(
                    context: context,
                    builder: (_) => LignesDevisDialog(d: d),
                  );
                default:
                  await executer(context, () => repo.changerStatut(d.devis.id, a, acteur: acteur));
              }
            },
            itemBuilder: (_) => [
              if (d.devis.statut == 'brouillon') PopupMenuItem(value: 'lignes', child: Text(l.devisModifierLignes)),
              if (modifiable) PopupMenuItem(value: 'envoye', child: Text(l.devisMarquerEnvoye)),
              if (modifiable) PopupMenuItem(value: 'accepte', child: Text(l.devisMarquerAccepte)),
              if (modifiable) PopupMenuItem(value: 'refuse', child: Text(l.devisMarquerRefuse)),
              if (modifiable) PopupMenuItem(value: 'version', enabled: !lectureSeule, child: Text(l.devisNouvelleVersion)),
              if (modifiable && d.devis.statut != 'refuse')
                PopupMenuItem(value: 'commande', enabled: !lectureSeule, child: Text(l.devisVersCommande)),
              if (d.supprimable)
                PopupMenuItem(
                  value: 'supprimer',
                  child: Text(
                    d.devis.statut == 'brouillon' ? l.devisSupprimerBrouillon : l.actionSupprimer,
                    style: const TextStyle(color: AppColors.alerteTexte),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// D5 — Refus : motif (liste) + précision.
class RefusDevisDialog extends ConsumerStatefulWidget {
  const RefusDevisDialog({super.key, required this.d});
  final DevisDetail d;
  @override
  ConsumerState<RefusDevisDialog> createState() => _RefusDevisDialogState();
}

class _RefusDevisDialogState extends ConsumerState<RefusDevisDialog> {
  String? _motif;
  final _texte = TextEditingController();

  @override
  void dispose() {
    _texte.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final valide = _motif != null && (_motif != 'autre' || _texte.text.trim().isNotEmpty);
    return AlertDialog(
      title: Text('${l.devisMarquerRefuse} · ${widget.d.numeroAffiche}'),
      content: SizedBox(
        width: 420,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l.refusPourquoi, style: const TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final m in DevisRepository.motifsRefus)
                  ChoiceChip(
                    key: Key('refus-$m'),
                    label: Text(libelleMotifRefus(l, m)),
                    selected: _motif == m,
                    onSelected: (_) => setState(() => _motif = m),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              key: const Key('refus-texte'),
              controller: _texte,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(labelText: l.precision, hintText: l.refusExemple),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l.actionAnnuler)),
        FilledButton(
          key: const Key('refus-valider'),
          onPressed: !valide
              ? null
              : () async {
                  final ok = await executer(
                    context,
                    () => ref
                        .read(devisRepoProvider)
                        .refuser(widget.d.devis.id, motif: _motif!, texte: _texte.text, acteur: ref.read(acteurProvider)),
                  );
                  if (ok && context.mounted) Navigator.of(context).pop();
                },
          child: Text(l.devisMarquerRefuse),
        ),
      ],
    );
  }
}

/// D1 — Modifier quantités et prix d'un devis en brouillon (nouvelle version).
class LignesDevisDialog extends ConsumerStatefulWidget {
  const LignesDevisDialog({super.key, required this.d});
  final DevisDetail d;
  @override
  ConsumerState<LignesDevisDialog> createState() => _LignesDevisDialogState();
}

class _LignesDevisDialogState extends ConsumerState<LignesDevisDialog> {
  late final _qte = {for (final x in widget.d.lignes) x.id: TextEditingController(text: '${x.quantite}')};
  late final _prix = {for (final x in widget.d.lignes) x.id: TextEditingController(text: x.prixUnitaire.toStringAsFixed(2))};

  @override
  void dispose() {
    for (final c in [..._qte.values, ..._prix.values]) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    double? prix(String id) => double.tryParse(_prix[id]!.text.trim().replaceAll(',', '.'));
    final valide = widget.d.lignes.every((x) => (int.tryParse(_qte[x.id]!.text) ?? 0) > 0 && (prix(x.id) ?? -1) >= 0);
    return AlertDialog(
      title: Text('${l.devisModifierLignes} · ${widget.d.numeroAffiche}'),
      scrollable: true,
      content: SizedBox(
        width: 620,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final x in widget.d.lignes)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(x.designation, style: const TextStyle(fontWeight: FontWeight.w600)),
                    ),
                    SizedBox(
                      width: 100,
                      child: TextField(
                        key: Key('devis-qte-${x.id}'),
                        controller: _qte[x.id],
                        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                        onChanged: (_) => setState(() {}),
                        decoration: InputDecoration(labelText: l.quantite, isDense: true),
                      ),
                    ),
                    const SizedBox(width: 8),
                    SizedBox(
                      width: 230,
                      child: TextField(
                        key: Key('devis-prix-${x.id}'),
                        controller: _prix[x.id],
                        inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))],
                        onChanged: (_) => setState(() {}),
                        decoration: InputDecoration(labelText: l.prixUnitaire, isDense: true),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l.actionAnnuler)),
        FilledButton(
          key: const Key('devis-lignes-valider'),
          onPressed: !valide
              ? null
              : () async {
                  final ok = await executer(context, () async {
                    for (final x in widget.d.lignes) {
                      await ref
                          .read(devisRepoProvider)
                          .modifierLigne(
                            x.id,
                            quantite: int.parse(_qte[x.id]!.text),
                            prixUnitaire: prix(x.id),
                            acteur: ref.read(acteurProvider),
                          );
                    }
                  });
                  if (ok && context.mounted) Navigator.of(context).pop();
                },
          child: Text(l.actionEnregistrer),
        ),
      ],
    );
  }
}

/// D3 / D4 — Conversion en commande : lignes retenues et quantités, délai, N° BC client.
/// Le prix du devis devient le prix convenu des pièces.
class ConversionDevisDialog extends ConsumerStatefulWidget {
  const ConversionDevisDialog({super.key, required this.d});
  final DevisDetail d;
  @override
  ConsumerState<ConversionDevisDialog> createState() => _ConversionDevisDialogState();
}

class _ConversionDevisDialogState extends ConsumerState<ConversionDevisDialog> {
  late final _retenues = {for (final x in widget.d.lignes) x.id: true};
  late final _qte = {for (final x in widget.d.lignes) x.id: TextEditingController(text: '${x.quantite}')};
  final _bc = TextEditingController();
  DateTime? _delai;

  @override
  void dispose() {
    for (final c in [..._qte.values, _bc]) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final quantites = {
      for (final x in widget.d.lignes)
        if (_retenues[x.id]!) x.id: int.tryParse(_qte[x.id]!.text) ?? 0,
    };
    final valide = _delai != null && quantites.isNotEmpty && quantites.values.every((q) => q > 0);
    return AlertDialog(
      title: Text('${l.devisVersCommande} · ${widget.d.numeroAffiche}'),
      scrollable: true,
      content: SizedBox(
        width: 600,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l.conversionAide, style: const TextStyle(fontSize: 12, color: AppColors.texteSecondaire)),
            const SizedBox(height: 8),
            for (final x in widget.d.lignes)
              Row(
                children: [
                  Checkbox(
                    key: Key('conv-ligne-${x.id}'),
                    value: _retenues[x.id],
                    onChanged: (v) => setState(() => _retenues[x.id] = v ?? false),
                  ),
                  Expanded(child: Text('${x.designation} · ${montantDa(context, x.prixUnitaire)}')),
                  SizedBox(
                    width: 110,
                    child: TextField(
                      key: Key('conv-qte-${x.id}'),
                      controller: _qte[x.id],
                      enabled: _retenues[x.id],
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      onChanged: (_) => setState(() {}),
                      decoration: InputDecoration(labelText: l.quantite, isDense: true, helperText: '/ ${x.quantite}'),
                    ),
                  ),
                ],
              ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              key: const Key('conv-delai'),
              onPressed: () async {
                final now = DateTime.now();
                final d = await showDatePicker(
                  context: context,
                  helpText: l.delai,
                  initialDate: _delai ?? now.add(const Duration(days: 14)),
                  firstDate: DateTime(now.year, now.month, now.day),
                  lastDate: DateTime(2100),
                );
                if (d != null) setState(() => _delai = d);
              },
              icon: const Icon(Icons.event),
              label: Text(_delai == null ? '${l.delai} *' : '${l.delai} : ${dateCourte(context, _delai!)}'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _bc,
              decoration: InputDecoration(labelText: l.bcClientNumero, helperText: l.bcClientAide),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l.actionAnnuler)),
        FilledButton(
          key: const Key('conv-valider'),
          onPressed: !valide
              ? null
              : () async {
                  final ok = await executer(
                    context,
                    () => ref
                        .read(devisRepoProvider)
                        .convertirEnCommande(
                          widget.d.devis.id,
                          delai: DateTime(_delai!.year, _delai!.month, _delai!.day, 17).toUtc(),
                          quantites: quantites,
                          bcClient: _bc.text,
                          surServeur: ref.read(estServeurProvider),
                          acteur: ref.read(acteurProvider),
                        ),
                    succes: l.devisConverti,
                  );
                  if (ok && context.mounted) Navigator.of(context).pop();
                },
          child: Text(l.devisVersCommande),
        ),
      ],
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
        width: 890,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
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
              Row(
                children: [
                  SizedBox(
                    width: 160,
                    child: TextField(
                      controller: _validite,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      decoration: InputDecoration(labelText: l.devisValidite, suffixText: l.jours),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      controller: _note,
                      decoration: InputDecoration(labelText: l.note),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: Text(
                  '${l.totalHt} : ${montantDa(context, total)}',
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.bleuNuit),
                ),
              ),
            ],
          ),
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
                    () => ref
                        .read(devisRepoProvider)
                        .creer(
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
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
                width: 230,
                child: TextField(
                  key: Key('devis-prix-$i'),
                  controller: x.prix,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9., ]'))],
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(labelText: l.prixUnitaire, isDense: true),
                ),
              ),
              if (_lignes.length > 1)
                IconButton(
                  tooltip: context.l10n.actionSupprimer,
                  onPressed: () => setState(() => _lignes.removeAt(i).dispose()),
                  icon: const Icon(Icons.close, size: 18),
                ),
            ],
          ),
          if (s != null)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                s.references.isEmpty
                    ? l.devisAucuneReference
                    : '${l.devisBase(s.references.length)} : '
                          '${NumberFormat('#0.0', Localizations.localeOf(context).languageCode).format(s.minutesParPiece)} ${l.minParPiece} · '
                          '${l.devisCoutTemps} ${montantDa(context, s.coutTempsParPiece!)} · '
                          '${l.matiere} ${montantDa(context, s.matiereParPiece ?? 0)} · '
                          '${(s.exterieurParPiece ?? 0) > 0 ? '${l.navSousTraitance} ${montantDa(context, s.exterieurParPiece!)} · ' : ''}'
                          '${l.marge} ${s.margePct.toStringAsFixed(0)} %'
                          '${s.references.any((r) => r.tauxManquant) ? ' · ${l.devisTauxManquant}' : ''}',
                style: TextStyle(fontSize: 12, color: s.references.isEmpty ? AppColors.alerteTexte : AppColors.texteSecondaire),
              ),
            ),
        ],
      ),
    );
  }
}
