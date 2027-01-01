import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' show DateFormat, NumberFormat;
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../core/util/disque_plein.dart';
import '../../data/db/database.dart';
import '../../data/repositories/atelier_repository.dart';
import '../../data/repositories/devis_repository.dart';
import '../../data/repositories/encaissements_repository.dart';
import '../../data/repositories/journee_repository.dart';
import '../../data/repositories/performance_repository.dart';
import '../../data/repositories/stock_repository.dart';
import '../../data/repositories/commandes_repository.dart';
import '../../data/repositories/flux_repository.dart';
import '../../data/repositories/listes_repository.dart';
import '../../data/repositories/suivi_repository.dart';
import '../../domain/natures_operation.dart';
import '../../domain/etapes.dart';
import '../../l10n/l10n.dart';
import '../../providers.dart';
import '../commun/double_clic.dart';
import 'etapes_pages.dart' show peutReculer;
import '../commun/filtres.dart' show nomClient;
import '../commun/widgets.dart';
import '../settings/etapes_motifs_tabs.dart';
import 'aller_a.dart';
import 'pointages_a_verifier.dart' show libellePointage;
import 'commandes_changements.dart' show BoutonDelai;
import 'commandes_page.dart' show peutConfirmer;
import 'plan_widgets.dart';
import 'stock_page.dart';
import '../../core/util/delais.dart';
import 'journee_page.dart' show formatDuree;

String messageErreurFlux(AppLocalizations l, ErreurFlux e) => switch (e) {
  ErreurFlux.etapeIntrouvable => l.erreurEtapeIntrouvable,
  ErreurFlux.dejaDerniere => l.erreurDejaDerniere,
  ErreurFlux.dejaPremiere => l.erreurDejaPremiere,
  ErreurFlux.motifObligatoire => l.erreurMotifObligatoire,
  ErreurFlux.quantiteInvalide => l.erreurQuantite,
  ErreurFlux.achatObligatoire => l.erreurAchatObligatoire,
  ErreurFlux.fabricationNonTerminee => l.erreurFabricationNonTerminee,
  ErreurFlux.prixObligatoire => l.erreurPrixObligatoire,
  ErreurFlux.machineEnPanne => l.erreurMachineEnPanne,
  ErreurFlux.ouvrierNonHabilite => l.erreurOuvrierNonHabilite,
  ErreurFlux.affectationTerminee => l.erreurAffectationTerminee,
  ErreurFlux.pasEnCours => l.erreurPasEnCours,
  ErreurFlux.dejaEnCours => l.erreurDejaEnCours,
  ErreurFlux.livraisonServeurSeul => l.erreurLivraisonServeurSeul,
  ErreurFlux.rienALivrer => l.erreurRienALivrer,
  ErreurFlux.heuresInvalides => l.erreurHeures,
  ErreurFlux.dejaAffectee => l.erreurDejaAffectee,
  ErreurFlux.depasseReste => l.erreurQuantiteSansMachine,
  ErreurFlux.depassePrecedente => l.erreurDepassePrecedente,
  ErreurFlux.machineAuTravail => l.erreurMachineAuTravail,
  ErreurFlux.machineEnDouble => l.erreurMachineEnDouble,
  ErreurFlux.provenanceInvalide => l.erreurProvenance,
  ErreurFlux.stockInsuffisant => l.erreurStockInsuffisant,
  ErreurFlux.operationPrecedenteNonAffectee => l.erreurOperationPrecedente,
  ErreurFlux.premiereNonValidee => l.erreurPremiereNonValidee,
  ErreurFlux.premiereEnAttente => l.erreurPremiereEnAttente,
  ErreurFlux.horodatageInvalide => l.erreurHorodatage,
  ErreurFlux.dejaControlee => l.erreurDejaControlee,
  ErreurFlux.machineIdentique => l.erreurMachineIdentique,
  ErreurFlux.accordObligatoire => l.erreurAccordObligatoire,
  ErreurFlux.operationExterne => l.erreurOperationExterne,
  ErreurFlux.fournisseurObligatoire => l.erreurFournisseurObligatoire,
  ErreurFlux.travailEnCours => l.erreurTravailEnCours,
  ErreurFlux.sousLeDejaFait => l.erreurSousLeDejaFait,
  ErreurFlux.pieceTropAvancee => l.erreurPieceTropAvancee,
  ErreurFlux.blDejaPaye => l.erreurBlDejaPaye,
  ErreurFlux.blDejaFacture => l.erreurBlDejaFacture,
  ErreurFlux.remiseInvalide => l.erreurRemise,
  ErreurFlux.blAnnule => l.erreurBlAnnule,
  ErreurFlux.livraisonSansPrix => l.erreurLivraisonSansPrix,
  ErreurFlux.dejaAvancee => l.telDejaFait,
  ErreurFlux.controleNonTermine => l.erreurControleNonTermine,
  ErreurFlux.livraisonNonTerminee => l.erreurLivraisonNonTerminee,
  ErreurFlux.paiementNonTermine => l.erreurPaiementNonTermine,
};

/// X3 — avant d'enregistrer une fenêtre ouverte à [ouverteA] : si quelqu'un d'autre a
/// changé ces pièces entre-temps, on prévient (« modifiée par X à 10:42 ») et on demande.
Future<bool> verifierModifConcurrente(
  BuildContext context,
  WidgetRef ref, {
  List<String> pieceIds = const [],
  String? entiteId,
  required DateTime ouverteA,
}) async {
  final m = await ref
      .read(historiqueRepoProvider)
      .modifieeDepuis(pieceIds: pieceIds, entiteId: entiteId, depuis: ouverteA, moi: ref.read(acteurProvider));
  if (m == null || !context.mounted) return m == null;
  final l = context.l10n;
  final ok = await showDialog<bool>(
    context: context,
    builder: (c) => AlertDialog(
      key: const Key('modif-concurrente'),
      icon: const Icon(Icons.group_outlined, color: AppColors.orange),
      title: Text(l.modifConcurrenteTitre),
      content: Text(l.modifConcurrenteTexte(m.qui, DateFormat.Hm().format(m.quand))),
      actions: [
        TextButton(onPressed: () => Navigator.of(c).pop(false), child: Text(l.actionAnnuler)),
        FilledButton(
          key: const Key('modif-concurrente-ok'),
          onPressed: () => Navigator.of(c).pop(true),
          child: Text(l.enregistrerQuandMeme),
        ),
      ],
    ),
  );
  return ok ?? false;
}

String messageErreurStock(AppLocalizations l, ErreurStock e) => switch (e) {
  ErreurStock.dimensionVide => l.erreurStockDimension,
  ErreurStock.doublon => l.erreurStockDoublon,
  ErreurStock.quantiteInvalide => l.erreurQuantite,
  ErreurStock.insuffisant => l.erreurStockInsuffisant,
  ErreurStock.articleInactif => l.erreurStockInactif,
};

String messageErreurCommande(AppLocalizations l, ErreurCommande e) => switch (e) {
  ErreurCommande.sansClient => l.erreurCommandeSansClient,
  ErreurCommande.sansLigne => l.erreurCommandeSansLigne,
  ErreurCommande.designationVide => l.champObligatoire,
  ErreurCommande.quantiteInvalide => l.erreurQuantite,
  ErreurCommande.delaiAvantCommande => l.erreurDelai,
};

/// Exécute une action métier et affiche l'erreur traduite si elle est refusée.
/// Exécute une action qui fait avancer une pièce, puis dit où elle est partie (« CMD-… → Achats »).
Future<bool> executerAvance(
  BuildContext context,
  WidgetRef ref,
  Future<void> Function() action, {
  required String pieceId,
  required String numero,
}) async {
  final ok = await executer(context, action);
  if (!ok || !context.mounted) return ok;
  final l = context.l10n;
  final piece = await ref.read(fluxRepoProvider).piece(pieceId);
  final code = EtapeCode.depuisCode(piece.etapeActuelle);
  if (context.mounted) afficherMessage(context, l.pieceAvanceeVers(numero, code == null ? piece.etapeActuelle : l.etape(code)));
  return ok;
}

Future<bool> executer(BuildContext context, Future<void> Function() action, {String? succes}) async {
  // 2e clic d'un double clic : l'action est déjà partie.
  if (GardeDoubleClic.refuse()) return false;
  final l = context.l10n;
  try {
    await action();
    if (succes != null && context.mounted) afficherMessage(context, succes);
    return true;
  } on FluxException catch (e) {
    if (context.mounted) afficherMessage(context, messageErreurFlux(l, e.erreur), erreur: true);
  } on CommandeException catch (e) {
    if (context.mounted) afficherMessage(context, messageErreurCommande(l, e.erreur), erreur: true);
  } on EncaissementException catch (e) {
    if (context.mounted) {
      afficherMessage(context, switch (e.erreur) {
        ErreurEncaissement.montantInvalide => l.erreurMontant,
        ErreurEncaissement.depasseReste => l.erreurDepasseReste,
        ErreurEncaissement.blAnnule => l.erreurBlAnnule,
        ErreurEncaissement.factureServeurSeul => l.erreurFactureServeur,
        ErreurEncaissement.blSansPrix => l.erreurBlSansPrix,
        ErreurEncaissement.prixManquant => l.erreurBlPrixManquant,
        ErreurEncaissement.pasUnCheque => l.erreurPasUnCheque,
        ErreurEncaissement.motifObligatoire => l.erreurMotifObligatoire,
        ErreurEncaissement.rienARegler => l.erreurRienARegler,
      }, erreur: true);
    }
  } on DevisException catch (e) {
    if (context.mounted) {
      afficherMessage(context, switch (e.erreur) {
        ErreurDevis.sansClient => l.erreurCommandeSansClient,
        ErreurDevis.sansLigne => l.erreurCommandeSansLigne,
        ErreurDevis.ligneInvalide => l.erreurQuantite,
        ErreurDevis.dejaConverti => l.erreurDevisDejaConverti,
        ErreurDevis.motifRefusObligatoire => l.motifObligatoireAide,
        ErreurDevis.pasModifiable => l.erreurDevisPasModifiable,
      }, erreur: true);
    }
  } on StockException catch (e) {
    if (context.mounted) afficherMessage(context, messageErreurStock(l, e.erreur), erreur: true);
  } on JourneeException catch (e) {
    if (context.mounted) {
      afficherMessage(context, switch (e.erreur) {
        ErreurJournee.travailEnCours => l.erreurJourneeTravailEnCours,
        ErreurJournee.dejaCommencee => l.erreurJourneeDejaCommencee,
        ErreurJournee.pasCommencee => l.erreurJourneePasCommencee,
      }, erreur: true);
    }
  } catch (e) {
    // J3 — disque plein : message clair au lieu de l'erreur technique.
    if (!signalerSiDisquePlein(e)) rethrow;
    if (context.mounted) afficherMessage(context, l.disquePlein, erreur: true);
  }
  return false;
}

/// J6 — FIN (téléphone ou fiche papier) : si l'opération précédente n'a pas encore donné
/// autant de pièces, on demande « Déclarer quand même ? » (le bureau vérifiera).
Future<bool> executerFin(BuildContext context, Future<void> Function(bool forcer) action, {String? succes}) {
  final l = context.l10n;
  return executer(context, () async {
    try {
      await action(false);
    } on FluxException catch (e) {
      if (e.erreur != ErreurFlux.depassePrecedente || !context.mounted) rethrow;
      final oui = await showDialog<bool>(
        context: context,
        builder: (c) => AlertDialog(
          key: const Key('depasse-precedente'),
          icon: const Icon(Icons.call_split, color: AppColors.orange),
          content: Text(l.depassePrecedenteConfirmer),
          actions: [
            TextButton(onPressed: () => Navigator.of(c).pop(false), child: Text(l.actionAnnuler)),
            FilledButton(
              key: const Key('depasse-precedente-ok'),
              onPressed: () => Navigator.of(c).pop(true),
              child: Text(l.declarerQuandMeme),
            ),
          ],
        ),
      );
      if (oui != true) rethrow;
      await action(true);
    }
  }, succes: succes);
}

/// Retour arrière avec les deux questions de J7 : une machine travaille encore sur la
/// pièce ? (on prévient, on retire son travail si le bureau confirme) ; retour à Achats
/// avec de la matière prise du magasin ? (revient-elle vraiment au stock ?).
Future<bool> reculerPiece(BuildContext context, WidgetRef ref, String pieceId, ({String? motifId, String? texte}) m) async {
  final l = context.l10n;
  final flux = ref.read(fluxRepoProvider);
  final acteur = ref.read(acteurProvider);
  final p = await flux.piece(pieceId);
  var matiereRendue = true;
  if (p.etapeActuelle == EtapeCode.fabrication.name &&
      await flux.precedente(p) == EtapeCode.achats.name &&
      await flux.matiereDuStock(pieceId)) {
    if (!context.mounted) return false;
    final r = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        key: const Key('matiere-rendue'),
        icon: const Icon(Icons.inventory_2_outlined, color: AppColors.orange),
        content: Text(l.matiereRevientAuStock),
        actions: [
          TextButton(key: const Key('matiere-rendue-non'), onPressed: () => Navigator.of(c).pop(false), child: Text(l.matiereDejaUtilisee)),
          FilledButton(
            key: const Key('matiere-rendue-oui'),
            onPressed: () => Navigator.of(c).pop(true),
            child: Text(l.matiereRemiseAuStock),
          ),
        ],
      ),
    );
    if (r == null) return false;
    matiereRendue = r;
  }
  if (!context.mounted) return false;
  return executer(context, () async {
    Future<void> faire(bool forcer) =>
        flux.reculer(pieceId, motifId: m.motifId, motifTexte: m.texte, forcer: forcer, matiereRendue: matiereRendue, acteur: acteur);
    try {
      await faire(false);
    } on FluxException catch (e) {
      if (e.erreur != ErreurFlux.machineAuTravail || !context.mounted) rethrow;
      final oui = await showDialog<bool>(
        context: context,
        builder: (c) => AlertDialog(
          key: const Key('machine-au-travail'),
          icon: const Icon(Icons.precision_manufacturing_outlined, color: AppColors.rouge),
          content: Text(l.machineAuTravailConfirmer),
          actions: [
            TextButton(onPressed: () => Navigator.of(c).pop(false), child: Text(l.actionAnnuler)),
            FilledButton(
              key: const Key('machine-au-travail-ok'),
              onPressed: () => Navigator.of(c).pop(true),
              child: Text(l.reculerQuandMeme),
            ),
          ],
        ),
      );
      if (oui != true) rethrow;
      await faire(true);
    }
  }, succes: l.retourFait);
}

/// Isole un texte technique latin (brut, cotes, références) dans une phrase arabe :
/// sans cela « Plat 130 × 20 » s'affiche dans le désordre en RTL.
String ltr(String s) => '\u2066$s\u2069';

/// « → » dans le sens de lecture : en arabe la suite est à gauche.
String fleche(BuildContext context) => Directionality.of(context) == TextDirection.rtl ? '←' : '→';

/// « BC 117 » reste « BC 117 » : le sigle n'est ajouté que si le client ne l'a pas déjà écrit.
String bcAffiche(AppLocalizations l, String numero) {
  final n = numero.trim();
  return RegExp(r'^(bc|po)\b', caseSensitive: false).hasMatch(n) ? n : '${l.bcClientCourt} $n';
}

String dateCourte(BuildContext context, DateTime d) => DateFormat.yMMMd(Localizations.localeOf(context).languageCode).format(d.toLocal());

/// « 08:15 » aujourd'hui, « 31/12 08:15 » un autre jour (journée ou machine jamais arrêtée).
String depuisQuand(DateTime d, {DateTime? maintenant}) {
  final l = d.toLocal(), n = (maintenant ?? DateTime.now()).toLocal();
  final memeJour = l.year == n.year && l.month == n.month && l.day == n.day;
  return ltr(DateFormat(memeJour ? 'HH:mm' : 'dd/MM HH:mm', 'fr').format(l));
}

String montantDa(BuildContext context, double v) =>
    '${NumberFormat.decimalPatternDigits(locale: Localizations.localeOf(context).languageCode, decimalDigits: 2).format(v)} DA';

/// Nom affiché d'une étape (nom choisi par l'atelier, sinon traduit).
final etapesParCodeProvider = Provider<Map<String, Etape>>((ref) {
  final etapes = ref.watch(etapesProvider).value ?? const <Etape>[];
  return {for (final e in etapes) e.code: e};
});

String nomEtape(AppLocalizations l, Map<String, Etape> etapes, String code) {
  final e = etapes[code];
  if (e != null) return l.libelleEtape(e);
  final c = EtapeCode.depuisCode(code);
  return c == null ? code : l.etape(c);
}

class EtiquetteEtape extends ConsumerWidget {
  const EtiquetteEtape(this.code, {super.key});
  final String code;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Etiquette(
    nomEtape(context.l10n, ref.watch(etapesParCodeProvider), code),
    fond: couleurEtape(code).withValues(alpha: 0.12),
    couleur: couleurEtape(code),
  );
}

class EtiquettePriorite extends StatelessWidget {
  const EtiquettePriorite(this.code, {super.key});
  final String code;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final (fond, couleur) = switch (code) {
      'urgente' => (AppColors.erreurFond, AppColors.rouge),
      'basse' => (AppColors.neutreFond, AppColors.neutreTexte),
      _ => (AppColors.infoFond, AppColors.bleuNuit),
    };
    return Etiquette(l.priorite(code) ?? code, fond: fond, couleur: couleur);
  }
}

/// Délai en rouge s'il est dépassé.
class TexteDelai extends ConsumerWidget {
  const TexteDelai(this.delai, {super.key, this.actif = true});
  final DateTime delai;
  final bool actif;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final retard = actif && delaiDepasse(delai, ref.watch(horlogeProvider).maintenant());
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          retard ? Icons.warning_amber_rounded : Icons.event_outlined,
          size: 15,
          color: retard ? AppColors.rouge : AppColors.texteSecondaire,
        ),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            dateCourte(context, delai),
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 12,
              color: retard ? AppColors.rouge : AppColors.texteSecondaire,
              fontWeight: retard ? FontWeight.w700 : null,
            ),
          ),
        ),
      ],
    );
  }
}

final motifsActifsProvider = StreamProvider.family<List<Motif>, TypeMotif>(
  (ref, t) => ref.watch(listesRepoProvider).surveillerMotifs(t, inclureInactifs: false),
);

/// Choix d'un motif (liste de Paramètres → Motifs) + texte libre. Renvoie (motifId, texte) ou null.
Future<({String? motifId, String? texte})?> choisirMotif(BuildContext context, {required TypeMotif type, required String titre}) {
  return showDialog<({String? motifId, String? texte})>(
    context: context,
    builder: (_) => _DialogMotif(type: type, titre: titre),
  );
}

class _DialogMotif extends ConsumerStatefulWidget {
  const _DialogMotif({required this.type, required this.titre});
  final TypeMotif type;
  final String titre;

  @override
  ConsumerState<_DialogMotif> createState() => _DialogMotifState();
}

class _DialogMotifState extends ConsumerState<_DialogMotif> {
  String? _motif;
  final _texte = TextEditingController();

  @override
  void dispose() {
    _texte.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final motifs = ref.watch(motifsActifsProvider(widget.type)).value ?? const [];
    final ok = _motif != null || _texte.text.trim().isNotEmpty;
    return AlertDialog(
      title: Text(widget.titre),
      content: SizedBox(
        width: 460,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l.motifObligatoireAide, style: const TextStyle(fontSize: 12, color: AppColors.texteSecondaire)),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final m in motifs)
                  ChoiceChip(
                    key: Key('motif-choix-${m.id}'),
                    label: Text(l.libelleMotif(m)),
                    selected: _motif == m.id,
                    onSelected: (v) => setState(() => _motif = v ? m.id : null),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              key: const Key('motif-texte'),
              controller: _texte,
              decoration: InputDecoration(labelText: l.precision, isDense: true),
              onChanged: (_) => setState(() {}),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l.actionAnnuler)),
        FilledButton(
          key: const Key('motif-valider'),
          onPressed: ok ? () => Navigator.of(context).pop((motifId: _motif, texte: _texte.text)) : null,
          child: Text(l.actionConfirmer),
        ),
      ],
    );
  }
}

/// Bouton « ↩ Retour arrière » (toutes les étapes, motif obligatoire).
class BoutonRetour extends ConsumerWidget {
  const BoutonRetour({super.key, required this.pieceId, this.texte = false});
  final String pieceId;

  /// Avec son nom (fiche de la pièce), au lieu de la flèche seule.
  final bool texte;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    const icone = Icon(Icons.undo, color: AppColors.orange);
    Future<void> reculer() async {
      final m = await choisirMotif(context, type: TypeMotif.retour, titre: l.retourArriere);
      if (m == null || !context.mounted) return;
      await reculerPiece(context, ref, pieceId, m);
    }

    return texte
        ? TextButton.icon(key: Key('fiche-retour-$pieceId'), onPressed: reculer, icon: icone, label: Text(l.retourArriere))
        : IconButton(key: Key('retour-$pieceId'), tooltip: l.retourArriere, icon: icone, onPressed: reculer);
  }
}

/// Carte d'une pièce dans une liste d'étape : numéro, désignation, client, quantité, délai, priorité.
class LignePiece extends StatelessWidget {
  const LignePiece({super.key, required this.p, this.actions = const [], this.sousTitre, this.onTap});
  final PieceSuivi p;
  final List<Widget> actions;
  final Widget? sousTitre;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final boutons = [
      // Pas de 2e bouton plan quand l'étape affiche déjà « Plan · indice X » (Préparation).
      if (!actions.any((a) => a is BoutonPlan)) BoutonPlan(pieceId: p.piece.id, compact: true),
      for (final a in actions) ...[if (a is! SizedBox) const SizedBox(width: 6), a],
    ];
    return LayoutBuilder(
      builder: (context, c) {
        // Panneau étroit : les boutons passent sous le texte, qui garde toute la largeur.
        final etroit = c.maxWidth < 560 && actions.isNotEmpty;
        return ListTile(
          key: Key('piece-${p.piece.id}'),
          onTap: onTap ?? () => ouvrirFichePiece(context, p),
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          title: Wrap(
            spacing: 10,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                p.numero,
                style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.bleuNuit, fontFamily: AppFonts.latin),
              ),
              Text(p.piece.designation, style: const TextStyle(fontWeight: FontWeight.w600)),
              Text('× ${p.piece.quantite}', style: const TextStyle(color: AppColors.texteSecondaire)),
            ],
          ),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Wrap(
              spacing: 10,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(nomClient(context, p.societe), style: const TextStyle(fontSize: 12)),
                TexteDelai(
                  p.delai,
                  actif: delaiSuivi(statut: p.piece.statut, etape: p.piece.etapeActuelle),
                ),
                if (p.piece.priorite != 'normale' && delaiSuivi(statut: p.piece.statut, etape: p.piece.etapeActuelle))
                  EtiquettePriorite(p.piece.priorite),
                if (p.piece.reparation)
                  Tooltip(
                    message: p.piece.etatReception ?? '',
                    child: Etiquette(
                      p.piece.etatReception == null ? l.reparation : '${l.reparation} · ${p.piece.etatReception}',
                      icone: Icons.handyman,
                      fond: AppColors.alerteFond,
                      couleur: AppColors.orange,
                    ),
                  )
                else if (p.matiereClient)
                  Etiquette(l.matiereClientCourt, fond: AppColors.neutreFond, couleur: AppColors.neutreTexte),
                if (p.piece.tempsNonSaisi) Etiquette(l.tempsNonSaisi, fond: AppColors.alerteFond, couleur: AppColors.alerteTexte),
                ?sousTitre,
                if (etroit)
                  SizedBox(
                    width: double.infinity,
                    child: Wrap(
                      alignment: WrapAlignment.end,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      runSpacing: 4,
                      children: boutons,
                    ),
                  ),
              ],
            ),
          ),
          // Boutons à droite, espacés régulièrement et centrés verticalement : la même
          // action tombe au même endroit d'une ligne à l'autre.
          trailing: etroit ? null : Row(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.center, children: boutons),
        );
      },
    );
  }
}

/// Fiche pièce : informations + historique complet (qui, quoi, quand).
Future<void> ouvrirFichePiece(BuildContext context, PieceSuivi p) => showDialog<void>(
  context: context,
  builder: (_) => FichePiece(p: p),
);

final _historiqueProvider = StreamProvider.family<List<EvenementPiece>, String>(
  (ref, id) => ref.watch(suiviRepoProvider).surveillerHistorique(id),
);
final _pieceProvider = StreamProvider.autoDispose.family<PieceSuivi?, String>(
  (ref, id) => ref.watch(suiviRepoProvider).surveillerPiece(id),
);
final _matiereProvider = StreamProvider.family<List<Achat>, String>((ref, id) => ref.watch(suiviRepoProvider).surveillerMatierePiece(id));
final _tempsProvider = FutureProvider.family<EstimeReel, String>((ref, id) => ref.watch(performanceRepoProvider).estimeReel(id));

class FichePiece extends ConsumerWidget {
  const FichePiece({super.key, required PieceSuivi p}) : _ouverte = p;

  static final _reculables = {
    for (final e in [
      EtapeCode.ingenieur,
      EtapeCode.achats,
      EtapeCode.fabrication,
      EtapeCode.controle,
      EtapeCode.tarification,
      EtapeCode.livraison,
    ])
      e.name,
  };

  /// Pièce telle qu'elle était à l'ouverture ; la fiche suit ensuite les changements.
  final PieceSuivi _ouverte;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final p = ref.watch(_pieceProvider(_ouverte.piece.id)).value ?? _ouverte;
    final etapes = ref.watch(etapesParCodeProvider);
    final evts = ref.watch(_historiqueProvider(p.piece.id)).value ?? const [];
    final temps = ref.watch(_tempsProvider(p.piece.id)).value;
    final matiere = ref.watch(_matiereProvider(p.piece.id)).value ?? const <Achat>[];
    String unite(String u) => switch (u) {
      'kg' => l.uniteKg,
      'm' => l.uniteM,
      'piece' => l.unitePiece,
      _ => u,
    };
    String qte(Achat a) => '${a.quantite.toStringAsFixed(3).replaceFirst(RegExp(r'\.?0+$'), '').replaceAll('.', ',')} ${unite(a.unite)}';
    final format = DateFormat.yMMMd(Localizations.localeOf(context).languageCode).add_Hm();
    return AlertDialog(
      title: Row(
        children: [
          Expanded(child: Text('${p.numero} · ${p.piece.designation}')),
          if (peutConfirmer(ref, EtapeCode.achats) && !p.matiereClient) ...[
            TextButton.icon(
              key: Key('reste-stock-${p.piece.id}'),
              onPressed: () => showDialog<void>(
                context: context,
                builder: (_) => ResteEnStockDialog(pieceId: p.piece.id, numero: p.numero, matiereId: p.piece.matiereId),
              ),
              icon: const Icon(Icons.warehouse_outlined, size: 18),
              label: Text(l.mettreResteEnStock),
            ),
            const SizedBox(width: 6),
          ],
          BoutonPlan(pieceId: p.piece.id, ajout: true),
          const SizedBox(width: 10),
          EtiquetteEtape(p.piece.etapeActuelle),
        ],
      ),
      content: SizedBox(
        width: 680,
        height: 520,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              spacing: 18,
              runSpacing: 8,
              children: [
                _Info(l.societe, nomClient(context, p.societe)),
                _Info(l.quantite, '${p.piece.quantite}'),
                _Info(l.quantiteFaite, '${p.piece.quantiteFaite}'),
                _Info(l.quantiteAcceptee, '${p.piece.quantiteAcceptee}'),
                _Info(l.quantiteLivree, '${p.piece.quantiteLivree}'),
                _Info(l.delai, dateCourte(context, p.delai)),
                if (p.piece.reference != null) _Info(l.reference, p.piece.reference!),
                if (p.piece.brut != null) _Info(l.brut, p.piece.brut!),
                if (matiere.isNotEmpty)
                  _Info(
                    l.matiere,
                    [
                      for (final a in matiere)
                        a.origine == 'stock'
                            ? l.achatDetailStock(qte(a))
                            : '${l.achatDetailAchat(qte(a))}${a.fournisseur == null ? '' : ' (${a.fournisseur})'}',
                    ].join(' · '),
                  ),
                if (temps?.minutesEstimees != null) _Info(l.tempsEstime, formatDuree(Duration(minutes: temps!.minutesEstimees!.round()))),
                if (temps != null && temps.minutesReelles > 0)
                  _Info(l.tempsReel, formatDuree(Duration(minutes: temps.minutesReelles.round()))),
                if (temps?.ecartPct != null && temps!.minutesReelles > 0)
                  _Info(
                    l.ecartEstime,
                    '${temps.ecartPct! >= 0 ? '+' : ''}${temps.ecartPct!.toStringAsFixed(0)} %',
                    couleur: temps.ecartPct! > 10 ? AppColors.rouge : (temps.ecartPct! < -10 ? AppColors.vert : null),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            FichiersPiece(pieceId: p.piece.id),
            const SizedBox(height: 14),
            Text(
              l.historique,
              style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.bleuNuit),
            ),
            const SizedBox(height: 6),
            Expanded(
              child: evts.isEmpty
                  ? Align(
                      alignment: AlignmentDirectional.topStart,
                      child: Text(l.historiqueVide, style: const TextStyle(color: AppColors.texteSecondaire)),
                    )
                  : Card(
                      child: ListView.separated(
                        itemCount: evts.length,
                        separatorBuilder: (_, _) => const Divider(),
                        itemBuilder: (_, i) {
                          final h = evts[i].historique;
                          final retour = h.type == 'retour';
                          return ListTile(
                            dense: true,
                            leading: Icon(
                              retour ? Icons.undo : Icons.check_circle_outline,
                              color: retour ? AppColors.orange : AppColors.vert,
                              size: 20,
                            ),
                            title: Text('${_libelleAction(context, l, etapes, h)}${_precision(context, h)}'),
                            subtitle: Text(
                              '${format.format(h.horodatage.toLocal())} · ${evts[i].auteur ?? l.systeme}'
                              '${h.motif != null && h.motif!.length < 40 && !h.motif!.contains('-') ? ' · ${h.motif}' : ''}',
                            ),
                          );
                        },
                      ),
                    ),
            ),
          ],
        ),
      ),
      actions: [
        // En Fabrication, aucune liste n'a la flèche ↩ : elle est ici, comme à toutes les étapes.
        if (p.piece.statut == 'active' && _reculables.contains(p.piece.etapeActuelle) && peutReculer(ref, p.piece.etapeActuelle))
          BoutonRetour(pieceId: p.piece.id, texte: true),
        BoutonDelai(p: p, texte: true),
        BoutonAllerA(pieceId: p.piece.id, texte: true),
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l.actionFermer)),
      ],
    );
  }

  /// « : 12 janv. 2027 → 20 janv. 2027 » quand l'événement a changé le délai ;
  /// « · Fin 28/12 14:30 » pour un temps saisi au bureau.
  static String _precision(BuildContext context, Historique h) {
    if (h.action == 'pointage_bureau' && h.details != null) {
      try {
        final d = jsonDecode(h.details!) as Map<String, dynamic>;
        final heure = DateTime.parse('${d['heure']}').toLocal();
        final f = DateFormat('dd/MM HH:mm', Localizations.localeOf(context).languageCode);
        return ' · ${libellePointage(context.l10n, '${d['type']}')} ${ltr(f.format(heure))}';
      } on FormatException {
        return '';
      }
    }
    if (h.action == 'commentaire' && h.details != null) {
      try {
        return ' : ${(jsonDecode(h.details!) as Map<String, dynamic>)['texte']}';
      } on FormatException {
        return '';
      }
    }
    if (h.action != 'commande_modifiee' || h.details == null) return '';
    try {
      final d = (jsonDecode(h.details!) as Map<String, dynamic>)['delai'];
      if (d is! Map) return '';
      String date(Object? v) => v is String ? dateCourte(context, DateTime.parse(v)) : context.l10n.delaiDeLaCommande;
      return ' · ${context.l10n.delai} : ${date(d['avant'])} ${fleche(context)} ${date(d['apres'])}';
    } on FormatException {
      return '';
    }
  }

  static String _libelleAction(BuildContext context, AppLocalizations l, Map<String, Etape> etapes, Historique h) {
    String e(String? c) => c == null ? '' : nomEtape(l, etapes, c);
    return switch (h.action) {
      'etape_suivante' => '${e(h.etapeAvant)} ${fleche(context)} ${e(h.etapeApres)}',
      'retour_arriere' => '${l.retourArriere} : ${e(h.etapeAvant)} ${fleche(context)} ${e(h.etapeApres)}',
      'preparation' => l.actionPreparation,
      'affectation' => l.actionAffectation,
      'affectation_retouche' => l.actionAffectationRetouche,
      'fin' => l.actionFinPointage,
      'pointage_bureau' => l.actionPointageBureau,
      'pretes_suivante' => l.actionPretesSuivante,
      'stock_entree' => l.actionStockEntree,
      'stock_sortie' => l.actionStockSortie,
      'controle_conforme' => l.actionControleConforme,
      'controle_rejet' => l.actionControleRejet,
      'livraison' => l.actionLivraison,
      'plan_ajoute' => l.actionPlanAjoute,
      'plan_remplace' => l.actionPlanRemplace,
      'fichier_cao_ajoute' => l.actionFichierCaoAjoute,
      'reglage' => l.actionReglage,
      'fin_annulee' => l.actionFinAnnulee,
      'premiere_prete' => l.actionPremierePrete,
      'premiere_validee' => l.actionPremiereValidee,
      'premiere_refusee' => l.actionPremiereRefusee,
      'interruption_urgence' => l.actionInterruption,
      'transfert' => l.actionTransfert,
      'commentaire' => l.actionCommentaire,
      'photo_ajoutee' => l.actionPhotoAjoutee,
      'releve' => l.actionReleve,
      'probleme_signale' => l.actionProblemeSignale,
      'probleme_traite' => l.actionProblemeTraite,
      'pointage_corrige' => l.actionPointageCorrige,
      'pointage_valide' => l.actionPointageValide,
      'controle_derogation' => l.actionControleDerogation,
      'controle_rebut' => l.actionControleRebut,
      'controle_passe_100' => l.actionControle100,
      'sous_traitance_envoi' => l.actionSousTraitanceEnvoi,
      'sous_traitance_reception' => l.actionSousTraitanceReception,
      'sous_traitance_annulee' => l.actionSousTraitanceAnnulee,
      'achat_besoin' => l.histAchatBesoin,
      'achat_commande' => l.histAchatCommande,
      'achat_reception' => l.histAchatReception,
      'achat_reception_non_conforme' => l.histAchatReceptionNonConforme,
      'achat_annule' => l.histAchatAnnule,
      'bcf_cree' => l.histBcfCree,
      'lancement_complet' => l.histLancementComplet,
      'commande_modifiee' => l.histCommandeModifiee,
      'commande_annulee' => l.histCommandeAnnulee,
      'piece_annulee' => l.histPieceAnnulee,
      'ligne_ajoutee' => l.histLigneAjoutee,
      'bc_client' => l.histBcClient,
      'retour_client' => l.retourClient,
      'remise' => l.remiseBl,
      'bl_annule' => l.histBlAnnule,
      'creance_perte' => l.passerEnPerte,
      'cheque_encaisse' => l.histChequeEncaisse,
      'cheque_rejete' => l.histChequeRejete,
      'credit_impute' => l.modeCredit,
      'acompte' => l.acompte,
      'avoir' => l.modeAvoir,
      'retrait' => l.retirerDeLaFile,
      final a when a.startsWith('controle_intermediaire_') => l.actionControleIntermediaire,
      _ => h.action,
    };
  }
}

class _Info extends StatelessWidget {
  const _Info(this.libelle, this.valeur, {this.couleur});
  final String libelle;
  final String valeur;
  final Color? couleur;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(libelle, style: const TextStyle(fontSize: 11, color: AppColors.texteSecondaire)),
      Text(
        valeur,
        style: TextStyle(fontWeight: FontWeight.w700, color: couleur),
      ),
    ],
  );
}

/// Liste vide d'une étape.
class ListeVide extends StatelessWidget {
  const ListeVide(this.texte, {super.key, this.icone = Icons.check_circle_outline});
  final String texte;
  final IconData icone;

  @override
  Widget build(BuildContext context) => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icone, size: 44, color: AppColors.bordureChamp),
        const SizedBox(height: 10),
        Text(
          texte,
          textAlign: TextAlign.center,
          style: const TextStyle(color: AppColors.texteSecondaire),
        ),
      ],
    ),
  );
}

/// Libellé d'un type d'opération (types de base traduits, types de l'atelier tels quels).
/// Nom affiché d'une opération : l'opération créée d'office (« Usinage », gamme vide) est
/// traduite dans la langue de l'utilisateur (R11) ; les autres noms sont ceux saisis.
String nomOperation(AppLocalizations l, String description) =>
    description.isEmpty || description == AtelierRepository.operationParDefaut ? l.operationParDefaut : description;

String libelleNature(AppLocalizations l, String code, [List<NatureOperation> natures = const []]) => switch (code) {
  'usinage' => l.natureUsinage,
  'traitement_thermique' => l.natureTraitementThermique,
  'traitement_surface' => l.natureTraitementSurface,
  'rectification' => l.natureRectification,
  'soudure' => l.natureSoudure,
  'peinture' => l.naturePeinture,
  'montage' => l.natureMontage,
  'autre' => l.natureAutre,
  _ => natures.where((n) => n.code == code).firstOrNull?.libelle ?? code,
};

/// Types d'opération de l'atelier (Paramètres → Types d'opération).
final naturesOperationProvider = StreamProvider<List<NatureOperation>>(
  (ref) => ref.watch(parametresRepoProvider).surveiller<Object?>(NaturesOperation.cle).map(NaturesOperation.depuisJson),
);

/// Ouvriers d'une machine, reconnaissables d'un coup d'œil : icône personne et couleur à part
/// (la machine garde son icône et le bleu nuit). [actif] : celui qui travaille, en gras, le premier.
class NomsOuvriers extends StatelessWidget {
  const NomsOuvriers(this.noms, {super.key, this.actif, this.max = 3, this.taille = 12, this.lignes = 2});
  final List<String> noms;
  final String? actif;

  /// Au-delà : « +2 » (tous les noms dans l'info-bulle).
  final int max;
  final double taille;
  final int lignes;

  @override
  Widget build(BuildContext context) {
    final tous = [?actif, ...noms.where((n) => n != actif)];
    if (tous.isEmpty) {
      return Text(
        context.l10n.aucunOuvrierMachine,
        style: TextStyle(fontSize: taille, color: AppColors.orange),
      );
    }
    final montres = tous.take(max).toList();
    final ligne = Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(Icons.person, size: taille + 4, color: AppColors.ouvrier),
        const SizedBox(width: 4),
        Flexible(
          child: Text.rich(
            TextSpan(
              children: [
                for (final (i, n) in montres.indexed)
                  TextSpan(
                    text: i == 0 ? n : ' · $n',
                    style: TextStyle(fontWeight: n == actif ? FontWeight.w700 : FontWeight.w500),
                  ),
                if (tous.length > max) TextSpan(text: ' ${ltr('+${tous.length - max}')}'),
              ],
            ),
            maxLines: lignes,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: taille, color: AppColors.ouvrier),
          ),
        ),
      ],
    );
    return tous.length > max ? Tooltip(message: tous.join('\n'), child: ligne) : ligne;
  }
}

/// Une machine avec ses ouvriers dessous (listes de choix).
class MachineEtOuvriers extends StatelessWidget {
  const MachineEtOuvriers({
    super.key,
    required this.machine,
    required this.ouvriers,
    this.icone = Icons.precision_manufacturing_outlined,
    this.couleurIcone = AppColors.bleuNuit,
  });
  final String machine;
  final List<String> ouvriers;
  final IconData icone;
  final Color couleurIcone;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(icone, size: 18, color: couleurIcone),
      const SizedBox(width: 8),
      Flexible(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              machine,
              maxLines: 2, // « Centre 3 - DMG DMU 50 (5 axes) » en entier
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.bleuNuit),
            ),
            NomsOuvriers(ouvriers, max: 2),
          ],
        ),
      ),
    ],
  );
}
