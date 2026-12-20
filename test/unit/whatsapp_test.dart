import 'package:flutter_test/flutter_test.dart';
import 'package:usiflow/core/util/whatsapp.dart';

void main() {
  test('numéro WhatsApp : national algérien, international, invalide', () {
    expect(WhatsApp.numeroInternational('0555 12 34 56'), '213555123456');
    expect(WhatsApp.numeroInternational('05.55.12.34.56'), '213555123456');
    expect(WhatsApp.numeroInternational('+213 555 12 34 56'), '213555123456');
    expect(WhatsApp.numeroInternational('00213555123456'), '213555123456');
    expect(WhatsApp.numeroInternational('213555123456'), '213555123456');
    expect(WhatsApp.numeroInternational('+33 6 12 34 56 78'), '33612345678');
    expect(WhatsApp.numeroInternational('025 41 22 33'), '21325412233', reason: 'fixe Blida');
    expect(WhatsApp.numeroInternational(''), isNull);
    expect(WhatsApp.numeroInternational('12'), isNull);
    expect(WhatsApp.numeroInternational(null), isNull);
  });

  test('message : champs remplacés et lien wa.me encodé', () {
    final t = WhatsApp.remplir('Bonjour [client], [pieces] [inconnu]', {'client': 'Sonelgaz', 'pieces': 'Axe × 10'});
    expect(t, 'Bonjour Sonelgaz, Axe × 10 [inconnu]');
    final u = WhatsApp.lien('213555123456', 'Prêt & livré');
    expect(u.host, 'wa.me');
    expect(u.path, '/213555123456');
    expect(u.queryParameters['text'], 'Prêt & livré');
  });
}
