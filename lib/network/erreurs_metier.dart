import '../data/repositories/clients_repository.dart';
import '../data/repositories/commandes_repository.dart';
import '../data/repositories/devis_repository.dart';
import '../data/repositories/encaissements_repository.dart';
import '../data/repositories/journee_repository.dart';
import '../data/repositories/stock_repository.dart';

/// Refus métier envoyés au téléphone (« stock:insuffisant »), relus en erreurs déjà connues
/// de l'interface : le même message que sur le PC.
String? codeErreurMetier(Object e) => switch (e) {
  CommandeException(:final erreur) => 'commande:${erreur.name}',
  ClientException(:final erreur) => 'client:${erreur.name}',
  StockException(:final erreur) => 'stock:${erreur.name}',
  EncaissementException(:final erreur) => 'encaissement:${erreur.name}',
  DevisException(:final erreur) => 'devis:${erreur.name}',
  JourneeException(:final erreur) => 'journee:${erreur.name}',
  _ => null,
};

/// null : pas un refus métier, ou inconnu de cette version.
Exception? erreurMetierDepuis(String code) {
  final i = code.indexOf(':');
  if (i < 0) return null;
  final nom = code.substring(i + 1);
  T? lire<T extends Enum>(List<T> valeurs) => valeurs.where((v) => v.name == nom).firstOrNull;
  Exception? faire<T extends Enum>(List<T> valeurs, Exception Function(T) f) => switch (lire(valeurs)) {
    null => null,
    final v => f(v),
  };
  return switch (code.substring(0, i)) {
    'commande' => faire(ErreurCommande.values, CommandeException.new),
    'client' => faire(ErreurClient.values, ClientException.new),
    'stock' => faire(ErreurStock.values, StockException.new),
    'encaissement' => faire(ErreurEncaissement.values, EncaissementException.new),
    'devis' => faire(ErreurDevis.values, DevisException.new),
    'journee' => faire(ErreurJournee.values, JourneeException.new),
    _ => null,
  };
}
