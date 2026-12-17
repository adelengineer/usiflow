import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:usiflow/core/security/hachage.dart';

String hex(List<int> b) => b.map((x) => x.toRadixString(16).padLeft(2, '0')).join();

void main() {
  group('PBKDF2-HMAC-SHA256', () {
    test('vecteurs de référence (RFC 7914 § 11)', () {
      expect(
        hex(Hachage.pbkdf2(utf8.encode('passwd'), utf8.encode('salt'), 1, 64)),
        '55ac046e56e3089fec1691c22544b605f94185216dde0465e68b9d57c20dacbc49ca9cccf179b645991664b39d77ef317c71b845b1e30bd509112041d3a19783',
      );
    });

    test('vecteur 1 itération, 32 octets', () {
      expect(
        hex(Hachage.pbkdf2(utf8.encode('password'), utf8.encode('salt'), 1, 32)),
        '120fb6cffcf8b32c43e7225256c4f837a86548c92ccc35480805987cb70be17b',
      );
    });
  });

  group('Hachage', () {
    const h = Hachage.rapide();

    test('un mot de passe haché se vérifie, un faux non', () async {
      final stocke = await h.hacherMotDePasse('secret123');
      expect(stocke, startsWith(r'pbkdf2-sha256$1000$'));
      expect(stocke, isNot(contains('secret123')));
      expect(await h.verifier('secret123', stocke), isTrue);
      expect(await h.verifier('secret124', stocke), isFalse);
    });

    test('deux hachages du même PIN diffèrent (sel aléatoire)', () async {
      final a = await h.hacherPin('1234');
      final b = await h.hacherPin('1234');
      expect(a, isNot(b));
      expect(await h.verifier('1234', a), isTrue);
      expect(await h.verifier('1234', b), isTrue);
    });

    test('valeurs stockées invalides refusées sans exception', () async {
      expect(await h.verifier('x', null), isFalse);
      expect(await h.verifier('x', 'nimporte'), isFalse);
      expect(await h.verifier('x', r'md5$1$AA==$AA=='), isFalse);
      expect(await h.verifier('x', r'pbkdf2-sha256$0$AA==$AA=='), isFalse);
    });

    test('le calcul en isolat donne le même résultat', () async {
      const lent = Hachage(iterationsMotDePasse: 2000, iterationsPin: 2000);
      final s = await lent.hacherPin('9876');
      expect(await const Hachage.rapide().verifier('9876', s), isTrue);
    });
  });

  test('règles de format', () {
    expect(ReglesSecrets.pinValide('1234'), isTrue);
    expect(ReglesSecrets.pinValide('123'), isFalse);
    expect(ReglesSecrets.pinValide('12a4'), isFalse);
    expect(ReglesSecrets.pinValide('12345'), isFalse);
    expect(ReglesSecrets.motDePasseValide('12345'), isFalse);
    expect(ReglesSecrets.motDePasseValide('123456'), isTrue);
  });
}
