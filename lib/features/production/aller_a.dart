import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/repositories/suivi_repository.dart';
import '../../domain/etapes.dart';
import '../../l10n/l10n.dart';
import '../../providers.dart';
import '../commun/cible.dart';
import '../shell/sections.dart';
import 'commun_production.dart';

/// Onglets de Livraison & paiement.
abstract final class OngletLivraison {
  static const aLivrer = 0, bons = 1, aEncaisser = 2, aRelancer = 3;
}

/// Où travailler sur une pièce : écran, onglet, machine.
typedef EndroitPiece = ({Section section, int? onglet, String? machineId, String id});

/// Endroit exact où se trouve la pièce dans le programme, d'après son étape et, en
/// Fabrication, la file de la machine (ou la sous-traitance).
Future<EndroitPiece> endroitDeLaPiece(WidgetRef ref, PieceSuivi p) async {
  EndroitPiece a(Section s, {int? onglet, String? machineId, String? id}) =>
      (section: s, onglet: onglet, machineId: machineId, id: id ?? p.piece.id);
  if (p.piece.statut == 'annulee') return a(Section.commandes, id: p.piece.commandeId);
  switch (EtapeCode.depuisCode(p.piece.etapeActuelle)) {
    case EtapeCode.commande:
      return a(Section.commandes, id: p.piece.commandeId);
    case EtapeCode.ingenieur:
      return a(Section.preparation);
    case EtapeCode.achats:
      return a(Section.achats);
    case EtapeCode.fabrication:
      final atelier = ref.read(atelierRepoProvider);
      final machine = await atelier.machineDeLaPiece(p.piece.id);
      if (machine != null) return a(Section.affectation, machineId: machine);
      return a(await atelier.estChezSousTraitant(p.piece.id) ? Section.sousTraitance : Section.affectation);
    case EtapeCode.controle:
      return a(Section.controle);
    case EtapeCode.tarification:
      return a(Section.tarification);
    case EtapeCode.livraison:
      return a(Section.livraison, onglet: OngletLivraison.aLivrer);
    case EtapeCode.paiement:
      final bl = await ref.read(livraisonsRepoProvider).dernierBonDeLaPiece(p.piece.id);
      return a(Section.livraison, onglet: OngletLivraison.bons, id: bl);
    case EtapeCode.archive:
      return a(Section.archive);
    case null:
      return a(Section.suivi);
  }
}

/// « Aller à la pièce » : ferme les fenêtres ouvertes, ouvre l'écran de l'étape où elle se
/// trouve, défile jusqu'à elle et l'entoure. Sans le droit de voir cet écran : ouvre sa fiche.
Future<void> allerALaPiece(BuildContext context, WidgetRef ref, String pieceId) async {
  final routeur = GoRouter.of(context);
  final navigateur = Navigator.of(context, rootNavigator: true);
  final cible = ref.read(cibleProvider.notifier);
  final permissions = ref.read(sessionProvider)?.permissions;
  final p = await ref.read(suiviRepoProvider).piece(pieceId);
  if (p == null || permissions == null || !context.mounted) return;
  final e = await endroitDeLaPiece(ref, p);
  if (!context.mounted) return;
  if (!e.section.autorisee(permissions)) {
    await ouvrirFichePiece(context, p);
    return;
  }
  navigateur.popUntil((r) => r is! PopupRoute);
  cible.viser(e.id, e.section, numero: p.numero, onglet: e.onglet, machineId: e.machineId);
  routeur.go(e.section.route);
}

/// Ouvre la fiche d'une pièce connue par son identifiant (recherche, notifications, journée…).
Future<void> ouvrirFicheParId(BuildContext context, WidgetRef ref, String pieceId) async {
  final p = await ref.read(suiviRepoProvider).piece(pieceId);
  if (p != null && context.mounted) await ouvrirFichePiece(context, p);
}

/// Petit bouton « Aller à la pièce » d'une ligne de liste.
class BoutonAllerA extends ConsumerWidget {
  const BoutonAllerA({super.key, required this.pieceId, this.texte = false});
  final String pieceId;

  /// Avec le libellé (fiche de la pièce) ou l'icône seule.
  final bool texte;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    void aller() => allerALaPiece(context, ref, pieceId);
    if (texte) {
      return TextButton.icon(
        key: Key('aller-a-$pieceId'),
        onPressed: aller,
        icon: const Icon(Icons.my_location, size: 18),
        label: Text(l.allerALaPiece),
      );
    }
    return IconButton(key: Key('aller-a-$pieceId'), tooltip: l.allerALaPiece, onPressed: aller, icon: const Icon(Icons.my_location));
  }
}

/// Petit bouton « Fiche de la pièce » (quand un clic sur la ligne va à la pièce).
class BoutonFiche extends ConsumerWidget {
  const BoutonFiche({super.key, required this.pieceId});
  final String pieceId;

  @override
  Widget build(BuildContext context, WidgetRef ref) => IconButton(
    key: Key('fiche-de-$pieceId'),
    tooltip: context.l10n.fichePieceTitre,
    onPressed: () => ouvrirFicheParId(context, ref, pieceId),
    icon: const Icon(Icons.info_outline),
  );
}
