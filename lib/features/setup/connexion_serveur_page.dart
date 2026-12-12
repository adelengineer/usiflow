import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/config/app_config.dart';
import '../../device/config_appareil.dart';
import '../../l10n/l10n.dart';
import '../../network/client_serveur.dart';
import '../../network/synchronisation.dart';
import '../../providers.dart';
import '../commun/widgets.dart';

/// Appareil client : adresse du Serveur + code d'appairage, puis 1re synchronisation.
class ConnexionServeurPage extends ConsumerStatefulWidget {
  const ConnexionServeurPage({super.key});

  @override
  ConsumerState<ConnexionServeurPage> createState() => _ConnexionServeurPageState();
}

class _ConnexionServeurPageState extends ConsumerState<ConnexionServeurPage> {
  final _hote = TextEditingController();
  final _port = TextEditingController(text: '${AppConfig.portServeur}');
  final _nom = TextEditingController();
  final _code = TextEditingController();
  bool _enCours = false;
  String? _message;
  bool _erreur = false;

  @override
  void dispose() {
    for (final c in [_hote, _port, _nom, _code]) {
      c.dispose();
    }
    super.dispose();
  }

  ClientServeur _client() => ClientServeur(hote: _hote.text.trim(), port: int.tryParse(_port.text) ?? AppConfig.portServeur);

  String _texteErreur(ReseauException e, {InfoServeur? info}) {
    final l = context.l10n;
    return switch (e.erreur) {
      ErreurReseau.injoignable || ErreurReseau.reponseInvalide => l.serveurInjoignable,
      ErreurReseau.codeInvalide => l.codeInvalide,
      ErreurReseau.versionIncompatible => l.versionIncompatible(info?.versionApp ?? '?', versionApplication),
      ErreurReseau.nonAutorise => l.appareilDesactive,
    };
  }

  Future<void> _tester() async {
    setState(() => _enCours = true);
    final c = _client();
    try {
      final info = await c.info();
      final ok = info.versionProtocole == AppConfig.versionProtocole &&
          info.versionSchema == ref.read(databaseProvider).schemaVersion;
      setState(() {
        _erreur = !ok;
        _message = ok ? context.l10n.serveurTrouve(info.nomAtelier) : context.l10n.versionIncompatible(info.versionApp, versionApplication);
      });
    } on ReseauException catch (e) {
      setState(() {
        _erreur = true;
        _message = _texteErreur(e);
      });
    } finally {
      c.fermer();
      if (mounted) setState(() => _enCours = false);
    }
  }

  Future<void> _appairer() async {
    final l = context.l10n;
    // Message précis : quel champ est faux, et pourquoi.
    final hote = _hote.text.trim();
    final partiesIp = hote.split('.');
    final ipValide = partiesIp.length == 4 && partiesIp.every((x) => (int.tryParse(x) ?? -1) >= 0 && (int.tryParse(x) ?? 256) <= 255);
    final probleme = hote.isEmpty
        ? l.erreurIpVide
        : !ipValide && RegExp(r'^[0-9.]+$').hasMatch(hote)
            ? l.erreurIpInvalide
            : _nom.text.trim().isEmpty
                ? l.erreurNomAppareilVide
                : !RegExp(r'^[0-9]{6}$').hasMatch(_code.text.trim())
                    ? l.erreurCodeSixChiffres
                    : null;
    if (probleme != null) {
      setState(() {
        _erreur = true;
        _message = probleme;
      });
      return;
    }
    setState(() => _enCours = true);
    final config = ref.read(configAppareilProvider);
    final db = ref.read(databaseProvider);
    final c = _client();
    try {
      final jeton = await c.appairer(
        code: _code.text.trim(),
        appareilId: config.appareilId,
        type: config.mode!.typeAppareil,
        nom: _nom.text.trim(),
        versionSchema: db.schemaVersion,
        versionApp: versionApplication,
      );
      setState(() => _message = l.synchronisationEnCours);
      // Première synchronisation avant d'ouvrir l'écran de connexion (utilisateurs, rôles…).
      final sync = ServiceSynchronisation(db: db, client: c, appareilId: config.appareilId, jeton: jeton, versionApp: versionApplication);
      await sync.synchroniser();
      await sync.arreter();
      await ref.read(configAppareilProvider.notifier).enregistrerAppairage(
            hote: _hote.text.trim(),
            port: int.tryParse(_port.text) ?? AppConfig.portServeur,
            jeton: jeton,
            nom: _nom.text.trim(),
          );
    } on ReseauException catch (e) {
      c.fermer();
      setState(() {
        _erreur = true;
        _message = _texteErreur(e);
      });
    } finally {
      if (mounted) setState(() => _enCours = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final config = ref.watch(configAppareilProvider);
    final telephone = config.mode == ModeAppareil.telephone;
    return PageCentree(
      largeurMax: 560,
      actions: SelecteurLangue(
        actuelle: config.langue ?? 'fr',
        onChoisir: (c) => ref.read(configAppareilProvider.notifier).definirLangue(c),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        TitrePage(l.connexionServeurTitre, sousTitre: l.connexionServeurSousTitre),
        const SizedBox(height: 20),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Row(children: [
                Expanded(
                  flex: 3,
                  child: TextField(
                    key: const Key('serveur-hote'),
                    controller: _hote,
                    keyboardType: TextInputType.url,
                    decoration: InputDecoration(
                        labelText: '${l.adresseServeur} *', hintText: l.adresseServeurExemple, helperText: l.adresseServeurDistanceAide, helperMaxLines: 3),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: _port,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    decoration: InputDecoration(labelText: l.port),
                  ),
                ),
              ]),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: _enCours ? null : _tester,
                icon: const Icon(Icons.wifi_find_outlined),
                label: Text(l.testerConnexion),
              ),
              const Divider(height: 32),
              TextField(
                key: const Key('serveur-nom-appareil'),
                controller: _nom,
                decoration: InputDecoration(labelText: '${l.nomAppareil} *', hintText: l.nomAppareilExemple),
              ),
              const SizedBox(height: 12),
              TextField(
                key: const Key('serveur-code'),
                controller: _code,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(6)],
                style: const TextStyle(fontSize: 22, letterSpacing: 6, fontWeight: FontWeight.w700),
                decoration: InputDecoration(labelText: '${l.codeAppairage} *', helperText: l.codeAppairageAide, helperMaxLines: 2),
              ),
            ]),
          ),
        ),
        if (_message != null) ...[
          const SizedBox(height: 12),
          _erreur ? Bandeau.erreur(_message!) : Bandeau.succes(_message!),
        ],
        const SizedBox(height: 20),
        SizedBox(
          height: telephone ? 56 : null,
          child: FilledButton.icon(
            key: const Key('serveur-appairer'),
            onPressed: _enCours ? null : _appairer,
            icon: _enCours
                ? const SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                : const Icon(Icons.link),
            label: Text(l.appairer),
          ),
        ),
      ]),
    );
  }
}
