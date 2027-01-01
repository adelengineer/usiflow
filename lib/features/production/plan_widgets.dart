import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:material_ui/material_ui.dart';
import 'package:printing/printing.dart';

import '../../core/theme/app_theme.dart';
import '../../data/db/database.dart';
import '../../data/repositories/plans_repository.dart';
import '../../device/config_appareil.dart';
import '../../domain/etapes.dart';
import '../../l10n/l10n.dart';
import '../../network/client_serveur.dart';
import '../../providers.dart';
import '../commun/widgets.dart';
import 'commandes_page.dart' show peutConfirmer;
import 'commun_production.dart' show ltr;

final planPieceProvider = StreamProvider.family<Plan?, String>((ref, pieceId) => ref.watch(plansRepoProvider).surveillerPourPiece(pieceId));

/// Peut ajouter ou remplacer un plan : sur le Serveur, avec le droit Commande ou Préparation.
bool peutGererPlan(WidgetRef ref) =>
    ref.watch(configAppareilProvider).mode == ModeAppareil.serveur &&
    (peutConfirmer(ref, EtapeCode.ingenieur) || peutConfirmer(ref, EtapeCode.commande));

/// Bouton « Plan » d'une pièce.
/// - plan présent : l'ouvre (PDF ou image) ;
/// - aucun plan et [ajout] : « Ajouter le plan » (Serveur seulement).
class BoutonPlan extends ConsumerWidget {
  const BoutonPlan({super.key, required this.pieceId, this.ajout = false, this.compact = false, this.grand = false});
  final String pieceId;
  final bool ajout;

  /// Icône seule (listes).
  final bool compact;

  /// Gros bouton (téléphone de l'ouvrier).
  final bool grand;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final plan = ref.watch(planPieceProvider(pieceId)).value;
    final gerer = ajout && peutGererPlan(ref);
    if (plan == null) {
      if (!gerer) return const SizedBox.shrink();
      return OutlinedButton.icon(
        key: Key('ajouter-plan-$pieceId'),
        onPressed: () => choisirEtAjouterPlan(context, ref, pieceId),
        icon: const Icon(Icons.upload_file, size: 18),
        label: Text(l.ajouterPlan),
      );
    }
    void ouvrir() => ouvrirPlan(context, plan, pieceId: gerer ? pieceId : null);
    if (compact) {
      return IconButton(
        key: Key('voir-plan-$pieceId'),
        tooltip: l.planIndice(plan.indice),
        onPressed: ouvrir,
        icon: Icon(plan.typeFichier == 'pdf' ? Icons.picture_as_pdf_outlined : Icons.image_outlined, color: AppColors.bleuAcier),
      );
    }
    if (grand) {
      return SizedBox(
        height: 56,
        child: OutlinedButton.icon(
          key: Key('voir-plan-$pieceId'),
          style: OutlinedButton.styleFrom(
            textStyle: Theme.of(context).textTheme.labelLarge!.copyWith(fontSize: 18, fontWeight: FontWeight.w700),
          ),
          onPressed: ouvrir,
          icon: const Icon(Icons.description_outlined, size: 26),
          label: Text(l.voirPlan),
        ),
      );
    }
    return OutlinedButton.icon(
      key: Key('voir-plan-$pieceId'),
      onPressed: ouvrir,
      icon: Icon(plan.typeFichier == 'pdf' ? Icons.picture_as_pdf_outlined : Icons.image_outlined, size: 18),
      label: Text(l.planIndice(plan.indice)),
    );
  }
}

/// Nom affiché d'un fichier de la pièce : « Photo du … » pour une photo jointe, « Plan · indice A » sinon.
String titreFichier(BuildContext context, Plan p) => PlansRepository.estPhotoJointe(p)
    ? context.l10n.photoDu(ltr(DateFormat('dd/MM/yyyy HH:mm').format(p.date.toLocal())))
    : context.l10n.planIndice(p.indice);

/// Photos jointes à la pièce (téléphone) : rien s'il n'y en a pas, la photo si elle est seule, sinon le choix.
class BoutonPhotos extends ConsumerWidget {
  const BoutonPhotos({super.key, required this.pieceId});
  final String pieceId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final photos = (ref.watch(fichiersPieceProvider(pieceId)).value ?? const <Plan>[]).where(PlansRepository.estPhotoJointe).toList();
    if (photos.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: OutlinedButton.icon(
        key: Key('voir-photos-$pieceId'),
        style: OutlinedButton.styleFrom(
          minimumSize: const Size.fromHeight(54),
          textStyle: Theme.of(context).textTheme.labelLarge!.copyWith(fontSize: 18, fontWeight: FontWeight.w700),
        ),
        onPressed: () async {
          final choix = photos.length == 1
              ? photos.single
              : await showModalBottomSheet<Plan>(
                  context: context,
                  isScrollControlled: true,
                  useSafeArea: true,
                  showDragHandle: true,
                  builder: (c) => SafeArea(
                    child: SingleChildScrollView(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          for (final f in photos)
                            ListTile(
                              key: Key('photo-jointe-${f.id}'),
                              minTileHeight: 58,
                              leading: const Icon(Icons.image_outlined, size: 28),
                              title: Text(titreFichier(c, f), style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
                              onTap: () => Navigator.of(c).pop(f),
                            ),
                        ],
                      ),
                    ),
                  ),
                );
          if (choix != null && context.mounted) await ouvrirPlan(context, choix);
        },
        icon: const Icon(Icons.photo_library_outlined, size: 26),
        label: Text(context.l10n.voirPhotos(photos.length)),
      ),
    );
  }
}

/// Sélecteur de fichier (PDF ou image) puis enregistrement du plan.
Future<void> choisirEtAjouterPlan(BuildContext context, WidgetRef ref, String pieceId) async {
  final l = context.l10n;
  final f = await FilePicker.pickFile(
    dialogTitle: l.ajouterPlan,
    type: FileType.custom,
    allowedExtensions: PlansRepository.extensionsAcceptees,
  );
  if (f == null || !context.mounted) return;
  final messenger = ScaffoldMessenger.of(context);
  try {
    final octets = await f.xFile.readAsBytes();
    final plan = await ref
        .read(plansRepoProvider)
        .ajouter(pieceId: pieceId, nomFichier: f.name, contenu: octets, acteur: ref.read(acteurProvider));
    messenger.showSnackBar(SnackBar(content: Text(plan.typeFichier == 'cao' ? l.fichierCaoAjoute(f.name) : l.planEnregistre(plan.indice))));
  } on PlanException catch (e) {
    messenger.showSnackBar(
      SnackBar(
        backgroundColor: AppColors.rouge,
        content: Text(switch (e.erreur) {
          ErreurPlan.formatNonSupporte => l.erreurFormatPlan,
          ErreurPlan.fichierVide => l.erreurFormatPlan,
          ErreurPlan.fichierTropGros => l.erreurPlanTropGros(PlansRepository.tailleMax ~/ (1024 * 1024)),
          ErreurPlan.pieceInconnue => l.erreurInattendue('piece'),
        }),
      ),
    );
  }
}

/// Ouvre le plan en plein écran. [pieceId] non nul : bouton « Remplacer ».
/// Fichier CAO : ouvert avec le logiciel du PC (Windows), sinon message.
Future<void> ouvrirPlan(BuildContext context, Plan plan, {String? pieceId}) => Navigator.of(context).push(
  MaterialPageRoute<void>(
    fullscreenDialog: true,
    builder: (_) => plan.typeFichier == 'cao' ? _FichierCaoPage(plan: plan) : PlanPage(plan: plan, pieceId: pieceId),
  ),
);

class _FichierCaoPage extends ConsumerWidget {
  const _FichierCaoPage({required this.plan});
  final Plan plan;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final contenu = ref.watch(contenuPlanProvider(plan.id));
    final nom = plan.nomOriginal ?? plan.fichier;
    return Scaffold(
      appBar: AppBar(title: Text(nom)),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.view_in_ar_outlined, size: 72, color: AppColors.bleuAcier),
              const SizedBox(height: 12),
              Text(nom, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
              const SizedBox(height: 16),
              if (!Platform.isWindows)
                Bandeau(l.fichierCaoSurPc)
              else
                contenu.when(
                  loading: () => const CircularProgressIndicator(),
                  error: (e, _) => Bandeau.erreur(e is ReseauException ? l.erreurPlanServeur : l.erreurPlanIntrouvable),
                  data: (_) => FilledButton.icon(
                    key: const Key('ouvrir-cao'),
                    onPressed: () {
                      final f = ref.read(plansRepoProvider).fichierLocal(plan);
                      if (f != null) Process.run('explorer.exe', [f.path]);
                    },
                    icon: const Icon(Icons.open_in_new),
                    label: Text(l.ouvrirAvecLogiciel),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Fichiers joints à la pièce (fiche pièce) : plans de tous indices, photos, CAO.
final fichiersPieceProvider = StreamProvider.family<List<Plan>, String>(
  (ref, pieceId) => ref.watch(plansRepoProvider).surveillerFichiersPiece(pieceId),
);

class FichiersPiece extends ConsumerWidget {
  const FichiersPiece({super.key, required this.pieceId});
  final String pieceId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final fichiers = ref.watch(fichiersPieceProvider(pieceId)).value ?? const [];
    final actuel = ref.watch(planPieceProvider(pieceId)).value;
    final gerer = peutGererPlan(ref);
    if (fichiers.isEmpty && !gerer) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                l.fichiersJoints,
                style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.bleuNuit),
              ),
            ),
            if (gerer)
              TextButton.icon(
                key: Key('ajouter-fichier-$pieceId'),
                onPressed: () => choisirEtAjouterPlan(context, ref, pieceId),
                icon: const Icon(Icons.attach_file, size: 18),
                label: Text(l.ajouterFichier),
              ),
          ],
        ),
        Wrap(
          spacing: 8,
          runSpacing: 6,
          children: [
            for (final f in fichiers)
              ActionChip(
                avatar: Icon(
                  switch (f.typeFichier) {
                    'pdf' => Icons.picture_as_pdf_outlined,
                    'image' => PlansRepository.estPhotoJointe(f) ? Icons.photo_camera_outlined : Icons.image_outlined,
                    _ => Icons.view_in_ar_outlined,
                  },
                  size: 18,
                  color: f.id == actuel?.id ? AppColors.vert : AppColors.bleuAcier,
                ),
                label: Text(
                  f.typeFichier == 'cao' ? (f.nomOriginal ?? f.fichier) : '${titreFichier(context, f)}${f.id == actuel?.id ? ' ✓' : ''}',
                ),
                onPressed: () => ouvrirPlan(context, f),
              ),
          ],
        ),
      ],
    );
  }
}

class PlanPage extends ConsumerWidget {
  const PlanPage({super.key, required this.plan, this.pieceId});
  final Plan plan;
  final String? pieceId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final contenu = ref.watch(contenuPlanProvider(plan.id));
    return Scaffold(
      appBar: AppBar(
        title: Text(titreFichier(context, plan)),
        actions: [
          if (pieceId != null)
            TextButton.icon(
              key: const Key('remplacer-plan'),
              onPressed: () async {
                await choisirEtAjouterPlan(context, ref, pieceId!);
                if (context.mounted) Navigator.of(context).pop();
              },
              icon: const Icon(Icons.upload_file),
              label: Text(l.remplacerPlan),
            ),
        ],
      ),
      body: contenu.when(
        loading: () => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [const CircularProgressIndicator(), const SizedBox(height: 12), Text(l.chargementPlan)],
          ),
        ),
        error: (e, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Bandeau.erreur(e is ReseauException ? l.erreurPlanServeur : l.erreurPlanIntrouvable),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: () => ref.invalidate(contenuPlanProvider(plan.id)),
                  icon: const Icon(Icons.refresh),
                  label: Text(l.actionReessayer),
                ),
              ],
            ),
          ),
        ),
        data: (octets) => plan.typeFichier == 'pdf'
            ? PdfPreview(
                key: const Key('plan-pdf'),
                build: (_) async => octets,
                useActions: true,
                allowSharing: false,
                canChangePageFormat: false,
                canChangeOrientation: false,
                canDebug: false,
                dynamicLayout: false,
                pdfFileName: 'plan-${plan.indice}.pdf',
              )
            : InteractiveViewer(
                key: const Key('plan-image'),
                minScale: 0.5,
                maxScale: 8,
                child: Center(child: Image.memory(octets, fit: BoxFit.contain)),
              ),
      ),
    );
  }
}
