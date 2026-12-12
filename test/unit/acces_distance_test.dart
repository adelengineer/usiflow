import 'package:flutter_test/flutter_test.dart';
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
}
