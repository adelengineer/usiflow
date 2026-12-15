import 'package:material_ui/material_ui.dart';

import '../data/db/database.dart' show Etape, Motif;
import '../data/repositories/listes_repository.dart' show TypeMotif;
import '../domain/etapes.dart';
import '../domain/permissions.dart';
import 'app_localizations.dart';

export 'app_localizations.dart';

/// Langues de l'interface (choix par utilisateur, § 5).
const languesSupportees = [Locale('fr'), Locale('ar'), Locale('en')];

extension ContexteL10n on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}

/// Traductions des codes stables stockés en base (étapes, rôles, motifs…).
/// Un libellé saisi par l'atelier a toujours priorité sur la traduction.
extension LibellesMetier on AppLocalizations {
  String etape(EtapeCode e) => switch (e) {
        EtapeCode.commande => etapeCommande,
        EtapeCode.ingenieur => etapeIngenieur,
        EtapeCode.achats => etapeAchats,
        EtapeCode.fabrication => etapeFabrication,
        EtapeCode.controle => etapeControle,
        EtapeCode.tarification => etapeTarification,
        EtapeCode.livraison => etapeLivraison,
        EtapeCode.paiement => etapePaiement,
        EtapeCode.archive => etapeArchive,
      };

  String modeleRole(ModeleRole m) => switch (m) {
        ModeleRole.responsable => roleResponsable,
        ModeleRole.ingenieur => roleIngenieur,
        ModeleRole.achats => roleAchats,
        ModeleRole.ouvrier => roleOuvrier,
        ModeleRole.controle => roleControle,
        ModeleRole.facturation => roleFacturation,
        ModeleRole.livraison => roleLivraison,
      };

  /// Nom affiché d'un rôle : nom libre s'il existe, sinon nom traduit du modèle.
  String libelleRole({String? nom, String? modele}) {
    if (nom != null && nom.trim().isNotEmpty) return nom;
    final m = ModeleRole.depuisCode(modele);
    return m == null ? '—' : modeleRole(m);
  }

  String droit(Droit d) => switch (d) {
        Droit.admin => droitAdmin,
        Droit.voirPrix => droitVoirPrix,
        Droit.voirClients => droitVoirClients,
        Droit.affecter => droitAffecter,
        Droit.retourArriere => droitRetourArriere,
        Droit.parametres => droitParametres,
      };

  String? motifCode(String code) => switch (code) {
        'panne' => motifPanne,
        'manque_matiere' => motifManqueMatiere,
        'reglage' => motifReglage,
        'attente_controle' => motifAttenteControle,
        'pause' => motifPause,
        'coupure' => motifCoupure,
        'attente_ingenieur' => motifAttenteIngenieur,
        'cote_hors_tolerance' => motifCoteHorsTolerance,
        'etat_surface' => motifEtatSurface,
        'confirme_par_erreur' => motifConfirmeParErreur,
        'erreur_saisie' => motifErreurSaisie,
        'demande_client' => motifDemandeClient,
        'autre' => motifAutre,
        _ => null,
      };

  String? priorite(String code) => switch (code) {
        'urgente' => prioriteUrgente,
        'normale' => prioriteNormale,
        'basse' => prioriteBasse,
        _ => null,
      };

  String nomLangue(String code) => switch (code) {
        'ar' => langueAr,
        'en' => langueEn,
        _ => langueFr,
      };

  /// Nom affiché d'une étape : nom choisi par l'atelier, sinon nom traduit.
  String libelleEtape(Etape e) {
    final perso = e.nom;
    if (perso != null && perso.isNotEmpty) return perso;
    final code = EtapeCode.depuisCode(e.code);
    return code == null ? e.code : etape(code);
  }

  String libelleMotif(Motif m) => m.libelle ?? (m.code == null ? '' : motifCode(m.code!) ?? m.code!);

  String typeMotif(TypeMotif t) => switch (t) {
        TypeMotif.pause => typeMotifPause,
        TypeMotif.rejet => typeMotifRejet,
        TypeMotif.retour => typeMotifRetour,
        TypeMotif.annulation => typeMotifAnnulation,
      };
}
