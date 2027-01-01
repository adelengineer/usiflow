import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/config/app_config.dart';
import '../../device/config_appareil.dart';
import '../../l10n/l10n.dart';
import '../../network/client_serveur.dart';
import '../../network/decouverte.dart';
import '../../network/synchronisation.dart';
import '../../providers.dart';
import '../commun/widgets.dart';
import 'scanner_qr_page.dart';
import '../commun/saisie_nombres.dart';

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
  bool _recherche = false;
  List<ServeurTrouve> _trouves = const [];

  @override
  void initState() {
    super.initState();
    // L'adresse du Serveur est cherchée seule sur le Wi-Fi : rien à taper si elle est trouvée.
    WidgetsBinding.instance.addPostFrameCallback((_) => _rechercher());
  }

  Future<void> _rechercher() async {
    if (_recherche) return;
    setState(() => _recherche = true);
    final trouves = await Decouverte.chercher();
    if (!mounted) return;
    setState(() {
      _recherche = false;
      _trouves = trouves;
      if (trouves.length == 1 && _hote.text.trim().isEmpty) _choisir(trouves.single);
    });
  }

  void _choisir(ServeurTrouve t) {
    _hote.text = t.hote;
    _port.text = '${t.port}';
    _erreur = false;
    _message = context.l10n.serveurTrouve(t.nomAtelier);
  }

  Future<void> _scanner() async {
    final l = context.l10n;
    final texte = await scannerQr(context);
    if (texte == null || !mounted) return;
    final lien = LienAppairage.decoder(texte);
    if (lien == null) {
      setState(() {
        _erreur = true;
        _message = l.qrNonReconnu;
      });
      return;
    }
    setState(() => _enCours = true);
    _port.text = '${lien.port}';
    if (lien.code != null) _code.text = lien.code!;
    // Première adresse du QR qui répond (Wi-Fi de l'atelier, sinon NetBird).
    String? bonne;
    InfoServeur? info;
    for (final h in lien.hotes) {
      final c = ClientServeur(hote: h, port: lien.port);
      try {
        info = await c.info();
        bonne = h;
        break;
      } on ReseauException {
        continue;
      } finally {
        c.fermer();
      }
    }
    if (!mounted) return;
    setState(() {
      _enCours = false;
      _hote.text = bonne ?? lien.hotes.first;
      _erreur = bonne == null;
      _message = bonne == null ? l.serveurInjoignable : '${l.serveurTrouve(info!.nomAtelier)} ${l.qrLuSuite}';
    });
  }

  @override
  void dispose() {
    for (final c in [_hote, _port, _nom, _code]) {
      c.dispose();
    }
    super.dispose();
  }

  ClientServeur _client() => ClientServeur(hote: _hote.text.trim(), port: lireEntier(_port.text) ?? AppConfig.portServeur);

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
      final ok = info.versionProtocole == AppConfig.versionProtocole && info.versionSchema == ref.read(databaseProvider).schemaVersion;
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
      final sync = ServiceSynchronisation(
        db: db,
        client: c,
        appareilId: config.appareilId,
        jeton: jeton,
        versionApp: versionApplication,
        horloge: ref.read(horlogeProvider),
      );
      await sync.synchroniser();
      await sync.arreter();
      await ref
          .read(configAppareilProvider.notifier)
          .enregistrerAppairage(
            hote: _hote.text.trim(),
            port: lireEntier(_port.text) ?? AppConfig.portServeur,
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TitrePage(l.connexionServeurTitre, sousTitre: l.connexionServeurSousTitre),
          const SizedBox(height: 20),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (Platform.isAndroid || Platform.isIOS) ...[
                    SizedBox(
                      height: 56,
                      child: FilledButton.tonalIcon(
                        key: const Key('scanner-qr'),
                        onPressed: _enCours ? null : _scanner,
                        icon: const Icon(Icons.qr_code_scanner, size: 26),
                        label: Text(l.scannerQrServeur, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  _ServeursTrouves(
                    recherche: _recherche,
                    trouves: _trouves,
                    choisi: _hote.text.trim(),
                    onChoisir: (t) => setState(() => _choisir(t)),
                    onRechercher: _rechercher,
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        flex: 3,
                        child: TextField(
                          key: const Key('serveur-hote'),
                          controller: _hote,
                          keyboardType: TextInputType.url,
                          decoration: InputDecoration(
                            labelText: '${l.adresseServeur} *',
                            hintText: l.adresseServeurExemple,
                            helperText: l.adresseServeurDistanceAide,
                            helperMaxLines: 3,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextField(
                          controller: _port,
                          keyboardType: TextInputType.number,
                          inputFormatters: saisieEntier,
                          decoration: InputDecoration(labelText: l.port),
                        ),
                      ),
                    ],
                  ),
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
                    inputFormatters: [const ChiffresLatins(), FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(6)],
                    style: const TextStyle(fontSize: 22, letterSpacing: 6, fontWeight: FontWeight.w700),
                    decoration: InputDecoration(labelText: '${l.codeAppairage} *', helperText: l.codeAppairageAide, helperMaxLines: 2),
                  ),
                ],
              ),
            ),
          ),
          if (_message != null) ...[const SizedBox(height: 12), _erreur ? Bandeau.erreur(_message!) : Bandeau.succes(_message!)],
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
        ],
      ),
    );
  }
}

/// Serveurs trouvés seuls sur le Wi-Fi (un appui remplit l'adresse).
class _ServeursTrouves extends StatelessWidget {
  const _ServeursTrouves({
    required this.recherche,
    required this.trouves,
    required this.choisi,
    required this.onChoisir,
    required this.onRechercher,
  });
  final bool recherche;
  final List<ServeurTrouve> trouves;
  final String choisi;
  final ValueChanged<ServeurTrouve> onChoisir;
  final VoidCallback onRechercher;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                recherche ? l.rechercheServeur : (trouves.isEmpty ? l.aucunServeurTrouve : l.serveursTrouves),
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
            if (recherche)
              const SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2))
            else
              TextButton.icon(
                key: const Key('rechercher-serveur'),
                onPressed: onRechercher,
                icon: const Icon(Icons.wifi_find, size: 18),
                label: Text(l.rechercherANouveau),
              ),
          ],
        ),
        for (final t in trouves)
          Card(
            child: ListTile(
              key: Key('serveur-trouve-${t.hote}'),
              leading: Icon(choisi == t.hote ? Icons.check_circle : Icons.dns_outlined),
              title: Text(t.nomAtelier.isEmpty ? 'UsiFlow' : t.nomAtelier, style: const TextStyle(fontWeight: FontWeight.w700)),
              subtitle: Text('${t.hote} : ${t.port}', textDirection: TextDirection.ltr),
              onTap: () => onChoisir(t),
            ),
          ),
      ],
    );
  }
}
