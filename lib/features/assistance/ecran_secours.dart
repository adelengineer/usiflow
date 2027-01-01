import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:material_ui/material_ui.dart';

import '../../core/diagnostic/controle_sante.dart';
import '../../core/diagnostic/rapport_erreur.dart';
import '../../core/sauvegarde/sauvegarde_service.dart';
import '../../core/theme/app_theme.dart';
import '../../data/db/database.dart';
import '../../device/config_appareil.dart';
import '../../l10n/l10n.dart';
import '../../providers.dart' show versionApplication;
import '../commun/widgets.dart';
import 'assistance_providers.dart' show fichierBaseDans, fichierDossierSauvegarde;
import 'rapport_dialog.dart';
import 'sante_widgets.dart' show tailleLisible;

/// Affiché à la place de l'application quand la base ne s'ouvre pas : sans lui, l'écran
/// resterait vide. Sur le Serveur, il propose de restaurer une sauvegarde.
class EcranSecours extends StatefulWidget {
  const EcranSecours({super.key, required this.erreur, required this.config, required this.db, required this.donnees});
  final Object erreur;
  final ConfigAppareil config;
  final AppDatabase db;
  final Directory donnees;

  /// Dossier noté par le dernier contrôle de santé, sinon celui par défaut.
  static Directory dossierSauvegardes(Directory donnees) {
    final defaut = Directory('${donnees.path}${Platform.pathSeparator}Sauvegardes');
    try {
      final f = File('${donnees.path}${Platform.pathSeparator}$fichierDossierSauvegarde');
      final t = f.existsSync() ? f.readAsStringSync().trim() : '';
      return t.isNotEmpty && Directory(t).existsSync() ? Directory(t) : defaut;
    } on FileSystemException {
      return defaut;
    }
  }

  @override
  State<EcranSecours> createState() => _EcranSecoursState();
}

class _EcranSecoursState extends State<EcranSecours> {
  late String _langue = widget.config.langue ?? 'fr';

  @override
  Widget build(BuildContext context) {
    final locale = Locale(_langue);
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      locale: locale,
      supportedLocales: languesSupportees,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      theme: buildAppTheme(locale),
      home: _Contenu(widget, _langue, (l) => setState(() => _langue = l)),
    );
  }
}

class _Contenu extends StatefulWidget {
  const _Contenu(this.e, this.langue, this.surLangue);
  final EcranSecours e;
  final String langue;
  final ValueChanged<String> surLangue;

  @override
  State<_Contenu> createState() => _ContenuState();
}

class _ContenuState extends State<_Contenu> {
  late var _dossier = EcranSecours.dossierSauvegardes(widget.e.donnees);
  List<FichierSauvegarde>? _copies;
  bool _enCours = false;
  String? _echec;

  bool get _endommagee => estBaseEndommagee(widget.e.erreur);
  bool get _serveur => widget.e.config.mode == ModeAppareil.serveur;
  SauvegardeService get _service => SauvegardeService(widget.e.db, dossier: _dossier);

  @override
  void initState() {
    super.initState();
    _lister();
  }

  Future<void> _lister() async {
    List<FichierSauvegarde> l;
    try {
      l = await _service.lister();
    } on FileSystemException {
      l = const [];
    }
    if (mounted) setState(() => _copies = l);
  }

  Future<void> _autreDossier() async {
    final uri = await FilePicker.pickDirectory(dialogTitle: context.l10n.secoursAutreDossier);
    if (uri == null || uri.scheme != 'file') return;
    _dossier = Directory(uri.toFilePath());
    await _lister();
  }

  Future<void> _restaurer(FichierSauvegarde f, String quand) async {
    final l = context.l10n;
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(l.restaurerTitre(quand)),
        content: SizedBox(width: 440, child: Text(l.secoursPerte)),
        actions: [
          TextButton(onPressed: () => Navigator.of(c).pop(false), child: Text(l.actionAnnuler)),
          FilledButton(key: const Key('secours-confirmer'), onPressed: () => Navigator.of(c).pop(true), child: Text(l.restaurer)),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    setState(() {
      _enCours = true;
      _echec = null;
    });
    try {
      await _service.preparerRestauration(f, base: fichierBaseDans(widget.e.donnees));
    } on SauvegardeEndommagee {
      _echec = l.sauvegardeEndommagee;
    } on Object catch (e) {
      _echec = l.erreurInattendue('$e');
    }
    if (!mounted) return;
    setState(() => _enCours = false);
    if (_echec != null) return;
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (c) => AlertDialog(
        key: const Key('secours-pret'),
        title: Text(l.restaurationPrete),
        content: Text(l.restaurationPreteAide),
        actions: [FilledButton(onPressed: () => exit(0), child: Text(l.fermerUsiflow))],
      ),
    );
  }

  Future<RapportErreur> _rapport(String description) => RapportErreur.creer(
    ContexteRapport(
      version: versionApplication,
      maintenant: DateTime.now(),
      mode: widget.e.config.mode?.name,
      langue: widget.langue,
      appareilId: widget.e.config.appareilId,
      sauvegardes: _serveur ? _copies : null,
      erreurOuverture: widget.e.erreur,
    ),
    description: description,
  );

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final format = DateFormat.yMMMd(Localizations.localeOf(context).languageCode).add_Hm();
    final copies = _copies;
    return PageCentree(
      actions: TextButton.icon(
        // Les trois langues tour à tour : pas de menu qui dépende de l'application.
        onPressed: () => widget.surLangue(switch (widget.langue) {
          'fr' => 'ar',
          'ar' => 'en',
          _ => 'fr',
        }),
        icon: const Icon(Icons.language),
        label: Text(codeLangue(widget.langue)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TitrePage(l.secoursTitre),
          const SizedBox(height: 14),
          Bandeau.erreur(
            !_endommagee
                ? l.secoursAutre
                : _serveur
                ? l.secoursEndommagee
                : l.secoursEndommageeClient,
          ),
          if (_endommagee && _serveur) ...[
            const SizedBox(height: 14),
            if (copies == null)
              const Center(child: CircularProgressIndicator())
            else if (copies.isEmpty)
              Bandeau.alerte(l.secoursAucuneCopie(_dossier.path))
            else
              Card(
                child: Column(
                  children: [
                    for (final (i, f) in copies.take(7).indexed)
                      ListTile(
                        key: Key('secours-copie-$i'),
                        leading: const Icon(Icons.inventory_outlined, color: AppColors.bleuAcier),
                        title: Text(format.format(f.date)),
                        subtitle: Text(tailleLisible(f.taille)),
                        trailing: FilledButton(
                          onPressed: _enCours ? null : () => _restaurer(f, format.format(f.date)),
                          child: Text(l.restaurer),
                        ),
                      ),
                  ],
                ),
              ),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton.icon(
                style: TextButton.styleFrom(minimumSize: const Size(0, 48)),
                onPressed: _enCours ? null : _autreDossier,
                icon: const Icon(Icons.folder_open),
                label: Text(l.secoursAutreDossier),
              ),
            ),
          ],
          if (_enCours) const LinearProgressIndicator(),
          if (_echec != null) Bandeau.erreur(_echec!),
          const SizedBox(height: 14),
          OutlinedButton.icon(
            key: const Key('rapport-erreur'),
            style: OutlinedButton.styleFrom(minimumSize: const Size(0, 48)),
            onPressed: () => showDialog<void>(
              context: context,
              builder: (_) => RapportDialog(generer: _rapport),
            ),
            icon: const Icon(Icons.support_agent),
            label: Text(l.rapportBouton),
          ),
        ],
      ),
    );
  }
}
