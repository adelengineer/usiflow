import 'dart:convert';
import 'dart:io';

import '../../data/repositories/parametres_repository.dart';
import '../util/horloge.dart';
import 'licence.dart';

/// Licence installée sur le Serveur : état calculé, publié aux postes clients
/// (paramètre `licence_etat`, synchronisé), import de clé et mode éditeur.
class LicenceService {
  LicenceService({required this.parametres, required this.dossierDonnees, Horloge? horloge, this.clePublique = ReglesLicence.clePublique})
      : horloge = horloge ?? const HorlogeSysteme();

  /// Remplaçable uniquement dans les tests.
  final String clePublique;
  final ParametresRepository parametres;
  final Directory dossierDonnees;
  final Horloge horloge;

  static const cleLicence = 'licence';
  static const cleEtat = 'licence_etat';
  static const clePremierDemarrage = 'premier_demarrage';
  static const cleDerniereDate = 'derniere_date_vue';

  /// Fichier de l'éditeur (clé privée) : présent UNIQUEMENT sur le PC de l'éditeur.
  static const fichierEditeur = 'usiflow-editeur.key';

  String? _code;
  Future<String> codeMachine() async => _code ??= await CodeMachine.lire(dossierDonnees);

  Future<EtatLicence> etat() async {
    final maintenant = horloge.maintenant().toLocal();
    var premier = DateTime.tryParse('${await parametres.lire<Object>(clePremierDemarrage) ?? ''}');
    if (premier == null) {
      premier = maintenant;
      await parametres.ecrire(clePremierDemarrage, maintenant.toIso8601String());
    }
    final vue = DateTime.tryParse('${await parametres.lire<Object>(cleDerniereDate) ?? ''}');
    if (vue == null || maintenant.isAfter(vue)) await parametres.ecrire(cleDerniereDate, maintenant.toIso8601String());
    Licence? licence;
    final cle = await parametres.lire<Object>(cleLicence);
    if (cle is String && cle.isNotEmpty) {
      try {
        licence = await CodecLicence.verifier(cle, codeMachine: await codeMachine(), clePublique: clePublique);
      } on LicenceException {
        licence = null; // clé d'une autre machine ou abîmée : retour à l'essai
      }
    }
    final e = EtatLicence.calculer(maintenant: maintenant, premierDemarrage: premier.toLocal(), derniereDateVue: vue?.toLocal(), licence: licence);
    final json = e.toJson();
    if (jsonEncode(await parametres.lire<Object>(cleEtat)) != jsonEncode(json)) await parametres.ecrire(cleEtat, json);
    return e;
  }

  /// Vérifie puis enregistre la clé (texte ou contenu d'un fichier .lic).
  Future<Licence> installer(String cle) async {
    final l = await CodecLicence.verifier(cle, codeMachine: await codeMachine(), clePublique: clePublique);
    await parametres.ecrire(cleLicence, cle.trim());
    await etat();
    return l;
  }

  // ------------------------------------------------------------ Mode éditeur
  File get _fichierEditeur => File('${dossierDonnees.path}${Platform.pathSeparator}$fichierEditeur');

  Future<bool> estEditeur() => _fichierEditeur.exists();

  Future<String> generer({required String codeMachine, required String societe, required DateTime fin}) async {
    final graine = base64Url.decode((await _fichierEditeur.readAsString()).trim());
    final now = horloge.maintenant().toLocal();
    return CodecLicence.signer(
      Licence(codeMachine: codeMachine.trim().toUpperCase(), societe: societe.trim(), fin: fin, emise: DateTime(now.year, now.month, now.day)),
      graine,
    );
  }
}

/// État lu sur un poste client (publié par le Serveur).
EtatLicence? etatDepuisJson(Object? v) {
  if (v is! Map) return null;
  final statut = StatutLicence.values.where((s) => s.name == v['statut']).firstOrNull;
  if (statut == null) return null;
  final fin = DateTime.tryParse('${v['fin'] ?? ''}');
  return EtatLicence(
    statut: statut,
    joursRestants: (v['jours'] as num?)?.toInt() ?? 0,
    licence: fin == null ? null : Licence(codeMachine: '', societe: '${v['societe'] ?? ''}', fin: fin, emise: fin),
    horlogeReculee: v['horloge_reculee'] == true,
  );
}
