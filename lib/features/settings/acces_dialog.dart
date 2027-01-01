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
class AccesDialog extends StatefulWidget {
  const AccesDialog({
    super.key,
    required this.nom,
    required this.role,
    required this.acces,
    required this.enregistrer,
    this.sansPin = false,
  });
  final String nom;

  /// Enregistre (base du PC, ou demande au Serveur depuis le téléphone) ; faux : refusé.
  final Future<bool> Function(AccesPersonne a) enregistrer;

  /// Sans code PIN, rien de ce qui est ouvert ici ne sert encore sur le téléphone.
  final bool sansPin;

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
          builder: (_) => AccesDialog(
            nom: d.utilisateur.nom,
            role: role,
            acces: acces,
            sansPin: !d.aPin,
            enregistrer: (a) async {
              await ref.read(utilisateursRepoProvider).definirAcces(d.utilisateur.id, a, acteur: ref.read(acteurProvider));
              return true;
            },
          ),
        ) ??
        false;
  }

  @override
  State<AccesDialog> createState() => _AccesDialogState();
}

class _AccesDialogState extends State<AccesDialog> {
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
    final ok = await widget.enregistrer(_saisie);
    if (!mounted) return;
    if (!ok) return setState(() => _enCours = false);
    afficherMessage(context, context.l10n.accesEnregistre(widget.nom));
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
    // Téléphone : le nom au-dessus des trois choix, et toute la largeur.
    final etroit = MediaQuery.sizeOf(context).width < 600;
    final commeRole = TextButton(
      key: const Key('acces-role'),
      onPressed: _saisie.estVide
          ? null
          : () => setState(() {
              _pc.clear();
              _droits.clear();
              _tel.clear();
            }),
      child: Text(l.accesCommeRole),
    );
    return AlertDialog(
      insetPadding: etroit ? const EdgeInsets.symmetric(horizontal: 8, vertical: 16) : null,
      contentPadding: etroit ? const EdgeInsets.fromLTRB(16, 8, 16, 8) : null,
      title: Text(l.accesTitre(widget.nom)),
      content: SizedBox(
        width: 640,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l.accesAide, style: const TextStyle(color: AppColors.texteSecondaire)),
              if (etroit) Align(alignment: AlignmentDirectional.centerStart, child: commeRole),
              titre(l.accesTelephone),
              Text(l.accesTelephoneAide, style: const TextStyle(fontSize: 13, color: AppColors.texteSecondaire)),
              if (widget.sansPin) ...[const SizedBox(height: 6), Bandeau.alerte(l.telSansPin)],
              const SizedBox(height: 4),
              for (final e in EcranTelephone.values)
                if (!e.responsableSeul || admin)
                  _LigneNiveau(
                    etroit: etroit,
                    cle: 'tel-${e.name}',
                    icone: iconeEcran(e),
                    libelle: e.avecPrix ? '${nomEcran(l, e)} (${l.accesMontrePrix})' : nomEcran(l, e),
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
                    etroit: etroit,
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
        if (!etroit) commeRole,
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
    required this.etroit,
    this.icone,
  });
  final String cle, libelle;
  final IconData? icone;
  final bool etroit;
  final Niveau valeur;
  final List<Niveau> choix;
  final ValueChanged<Niveau> onChange;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final nom = Row(
      children: [
        if (icone != null) ...[Icon(icone, size: 20, color: AppColors.bleuAcier), const SizedBox(width: 8)],
        Expanded(
          child: Text(libelle, style: TextStyle(fontSize: 15, fontWeight: etroit ? FontWeight.w600 : null)),
        ),
      ],
    );
    final boutons = SegmentedButton<Niveau>(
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
    );
    return Padding(
      padding: EdgeInsets.symmetric(vertical: etroit ? 8 : 4),
      child: etroit
          ? Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [nom, const SizedBox(height: 4), boutons])
          : Row(
              children: [
                Expanded(child: nom),
                const SizedBox(width: 8),
                boutons,
              ],
            ),
    );
  }
}
