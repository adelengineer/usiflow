// Jeu 3 (2026-12-17) — cas 6 : une pièce passe du tour (Op.10) à la fraiseuse (Op.20) en
// chevauchement, avec la matière prise d'un reste d'une commande précédente + un achat.
// Cas 5 (réimpression de fiche) à la fin.
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:usiflow/data/repositories/commandes_repository.dart';
import 'package:usiflow/data/repositories/historique_repository.dart';
import 'package:usiflow/data/repositories/stock_repository.dart';

import 'atelier_simule_test.dart' show Atelier, ouv;

void main() {
  late Atelier w;
  setUp(() async {
    w = Atelier();
    await w.demarrer();
  });
  tearDown(() => w.arreter());

  Future<({String piece, String op10, String op20, String article, StockRepository stock})> preparer({int quantite = 10}) async {
    final stock = StockRepository(w.s.db, w.s.historique, horloge: w.s.horloge);
    final article = await stock.enregistrer(dimension: 'C45 rond Ø50', unite: 'm', acteur: w.resp);
    // Reste d'une commande précédente : 1,2 m remis au magasin.
    await stock.entree(article, quantite: 1.2, origine: 'reste', note: 'reste CMD précédente', acteur: w.resp);
    final id = await w.commandes.creer(
      SaisieCommande(
        clientId: w.clientId,
        delai: DateTime.utc(2027, 1, 10),
        matiereClient: false,
        lignes: [SaisieLigne(designation: 'Bride', quantite: quantite)],
      ),
      acteur: w.resp,
      surServeur: true,
    );
    final p = (await w.commandes.pieces(id)).single.id;
    await w.flux.avancer(p, acteur: w.resp);
    await w.flux.definirPreparation(
      p,
      operations: const [(description: 'Tournage', typeMachine: 'Tour CN'), (description: 'Fraisage', typeMachine: 'Tour CN')],
      brut: 'Ø50 × 1,5 m',
      acteur: w.resp,
    );
    await w.flux.avancer(p, acteur: w.resp);
    // Stock + achat : 1 m du reste, 0,5 m acheté.
    await w.flux.confirmerAchat(p, quantite: 0.5, unite: 'm', quantiteStock: 1.0, articleStockId: article, fournisseur: 'Métal Blida', acteur: w.resp);
    final ops = await w.flux.operations(p);
    return (piece: p, op10: ops[0].id, op20: ops[1].id, article: article, stock: stock);
  }

  test('J3-6a chevauchement Op.10 → Op.20 avec deux téléphones hors ligne', () async {
    final x = await preparer();
    final out = StringBuffer();
    out.writeln('après Achats : étape=${(await w.flux.piece(x.piece)).etapeActuelle} stock dispo=${await x.stock.disponible(x.article)} m');
    final a10 = await w.atelier.affecter(pieceId: x.piece, machineId: w.machines['T1']!, ouvrierId: w.ouvriers['Karim']!, operationId: x.op10, acteur: w.resp);
    Object? e20;
    String? a20;
    try {
      a20 = await w.atelier.affecter(pieceId: x.piece, machineId: w.machines['F1']!, ouvrierId: w.ouvriers['Yacine']!, operationId: x.op20, acteur: w.resp);
    } catch (e) {
      e20 = e;
    }
    out.writeln('Op.20 affectée pendant Op.10 en file : ${a20 != null} ${e20 ?? ''}');
    final tk = await w.appareil('tel-karim', 'telephone');
    final ty = await w.appareil('tel-yacine', 'telephone');
    // Réseau coupé. Karim tourne 6 pièces et les passe ; Yacine fraise… 8 (plus que tourné).
    await tk.atelier.debut(a10, acteur: ouv(w, 'Karim', tk));
    w.avancer(const Duration(hours: 1));
    if (a20 != null) {
      await ty.atelier.debut(a20, acteur: ouv(w, 'Yacine', ty));
      w.avancer(const Duration(hours: 1));
      Object? e;
      try {
        await ty.atelier.fin(a20, quantite: 8, acteur: ouv(w, 'Yacine', ty));
      } catch (err) {
        e = err;
      }
      out.writeln('FIN Op.20 de 8 hors ligne (Op.10 : 0 fini sur ce téléphone) : ${e ?? 'acceptée'}');
    }
    await tk.atelier.fin(a10, quantite: 10, acteur: ouv(w, 'Karim', tk));
    await w.toutSynchroniser();
    final p = await w.flux.piece(x.piece);
    final ops = await w.flux.operations(x.piece);
    final alertes = await w.s.db.select(w.s.db.notificationsAtelier).get();
    out.writeln('Serveur : étape=${p.etapeActuelle} faite=${p.quantiteFaite} ops=${ops.map((o) => '${o.description}:${o.statut}')} '
        'alertes=${alertes.map((a) => a.texte ?? a.type)}');
    // ignore: avoid_print
    print('J3-6a\n$out');
  });

  test('J3-6c Op.10 : 2 rebuts ; Op.20 déclare quand même 10 (en ligne)', () async {
    final x = await preparer();
    final a10 = await w.atelier.affecter(pieceId: x.piece, machineId: w.machines['T1']!, ouvrierId: w.ouvriers['Karim']!, operationId: x.op10, acteur: w.resp);
    final a20 = await w.atelier.affecter(pieceId: x.piece, machineId: w.machines['F1']!, ouvrierId: w.ouvriers['Yacine']!, operationId: x.op20, acteur: w.resp);
    final k = Acteur(utilisateurId: w.ouvriers['Karim'], appareilId: 'srv');
    final y = Acteur(utilisateurId: w.ouvriers['Yacine'], appareilId: 'srv');
    await w.atelier.debut(a10, acteur: k);
    await w.atelier.debut(a20, acteur: y);
    w.avancer(const Duration(hours: 1));
    Object? e;
    try {
      await w.atelier.fin(a20, quantite: 10, acteur: y);
    } catch (err) {
      e = err;
    }
    await w.atelier.fin(a10, quantite: 8, rebut: 2, motifRebut: 'cote', acteur: k);
    final p = await w.flux.piece(x.piece);
    final ops = await w.flux.operations(x.piece);
    // ignore: avoid_print
    print('J3-6c FIN Op.20 = 10 avant la fin d’Op.10 : ${e ?? 'acceptée'} ; ensuite Op.10 = 8 bonnes + 2 rebuts → '
        'étape=${p.etapeActuelle} faite=${p.quantiteFaite} ops=${ops.map((o) => '${o.description}:${o.statut}')}');
    // Karim refait les 2 pièces au tour : Op.20 n'a jamais vu ces 2 pièces.
    final reste = await w.atelier.aAffecter(x.piece, operationId: x.op10);
    String? r10;
    try {
      r10 = await w.atelier.affecter(pieceId: x.piece, machineId: w.machines['T1']!, ouvrierId: w.ouvriers['Karim']!, operationId: x.op10, acteur: w.resp);
    } catch (err) {
      // ignore: avoid_print
      print('J3-6c ré-affectation Op.10 : $err (reste=${reste?.reste})');
    }
    if (r10 != null) {
      await w.atelier.debut(r10, acteur: k);
      await w.atelier.fin(r10, quantite: 2, acteur: k);
    }
    final p2 = await w.flux.piece(x.piece);
    final ops2 = await w.flux.operations(x.piece);
    // ignore: avoid_print
    print('J3-6c après les 2 refaites au tour : étape=${p2.etapeActuelle} ops=${ops2.map((o) => '${o.description}:${o.statut}')}');
  });

  test('J3-6b retour arrière en Achats pendant que le tour travaille : stock et affectation', () async {
    final x = await preparer();
    final a10 = await w.atelier.affecter(pieceId: x.piece, machineId: w.machines['T1']!, ouvrierId: w.ouvriers['Karim']!, operationId: x.op10, acteur: w.resp);
    final tk = await w.appareil('tel-karim', 'telephone');
    await tk.atelier.debut(a10, acteur: ouv(w, 'Karim', tk));
    await tk.synchro();
    final avant = await x.stock.disponible(x.article);
    await w.flux.reculer(x.piece, motifTexte: 'mauvaise matière', acteur: w.resp);
    final apres = await x.stock.disponible(x.article);
    final aff = await (w.s.db.select(w.s.db.affectations)..where((a) => a.id.equals(a10))).getSingle();
    // Le téléphone (hors ligne) finit quand même ses pièces.
    w.avancer(const Duration(hours: 1));
    await tk.atelier.fin(a10, quantite: 10, acteur: ouv(w, 'Karim', tk));
    await w.toutSynchroniser();
    final p = await w.flux.piece(x.piece);
    final alertes = await w.s.db.select(w.s.db.notificationsAtelier).get();
    final achats = await (w.s.db.select(w.s.db.achats)..where((a) => a.pieceId.equals(x.piece))).get();
    // ignore: avoid_print
    print('J3-6b stock avant=$avant après retour=$apres ; affectation en cours après retour=${aff.statut} ; '
        'après FIN du téléphone : étape=${p.etapeActuelle} faite=${p.quantiteFaite} achats=${achats.map((a) => a.statut)} alertes=${alertes.map((a) => a.texte ?? a.type)}');
  });

  test('J3-5 fiche suiveuse : imprimante en panne puis réimpression → une seule fiche en attente', () async {
    final p = await w.pieceEnFabrication(quantite: 3);
    final a = await w.atelier.affecter(pieceId: p, machineId: w.machines['T1']!, ouvrierId: w.ouvriers['Karim']!, acteur: w.resp);
    final travail = (await w.atelier.surveillerFiles().first).expand((f) => f.travaux).where((t) => t.affectation.id == a).toList();
    await w.atelier.enregistrerImpressions(travail, acteur: w.resp); // « envoyée » mais pas sortie
    await w.atelier.enregistrerImpressions(travail, acteur: w.resp); // réimpression
    final enAttente = await w.atelier.surveillerFichesEnAttente().first;
    final fiches = await w.s.db.select(w.s.db.fichesImprimees).get();
    expect(enAttente, {a});
    expect(fiches.where((f) => f.statut == 'en_attente'), hasLength(1));
    await w.atelier.saisirFiche(a, debut: w.s.horloge.maintenant(), fin: w.s.horloge.maintenant().add(const Duration(hours: 1)), quantite: 3, acteur: w.resp);
    expect(await w.atelier.surveillerFichesEnAttente().first, isEmpty);
    expect((await w.flux.piece(p)).etapeActuelle, 'controle');
  });
}
