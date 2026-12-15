import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../device/config_appareil.dart';
import '../../l10n/l10n.dart';
import '../../providers.dart';
import '../commun/widgets.dart';

/// Premier écran : rôle de cet appareil (Serveur, Poste client, Téléphone).
class ModePage extends ConsumerStatefulWidget {
  const ModePage({super.key});

  @override
  ConsumerState<ModePage> createState() => _ModePageState();
}

class _ModePageState extends ConsumerState<ModePage> {
  ModeAppareil? _choix;
  bool _enCours = false;

  /// Sur Windows : Serveur ou Poste client. Sur Android : téléphone (fixé au démarrage).
  List<ModeAppareil> get _modes =>
      Platform.isAndroid || Platform.isIOS ? const [ModeAppareil.telephone] : const [ModeAppareil.serveur, ModeAppareil.posteClient];

  Future<void> _valider() async {
    final c = _choix;
    if (c == null) return;
    setState(() => _enCours = true);
    await ref.read(configAppareilProvider.notifier).choisirMode(c);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final config = ref.watch(configAppareilProvider);
    return PageCentree(
      actions: SelecteurLangue(
        actuelle: config.langue ?? 'fr',
        onChoisir: (c) => ref.read(configAppareilProvider.notifier).definirLangue(c),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TitrePage(l.modeTitre, sousTitre: l.modeSousTitre),
          const SizedBox(height: 20),
          for (final m in _modes) ...[
            _CarteMode(mode: m, choisi: _choix == m, onTap: () => setState(() => _choix = m)),
            const SizedBox(height: 12),
          ],
          if (_modes.contains(ModeAppareil.serveur)) ...[Bandeau.alerte(l.modeUnSeulServeur), const SizedBox(height: 16)],
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: FilledButton.icon(
              key: const Key('mode-continuer'),
              onPressed: _choix == null || _enCours ? null : _valider,
              icon: const Icon(Icons.arrow_forward),
              label: Text(l.actionContinuer),
            ),
          ),
        ],
      ),
    );
  }
}

class _CarteMode extends StatelessWidget {
  const _CarteMode({required this.mode, required this.choisi, required this.onTap});
  final ModeAppareil mode;
  final bool choisi;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final (titre, desc, icone) = switch (mode) {
      ModeAppareil.serveur => (l.modeServeur, l.modeServeurDesc, Icons.dns_outlined),
      ModeAppareil.posteClient => (l.modePosteClient, l.modePosteClientDesc, Icons.desktop_windows_outlined),
      ModeAppareil.telephone => (l.modeTelephone, l.modeTelephoneDesc, Icons.smartphone_outlined),
    };
    return Material(
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSizes.rayonCarte),
        side: BorderSide(color: choisi ? AppColors.bleuAcier : AppColors.bordure, width: choisi ? 2 : 1),
      ),
      child: InkWell(
        key: Key('mode-${mode.name}'),
        borderRadius: BorderRadius.circular(AppSizes.rayonCarte),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: choisi ? AppColors.bleuAcier : AppColors.infoFond,
                  borderRadius: BorderRadius.circular(AppSizes.rayon),
                ),
                child: Icon(icone, color: choisi ? Colors.white : AppColors.bleuAcier),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      titre,
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.bleuNuit),
                    ),
                    const SizedBox(height: 4),
                    Text(desc, style: const TextStyle(fontSize: 13, color: AppColors.texteSecondaire, height: 1.4)),
                  ],
                ),
              ),
              Icon(
                choisi ? Icons.radio_button_checked : Icons.radio_button_off,
                color: choisi ? AppColors.bleuAcier : AppColors.bordureChamp,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
