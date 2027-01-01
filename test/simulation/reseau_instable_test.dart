// Beaucoup de téléphones EN MÊME TEMPS à travers un mauvais Wi-Fi : connexions refusées,
// coupées au milieu d'une requête ou d'une réponse, lentes. Rien ne doit être perdu ni compté deux fois.
import 'dart:async';
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:usiflow/core/config/app_config.dart';
import 'package:usiflow/data/repositories/historique_repository.dart';
import 'package:usiflow/network/synchronisation.dart';

import 'atelier_simule_test.dart' show Atelier, Appareil;

/// Relais TCP qui abîme une partie des connexions.
class MauvaisReseau {
  MauvaisReseau(this.cible, this.r);
  final int cible;
  final Random r;
  late final ServerSocket _s;
  double taux = 0.4;
  int connexions = 0, abimees = 0;
  int get port => _s.port;

  Future<void> demarrer() async {
    _s = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
    _s.listen((a) => unawaited(_relayer(a)));
  }

  /// Les connexions restent ouvertes d'une requête à l'autre : chaque paquet court le risque.
  Future<void> _relayer(Socket a) async {
    connexions++;
    a.done.ignore();
    if (r.nextDouble() < taux / 2) {
      abimees++;
      return a.destroy();
    }
    final Socket b;
    try {
      b = await Socket.connect(InternetAddress.loopbackIPv4, cible);
    } on SocketException {
      return a.destroy();
    }
    b.done.ignore();
    void couper() {
      a.destroy();
      b.destroy();
    }

    void passer(Socket de, Socket vers) {
      late final StreamSubscription<List<int>> sub;
      sub = de.listen(
        (d) async {
          if (r.nextDouble() < taux / 2) {
            abimees++;
            // Une partie passe (requête ou réponse tronquée), ou tout passe puis ça coupe (réponse perdue).
            vers.add(d.sublist(0, r.nextInt(d.length + 1)));
            sub.pause();
            await Future<void>.delayed(const Duration(milliseconds: 5));
            return couper();
          }
          if (taux > 0) {
            sub.pause();
            await Future<void>.delayed(Duration(milliseconds: r.nextInt(25)));
            sub.resume();
          }
          vers.add(d);
        },
        onDone: vers.destroy,
        onError: (_) => couper(),
      );
    }

    passer(a, b);
    passer(b, a);
  }

  Future<void> arreter() => _s.close();
}

void main() {
  final n = int.parse(Platform.environment['RESEAU_TELEPHONES'] ?? '8');
  final tours = int.parse(Platform.environment['RESEAU_TOURS'] ?? '6');
  final graine = int.parse(Platform.environment['RESEAU_GRAINE'] ?? '1');
  test('$n téléphones en même temps sur un Wi-Fi qui coupe : rien de perdu, rien en double', () async {
    final r = Random(graine);
    final w = Atelier();
    await w.demarrer();
    addTearDown(w.arreter);
    final reseau = MauvaisReseau(w.http.port!, r);
    await reseau.demarrer();
    addTearDown(reseau.arreter);
    reseau.taux = 0;
    final noms = w.ouvriers.keys.toList();
    final tels = <Appareil>[for (var i = 0; i < n; i++) await w.appareil('tel-$i', 'telephone', port: reseau.port)];
    reseau.taux = 0.4;
    final faits = <String, int>{}; // affectation → quantité déclarée
    var pire = Duration.zero, descente = Duration.zero;
    for (var t = 0; t < tours; t++) {
      final lot = <(Appareil, String, String)>[];
      for (final (i, tel) in tels.indexed) {
        final ouvrier = w.ouvriers[noms[i % noms.length]]!;
        final q = 1 + r.nextInt(9);
        final p = await w.pieceEnFabrication(quantite: q, designation: 'R$t-$i');
        final a = await w.atelier.affecter(pieceId: p, machineId: w.machines.values.elementAt(i % 3), ouvrierId: ouvrier, acteur: w.resp);
        faits[a] = q;
        lot.add((tel, a, ouvrier));
      }
      // Le travail descend (en réessayant), puis chacun pointe et synchronise comme il peut.
      Future<void> unOuvrier((Appareil, String, String) x) async {
        final (tel, a, o) = x;
        final ac = Acteur(utilisateurId: o, appareilId: tel.id);
        Future<bool> recu() async => (await tel.db.customSelect("SELECT 1 FROM affectation WHERE id = '$a'").get()).isNotEmpty;
        // Une synchro déjà en cours rend la main tout de suite : on laisse passer un peu de temps.
        final attente = Stopwatch()..start();
        while (!await recu() && attente.elapsed < const Duration(seconds: 40)) {
          await tel.synchro();
          await Future<void>.delayed(const Duration(milliseconds: 50));
        }
        if (attente.elapsed > descente) descente = attente.elapsed;
        await tel.atelier.debut(a, acteur: ac);
        unawaited(tel.synchro());
        await Future<void>.delayed(Duration(milliseconds: r.nextInt(30)));
        await tel.atelier.fin(a, quantite: faits[a]!, acteur: ac);
        await tel.synchro();
      }

      // Pendant ce temps le PC lit sa file : son écran ne doit pas attendre les téléphones.
      var fini = false;
      final lecteur = () async {
        while (!fini) {
          final c = Stopwatch()..start();
          await w.atelier.surveillerFiles().first;
          if (c.elapsed > pire) pire = c.elapsed;
          await Future<void>.delayed(const Duration(milliseconds: 20));
        }
      }();
      await Future.wait(lot.map(unOuvrier));
      fini = true;
      await lecteur;
      w.avancer(const Duration(minutes: 20));
    }
    // Le réseau revient : tout le monde se met d'accord.
    reseau.taux = 0;
    // Une requête restée sans réponse occupe l'appareil jusqu'à son délai (8 s).
    for (var k = 0; k < 4; k++) {
      await Future.wait(tels.map((t) => t.synchro()));
      if (k == 0) await Future<void>.delayed(AppConfig.delaiRequete + const Duration(seconds: 1));
    }
    for (final t in tels) {
      expect(await t.enAttente(), 0, reason: '${t.id} : file vidée');
      expect(t.sync.etat.connexion, EtatConnexion.connecte);
    }
    final lignes = await w.s.db
        .customSelect("SELECT affectation_id a, type, COUNT(*) n, SUM(quantite_faite) q FROM pointage WHERE supprime = 0 GROUP BY 1, 2")
        .get();
    final vu = {for (final l in lignes) '${l.read<String>('a')}/${l.read<String>('type')}': (l.read<int>('n'), l.readNullable<int>('q'))};
    for (final f in faits.entries) {
      expect(vu['${f.key}/debut'], (1, null), reason: 'un seul DÉBUT');
      expect(vu['${f.key}/fin'], (1, f.value), reason: 'une seule FIN, bonne quantité');
    }
    final pieces = await w.s.db.customSelect("SELECT etape_actuelle e, quantite q, quantite_faite f FROM piece").get();
    expect(pieces.every((p) => p.read<String>('e') == 'controle' && p.read<int>('q') == p.read<int>('f')), isTrue);
    final conflits = await w.s.db.customSelect("SELECT texte FROM notification WHERE type = 'conflit_synchro'").get();
    expect(conflits.map((c) => c.data), isEmpty, reason: 'un envoi répété n’est pas un conflit');
    // ignore: avoid_print
    print('@@ ${reseau.connexions} connexions, ${reseau.abimees} abîmées, ${faits.length} travaux, lecture PC la plus lente ${pire.inMilliseconds} ms, travail reçu au plus tard après ${descente.inMilliseconds} ms');
  }, timeout: const Timeout(Duration(minutes: 8)));
}
