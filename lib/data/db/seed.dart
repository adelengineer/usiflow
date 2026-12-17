import 'dart:convert';

import 'package:drift/drift.dart';

import '../../core/config/app_config.dart';
import '../../domain/etapes.dart';
import '../../domain/permissions.dart';
import 'database.dart';

/// Données créées à la première ouverture de la base.
///
/// Uniquement ce que le cahier des charges fixe explicitement :
/// * les 9 étapes du flux (§ 3) ;
/// * les 7 rôles de base, modifiables (§ 2) ;
/// * les motifs de pause listés au § 4 (+ « coupure » du scénario 8) ;
/// * les 2 motifs de rejet cités en exemple au § 4 et les motifs de retour de la maquette ;
/// * les priorités Urgente / Normale / Basse (§ 5) ;
/// * les préfixes CMD / BL (§ 5).
/// Aucun taux horaire, marge ou prix par défaut (règle : la donnée vient de l'atelier).
class SeedInitial {
  SeedInitial(this.db);
  final AppDatabase db;

  static const motifsPause = ['panne', 'manque_matiere', 'reglage', 'attente_controle', 'pause', 'coupure', 'attente_ingenieur'];
  static const motifsRejet = ['cote_hors_tolerance', 'etat_surface'];
  static const motifsRetour = ['confirme_par_erreur', 'erreur_saisie', 'demande_client', 'autre'];
  static const priorites = ['urgente', 'normale', 'basse'];

  Future<void> executer() async {
    await db.batch((b) {
      var ordre = 1;
      for (final e in EtapeCode.values) {
        b.insert(
          db.etapes,
          EtapesCompanion.insert(code: e.name, ordre: ordre++, obligatoire: Value(e.verrouillee || e != EtapeCode.achats)),
        );
      }
      for (final m in ModeleRole.values) {
        b.insert(
          db.roles,
          RolesCompanion.insert(
            modele: Value(m.name),
            permissions: Value(m.permissionsParDefaut.toJson()),
            systeme: Value(m == ModeleRole.responsable),
          ),
        );
      }
      void motifs(String type, List<String> codes) {
        var i = 0;
        for (final c in codes) {
          b.insert(db.motifs, MotifsCompanion.insert(type: type, code: Value(c), ordre: Value(i++)));
        }
      }

      motifs('pause', motifsPause);
      motifs('rejet', motifsRejet);
      motifs('retour', motifsRetour);
      var rang = 1;
      for (final p in priorites) {
        b.insert(db.niveauxPriorite, NiveauxPrioriteCompanion.insert(code: p, rang: rang++));
      }
      b.insert(db.parametres, ParametresCompanion.insert(cle: 'prefixe_commande', valeur: jsonEncode(AppConfig.prefixeCommande)));
      b.insert(db.parametres, ParametresCompanion.insert(cle: 'prefixe_bl', valeur: jsonEncode(AppConfig.prefixeBonLivraison)));
      b.insert(db.parametres, ParametresCompanion.insert(cle: 'prefixe_facture', valeur: jsonEncode(AppConfig.prefixeFacture)));
      b.insert(
        db.parametres,
        ParametresCompanion.insert(cle: 'sauvegardes_conservees', valeur: jsonEncode(AppConfig.sauvegardesConservees)),
      );
    });
  }
}
