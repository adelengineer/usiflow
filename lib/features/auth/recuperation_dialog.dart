import 'dart:io';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/config/app_config.dart';
import '../../core/security/hachage.dart';
import '../../data/db/database.dart';
import '../../domain/services/recuperation_service.dart';
import '../../l10n/l10n.dart';
import '../commun/widgets.dart';
import '../commun/saisie_nombres.dart';

/// « Mot de passe oublié ? » sur le PC Serveur : code dans un fichier, puis nouveau mot de passe.
Future<String?> ouvrirRecuperation(BuildContext context, RecuperationService service) async {
  final fichier = await service.genererCode();
  if (!context.mounted) return null;
  final identifiant = await showDialog<String>(
    context: context,
    barrierDismissible: false,
    builder: (_) => _RecuperationDialog(service: service, fichier: fichier),
  );
  if (identifiant == null) await service.annuler();
  return identifiant;
}

class _RecuperationDialog extends StatefulWidget {
  const _RecuperationDialog({required this.service, required this.fichier});
  final RecuperationService service;
  final File fichier;

  @override
  State<_RecuperationDialog> createState() => _RecuperationDialogState();
}

class _RecuperationDialogState extends State<_RecuperationDialog> {
  final _code = TextEditingController();
  final _mdp = TextEditingController();
  final _confirmation = TextEditingController();
  List<Utilisateur>? _admins;
  String? _choisi;
  String? _erreur;
  bool _enCours = false;

  @override
  void dispose() {
    _code.dispose();
    _mdp.dispose();
    _confirmation.dispose();
    super.dispose();
  }

  Future<void> _ouvrirDossier() async {
    if (Platform.isWindows) {
      await Process.run('explorer.exe', ['/select,', widget.fichier.path]);
    }
  }

  String _message(ErreurRecuperation e) {
    final l = context.l10n;
    return switch (e) {
      ErreurRecuperation.codeInvalide => l.erreurCodeRecuperation,
      ErreurRecuperation.codeExpire || ErreurRecuperation.tropDEssais => l.erreurCodeExpire,
      ErreurRecuperation.motDePasseCourt => l.erreurMotDePasseCourt(AppConfig.longueurMinMotDePasse),
      ErreurRecuperation.pasAdministrateur => l.recuperationAucunAdmin,
    };
  }

  Future<void> _executer(Future<void> Function() action) async {
    setState(() {
      _enCours = true;
      _erreur = null;
    });
    try {
      await action();
    } on RecuperationException catch (e) {
      if (e.erreur == ErreurRecuperation.codeExpire || e.erreur == ErreurRecuperation.tropDEssais) {
        await widget.service.genererCode();
        _code.clear();
        _admins = null;
      }
      if (mounted) setState(() => _erreur = _message(e.erreur));
    } finally {
      if (mounted) setState(() => _enCours = false);
    }
  }

  Future<void> _verifierCode() => _executer(() async {
    final admins = await widget.service.verifierCode(_code.text);
    setState(() {
      _admins = admins;
      _choisi = admins.isEmpty ? null : admins.first.id;
      if (admins.isEmpty) _erreur = context.l10n.recuperationAucunAdmin;
    });
  });

  Future<void> _valider() async {
    final l = context.l10n;
    if (_choisi == null) return;
    if (!ReglesSecrets.motDePasseValide(_mdp.text)) {
      setState(() => _erreur = l.erreurMotDePasseCourt(AppConfig.longueurMinMotDePasse));
      return;
    }
    if (_mdp.text != _confirmation.text) {
      setState(() => _erreur = l.erreurMotsDePasseDifferents);
      return;
    }
    await _executer(() async {
      await widget.service.reinitialiser(_choisi!, _mdp.text);
      final u = _admins!.firstWhere((a) => a.id == _choisi);
      if (mounted) Navigator.of(context).pop(u.identifiant ?? '');
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final admins = _admins;
    return AlertDialog(
      title: Text(l.recuperationTitre),
      content: SizedBox(
        width: 480,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (admins == null) ...[
                Text(l.recuperationExplication),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: SelectableText(
                        widget.fichier.path,
                        key: const Key('recup-chemin'),
                        style: const TextStyle(fontSize: 12, fontFamily: 'monospace'),
                      ),
                    ),
                    IconButton(
                      tooltip: MaterialLocalizations.of(context).copyButtonLabel,
                      onPressed: () => Clipboard.setData(ClipboardData(text: widget.fichier.path)),
                      icon: const Icon(Icons.copy, size: 18),
                    ),
                  ],
                ),
                if (Platform.isWindows)
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: OutlinedButton.icon(
                      onPressed: _ouvrirDossier,
                      icon: const Icon(Icons.folder_open_outlined),
                      label: Text(l.ouvrirDossier),
                    ),
                  ),
                const SizedBox(height: 14),
                TextField(
                  key: const Key('recup-code'),
                  controller: _code,
                  autofocus: true,
                  keyboardType: TextInputType.number,
                  inputFormatters: [const ChiffresLatins(), FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(8)],
                  onSubmitted: (_) => _verifierCode(),
                  decoration: InputDecoration(labelText: l.codeRecuperation, prefixIcon: const Icon(Icons.pin_outlined)),
                ),
              ] else ...[
                Text(l.recuperationChoisirCompte),
                const SizedBox(height: 12),
                RadioGroup<String>(
                  groupValue: _choisi,
                  onChanged: (v) => setState(() => _choisi = v),
                  child: Column(
                    children: [
                      for (final u in admins)
                        RadioListTile<String>(
                          key: Key('recup-admin-${u.identifiant}'),
                          value: u.id,
                          title: Text(u.nom),
                          subtitle: Text('${l.identifiant} : ${u.identifiant ?? '—'}'),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  key: const Key('recup-mdp'),
                  controller: _mdp,
                  obscureText: true,
                  decoration: InputDecoration(labelText: l.nouveauMotDePasse, prefixIcon: const Icon(Icons.lock_outline)),
                ),
                const SizedBox(height: 10),
                TextField(
                  key: const Key('recup-confirmation'),
                  controller: _confirmation,
                  obscureText: true,
                  onSubmitted: (_) => _valider(),
                  decoration: InputDecoration(labelText: l.confirmerMotDePasse, prefixIcon: const Icon(Icons.lock_outline)),
                ),
              ],
              if (_erreur != null) ...[const SizedBox(height: 12), Bandeau.erreur(_erreur!)],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _enCours ? null : () => Navigator.of(context).pop(),
          child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
        ),
        FilledButton(
          key: const Key('recup-valider'),
          onPressed: _enCours ? null : (admins == null ? _verifierCode : _valider),
          child: Text(admins == null ? l.verifier : l.valider),
        ),
      ],
    );
  }
}
