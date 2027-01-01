import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/diagnostic/rapport_erreur.dart';
import '../../core/theme/app_theme.dart';
import '../../l10n/l10n.dart';
import '../commun/widgets.dart';
import 'assistance_providers.dart';

/// Écrit le rapport là où l'utilisateur le trouvera (remplacé dans les tests).
typedef EcrireRapport = Future<File> Function(RapportErreur r);

Future<File> ecrireRapport(RapportErreur r) async {
  // Téléphone : fichier temporaire, donné à la feuille de partage. PC : Téléchargements.
  final d = Platform.isAndroid ? await getTemporaryDirectory() : await getDownloadsDirectory() ?? await getApplicationDocumentsDirectory();
  await d.create(recursive: true);
  // UTF-8 avec BOM : le Bloc-notes de Windows affiche bien les accents et l'arabe.
  return File('${d.path}${Platform.pathSeparator}${r.nomFichier}').writeAsString('\uFEFF${r.texte}', flush: true);
}

Future<void> ouvrirRapport(BuildContext context, WidgetRef ref) => showDialog<void>(
  context: context,
  builder: (_) => RapportDialog(generer: (d) => creerRapport(ref, d)),
);

/// Bouton discret des écrans de connexion : utilisable même quand on ne peut pas se connecter.
class BoutonRapport extends ConsumerWidget {
  const BoutonRapport({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => TextButton.icon(
    key: const Key('rapport-erreur'),
    style: TextButton.styleFrom(minimumSize: const Size(0, 48)),
    onPressed: () => ouvrirRapport(context, ref),
    icon: const Icon(Icons.support_agent),
    label: Text(context.l10n.rapportBouton),
  );
}

class RapportDialog extends StatefulWidget {
  const RapportDialog({super.key, required this.generer, this.ecrire = ecrireRapport});
  final Future<RapportErreur> Function(String description) generer;
  final EcrireRapport ecrire;

  @override
  State<RapportDialog> createState() => _RapportDialogState();
}

class _RapportDialogState extends State<RapportDialog> {
  final _description = TextEditingController();
  bool _enCours = false;
  String? _apercu;
  String? _echec;
  File? _fichier;

  @override
  void dispose() {
    _description.dispose();
    super.dispose();
  }

  Future<void> _agir(Future<void> Function() f) async {
    if (_enCours) return;
    setState(() {
      _enCours = true;
      _echec = null;
    });
    try {
      await f();
    } on Object catch (e) {
      if (mounted) _echec = context.l10n.rapportEchec('$e');
    }
    if (mounted) setState(() => _enCours = false);
  }

  Future<void> _voir() => _agir(() async {
    final r = await widget.generer(_description.text);
    if (mounted) _apercu = r.texte;
  });

  Future<void> _creer() => _agir(() async {
    final r = await widget.generer(_description.text);
    final f = await widget.ecrire(r);
    if (!mounted) return;
    _fichier = f;
    if (_apercu != null) _apercu = r.texte;
    if (Platform.isAndroid) await _partager(f);
  });

  Future<void> _partager(File f) => SharePlus.instance.share(ShareParams(files: [XFile(f.path, mimeType: 'text/plain')]));

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final f = _fichier;
    return AlertDialog(
      key: const Key('rapport-dialogue'),
      title: Text(l.rapportTitre),
      content: SizedBox(
        width: 560,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 6),
              TextField(
                key: const Key('rapport-description'),
                controller: _description,
                minLines: 3,
                maxLines: 6,
                maxLength: 2000,
                decoration: InputDecoration(labelText: l.rapportDescription, alignLabelWithHint: true),
              ),
              const SizedBox(height: 8),
              Bandeau(l.rapportConfidentialite, icone: Icons.lock_outline),
              const SizedBox(height: 8),
              if (_apercu == null)
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: TextButton.icon(
                    key: const Key('rapport-voir'),
                    style: TextButton.styleFrom(minimumSize: const Size(0, 48)),
                    onPressed: _enCours ? null : _voir,
                    icon: const Icon(Icons.visibility_outlined),
                    label: Text(l.rapportVoir),
                  ),
                )
              else
                Container(
                  constraints: const BoxConstraints(maxHeight: 240),
                  decoration: BoxDecoration(
                    border: Border.all(color: AppColors.bordure),
                    borderRadius: BorderRadius.circular(AppSizes.rayon),
                  ),
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(10),
                    // Rapport technique en français : toujours de gauche à droite.
                    child: SelectableText(
                      _apercu!,
                      key: const Key('rapport-apercu'),
                      textDirection: TextDirection.ltr,
                      style: const TextStyle(fontSize: 12, height: 1.4),
                    ),
                  ),
                ),
              if (_echec != null) ...[const SizedBox(height: 8), Bandeau.erreur(_echec!)],
              if (f != null) ...[
                const SizedBox(height: 8),
                KeyedSubtree(key: const Key('rapport-pret'), child: Bandeau.succes(l.rapportPret(f.uri.pathSegments.last))),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l.actionFermer)),
        if (f != null && Platform.isWindows)
          OutlinedButton.icon(
            onPressed: () => Process.run('explorer.exe', ['/select,', f.path]),
            icon: const Icon(Icons.folder_open),
            label: Text(l.rapportOuvrirDossier),
          ),
        FilledButton.icon(
          key: const Key('rapport-creer'),
          onPressed: _enCours ? null : _creer,
          icon: _enCours
              ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
              : Icon(Platform.isAndroid ? Icons.share : Icons.description_outlined),
          label: Text(Platform.isAndroid ? l.rapportPartager : l.rapportCreer),
        ),
      ],
    );
  }
}
