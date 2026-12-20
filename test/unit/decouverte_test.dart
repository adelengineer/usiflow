import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:usiflow/network/decouverte.dart';

void main() {
  test('QR d’appairage : aller-retour, adresses multiples, code facultatif', () {
    const lien = LienAppairage(hotes: ['192.168.43.134', '100.80.1.2'], port: 8742, code: '123456');
    final d = LienAppairage.decoder(lien.encoder())!;
    expect(d.hotes, ['192.168.43.134', '100.80.1.2']);
    expect(d.port, 8742);
    expect(d.code, '123456');
    expect(LienAppairage.decoder('https://exemple.dz'), isNull);
    expect(LienAppairage.decoder('USIFLOW:AFF:123'), isNull);
    expect(LienAppairage.decoder('usiflow://appairer?h=10.0.0.5&c=12')!.code, isNull);
  });

  test('recherche automatique : le Serveur répond avec son nom et son port', () async {
    final r = RepondeurDecouverte(nomAtelier: () async => 'Atelier Blida', portHttp: 8742, serveurId: 'srv-1');
    expect(await r.demarrer(port: 0, adresse: InternetAddress.loopbackIPv4), isTrue);
    try {
      final trouves = await Decouverte.chercher(
        attente: const Duration(milliseconds: 600),
        port: r.port!,
        cibles: [InternetAddress.loopbackIPv4],
      );
      expect(trouves, hasLength(1));
      expect(trouves.single.hote, '127.0.0.1');
      expect(trouves.single.nomAtelier, 'Atelier Blida');
      expect(trouves.single.port, 8742);
    } finally {
      r.arreter();
    }
  });
}
