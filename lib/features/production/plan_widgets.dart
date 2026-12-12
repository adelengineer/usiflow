import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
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
          style: OutlinedButton.styleFrom(textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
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
    messenger.showSnackBar(SnackBar(content: Text(l.planEnregistre(plan.indice))));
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
Future<void> ouvrirPlan(BuildContext context, Plan plan, {String? pieceId}) => Navigator.of(context).push(
  MaterialPageRoute<void>(
    fullscreenDialog: true,
    builder: (_) => PlanPage(plan: plan, pieceId: pieceId),
  ),
);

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
        title: Text(l.planIndice(plan.indice)),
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
