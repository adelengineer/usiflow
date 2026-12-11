import 'package:uuid/uuid.dart';

const _uuid = Uuid();

/// Identifiant unique créé SUR l'appareil (UUID v7, ordonné dans le temps).
///
/// Chaque ligne de chaque table a un tel id : un téléphone hors ligne peut
/// créer des données sans jamais entrer en conflit d'identifiant avec le
/// Serveur. La v7 est triée par date, ce qui garde les index SQLite compacts.
String nouvelId() => _uuid.v7();
