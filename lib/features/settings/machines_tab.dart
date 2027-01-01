import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' show NumberFormat;
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../data/repositories/machines_repository.dart';
import '../../data/repositories/utilisateurs_repository.dart';
import '../../l10n/l10n.dart';
import '../../providers.dart';
import '../commun/filtres.dart';
import '../commun/widgets.dart';

class _ArchivesMachines extends Notifier<bool> {
  @override
  bool build() => false;
  void basculer() => state = !state;
}

class _RechercheMachines extends Notifier<String> {
  @override
  String build() => '';
  void changer(String t) => state = t;
}

final _rechercheMachinesProvider = NotifierProvider.autoDispose<_RechercheMachines, String>(_RechercheMachines.new);

final _archivesMachinesProvider = NotifierProvider<_ArchivesMachines, bool>(_ArchivesMachines.new);

final machinesListeProvider = StreamProvider<List<MachineDetail>>(
  (ref) => ref.watch(machinesRepoProvider).surveiller(inclureArchives: ref.watch(_archivesMachinesProvider)),
);

/// Machines actives (fiche ouvrier, filtres).
final machinesActivesProvider = StreamProvider<List<MachineDetail>>((ref) => ref.watch(machinesRepoProvider).surveiller());

/// Utilisateurs actifs (choix des ouvriers d'une machine).
final utilisateursActifsProvider = StreamProvider<List<UtilisateurDetail>>((ref) => ref.watch(utilisateursRepoProvider).surveiller());

String messageErreurMachine(AppLocalizations l, ErreurMachine e) => switch (e) {
  ErreurMachine.nomVide || ErreurMachine.typeVide => l.champObligatoire,
  ErreurMachine.nomPris => l.erreurMachineNomPris,
  ErreurMachine.tauxNegatif => l.erreurValeurNegative,
};

/// « 1 500 DA/h ». Pas de valeur par défaut : non saisi = « Taux non saisi ».
String libelleTaux(AppLocalizations l, double? taux, String locale) =>
    taux == null ? l.tauxNonSaisi : l.tauxParHeure(NumberFormat.decimalPattern(locale).format(taux));

/// Paramètres → Machines : liste, état (active / en panne), ouvriers habilités.
class MachinesTab extends ConsumerWidget {
  const MachinesTab({super.key});

  Future<void> _ouvrir(BuildContext context, [MachineDetail? existante]) async {
    final nom = await showDialog<String>(
      context: context,
      builder: (_) => MachineDialog(existante: existante),
    );
    if (nom != null && context.mounted) afficherMessage(context, context.l10n.machineEnregistree(nom));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final modifiable = ref.watch(peutModifierReferentielProvider);
    final archives = ref.watch(_archivesMachinesProvider);
    final recherche = ref.watch(_rechercheMachinesProvider);
    final liste = ref.watch(machinesListeProvider);
    final locale = Localizations.localeOf(context).languageCode;
    final repo = ref.read(machinesRepoProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BarreOnglet(
          aide: l.aideMachines,
          actions: [
            ChampRechercheListe(
              cleChamp: const Key('recherche-machine'),
              aide: l.rechercherMachine,
              valeur: recherche,
              onChange: ref.read(_rechercheMachinesProvider.notifier).changer,
            ),
            FilledButton.icon(
              key: const Key('ajouter-machine'),
              onPressed: modifiable ? () => _ouvrir(context) : null,
              icon: const Icon(Icons.add),
              label: Text(l.nouvelleMachine),
            ),
            FilterChip(
              label: Text(l.afficherArchives),
              selected: archives,
              onSelected: (_) => ref.read(_archivesMachinesProvider.notifier).basculer(),
            ),
          ],
        ),
        Expanded(
          child: liste.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Bandeau.erreur(l.erreurInattendue('$e')),
            data: (tous) {
              final machines = [
                for (final d in tous)
                  if (correspond(recherche, [d.machine.nom, d.machine.type, d.machine.commandeNum, for (final u in d.ouvriers) u.nom])) d,
              ];
              if (machines.isEmpty && tous.isNotEmpty) {
                return AucunResultat(onEffacer: () => ref.read(_rechercheMachinesProvider.notifier).changer(''));
              }
              return machines.isEmpty
                  ? Align(alignment: AlignmentDirectional.topStart, child: Bandeau(l.aucuneMachine))
                  : Card(
                      child: ListView.separated(
                        itemCount: machines.length,
                        separatorBuilder: (_, _) => const Divider(),
                        itemBuilder: (context, i) {
                          final d = machines[i];
                          final m = d.machine;
                          final acteur = ref.read(acteurProvider);
                          return ListTile(
                            key: Key('machine-${m.id}'),
                            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                            leading: CircleAvatar(
                              backgroundColor: !m.actif
                                  ? AppColors.neutreFond
                                  : d.enPanne
                                  ? AppColors.erreurFond
                                  : AppColors.infoFond,
                              child: Icon(
                                Icons.precision_manufacturing_outlined,
                                color: !m.actif ? AppColors.neutreTexte : (d.enPanne ? AppColors.rouge : AppColors.bleuNuit),
                              ),
                            ),
                            title: Wrap(
                              spacing: 8,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                Text(m.nom, style: const TextStyle(fontWeight: FontWeight.w700)),
                                Text(
                                  '· ${m.type}${m.commandeNum == null ? '' : ' · ${m.commandeNum}'}',
                                  style: const TextStyle(color: AppColors.texteSecondaire),
                                ),
                              ],
                            ),
                            subtitle: Padding(
                              padding: const EdgeInsets.only(top: 6),
                              child: Wrap(
                                spacing: 6,
                                runSpacing: 6,
                                children: [
                                  if (!m.actif)
                                    Etiquette(l.etatArchive, fond: AppColors.alerteFond, couleur: AppColors.alerteTexte)
                                  else if (d.enPanne)
                                    Etiquette(l.machineEnPanne, fond: AppColors.erreurFond, couleur: AppColors.rouge)
                                  else
                                    Etiquette(l.machineActive, fond: AppColors.succesFond, couleur: AppColors.vert),
                                  Etiquette(
                                    libelleTaux(l, m.tauxHoraire, locale),
                                    fond: AppColors.neutreFond,
                                    couleur: AppColors.neutreTexte,
                                  ),
                                  if (d.ouvriers.isEmpty)
                                    Etiquette(l.aucunOuvrierMachine, fond: AppColors.alerteFond, couleur: AppColors.alerteTexte)
                                  else
                                    for (final u in d.ouvriers) Etiquette(u.nom),
                                ],
                              ),
                            ),
                            trailing: !modifiable
                                ? null
                                : Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      if (m.actif) ...[
                                        IconButton(
                                          key: Key('modifier-machine-${m.id}'),
                                          tooltip: l.actionModifier,
                                          onPressed: () => _ouvrir(context, d),
                                          icon: const Icon(Icons.edit_outlined),
                                        ),
                                        IconButton(
                                          key: Key('panne-${m.id}'),
                                          tooltip: d.enPanne ? l.remettreEnService : l.declarerPanne,
                                          onPressed: () async {
                                            await repo.definirEnPanne(m.id, !d.enPanne, acteur: acteur);
                                            if (context.mounted) {
                                              afficherMessage(
                                                context,
                                                d.enPanne ? l.machineRemiseEnService(m.nom) : l.machineDeclareeEnPanne(m.nom),
                                                onAnnuler: () => repo.definirEnPanne(m.id, d.enPanne, acteur: acteur),
                                              );
                                            }
                                          },
                                          icon: Icon(
                                            d.enPanne ? Icons.build_circle : Icons.build_circle_outlined,
                                            color: d.enPanne ? AppColors.vert : AppColors.orange,
                                          ),
                                        ),
                                        IconButton(
                                          key: Key('retirer-machine-${m.id}'),
                                          tooltip: '${l.actionArchiver} / ${l.actionSupprimer}',
                                          onPressed: () async {
                                            final archive = await repo.aServi(m.id);
                                            if (!context.mounted || !await confirmerRetrait(context, m.nom, archive: archive)) return;
                                            final r = await repo.retirer(m.id, acteur: acteur);
                                            if (context.mounted) {
                                              afficherMessage(
                                                context,
                                                r == ResultatRetraitMachine.supprimee
                                                    ? l.machineSupprimee(m.nom)
                                                    : l.machineArchivee(m.nom),
                                                onAnnuler: () =>
                                                    repo.reactiver(m.id, acteur: acteur, ouvriers: {for (final u in d.ouvriers) u.id}),
                                              );
                                            }
                                          },
                                          icon: const Icon(Icons.delete_outline, color: AppColors.rouge),
                                        ),
                                      ] else
                                        TextButton(
                                          onPressed: () => repo.reactiver(m.id, acteur: acteur),
                                          child: Text(l.actionReactiver),
                                        ),
                                    ],
                                  ),
                          );
                        },
                      ),
                    );
            },
          ),
        ),
      ],
    );
  }
}

/// Création / modification d'une machine. Renvoie le nom enregistré.
class MachineDialog extends ConsumerStatefulWidget {
  const MachineDialog({super.key, this.existante});
  final MachineDetail? existante;

  @override
  ConsumerState<MachineDialog> createState() => _MachineDialogState();
}

class _MachineDialogState extends ConsumerState<MachineDialog> {
  final _form = GlobalKey<FormState>();
  late final _nom = TextEditingController(text: widget.existante?.machine.nom);
  late final _type = TextEditingController(text: widget.existante?.machine.type);
  late final _cn = TextEditingController(text: widget.existante?.machine.commandeNum);
  late final _taux = TextEditingController(text: _nombre(widget.existante?.machine.tauxHoraire));
  late final Set<String> _ouvriers = {...?widget.existante?.ouvriers.map((u) => u.id)};
  final _focusType = FocusNode();
  List<String> _typesExistants = const [];
  bool _enCours = false;
  String? _erreur;

  static String _nombre(double? v) => v == null ? '' : (v == v.roundToDouble() ? v.toInt().toString() : v.toString());

  @override
  void initState() {
    super.initState();
    ref.read(machinesRepoProvider).typesUtilises().then((t) {
      if (mounted) setState(() => _typesExistants = t);
    });
  }

  @override
  void dispose() {
    for (final c in [_nom, _type, _cn, _taux]) {
      c.dispose();
    }
    _focusType.dispose();
    super.dispose();
  }

  Future<void> _enregistrer() async {
    if (!_form.currentState!.validate()) return;
    setState(() {
      _enCours = true;
      _erreur = null;
    });
    final l = context.l10n;
    final saisie = SaisieMachine(
      nom: _nom.text,
      type: _type.text,
      commandeNum: _cn.text,
      tauxHoraire: double.tryParse(_taux.text.replaceAll(',', '.').replaceAll(' ', '')),
      ouvrierIds: _ouvriers,
    );
    final repo = ref.read(machinesRepoProvider);
    final acteur = ref.read(acteurProvider);
    try {
      if (widget.existante == null) {
        await repo.creer(saisie, acteur: acteur);
      } else {
        await repo.modifier(widget.existante!.machine.id, saisie, acteur: acteur);
      }
      if (mounted) Navigator.of(context).pop(_nom.text.trim());
    } on MachineException catch (e) {
      setState(() => _erreur = messageErreurMachine(l, e.erreur));
    } finally {
      if (mounted) setState(() => _enCours = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final utilisateurs = ref.watch(utilisateursActifsProvider).value ?? const [];
    final suggestions = {..._typesExistants, ...l.typesMachineSuggeres.split('|')}.toList();
    return AlertDialog(
      title: Text(widget.existante == null ? l.nouvelleMachine : l.modifierMachine),
      content: SizedBox(
        width: 560,
        child: Form(
          key: _form,
          // Une erreur affichée s'efface dès que la valeur est corrigée.
          autovalidateMode: AutovalidateMode.onUserInteractionIfError,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  key: const Key('m-nom'),
                  controller: _nom,
                  autofocus: true,
                  decoration: InputDecoration(labelText: '${l.nomMachine} *', helperText: l.nomMachineAide),
                  validator: (v) => (v == null || v.trim().isEmpty) ? l.champObligatoire : null,
                ),
                const SizedBox(height: 12),
                RawAutocomplete<String>(
                  textEditingController: _type,
                  focusNode: _focusType,
                  optionsBuilder: (v) {
                    final q = v.text.trim().toLowerCase();
                    return suggestions.where((s) => q.isEmpty || s.toLowerCase().contains(q));
                  },
                  fieldViewBuilder: (context, controller, focus, onSubmit) => TextFormField(
                    key: const Key('m-type'),
                    controller: controller,
                    focusNode: focus,
                    decoration: InputDecoration(labelText: '${l.typeMachine} *', helperText: l.typeMachineAide),
                    validator: (v) => (v == null || v.trim().isEmpty) ? l.champObligatoire : null,
                  ),
                  optionsViewBuilder: (context, onSelected, options) => Align(
                    alignment: AlignmentDirectional.topStart,
                    child: Material(
                      elevation: 4,
                      borderRadius: BorderRadius.circular(AppSizes.rayon),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxHeight: 240, maxWidth: 520),
                        child: ListView(
                          shrinkWrap: true,
                          padding: EdgeInsets.zero,
                          children: [for (final o in options) ListTile(dense: true, title: Text(o), onTap: () => onSelected(o))],
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: TextFormField(
                        key: const Key('m-cn'),
                        controller: _cn,
                        decoration: InputDecoration(labelText: l.commandeNumerique, helperText: l.commandeNumeriqueAide),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        key: const Key('m-taux'),
                        controller: _taux,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,\s]'))],
                        decoration: InputDecoration(
                          labelText: l.tauxHoraire,
                          suffixText: 'DA/h',
                          helperText: l.tauxHoraireAide,
                          helperMaxLines: 2,
                        ),
                        validator: (v) {
                          if (v == null || v.trim().isEmpty) return null;
                          final n = double.tryParse(v.replaceAll(',', '.').replaceAll(' ', ''));
                          return (n == null || n < 0) ? l.erreurNombre : null;
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(l.ouvriersMachine, style: const TextStyle(fontWeight: FontWeight.w700)),
                const SizedBox(height: 4),
                Text(l.ouvriersMachineAide, style: const TextStyle(fontSize: 12, color: AppColors.texteSecondaire)),
                const SizedBox(height: 8),
                if (utilisateurs.isEmpty)
                  Bandeau(l.aucunUtilisateur)
                else
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final d in utilisateurs)
                        FilterChip(
                          key: Key('m-ouvrier-${d.utilisateur.id}'),
                          showCheckmark: false,
                          avatar: CircleAvatar(child: Text(initiales(d.utilisateur.nom), style: const TextStyle(fontSize: 10))),
                          label: Text(d.utilisateur.nom),
                          selected: _ouvriers.contains(d.utilisateur.id),
                          onSelected: (v) => setState(() => v ? _ouvriers.add(d.utilisateur.id) : _ouvriers.remove(d.utilisateur.id)),
                        ),
                    ],
                  ),
                if (_erreur != null) ...[const SizedBox(height: 12), Bandeau.erreur(_erreur!)],
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l.actionAnnuler)),
        FilledButton(key: const Key('m-enregistrer'), onPressed: _enCours ? null : _enregistrer, child: Text(l.actionEnregistrer)),
      ],
    );
  }
}
