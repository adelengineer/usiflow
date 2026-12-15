import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:material_ui/material_ui.dart';

import '../../core/config/app_config.dart';
import '../../core/licence/licence.dart';
import '../../core/theme/app_theme.dart';
import '../../l10n/l10n.dart';
import '../../providers.dart';
import '../commun/widgets.dart';

final _estEditeurProvider = FutureProvider<bool>((ref) async => await ref.watch(licenceServiceProvider)?.estEditeur() ?? false);
final _codeMachineProvider = FutureProvider<String?>((ref) async => ref.watch(licenceServiceProvider)?.codeMachine());

String _date(DateTime d) => DateFormat('dd/MM/yyyy').format(d);

String messageErreurLicence(AppLocalizations l, ErreurLicence e) => switch (e) {
  ErreurLicence.format => l.licenceErreurFormat,
  ErreurLicence.signature => l.licenceErreurSignature,
  ErreurLicence.autreMachine => l.licenceErreurMachine,
};

/// Paramètres → Licence : état, code machine, installation de la clé,
/// et (sur le PC de l'éditeur seulement) génération des clés.
class LicenceTab extends ConsumerWidget {
  const LicenceTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final etat = ref.watch(etatLicenceProvider).value;
    final serveur = ref.watch(licenceServiceProvider) != null;
    final editeur = ref.watch(_estEditeurProvider).value ?? false;
    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        if (etat != null) CarteEtatLicence(etat: etat),
        const SizedBox(height: 12),
        if (!serveur)
          Bandeau(l.licencePosteClient)
        else ...[
          if (etat?.transfertJours != null) ...[const _CarteTransfert(), const SizedBox(height: 12)],
          const _CarteCodeMachine(),
          const SizedBox(height: 12),
          const _CarteInstaller(),
          if (editeur) ...[const SizedBox(height: 12), const _CarteEditeur()],
        ],
      ],
    );
  }
}

(Color, Color, IconData) _couleurs(StatutLicence s) => switch (s) {
  StatutLicence.active => (AppColors.vert, AppColors.succesFond, Icons.verified_outlined),
  StatutLicence.essai => (AppColors.bleuAcier, AppColors.infoFond, Icons.hourglass_top),
  StatutLicence.alerte => (AppColors.orange, AppColors.alerteFond, Icons.schedule),
  StatutLicence.grace => (AppColors.rouge, AppColors.alerteFond, Icons.warning_amber_rounded),
  StatutLicence.expiree => (AppColors.rouge, AppColors.erreurFond, Icons.lock_outline),
};

class CarteEtatLicence extends StatelessWidget {
  const CarteEtatLicence({super.key, required this.etat});
  final EtatLicence etat;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final (couleur, fond, icone) = _couleurs(etat.statut);
    final titre = switch (etat.statut) {
      StatutLicence.essai => l.licenceStatutEssai,
      StatutLicence.active => l.licenceStatutActive,
      StatutLicence.alerte => l.licenceStatutAlerte,
      StatutLicence.grace => l.licenceStatutGrace,
      StatutLicence.expiree => l.licenceStatutExpiree,
    };
    final lic = etat.licence;
    return Card(
      key: const Key('carte-licence'),
      color: fond,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icone, color: couleur, size: 34),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    titre,
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16, color: couleur),
                  ),
                  const SizedBox(height: 4),
                  if (etat.statut == StatutLicence.grace)
                    Text(l.licenceGraceRestante(ReglesLicence.joursGrace + etat.joursRestants + 1))
                  else if (etat.statut != StatutLicence.expiree)
                    Text(l.licenceJoursRestants(lic == null ? etat.joursRestants : etat.joursRestants + 1)),
                  if (lic != null) ...[
                    if (lic.societe.isNotEmpty) Text(l.licenceSociete(lic.societe)),
                    Text(l.licenceFinLe(_date(lic.fin))),
                  ],
                  if (etat.statut == StatutLicence.expiree) ...[
                    const SizedBox(height: 6),
                    Text(l.licenceLectureSeuleAide, style: const TextStyle(fontSize: 12, color: AppColors.texteSecondaire)),
                  ],
                  if (etat.transfertJours != null) ...[
                    const SizedBox(height: 6),
                    Text(
                      l.licenceTransfertAlerte(etat.transfertJours!),
                      key: const Key('licence-transfert'),
                      style: const TextStyle(fontSize: 12, color: AppColors.rouge, fontWeight: FontWeight.w600),
                    ),
                  ],
                  if (etat.horlogeReculee) ...[
                    const SizedBox(height: 6),
                    Text(l.licenceHorlogeReculee, style: const TextStyle(fontSize: 12, color: AppColors.rouge)),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// X1 — base venue d'un autre PC : texte de demande de transfert à envoyer à l'éditeur.
class _CarteTransfert extends ConsumerWidget {
  const _CarteTransfert();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    return Card(
      color: AppColors.alerteFond,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l.licenceTransfertTitre,
              style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.rouge),
            ),
            const SizedBox(height: 6),
            Text(l.licenceTransfertAide, style: const TextStyle(fontSize: 12)),
            const SizedBox(height: 10),
            FilledButton.tonalIcon(
              key: const Key('copier-demande-transfert'),
              onPressed: () async {
                final t = await ref.read(licenceServiceProvider)?.demandeTransfert();
                if (t == null) return;
                await Clipboard.setData(ClipboardData(text: t));
                if (context.mounted) afficherMessage(context, l.licenceCopie);
              },
              icon: const Icon(Icons.copy, size: 18),
              label: Text(l.licenceCopierDemandeTransfert),
            ),
          ],
        ),
      ),
    );
  }
}

class _CarteCodeMachine extends ConsumerWidget {
  const _CarteCodeMachine();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final code = ref.watch(_codeMachineProvider).value;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l.licenceCodeMachine,
              style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.bleuNuit),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                SelectableText(
                  code ?? '…',
                  key: const Key('licence-code-machine'),
                  style: const TextStyle(fontFamily: 'monospace', fontSize: 22, fontWeight: FontWeight.w700, letterSpacing: 1.5),
                ),
                const SizedBox(width: 12),
                OutlinedButton.icon(
                  onPressed: code == null
                      ? null
                      : () async {
                          await Clipboard.setData(ClipboardData(text: code));
                          if (context.mounted) afficherMessage(context, l.licenceCopie);
                        },
                  icon: const Icon(Icons.copy, size: 18),
                  label: Text(l.licenceCopier),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(l.licenceCodeMachineAide, style: const TextStyle(fontSize: 12, color: AppColors.texteSecondaire)),
            Text(l.licencePrix(AppConfig.prixLicenceAnnuelle), style: const TextStyle(fontSize: 12, color: AppColors.texteSecondaire)),
          ],
        ),
      ),
    );
  }
}

class _CarteInstaller extends ConsumerStatefulWidget {
  const _CarteInstaller();
  @override
  ConsumerState<_CarteInstaller> createState() => _CarteInstallerState();
}

class _CarteInstallerState extends ConsumerState<_CarteInstaller> {
  final _cle = TextEditingController();

  @override
  void dispose() {
    _cle.dispose();
    super.dispose();
  }

  Future<void> _installer() async {
    final l = context.l10n;
    final service = ref.read(licenceServiceProvider);
    if (service == null || _cle.text.trim().isEmpty) return;
    try {
      final lic = await service.installer(_cle.text);
      ref.invalidate(etatLicenceProvider);
      _cle.clear();
      if (mounted) afficherMessage(context, l.licenceInstallee(_date(lic.fin)));
    } on LicenceException catch (e) {
      if (mounted) afficherMessage(context, messageErreurLicence(l, e.erreur), erreur: true);
    }
  }

  Future<void> _fichier() async {
    final f = await FilePicker.pickFile(
      dialogTitle: context.l10n.licenceFichier,
      type: FileType.custom,
      allowedExtensions: const ['lic', 'txt'],
    );
    if (f == null) return;
    final texte = String.fromCharCodes(await f.xFile.readAsBytes());
    setState(() => _cle.text = texte.trim());
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l.licenceImporter,
              style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.bleuNuit),
            ),
            const SizedBox(height: 10),
            TextField(
              key: const Key('licence-cle'),
              controller: _cle,
              minLines: 2,
              maxLines: 4,
              style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
              decoration: InputDecoration(labelText: l.licenceCleChamp),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 10,
              runSpacing: 8,
              children: [
                FilledButton.icon(
                  key: const Key('licence-installer'),
                  onPressed: _installer,
                  icon: const Icon(Icons.key),
                  label: Text(l.licenceImporter),
                ),
                OutlinedButton.icon(onPressed: _fichier, icon: const Icon(Icons.file_open_outlined), label: Text(l.licenceFichier)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Génération des clés : seulement sur le PC qui a le fichier privé de l'éditeur.
class _CarteEditeur extends ConsumerStatefulWidget {
  const _CarteEditeur();
  @override
  ConsumerState<_CarteEditeur> createState() => _CarteEditeurState();
}

class _CarteEditeurState extends ConsumerState<_CarteEditeur> {
  final _code = TextEditingController();
  final _societe = TextEditingController();
  late DateTime _fin = () {
    final n = DateTime.now();
    return DateTime(n.year + 1, n.month, n.day);
  }();
  String? _resultat;

  @override
  void dispose() {
    _code.dispose();
    _societe.dispose();
    super.dispose();
  }

  Future<void> _generer() async {
    final l = context.l10n;
    final service = ref.read(licenceServiceProvider);
    if (service == null || CodecLicence.normaliserCode(_code.text).length != 16) {
      afficherMessage(context, l.licenceErreurFormat, erreur: true);
      return;
    }
    final cle = await service.generer(codeMachine: _code.text, societe: _societe.text, fin: _fin);
    final dossier = Directory('${service.dossierDonnees.path}${Platform.pathSeparator}Licences');
    await dossier.create(recursive: true);
    final nom = (_societe.text.trim().isEmpty ? CodecLicence.normaliserCode(_code.text) : _societe.text.trim()).replaceAll(
      RegExp(r'[\\/:*?"<>|]'),
      '_',
    );
    final f = File('${dossier.path}${Platform.pathSeparator}$nom-${DateFormat('yyyy-MM-dd').format(_fin)}.lic');
    await f.writeAsString(cle, flush: true);
    setState(() => _resultat = cle);
    if (mounted) afficherMessage(context, l.licenceEditeurEnregistre(f.path));
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Card(
      key: const Key('carte-editeur'),
      color: AppColors.alerteFond,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l.licenceEditeurTitre,
              style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.bleuNuit),
            ),
            Text(l.licenceEditeurAide, style: const TextStyle(fontSize: 12, color: AppColors.rouge)),
            const SizedBox(height: 10),
            Wrap(
              spacing: 12,
              runSpacing: 10,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                SizedBox(
                  width: 240,
                  child: TextField(
                    controller: _code,
                    decoration: InputDecoration(labelText: l.licenceEditeurCodeClient),
                  ),
                ),
                SizedBox(
                  width: 260,
                  child: TextField(
                    controller: _societe,
                    decoration: InputDecoration(labelText: l.licenceEditeurSociete),
                  ),
                ),
                OutlinedButton.icon(
                  onPressed: () async {
                    final d = await showDatePicker(
                      context: context,
                      helpText: l.licenceEditeurFin,
                      initialDate: _fin,
                      firstDate: DateTime(2020),
                      lastDate: DateTime(2100),
                    );
                    if (d != null) setState(() => _fin = d);
                  },
                  icon: const Icon(Icons.event),
                  label: Text('${l.licenceEditeurFin} : ${_date(_fin)}'),
                ),
                FilledButton.icon(onPressed: _generer, icon: const Icon(Icons.vpn_key_outlined), label: Text(l.licenceEditeurGenerer)),
              ],
            ),
            if (_resultat != null) ...[
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: SelectableText(_resultat!, style: const TextStyle(fontFamily: 'monospace', fontSize: 11)),
                  ),
                  IconButton(
                    tooltip: l.licenceCopier,
                    onPressed: () => Clipboard.setData(ClipboardData(text: _resultat!)),
                    icon: const Icon(Icons.copy),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Bandeau dans la barre du haut (essai, bientôt fini, grâce, expirée).
class BandeauLicence extends ConsumerWidget {
  const BandeauLicence({super.key, this.onOuvrir});

  /// Ouvre Paramètres → Licence (null si l'utilisateur n'a pas accès aux Paramètres).
  final VoidCallback? onOuvrir;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final etat = ref.watch(etatLicenceProvider).value;
    if (etat == null || (etat.statut == StatutLicence.active && etat.transfertJours == null)) return const SizedBox.shrink();
    final (couleur, fond, icone) = etat.transfertJours != null ? _couleurs(StatutLicence.grace) : _couleurs(etat.statut);
    final texte = etat.transfertJours != null
        ? l.licenceBandeauTransfert(etat.transfertJours!)
        : switch (etat.statut) {
            StatutLicence.essai => l.licenceBandeauEssai(etat.joursRestants),
            StatutLicence.alerte => l.licenceBandeauAlerte(etat.joursRestants + 1),
            StatutLicence.grace => l.licenceBandeauGrace(ReglesLicence.joursGrace + etat.joursRestants + 1),
            _ => l.licenceBandeauExpiree,
          };
    return Padding(
      padding: const EdgeInsetsDirectional.only(end: 10),
      child: Tooltip(
        message: l.licenceRenouveler,
        child: ActionChip(
          key: const Key('bandeau-licence'),
          backgroundColor: fond,
          side: BorderSide(color: couleur.withValues(alpha: 0.5)),
          avatar: Icon(icone, color: couleur, size: 18),
          label: Text(
            texte,
            style: TextStyle(color: couleur, fontWeight: FontWeight.w600),
          ),
          onPressed: onOuvrir,
        ),
      ),
    );
  }
}
