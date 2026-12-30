import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../data/repositories/utilisateurs_repository.dart';
import '../../domain/acces.dart';
import '../../domain/etapes.dart';
import '../../domain/permissions.dart';
import '../../l10n/l10n.dart';
import '../../providers.dart';
import '../commun/widgets.dart';
import '../phone/ecrans_bureau.dart' show iconeEcran, nomEcran;

/// Accès d'UNE personne : chaque étape du PC et chaque écran du téléphone, Caché / Voir /
/// Modifier, et les droits particuliers. Départ : ce que donne son rôle ; seul ce qui diffère
/// du rôle est enregistré, le reste continue de suivre le rôle.
class AccesDialog extends ConsumerStatefulWidget {
  const AccesDialog({super.key, required this.utilisateur, required this.role, required this.acces});
  final UtilisateurDetail utilisateur;

  /// Permissions données par les rôles, sans les réglages de la personne.
  final Permissions role;
  final AccesPersonne acces;

  /// Ouvre la fenêtre ; vrai si enregistré.
  static Future<bool> ouvrir(BuildContext context, WidgetRef ref, UtilisateurDetail d) async {
    final roles = ref.read(rolesRepoProvider);
    final role = await roles.permissionsDesRoles(d.utilisateur.id);
    final acces = await roles.accesDe(d.utilisateur.id);
    if (!context.mounted) return false;
    return await showDialog<bool>(
          context: context,
          builder: (_) => AccesDialog(utilisateur: d, role: role, acces: acces),
        ) ??
        false;
  }

  @override
  ConsumerState<AccesDialog> createState() => _AccesDialogState();
}

class _AccesDialogState extends ConsumerState<AccesDialog> {
  late final _pc = {...widget.acces.pc};
  late final _droits = {...widget.acces.droits};
  late final _tel = {...widget.acces.telephone};
  bool _enCours = false;

  Niveau _roleSurPc(EtapeCode e) => widget.role.confirme(e)
      ? Niveau.modifier
      : widget.role.voit(e)
      ? Niveau.voir
      : Niveau.cache;

  AccesPersonne get _saisie => AccesPersonne(
    pc: {
      for (final e in _pc.entries)
        if (e.value != _roleSurPc(e.key)) e.key: e.value,
    },
    droits: {
      for (final e in _droits.entries)
        if (e.value != widget.role.a(e.key)) e.key: e.value,
    },
    telephone: {
      for (final e in _tel.entries)
        if (e.value != AccesPersonne.parDefaut(e.key, widget.role)) e.key: e.value,
    },
  );

  Future<void> _enregistrer() async {
    setState(() => _enCours = true);
    final u = widget.utilisateur.utilisateur;
    await ref.read(utilisateursRepoProvider).definirAcces(u.id, _saisie, acteur: ref.read(acteurProvider));
    if (!mounted) return;
    afficherMessage(context, context.l10n.accesEnregistre(u.nom));
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final admin = widget.role.estAdmin;
    Widget titre(String t) => Padding(
      padding: const EdgeInsets.only(top: 18, bottom: 6),
      child: Text(
        t,
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.bleuNuit),
      ),
    );
    return AlertDialog(
      title: Text(l.accesTitre(widget.utilisateur.utilisateur.nom)),
      content: SizedBox(
        width: 640,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l.accesAide, style: const TextStyle(color: AppColors.texteSecondaire)),
              titre(l.accesTelephone),
              Text(l.accesTelephoneAide, style: const TextStyle(fontSize: 13, color: AppColors.texteSecondaire)),
              const SizedBox(height: 4),
              for (final e in EcranTelephone.values)
                _LigneNiveau(
                  cle: 'tel-${e.name}',
                  icone: iconeEcran(e),
                  libelle: nomEcran(l, e),
                  valeur: _tel[e] ?? AccesPersonne.parDefaut(e, widget.role),
                  choix: [Niveau.cache, Niveau.voir, if (!e.lectureSeule) Niveau.modifier],
                  onChange: (n) => setState(() => _tel[e] = n),
                ),
              titre(l.accesPc),
              if (admin)
                Bandeau(l.accesResponsable)
              else ...[
                for (final e in EtapeCode.values)
                  _LigneNiveau(
                    cle: 'pc-${e.name}',
                    libelle: l.etape(e),
                    valeur: _pc[e] ?? _roleSurPc(e),
                    choix: Niveau.values,
                    onChange: (n) => setState(() => _pc[e] = n),
                  ),
                titre(l.accesDroits),
                for (final d in Droit.values)
                  if (d != Droit.admin)
                    SwitchListTile(
                      key: Key('acces-droit-${d.name}'),
                      contentPadding: EdgeInsets.zero,
                      dense: true,
                      title: Text(l.droit(d), style: const TextStyle(fontSize: 15)),
                      value: _droits[d] ?? widget.role.a(d),
                      onChanged: (v) => setState(() => _droits[d] = v),
                    ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          key: const Key('acces-role'),
          onPressed: _saisie.estVide
              ? null
              : () => setState(() {
                  _pc.clear();
                  _droits.clear();
                  _tel.clear();
                }),
          child: Text(l.accesCommeRole),
        ),
        TextButton(onPressed: () => Navigator.of(context).pop(false), child: Text(l.actionAnnuler)),
        FilledButton(key: const Key('acces-enregistrer'), onPressed: _enCours ? null : _enregistrer, child: Text(l.actionEnregistrer)),
      ],
    );
  }
}

class _LigneNiveau extends StatelessWidget {
  const _LigneNiveau({
    required this.cle,
    required this.libelle,
    required this.valeur,
    required this.choix,
    required this.onChange,
    this.icone,
  });
  final String cle, libelle;
  final IconData? icone;
  final Niveau valeur;
  final List<Niveau> choix;
  final ValueChanged<Niveau> onChange;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          if (icone != null) ...[Icon(icone, size: 20, color: AppColors.bleuAcier), const SizedBox(width: 8)],
          Expanded(child: Text(libelle, style: const TextStyle(fontSize: 15))),
          const SizedBox(width: 8),
          SegmentedButton<Niveau>(
            key: Key('acces-$cle'),
            showSelectedIcon: false,
            segments: [
              for (final n in choix)
                ButtonSegment(
                  value: n,
                  label: Text(switch (n) {
                    Niveau.cache => l.niveauCache,
                    Niveau.voir => l.niveauVoir,
                    Niveau.modifier => l.niveauModifier,
                  }),
                ),
            ],
            selected: {valeur},
            onSelectionChanged: (s) => onChange(s.first),
          ),
        ],
      ),
    );
  }
}
