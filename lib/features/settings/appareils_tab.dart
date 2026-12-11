import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:material_ui/material_ui.dart';

import '../../core/config/app_config.dart';
import '../../core/theme/app_theme.dart';
import '../../l10n/l10n.dart';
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

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final modifiable = ref.watch(peutModifierParametresProvider);
    final appareils = ref.watch(appareilsAppairesProvider).value ?? const [];
    final adresses = ref.watch(adressesLocalesProvider).value ?? const [];
    final code = ref.watch(appairageProvider).actuel;
    final port = ref.watch(configAppareilProvider).portServeur;
    final format = DateFormat.yMd(Localizations.localeOf(context).languageCode).add_Hm();

    String type(String t) => switch (t) {
          'telephone' => l.typeTelephone,
          'poste_client' => l.typePosteClient,
          'poste_admin' => l.typePosteAdmin,
          _ => l.typeServeur,
        };

    return ListView(children: [
      if (modifiable)
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Wrap(spacing: 32, runSpacing: 16, crossAxisAlignment: WrapCrossAlignment.center, children: [
              Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                Text(l.adresseCeServeur, style: const TextStyle(fontSize: 12, color: AppColors.texteSecondaire)),
                const SizedBox(height: 4),
                for (final a in adresses.isEmpty ? const ['—'] : adresses)
                  SelectableText('$a : $port',
                      textDirection: TextDirection.ltr,
                      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.bleuNuit)),
              ]),
              Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                FilledButton.icon(
                  key: const Key('generer-code'),
                  onPressed: _generer,
                  icon: const Icon(Icons.qr_code_2),
                  label: Text(l.appairerAppareil),
                ),
                if (code != null) ...[
                  const SizedBox(height: 10),
                  Text(
                    code.code,
                    key: const Key('code-appairage'),
                    textDirection: TextDirection.ltr,
                    style: const TextStyle(fontSize: 36, fontWeight: FontWeight.w700, letterSpacing: 8, color: AppColors.bleuAcier),
                  ),
                  Text(
                    l.codeAffiche(code.code, code.expire.difference(DateTime.now().toUtc()).inMinutes.clamp(1, AppConfig.validiteCodeAppairage.inMinutes)),
                    style: const TextStyle(fontSize: 12, color: AppColors.texteSecondaire),
                  ),
                ],
              ]),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 320),
                child: Text(l.codeAppairageExplication, style: const TextStyle(color: AppColors.texteSecondaire)),
              ),
            ]),
          ),
        ),
      const SizedBox(height: 14),
      Card(
        child: appareils.where((a) => a.type != 'serveur').isEmpty
            ? Padding(padding: const EdgeInsets.all(18), child: Text(l.aucunAppareil))
            : Column(children: [
                for (final a in appareils.where((a) => a.type != 'serveur')) ...[
                  ListTile(
                    leading: Icon(a.type == 'telephone' ? Icons.smartphone_outlined : Icons.desktop_windows_outlined,
                        color: a.actif ? AppColors.bleuAcier : AppColors.texteSecondaire),
                    title: Text(a.nom, style: const TextStyle(fontWeight: FontWeight.w600)),
                    subtitle: Text(
                        '${type(a.type)} · ${l.colDerniereSynchro} : ${a.derniereSynchro == null ? l.jamais : format.format(a.derniereSynchro!.toLocal())}'
                        '${a.versionApp == null ? '' : ' · v${a.versionApp}'}'),
                    trailing: !modifiable
                        ? null
                        : a.actif
                            ? TextButton(
                                style: TextButton.styleFrom(foregroundColor: AppColors.rouge),
                                onPressed: () async {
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
              ]),
      ),
    ]);
  }
}
