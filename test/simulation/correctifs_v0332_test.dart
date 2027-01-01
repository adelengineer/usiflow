// v0.3.32 : tests des correctifs R4–R12 du jeu 2 de la simulation d'atelier (2026-12-17).
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:usiflow/core/sauvegarde/sauvegarde_service.dart';
import 'package:usiflow/data/repositories/atelier_repository.dart';
import 'package:usiflow/core/util/horloge.dart';
import 'package:usiflow/data/repositories/historique_repository.dart';
import 'package:usiflow/domain/etapes.dart';
import 'package:usiflow/domain/permissions.dart';
import 'package:material_ui/material_ui.dart' show Locale;
import 'package:usiflow/l10n/app_localizations.dart';
import 'package:usiflow/features/production/commun_production.dart' show nomOperation;
import 'package:usiflow/network/appairage.dart';
import 'package:usiflow/network/envoi.dart';

import '../helpers.dart';
import 'atelier_simule_test.dart' show Atelier;

/// Pièce de [w] amenée jusqu'à un BL de [quantite] pièces à [prix] DA (fait sur le Serveur).
Future<String> blServeur(Atelier w, {int quantite = 2, double prix = 5000}) async {
  final p = await w.pieceEnFabrication(quantite: quantite);
  final a = await w.atelier.affecter(pieceId: p, machineId: w.machines['T1']!, ouvrierId: w.ouvriers['Karim']!, acteur: w.resp);
  await w.atelier.saisirFiche(
    a,
    debut: w.s.horloge.maintenant().subtract(const Duration(hours: 1)),
    fin: w.s.horloge.maintenant(),
    quantite: quantite,
    acteur: w.resp,
  );
  await w.flux.enregistrerControle(p, quantiteControlee: quantite, acteur: w.resp);
  while ((await w.flux.piece(p)).etapeActuelle == 'controle') {
    await w.flux.avancer(p, acteur: w.resp);
  }
  await w.flux.fixerPrix(p, prixUnitaire: prix, acteur: w.resp);
  while ((await w.flux.piece(p)).etapeActuelle != 'livraison') {
    await w.flux.avancer(p, acteur: w.resp);
  }
  await w.livraisons.creerBl(clientId: w.clientId, quantites: {p: quantite}, surServeur: true, acteur: w.resp);
  return (await w.s.db.select(w.s.db.livraisons).get()).last.id;
}

void main() {
  group('Serveur', () {
    late Atelier w;
    setUp(() async {
      w = Atelier();
      await w.demarrer();
    });
    tearDown(() => w.arreter());

    test('R7 un ouvrier connecté sur un poste client encaisse un BL → refusé par le Serveur, le bureau est prévenu', () async {
      final bl = await blServeur(w);
      final poste = await w.appareil('poste-atelier', 'poste_client');
      // Karim (rôle Ouvrier) se connecte sur le poste : la session est notée comme dans l'application.
      await poste.db.ecrireEtat('utilisateur_session', w.ouvriers['Karim']!);
      await poste.encaissements.enregistrer(
        livraisonId: bl,
        montant: 10000,
        mode: 'especes',
        acteur: Acteur(utilisateurId: w.ouvriers['Karim'], appareilId: 'poste-atelier'),
      );
      await w.toutSynchroniser();
      expect(await w.encaissements.payeBl(bl), 0, reason: 'le Serveur n’a rien encaissé');
      expect(await poste.encaissements.payeBl(bl), 0, reason: 'le paiement est annulé sur le poste aussi');
      expect(await poste.enAttente(), 0, reason: 'rien ne reste bloqué dans la file');
      final alertes = await w.s.db.select(w.s.db.notificationsAtelier).get();
      expect(alertes.map((a) => a.texte), contains('droits_refuses:paiement|Karim'));

      // Le responsable, sur le même poste : accepté.
      await poste.db.ecrireEtat('utilisateur_session', w.resp.utilisateurId!);
      await poste.encaissements.enregistrer(
        livraisonId: bl,
        montant: 10000,
        mode: 'especes',
        acteur: Acteur(utilisateurId: w.resp.utilisateurId, appareilId: 'poste-atelier'),
      );
      await w.toutSynchroniser();
      expect(await w.encaissements.payeBl(bl), 10000);
    });

    test('R7 prix changé sur un BL depuis un poste par quelqu’un sans droit Tarification → refusé', () async {
      final bl = await blServeur(w);
      final poste = await w.appareil('poste-atelier', 'poste_client');
      await poste.db.ecrireEtat('utilisateur_session', w.ouvriers['Yacine']!);
      await poste.db.customStatement(
        "UPDATE livraison_ligne SET prix_unitaire = 1, updated_at = '2030-01-01T00:00:00.000Z' WHERE livraison_id = ?",
        [bl],
      );
      await w.toutSynchroniser();
      final ligne = (await w.s.db.select(w.s.db.livraisonLignes).get()).single;
      expect(ligne.prixUnitaire, 5000, reason: 'le prix du Serveur est gardé');
      final locale = (await poste.db.select(poste.db.livraisonLignes).get()).single;
      expect(locale.prixUnitaire, 5000, reason: 'le poste reprend le prix du Serveur');
    });

    test('R7 file écrite avant la mise à jour (utilisateur inconnu) : acceptée comme avant', () async {
      final bl = await blServeur(w);
      final poste = await w.appareil('poste-caisse', 'poste_client');
      await poste.encaissements.enregistrer(
        livraisonId: bl,
        montant: 4000,
        mode: 'especes',
        acteur: const Acteur(appareilId: 'poste-caisse'),
      );
      await w.toutSynchroniser();
      expect(await w.encaissements.payeBl(bl), 4000);
    });

    test('R12 total de BL arrondi au centime (pas de 6 172 838,999999997)', () async {
      final bl = await blServeur(w, quantite: 3, prix: 2057612.9999999999);
      final total = await w.encaissements.montantBl(bl);
      expect(total, (total * 100).roundToDouble() / 100);
      final b = (await w.livraisons.surveillerBons().first).firstWhere((x) => x.livraison.id == bl);
      expect(b.montant, (b.montant * 100).roundToDouble() / 100);
      expect(b.brut, 6172839.0);
    });

    test('R9 le téléphone reçoit le PIN des ouvriers de ses machines, pas celui du responsable', () async {
      final tel = await w.appareil('tel-karim', 'telephone');
      final users = {for (final u in await tel.db.select(tel.db.utilisateurs).get()) u.id: u};
      expect(users[w.ouvriers['Karim']]?.pinHash, isNotNull);
      expect(users[w.resp.utilisateurId]?.pinHash, isNull);
      expect(users.values.every((u) => u.motDePasseHash == null), isTrue);
    });

    test('R8 après 5 codes faux le code d’appairage est annulé', () {
      final a = GestionAppairage(horloge: const HorlogeSysteme());
      final code = a.generer().code;
      for (var i = 0; i < GestionAppairage.essaisMax; i++) {
        expect(a.consommer('000000' == code ? '111111' : '000000'), isFalse);
      }
      expect(a.consommer(code), isFalse, reason: 'le vrai code ne marche plus : il faut en afficher un nouveau');
      final nouveau = a.generer().code;
      expect(a.consommer(nouveau), isTrue);
    });
  });

  test('R5 une sauvegarde coupée pendant l’écriture est reconnue comme abîmée', () async {
    final tmp = await Directory.systemTemp.createTemp('usiflow-r5');
    try {
      final c = await Contexte.creer();
      await c.creerAdmin();
      final bonne = File('${tmp.path}/bonne.db');
      await c.db.customStatement("VACUUM INTO '${bonne.path}'");
      await c.db.close();
      expect(SauvegardeService.estIntacte(bonne), isTrue);
      final octets = await bonne.readAsBytes();
      final coupee = File('${tmp.path}/coupee.db')..writeAsBytesSync(octets.sublist(0, octets.length ~/ 3));
      expect(SauvegardeService.estIntacte(coupee), isFalse);
      expect(SauvegardeService.estIntacte(File('${tmp.path}/absente.db')), isFalse);
    } finally {
      await tmp.delete(recursive: true);
    }
  });

  test('R11 l’opération créée d’office est traduite à l’affichage', () async {
    final ar = await AppLocalizations.delegate.load(const Locale('ar'));
    final fr = await AppLocalizations.delegate.load(const Locale('fr'));
    expect(nomOperation(ar, AtelierRepository.operationParDefaut), 'تشغيل');
    expect(nomOperation(fr, AtelierRepository.operationParDefaut), 'Usinage');
    expect(nomOperation(ar, 'Fraisage rainure'), 'Fraisage rainure');
  });

  test('R7 règles : qui peut quoi', () {
    expect(DroitsEnvoi.autorise('paiement', const Permissions()), isFalse);
    expect(DroitsEnvoi.autorise('paiement', Permissions.tout), isTrue);
    expect(
      DroitsEnvoi.autorise('prix', Permissions(etapesConfirmables: {EtapeCode.tarification}, droits: {Droit.voirPrix})),
      isTrue,
    );
    expect(DroitsEnvoi.autorise('prix', Permissions(etapesConfirmables: {EtapeCode.tarification})), isFalse);
  });
}
