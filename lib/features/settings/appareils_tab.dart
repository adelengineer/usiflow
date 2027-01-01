import 'dart:async';
import 'dart:io';

import 'package:barcode_widget/barcode_widget.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:material_ui/material_ui.dart';

import '../../core/config/app_config.dart';
import '../../core/theme/app_theme.dart';
import '../../data/db/database.dart' show Appareil;
import '../../l10n/l10n.dart';
import '../../network/appairage.dart';
import '../../network/decouverte.dart';
import '../../network/serveur_local.dart';
import '../../providers.dart';
import '../commun/widgets.dart';

/// Paramètres → Appareils : adresse du Serveur, code d'appairage, liste des appareils.
class AppareilsTab extends ConsumerStatefulWidget {
  const AppareilsTab({super.key});

  @override
  ConsumerState<AppareilsTab> createState() => _AppareilsTabState();
}

class _AppareilsTabState extends ConsumerState<AppareilsTab> {
  Timer? _minuterie;

  @override
  void dispose() {
    _minuterie?.cancel();
    super.dispose();
  }

  void _generer() {
    ref.read(appairageProvider).generer();
    _minuterie?.cancel();
    _minuterie = Timer.periodic(const Duration(seconds: 15), (_) => mounted ? setState(() {}) : null);
    setState(() {});
  }

  /// J1 — heures sans synchro d'un appareil actif (null = rien à signaler).
  int? _muet(Appareil a) {
    if (!a.actif || a.derniereSynchro == null) return null;
    final d = ref.read(horlogeProvider).maintenant().difference(a.derniereSynchro!);
    return d >= AppConfig.alerteAppareilMuet ? d.inHours : null;
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final modifiable = ref.watch(peutModifierParametresProvider);
    final appareils = ref.watch(appareilsAppairesProvider).value ?? const [];
    final adresses = ref.watch(adressesLocalesProvider).value ?? const [];
    final distantes = adresses.where(ServeurLocal.estAdresseDistante).toList();
    final locales = adresses.where((a) => !ServeurLocal.estAdresseDistante(a)).toList();
    final code = ref.watch(appairageProvider).actuel;
    final port = ref.watch(configAppareilProvider).portServeur;
    final format = DateFormat.yMd(Localizations.localeOf(context).languageCode).add_Hm();

    String type(String t) => switch (t) {
      'telephone' => l.typeTelephone,
      'poste_client' => l.typePosteClient,
      'poste_admin' => l.typePosteAdmin,
      _ => l.typeServeur,
    };

    return ListView(
      children: [
        if (modifiable)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Wrap(
                spacing: 32,
                runSpacing: 16,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(l.adresseCeServeur, style: const TextStyle(fontSize: 12, color: AppColors.texteSecondaire)),
                      const SizedBox(height: 4),
                      for (final a in locales.isEmpty ? const ['—'] : locales)
                        SelectableText(
                          '$a : $port',
                          textDirection: TextDirection.ltr,
                          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.bleuNuit),
                        ),
                      if (distantes.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Text(
                          l.adresseADistance,
                          style: const TextStyle(fontSize: 12, color: AppColors.vert, fontWeight: FontWeight.w600),
                        ),
                        for (final a in distantes)
                          SelectableText(
                            '$a : $port',
                            key: const Key('adresse-distante'),
                            textDirection: TextDirection.ltr,
                            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.vert),
                          ),
                      ],
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      FilledButton.icon(
                        key: const Key('generer-code'),
                        onPressed: _generer,
                        icon: const Icon(Icons.qr_code_2),
                        label: Text(l.appairerAppareil),
                      ),
                      if (code == null && ref.read(appairageProvider).echecs >= GestionAppairage.essaisMax) ...[
                        const SizedBox(height: 10),
                        SizedBox(
                          width: 320,
                          child: Text(
                            l.codeAnnuleEssais,
                            key: const Key('code-annule-essais'),
                            style: const TextStyle(color: AppColors.rouge, fontWeight: FontWeight.w600),
                          ),
                        ),
                      ],
                      if (code != null) ...[
                        const SizedBox(height: 10),
                        Text(
                          code.code,
                          key: const Key('code-appairage'),
                          textDirection: TextDirection.ltr,
                          style: const TextStyle(fontSize: 36, fontWeight: FontWeight.w700, letterSpacing: 8, color: AppColors.bleuAcier),
                        ),
                        Text(
                          l.codeAffiche(
                            code.code,
                            code.expire.difference(DateTime.now().toUtc()).inMinutes.clamp(1, AppConfig.validiteCodeAppairage.inMinutes),
                          ),
                          style: const TextStyle(fontSize: 12, color: AppColors.texteSecondaire),
                        ),
                        const SizedBox(height: 10),
                        // Le téléphone scanne ce QR : adresse(s) + port + code, rien à taper.
                        Container(
                          color: Colors.white,
                          padding: const EdgeInsets.all(8),
                          child: BarcodeWidget(
                            key: const Key('qr-appairage'),
                            barcode: Barcode.qrCode(),
                            data: LienAppairage(hotes: [...locales, ...distantes], port: port, code: code.code).encoder(),
                            width: 170,
                            height: 170,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(l.scannerQrAide, style: const TextStyle(fontSize: 12, color: AppColors.texteSecondaire)),
                      ],
                    ],
                  ),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 320),
                    child: Text(l.codeAppairageExplication, style: const TextStyle(color: AppColors.texteSecondaire)),
                  ),
                ],
              ),
            ),
          ),
        if (modifiable) ...[
          const SizedBox(height: 14),
          Card(
            child: ListTile(
              key: const Key('acces-distance'),
              leading: Icon(Icons.public, color: distantes.isEmpty ? AppColors.bleuAcier : AppColors.vert),
              title: Text(l.accesDistance, style: const TextStyle(fontWeight: FontWeight.w700)),
              subtitle: Text(distantes.isEmpty ? l.accesDistanceInactif : l.accesDistanceActif(distantes.first)),
              trailing: OutlinedButton(
                onPressed: () => showDialog<void>(context: context, builder: (_) => const _GuideAccesDistance()),
                child: Text(l.commentFaire),
              ),
            ),
          ),
        ],
        if (modifiable) ...[
          const SizedBox(height: 8),
          Card(
            child: ListTile(
              key: const Key('point-acces'),
              leading: Icon(Icons.wifi_tethering, color: locales.any(estPointAccesPc) ? AppColors.vert : AppColors.bleuAcier),
              title: Text(l.pointAccesPc, style: const TextStyle(fontWeight: FontWeight.w700)),
              subtitle: Text(locales.any(estPointAccesPc) ? l.pointAccesActif(locales.firstWhere(estPointAccesPc)) : l.pointAccesInactif),
              trailing: Wrap(
                spacing: 8,
                children: [
                  if (Platform.isWindows)
                    OutlinedButton(
                      onPressed: () => Process.run('explorer.exe', ['ms-settings:network-mobilehotspot']),
                      child: Text(l.ouvrirReglagesWindows),
                    ),
                  OutlinedButton(
                    onPressed: () => showDialog<void>(context: context, builder: (_) => const _GuidePointAcces()),
                    child: Text(l.commentFaire),
                  ),
                ],
              ),
            ),
          ),
        ],
        const SizedBox(height: 14),
        Card(
          child: appareils.where((a) => a.type != 'serveur').isEmpty
              ? Padding(padding: const EdgeInsets.all(18), child: Text(l.aucunAppareil))
              : Column(
                  children: [
                    for (final a in appareils.where((a) => a.type != 'serveur')) ...[
                      ListTile(
                        leading: Icon(
                          a.type == 'telephone' ? Icons.smartphone_outlined : Icons.desktop_windows_outlined,
                          color: a.actif ? AppColors.bleuAcier : AppColors.texteSecondaire,
                        ),
                        title: Text(a.nom, style: const TextStyle(fontWeight: FontWeight.w600)),
                        subtitle: Text(
                          '${type(a.type)} · ${l.colDerniereSynchro} : ${a.derniereSynchro == null ? l.jamais : format.format(a.derniereSynchro!.toLocal())}'
                          '${a.versionApp == null ? '' : ' · v${a.versionApp}'}'
                          '${_muet(a) == null ? '' : '\n⚠ ${l.appareilPasSynchro(_muet(a)!)}'}',
                          style: _muet(a) == null ? null : const TextStyle(color: AppColors.rouge),
                        ),
                        trailing: !modifiable
                            ? null
                            : a.actif
                            ? TextButton(
                                style: TextButton.styleFrom(foregroundColor: AppColors.rouge),
                                onPressed: () async {
                                  final oui = await confirmerDanger(
                                    context,
                                    titre: l.desactiverAppareilTitre(a.nom),
                                    texte: l.desactiverAppareilTexte,
                                    bouton: l.desactiverAppareil,
                                  );
                                  if (!oui) return;
                                  await ref.read(appareilsRepoProvider).definirActif(a.id, false, acteur: ref.read(acteurProvider));
                                  if (context.mounted) afficherMessage(context, l.appareilDesactiveOk);
                                },
                                child: Text(l.desactiverAppareil),
                              )
                            : TextButton(
                                onPressed: () => ref.read(appareilsRepoProvider).definirActif(a.id, true, acteur: ref.read(acteurProvider)),
                                child: Text(l.activerAppareil),
                              ),
                      ),
                      const Divider(),
                    ],
                  ],
                ),
        ),
      ],
    );
  }
}

/// Guide NetBird (gratuit : 5 utilisateurs, 100 appareils — tarifs NetBird, déc. 2026).
class _GuideAccesDistance extends StatelessWidget {
  const _GuideAccesDistance();

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final etapes = [l.guideNetbird1, l.guideNetbird2, l.guideNetbird3, l.guideNetbird4, l.guideNetbird5];
    return AlertDialog(
      title: Text(l.accesDistance),
      content: SizedBox(
        width: 560,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l.guideNetbirdIntro),
              const SizedBox(height: 12),
              for (var i = 0; i < etapes.length; i++)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CircleAvatar(
                        radius: 12,
                        backgroundColor: AppColors.bleuAcier,
                        child: Text(
                          '${i + 1}',
                          style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(child: SelectableText(etapes[i])),
                    ],
                  ),
                ),
              const SizedBox(height: 6),
              Bandeau(l.guideNetbirdNote),
            ],
          ),
        ),
      ),
      actions: [TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l.actionFermer))],
    );
  }
}

/// Point d'accès mobile de Windows : le PC crée lui-même le Wi-Fi (adresse habituelle 192.168.137.1).
bool estPointAccesPc(String ip) => ip.startsWith('192.168.137.');

class _GuidePointAcces extends StatelessWidget {
  const _GuidePointAcces();

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final etapes = [l.guidePointAcces1, l.guidePointAcces2, l.guidePointAcces3, l.guidePointAcces4];
    return AlertDialog(
      title: Text(l.pointAccesPc),
      content: SizedBox(
        width: 560,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l.guidePointAccesIntro),
              const SizedBox(height: 12),
              for (var i = 0; i < etapes.length; i++)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CircleAvatar(
                        radius: 12,
                        backgroundColor: AppColors.bleuAcier,
                        child: Text(
                          '${i + 1}',
                          style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(child: SelectableText(etapes[i])),
                    ],
                  ),
                ),
              const SizedBox(height: 6),
              Bandeau(l.guidePointAccesNote),
            ],
          ),
        ),
      ),
      actions: [TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l.actionFermer))],
    );
  }
}
