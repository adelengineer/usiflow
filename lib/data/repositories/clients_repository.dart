import 'package:drift/drift.dart';

import '../../core/util/horloge.dart';
import '../db/database.dart';
import 'historique_repository.dart';

class ClientDetail {
  const ClientDetail(this.client, this.contacts, {this.nombreCommandes = 0});
  final Client client;
  final List<ClientContact> contacts;
  final int nombreCommandes;
}

class SaisieContact {
  const SaisieContact({this.id, required this.nom, this.telephone, this.email});

  /// null = nouveau contact.
  final String? id;
  final String nom;
  final String? telephone;
  final String? email;
}

/// Informations fiscales toutes optionnelles (facturation « ouverte », § 4).
class SaisieClient {
  const SaisieClient({
    required this.societe,
    this.telephone,
    this.adresse,
    this.nif,
    this.rc,
    this.nis,
    this.articleImposition,
    this.margePct,
    this.contacts = const [],
  });
  final String societe;
  final String? telephone;
  final String? adresse;
  final String? nif;
  final String? rc;
  final String? nis;
  final String? articleImposition;

  /// Marge propre à ce client, en %. null = celle de la méthode de tarification.
  final double? margePct;
  final List<SaisieContact> contacts;
}

enum ErreurClient { societeVide, doublon, margeNegative, fusionIdentique, contactSansNom }

class ClientException implements Exception {
  const ClientException(this.erreur, {this.doublonId});
  final ErreurClient erreur;

  /// Client existant au nom identique (proposé à l'utilisateur au lieu d'un doublon).
  final String? doublonId;
  @override
  String toString() => 'ClientException(${erreur.name})';
}

enum ResultatRetraitClient { supprime, archive }

/// Sociétés clientes et leurs contacts, avec détection de doublons et fusion.
class ClientsRepository {
  ClientsRepository(this.db, this.historique, {Horloge? horloge}) : horloge = horloge ?? const HorlogeSysteme();

  final AppDatabase db;
  final HistoriqueRepository historique;
  final Horloge horloge;

  /// Tables qui pointent vers un client : réaffectées lors d'une fusion.
  static const tablesLiees = ['client_contact', 'article_client', 'commande', 'livraison', 'facture', 'paiement'];

  /// « SARL  Méca-Blida » → « sarl meca-blida » : minuscules, espaces réduits,
  /// accents retirés, pour retrouver un client quelle que soit la saisie.
  static String normaliser(String s) {
    const accents = {
      'à': 'a',
      'â': 'a',
      'ä': 'a',
      'á': 'a',
      'ç': 'c',
      'é': 'e',
      'è': 'e',
      'ê': 'e',
      'ë': 'e',
      'î': 'i',
      'ï': 'i',
      'í': 'i',
      'ô': 'o',
      'ö': 'o',
      'ó': 'o',
      'ù': 'u',
      'û': 'u',
      'ü': 'u',
      'ú': 'u',
    };
    final bas = s.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');
    return bas.split('').map((c) => accents[c] ?? c).join();
  }

  Stream<List<ClientDetail>> surveiller({String filtre = '', bool inclureArchives = false}) {
    final f = '%${normaliser(filtre)}%';
    return db
        .customSelect(
          '''
SELECT c.*, (SELECT COUNT(*) FROM commande cm WHERE cm.client_id = c.id AND cm.supprime = 0) AS nb_commandes
FROM client c
WHERE c.supprime = 0 AND c.fusionne_dans IS NULL AND (?1 OR c.actif = 1)
  AND (c.societe_normalisee LIKE ?2 OR IFNULL(c.telephone, '') LIKE ?2 OR IFNULL(c.nif, '') LIKE ?2)
ORDER BY c.actif DESC, c.societe_normalisee''',
          variables: [Variable.withBool(inclureArchives), Variable.withString(f)],
          readsFrom: {db.clients, db.clientContacts, db.commandes},
        )
        .watch()
        .asyncMap((rows) async {
          final clients = [for (final r in rows) (db.clients.map(r.data), r.read<int>('nb_commandes'))];
          final ids = [for (final c in clients) c.$1.id];
          final contacts = ids.isEmpty
              ? <ClientContact>[]
              : await (db.select(db.clientContacts)
                      ..where((t) => t.clientId.isIn(ids) & t.supprime.equals(false) & t.actif.equals(true))
                      ..orderBy([(t) => OrderingTerm.asc(t.nom)]))
                    .get();
          return [
            for (final c in clients)
              ClientDetail(c.$1, [
                for (final k in contacts)
                  if (k.clientId == c.$1.id) k,
              ], nombreCommandes: c.$2),
          ];
        });
  }

  /// Numéros connus d'un client (société puis contacts) : (nom, téléphone).
  Future<List<({String nom, String telephone})>> telephones(String clientId) async {
    final c = await (db.select(db.clients)..where((x) => x.id.equals(clientId))).getSingleOrNull();
    final contacts =
        await (db.select(db.clientContacts)
              ..where((t) => t.clientId.equals(clientId) & t.supprime.equals(false) & t.actif.equals(true))
              ..orderBy([(t) => OrderingTerm.asc(t.nom)]))
            .get();
    return [
      if (c != null && (c.telephone ?? '').trim().isNotEmpty) (nom: c.societe, telephone: c.telephone!.trim()),
      for (final k in contacts)
        if ((k.telephone ?? '').trim().isNotEmpty) (nom: k.nom, telephone: k.telephone!.trim()),
    ];
  }

  Future<List<ClientDetail>> lister({String filtre = '', bool inclureArchives = false}) =>
      surveiller(filtre: filtre, inclureArchives: inclureArchives).first;

  static String? _vide(String? s) => (s == null || s.trim().isEmpty) ? null : s.trim();

  Future<void> _verifier(SaisieClient s, {String? sauf}) async {
    if (s.societe.trim().isEmpty) throw const ClientException(ErreurClient.societeVide);
    if (s.margePct != null && s.margePct! < 0) throw const ClientException(ErreurClient.margeNegative);
    if (s.contacts.any((c) => c.nom.trim().isEmpty)) throw const ClientException(ErreurClient.contactSansNom);
    final doublon =
        await (db.select(db.clients)
              ..where(
                (c) =>
                    c.societeNormalisee.equals(normaliser(s.societe)) &
                    c.supprime.equals(false) &
                    c.fusionneDans.isNull() &
                    c.id.equals(sauf ?? '').not(),
              )
              ..limit(1))
            .getSingleOrNull();
    if (doublon != null) throw ClientException(ErreurClient.doublon, doublonId: doublon.id);
  }

  ClientsCompanion _companion(SaisieClient s, Acteur acteur, DateTime now) => ClientsCompanion(
    societe: Value(s.societe.trim()),
    societeNormalisee: Value(normaliser(s.societe)),
    telephone: Value(_vide(s.telephone)),
    adresse: Value(_vide(s.adresse)),
    nif: Value(_vide(s.nif)),
    rc: Value(_vide(s.rc)),
    nis: Value(_vide(s.nis)),
    articleImposition: Value(_vide(s.articleImposition)),
    margePct: Value(s.margePct),
    updatedAt: Value(now),
    appareilOrigine: Value(acteur.appareilId),
  );

  Future<String> creer(SaisieClient s, {required Acteur acteur}) => db.transaction(() async {
    await _verifier(s);
    final now = horloge.maintenant();
    final id = (await db.into(db.clients).insertReturning(_companion(s, acteur, now).copyWith(createdAt: Value(now)))).id;
    await _definirContacts(id, s.contacts, acteur);
    await historique.journaliser(
      acteur: acteur,
      entite: 'client',
      entiteId: id,
      action: 'creation',
      type: 'creation',
      details: {'societe': s.societe.trim()},
    );
    return id;
  });

  Future<void> modifier(String id, SaisieClient s, {required Acteur acteur}) => db.transaction(() async {
    await _verifier(s, sauf: id);
    await (db.update(db.clients)..where((c) => c.id.equals(id))).write(_companion(s, acteur, horloge.maintenant()));
    await _definirContacts(id, s.contacts, acteur);
    await historique.journaliser(acteur: acteur, entite: 'client', entiteId: id, action: 'modification');
  });

  /// Contacts : ceux absents de la saisie sont retirés (marqués supprimés).
  Future<void> _definirContacts(String clientId, List<SaisieContact> contacts, Acteur acteur) async {
    final now = horloge.maintenant();
    final actuels = await (db.select(db.clientContacts)..where((t) => t.clientId.equals(clientId) & t.supprime.equals(false))).get();
    final gardes = {
      for (final c in contacts)
        if (c.id != null) c.id!,
    };
    for (final a in actuels.where((a) => !gardes.contains(a.id))) {
      await (db.update(db.clientContacts)..where((t) => t.id.equals(a.id))).write(
        ClientContactsCompanion(supprime: const Value(true), updatedAt: Value(now), appareilOrigine: Value(acteur.appareilId)),
      );
    }
    for (final c in contacts) {
      final valeurs = ClientContactsCompanion(
        nom: Value(c.nom.trim()),
        telephone: Value(_vide(c.telephone)),
        email: Value(_vide(c.email)),
        updatedAt: Value(now),
        appareilOrigine: Value(acteur.appareilId),
      );
      if (c.id == null) {
        await db.into(db.clientContacts).insert(valeurs.copyWith(clientId: Value(clientId), createdAt: Value(now)));
      } else {
        await (db.update(db.clientContacts)..where((t) => t.id.equals(c.id!))).write(valeurs);
      }
    }
  }

  Future<bool> aDesDocuments(String id) async {
    final r = await db
        .customSelect(
          '''
SELECT EXISTS(SELECT 1 FROM commande WHERE client_id = ?1)
    OR EXISTS(SELECT 1 FROM article_client WHERE client_id = ?1)
    OR EXISTS(SELECT 1 FROM livraison WHERE client_id = ?1)
    OR EXISTS(SELECT 1 FROM facture WHERE client_id = ?1)
    OR EXISTS(SELECT 1 FROM paiement WHERE client_id = ?1) AS a''',
          variables: [Variable.withString(id)],
        )
        .getSingle();
    return r.read<bool>('a');
  }

  /// Sans commande ni document → supprimé ; sinon archivé (l'historique reste lisible).
  Future<ResultatRetraitClient> retirer(String id, {required Acteur acteur}) => db.transaction(() async {
    final garde = await aDesDocuments(id);
    await (db.update(db.clients)..where((c) => c.id.equals(id))).write(
      ClientsCompanion(
        actif: const Value(false),
        supprime: Value(!garde),
        updatedAt: Value(horloge.maintenant()),
        appareilOrigine: Value(acteur.appareilId),
      ),
    );
    await historique.journaliser(acteur: acteur, entite: 'client', entiteId: id, action: garde ? 'archivage' : 'suppression');
    return garde ? ResultatRetraitClient.archive : ResultatRetraitClient.supprime;
  });

  /// Réactive un client archivé, ou annule une suppression qui vient d'être faite.
  Future<void> reactiver(String id, {required Acteur acteur}) => db.transaction(() async {
    await (db.update(db.clients)..where((c) => c.id.equals(id))).write(
      ClientsCompanion(
        actif: const Value(true),
        supprime: const Value(false),
        updatedAt: Value(horloge.maintenant()),
        appareilOrigine: Value(acteur.appareilId),
      ),
    );
    await historique.journaliser(acteur: acteur, entite: 'client', entiteId: id, action: 'reactivation');
  });

  /// Fusion de clients (doublon « SARL X » / « X ») : tout ce qui appartenait à
  /// [sourceId] passe à [cibleId] ; la source reste en base, marquée fusionnée.
  Future<void> fusionner({required String sourceId, required String cibleId, required Acteur acteur}) => db.transaction(() async {
    if (sourceId == cibleId) throw const ClientException(ErreurClient.fusionIdentique);
    final now = horloge.maintenant().toIso8601String();
    for (final t in tablesLiees) {
      await db.customUpdate(
        'UPDATE $t SET client_id = ?1, updated_at = ?2, appareil_origine = ?3 WHERE client_id = ?4',
        variables: [
          Variable.withString(cibleId),
          Variable.withString(now),
          Variable<String>(acteur.appareilId),
          Variable.withString(sourceId),
        ],
        updates: {db.clientContacts, db.articlesClient, db.commandes, db.livraisons, db.factures, db.paiements},
      );
    }
    await (db.update(db.clients)..where((c) => c.id.equals(sourceId))).write(
      ClientsCompanion(
        fusionneDans: Value(cibleId),
        actif: const Value(false),
        updatedAt: Value(horloge.maintenant()),
        appareilOrigine: Value(acteur.appareilId),
      ),
    );
    await historique.journaliser(acteur: acteur, entite: 'client', entiteId: cibleId, action: 'fusion', details: {'source': sourceId});
  });
}
