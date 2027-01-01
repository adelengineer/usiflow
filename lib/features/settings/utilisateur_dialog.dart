import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/config/app_config.dart';
import '../../core/security/hachage.dart';
import '../../core/theme/app_theme.dart';
import '../../data/db/database.dart';
import '../../data/repositories/utilisateurs_repository.dart';
import '../../l10n/l10n.dart';
import '../../providers.dart';
import '../commun/erreurs.dart';
import '../commun/widgets.dart';
import 'machines_tab.dart';
import '../commun/saisie_nombres.dart';

final rolesActifsProvider = FutureProvider<List<Role>>((ref) => ref.watch(rolesRepoProvider).rolesActifs());

/// Création / modification d'un utilisateur. Renvoie le nom enregistré.
class UtilisateurDialog extends ConsumerStatefulWidget {
  const UtilisateurDialog({super.key, this.existant});
  final UtilisateurDetail? existant;

  @override
  ConsumerState<UtilisateurDialog> createState() => _UtilisateurDialogState();
}

class _UtilisateurDialogState extends ConsumerState<UtilisateurDialog> {
  final _form = GlobalKey<FormState>();
  late final _nom = TextEditingController(text: widget.existant?.utilisateur.nom);
  late final _fonction = TextEditingController(text: widget.existant?.utilisateur.fonction);
  late final _identifiant = TextEditingController(text: widget.existant?.utilisateur.identifiant);
  final _mdp = TextEditingController();
  final _pin = TextEditingController();
  late String _langue = widget.existant?.utilisateur.langue ?? 'fr';
  late bool _fiche = widget.existant?.utilisateur.fichePapierDefaut ?? false;
  late final Set<String> _roles = {...?widget.existant?.roles.map((r) => r.id)};
  final Set<String> _machines = {};
  bool _enCours = false;
  String? _erreur;

  @override
  void initState() {
    super.initState();
    final id = widget.existant?.utilisateur.id;
    if (id != null) {
      ref.read(machinesRepoProvider).machinesDe(id).then((m) {
        if (mounted) setState(() => _machines.addAll(m));
      });
    }
  }

  bool get _edition => widget.existant != null;

  @override
  void dispose() {
    for (final c in [_nom, _fonction, _identifiant, _mdp, _pin]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _enregistrer() async {
    if (!_form.currentState!.validate()) return;
    setState(() {
      _enCours = true;
      _erreur = null;
    });
    final l = context.l10n;
    final saisie = SaisieUtilisateur(
      nom: _nom.text,
      fonction: _fonction.text,
      identifiant: _identifiant.text,
      motDePasse: _mdp.text.isEmpty ? null : _mdp.text,
      pin: _pin.text.isEmpty ? null : _pin.text,
      langue: _langue,
      fichePapierDefaut: _fiche,
      roleIds: _roles,
    );
    final repo = ref.read(utilisateursRepoProvider);
    final acteur = ref.read(acteurProvider);
    try {
      final id = _edition ? widget.existant!.utilisateur.id : null;
      if (id != null) {
        await repo.modifier(id, saisie, acteur: acteur);
      }
      final uid = id ?? await repo.creer(saisie, acteur: acteur);
      await ref.read(machinesRepoProvider).definirMachinesDe(uid, _machines, acteur: acteur);
      if (mounted) Navigator.of(context).pop(_nom.text.trim());
    } on UtilisateurException catch (e) {
      setState(() => _erreur = messageErreurUtilisateur(l, e.erreur));
    } finally {
      if (mounted) setState(() => _enCours = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final roles = ref.watch(rolesActifsProvider).value ?? const [];
    final machines = ref.watch(machinesActivesProvider).value ?? const [];
    final ouvrier = _roles.isNotEmpty && roles.where((r) => _roles.contains(r.id)).every((r) => r.modele == 'ouvrier');
    final conserver = _edition ? l.motDePasseConserver : null;
    return AlertDialog(
      title: Text(_edition ? l.modifierUtilisateur : l.nouvelUtilisateur),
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
                  key: const Key('u-nom'),
                  controller: _nom,
                  autofocus: true,
                  decoration: InputDecoration(labelText: '${l.nomComplet} *'),
                  validator: (v) => (v == null || v.trim().isEmpty) ? l.champObligatoire : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _fonction,
                  decoration: InputDecoration(labelText: l.fonction),
                ),
                const SizedBox(height: 16),
                Text(l.roles, style: const TextStyle(fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final r in roles)
                      FilterChip(
                        key: Key('u-role-${r.modele ?? r.id}'),
                        label: Text(l.libelleRole(nom: r.nom, modele: r.modele)),
                        selected: _roles.contains(r.id),
                        onSelected: (v) => setState(() => v ? _roles.add(r.id) : _roles.remove(r.id)),
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(l.machinesOuvrier, style: const TextStyle(fontWeight: FontWeight.w700)),
                const SizedBox(height: 4),
                Text(
                  machines.isEmpty ? l.machinesOuvrierAucune : l.machinesOuvrierAide,
                  style: const TextStyle(fontSize: 12, color: AppColors.texteSecondaire),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final d in machines)
                      FilterChip(
                        key: Key('u-machine-${d.machine.id}'),
                        showCheckmark: false,
                        avatar: const Icon(Icons.precision_manufacturing_outlined, size: 16),
                        label: Text(d.machine.nom),
                        selected: _machines.contains(d.machine.id),
                        onSelected: (v) => setState(() => v ? _machines.add(d.machine.id) : _machines.remove(d.machine.id)),
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: TextFormField(
                        key: const Key('u-identifiant'),
                        controller: _identifiant,
                        decoration: InputDecoration(labelText: l.identifiant),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        key: const Key('u-mdp'),
                        controller: _mdp,
                        obscureText: true,
                        decoration: InputDecoration(labelText: l.motDePasse, helperText: conserver),
                        validator: (v) => (v == null || v.isEmpty || ReglesSecrets.motDePasseValide(v))
                            ? null
                            : l.erreurMotDePasseCourt(AppConfig.longueurMinMotDePasse),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: TextFormField(
                        key: const Key('u-pin'),
                        controller: _pin,
                        obscureText: true,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          const ChiffresLatins(),
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(AppConfig.longueurPin),
                        ],
                        decoration: InputDecoration(
                          labelText: l.pin(AppConfig.longueurPin),
                          helperText: conserver ?? (ouvrier ? l.pinSansTelephone : null),
                        ),
                        validator: (v) =>
                            (v == null || v.isEmpty || ReglesSecrets.pinValide(v)) ? null : l.erreurPin(AppConfig.longueurPin),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        initialValue: _langue,
                        decoration: InputDecoration(labelText: l.langue),
                        items: [
                          for (final c in const ['fr', 'ar', 'en']) DropdownMenuItem(value: c, child: Text(l.nomLangue(c))),
                        ],
                        onChanged: (v) => setState(() => _langue = v ?? 'fr'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  value: _fiche,
                  onChanged: (v) => setState(() => _fiche = v),
                  title: Text(l.fichePapierDefaut),
                  subtitle: Text(l.fichePapierDefautAide, style: const TextStyle(fontSize: 12)),
                ),
                if (_erreur != null) ...[const SizedBox(height: 8), Bandeau.erreur(_erreur!)],
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l.actionAnnuler)),
        FilledButton(key: const Key('u-enregistrer'), onPressed: _enCours ? null : _enregistrer, child: Text(l.actionEnregistrer)),
      ],
    );
  }
}
