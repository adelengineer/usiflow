import 'package:flutter_test/flutter_test.dart';
import 'package:usiflow/network/client_serveur.dart';
import 'package:usiflow/network/serveur_local.dart';

void main() {
  test('adresse à distance = plage 100.64.0.0/10 (NetBird, Tailscale)', () {
    expect(ServeurLocal.estAdresseDistante('100.64.0.1'), isTrue);
    expect(ServeurLocal.estAdresseDistante('100.101.12.7'), isTrue);
    expect(ServeurLocal.estAdresseDistante('100.127.255.254'), isTrue);
    expect(ServeurLocal.estAdresseDistante('100.63.1.1'), isFalse);
    expect(ServeurLocal.estAdresseDistante('100.128.0.1'), isFalse);
    expect(ServeurLocal.estAdresseDistante('192.168.1.10'), isFalse);
  });

  test('adresse du Serveur : IP + port, ou adresse web complète (tunnel)', () {
    expect(ClientServeur(hote: '192.168.1.10').adresse.toString(), 'http://192.168.1.10:8742');
    expect(ClientServeur(hote: 'https://atelier.exemple.dz').adresse.toString(), 'https://atelier.exemple.dz');
    expect(ClientServeur(hote: 'https://atelier.exemple.dz/').adresse.toString(), 'https://atelier.exemple.dz');
  });

  test('169.254.x.x (carte sans réseau) n’est pas proposée', () {
    expect(ServeurLocal.estAdresseUtile('169.254.8.231'), isFalse);
    expect(ServeurLocal.estAdresseUtile('192.168.43.134'), isTrue);
  });
}
