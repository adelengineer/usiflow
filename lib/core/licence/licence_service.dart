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

  /// X1 — date où la licence d'un autre PC a été vue ici pour la première fois.
  static const cleTransfertDepuis = 'licence_transfert_depuis';

  /// Jours laissés pour demander le transfert de licence (base déplacée sur un nouveau PC).
  static const joursTransfert = 7;

  /// Licence d'un autre PC trouvée dans la base (X1) : pour la demande de transfert.
  Licence? licenceAutrePc;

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
    int? transfert;
    licenceAutrePc = null;
    final cle = await parametres.lire<Object>(cleLicence);
    if (cle is String && cle.isNotEmpty) {
      try {
        licence = await CodecLicence.verifier(cle, codeMachine: await codeMachine(), clePublique: clePublique);
        if (await parametres.lire<Object>(cleTransfertDepuis) != null) await parametres.ecrire(cleTransfertDepuis, null);
      } on LicenceException catch (e) {
        licence = null; // clé abîmée : retour à l'essai
        if (e.erreur == ErreurLicence.autreMachine) {
          // X1 — base venue d'un autre PC : la licence reste valable [joursTransfert] jours,
          // le temps d'envoyer la demande de transfert à l'éditeur.
          final autre = await CodecLicence.verifier(cle, codeMachine: '', clePublique: clePublique, verifierMachine: false);
          licenceAutrePc = autre;
          var depuis = DateTime.tryParse('${await parametres.lire<Object>(cleTransfertDepuis) ?? ''}');
          if (depuis == null) {
            depuis = maintenant;
            await parametres.ecrire(cleTransfertDepuis, maintenant.toIso8601String());
          }
          final d = depuis.toLocal();
          final reste =
              joursTransfert -
              DateTime(maintenant.year, maintenant.month, maintenant.day).difference(DateTime(d.year, d.month, d.day)).inDays;
          if (reste > 0) {
            licence = autre;
            transfert = reste;
          }
        }
      }
    }
    final calc = EtatLicence.calculer(
      maintenant: maintenant,
      premierDemarrage: premier.toLocal(),
      derniereDateVue: vue?.toLocal(),
      licence: licence,
    );
    final e = transfert == null
        ? calc
        : EtatLicence(
            statut: calc.statut,
            joursRestants: calc.joursRestants,
            licence: calc.licence,
            horlogeReculee: calc.horlogeReculee,
            transfertJours: transfert,
          );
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

  /// X1 — texte à envoyer à l'éditeur : ancienne licence (société, fin, ancien code) et
  /// nouveau code machine. L'éditeur renvoie une clé pour le nouveau code, même date de fin.
  Future<String?> demandeTransfert() async {
    final a = licenceAutrePc;
    if (a == null) return null;
    String j(DateTime d) => '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
    return [
      'UsiFlow — demande de transfert de licence',
      'Société : ${a.societe}',
      'Fin de la licence : ${j(a.fin)}',
      'Ancien code machine : ${a.codeMachine}',
      'Nouveau code machine : ${await codeMachine()}',
    ].join('\n');
  }

  // ------------------------------------------------------------ Mode éditeur
  File get _fichierEditeur => File('${dossierDonnees.path}${Platform.pathSeparator}$fichierEditeur');

  Future<bool> estEditeur() => _fichierEditeur.exists();

  Future<String> generer({required String codeMachine, required String societe, required DateTime fin}) async {
    final graine = base64Url.decode((await _fichierEditeur.readAsString()).trim());
    final now = horloge.maintenant().toLocal();
    return CodecLicence.signer(
      Licence(
        codeMachine: codeMachine.trim().toUpperCase(),
        societe: societe.trim(),
        fin: fin,
        emise: DateTime(now.year, now.month, now.day),
      ),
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
    transfertJours: (v['transfert'] as num?)?.toInt(),
  );
}
