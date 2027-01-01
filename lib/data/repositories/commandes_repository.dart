import 'dart:convert';

import 'package:drift/drift.dart';

import '../../core/config/app_config.dart';
import '../../core/util/delais.dart';
import '../../core/util/horloge.dart';
import '../../core/util/numerotation.dart';
import '../../core/util/periode.dart';
import '../../core/util/recherche_sql.dart';
import '../db/database.dart';
import 'historique_repository.dart';
import 'plans_repository.dart';
import 'sequences_repository.dart';

/// Commandes affichées : en cours (au moins une pièce active), terminées (annulées comprises), toutes.
enum StatutCommandes { enCours, terminees, toutes }

class SaisieLigne {
  const SaisieLigne({
    required this.designation,
    required this.quantite,
    this.reference,
    this.priorite = 'normale',
    this.brut,
    this.modeControle = '100',
    this.articleClientId,
    this.reparation = false,
    this.etatReception,
    this.delai,
    this.prixConvenu,
  });
  final String designation;
  final String? reference;
  final int quantite;
  final String priorite;
  final String? brut;

  /// `100` (toutes les pièces) ou `echantillon`.
  final String modeControle;

  /// Pièce déjà fabriquée pour ce client (suggestion) ; null = nouvelle.
  final String? articleClientId;

  /// C6 — Réparation / modification d'une pièce du client : l'étape Achats est sautée.
  final bool reparation;

  /// État de la pièce du client à la réception (rayures, cote usée…).
  final String? etatReception;

  /// C4 — délai propre à la ligne (null = celui de la commande).
  final DateTime? delai;

  /// D4 — prix unitaire convenu (devis accepté).
  final double? prixConvenu;
}

class SaisieCommande {
  const SaisieCommande({
    required this.clientId,
    this.contactId,
    required this.delai,
    this.dateCommande,
    this.matiereClient = false,
    required this.lignes,
    this.bcClient,
    this.ouverte = false,
  });

  /// C3 — N° du bon de commande du client (peut venir plus tard).
  final String? bcClient;

  /// C8 — commande ouverte : les lignes sont les tranches (même article, délais différents).
  final bool ouverte;
  final String clientId;
  final String? contactId;
  final DateTime delai;
  final DateTime? dateCommande;
  final bool matiereClient;
  final List<SaisieLigne> lignes;
}

enum ErreurCommande { sansClient, sansLigne, designationVide, quantiteInvalide, delaiAvantCommande }

class CommandeException implements Exception {
  const CommandeException(this.erreur);
  final ErreurCommande erreur;
  @override
  String toString() => 'CommandeException(${erreur.name})';
}

/// Une commande dans la liste (avec le client et l'avancement de ses pièces).
class CommandeResume {
  const CommandeResume({
    required this.commande,
    required this.societe,
    required this.nombrePieces,
    required this.piecesALaCommande,
    required this.piecesArchivees,
    required this.piecesActives,
  });
  final Commande commande;
  final String societe;
  final int nombrePieces;

  /// Pièces encore à l'étape Commande (à valider).
  final int piecesALaCommande;
  final int piecesArchivees;
  final int piecesActives;

  /// Plus aucune pièce en cours (archivées, d'autres annulées en route) : rien à modifier ni à annuler.
  bool get terminee => piecesArchivees > 0 && piecesActives == 0;

  String get numeroAffiche => commande.numero ?? commande.numeroProvisoire ?? '—';
}

/// Numéros définitifs : attribués par le SERVEUR uniquement (jamais deux fois le même).
class NumerotationServeur {
  NumerotationServeur(this.db, {Horloge? horloge})
    : horloge = horloge ?? const HorlogeSysteme(),
      sequences = SequencesRepository(db, horloge: horloge);
  final AppDatabase db;
  final Horloge horloge;
  final SequencesRepository sequences;

  Future<String> _prefixe(String cle, String defaut) async {
    final r = await (db.select(db.parametres)..where((p) => p.cle.equals(cle))).getSingleOrNull();
    final v = r?.valeur.replaceAll('"', '');
    return (v == null || v.isEmpty) ? defaut : v;
  }

  /// Donne un numéro à chaque commande qui n'en a pas (créée hors ligne), puis à ses pièces.
  Future<void> completer() => db.transaction(() async {
    final sans =
        await (db.select(db.commandes)
              ..where((c) => c.numero.isNull())
              ..orderBy([(c) => OrderingTerm.asc(c.createdAt)]))
            .get();
    final prefixe = await _prefixe('prefixe_commande', AppConfig.prefixeCommande);
    for (final c in sans) {
      final annee = c.dateCommande.toLocal().year;
      final n = await sequences.prochain('CMD', annee: annee);
      await (db.update(db.commandes)..where((x) => x.id.equals(c.id))).write(
        CommandesCompanion(numero: Value(Numerotation.serie(prefixe, annee, n)), updatedAt: Value(horloge.maintenant())),
      );
    }
    final pieces = await db
        .customSelect(
          'SELECT p.id, p.ligne, c.numero FROM piece p JOIN commande c ON c.id = p.commande_id WHERE p.numero IS NULL AND c.numero IS NOT NULL',
          readsFrom: {db.pieces, db.commandes},
        )
        .get();
    for (final r in pieces) {
      await (db.update(db.pieces)..where((x) => x.id.equals(r.read<String>('id')))).write(
        PiecesCompanion(
          numero: Value(Numerotation.piece(r.read<String>('numero'), r.read<int>('ligne'))),
          updatedAt: Value(horloge.maintenant()),
        ),
      );
    }
  });

  /// Document fait avec des pièces de démonstration seulement (DEMO-…) : il a sa propre série,
  /// pour ne jamais prendre un vrai numéro (un essai sur la démo avait pris BL-2027-00001).
  Future<bool> toutDemo(Iterable<String> pieceIds) async {
    final ids = pieceIds.toSet().toList();
    if (ids.isEmpty) return false;
    final r = await db
        .customSelect(
          "SELECT COUNT(*) AS n FROM piece WHERE numero GLOB 'DEMO-*' AND id IN (SELECT value FROM json_each(?1))",
          variables: [Variable.withString(jsonEncode(ids))],
        )
        .getSingle();
    return r.read<int>('n') == ids.length;
  }

  Future<String> _serieDemo(String table, String colonne, String code) async {
    final annee = horloge.maintenant().toLocal().year;
    final prefixe = 'DEMO-$code-';
    final r = await db
        .customSelect(
          'SELECT IFNULL(MAX(CAST(substr("$colonne", ?2) AS INTEGER)), 0) AS m FROM "$table" WHERE "$colonne" GLOB ?1',
          variables: [Variable.withString('$prefixe[0-9][0-9][0-9][0-9]-*'), Variable.withInt(prefixe.length + 6)],
        )
        .getSingle();
    return Numerotation.serie('DEMO-$code', annee, r.read<int>('m') + 1);
  }

  Future<String> prochainBl({bool demo = false}) async {
    if (demo) return _serieDemo('livraison', 'numero_bl', 'BL');
    final prefixe = await _prefixe('prefixe_bl', AppConfig.prefixeBonLivraison);
    final annee = horloge.maintenant().toLocal().year;
    return Numerotation.serie(prefixe, annee, await sequences.prochain('BL', annee: annee));
  }

  Future<String> prochaineFacture({bool demo = false}) async {
    if (demo) return _serieDemo('facture', 'numero', 'FAC');
    final prefixe = await _prefixe('prefixe_facture', AppConfig.prefixeFacture);
    final annee = horloge.maintenant().toLocal().year;
    return Numerotation.serie(prefixe, annee, await sequences.prochain('FAC', annee: annee));
  }

  /// Bon de commande fournisseur : BCF-AAAA-NNNNN.
  Future<String> prochainBcf({bool demo = false}) async {
    if (demo) return _serieDemo('commande_fournisseur', 'numero', 'BCF');
    final prefixe = await _prefixe('prefixe_bcf', 'BCF');
    final annee = horloge.maintenant().toLocal().year;
    return Numerotation.serie(prefixe, annee, await sequences.prochain('BCF', annee: annee));
  }
}

/// Commandes : création (client, délai, lignes de pièces), liste, validation.
class CommandesRepository {
  CommandesRepository(this.db, this.historique, {Horloge? horloge})
    : horloge = horloge ?? const HorlogeSysteme(),
      numerotation = NumerotationServeur(db, horloge: horloge);

  final AppDatabase db;
  final HistoriqueRepository historique;
  final Horloge horloge;
  final NumerotationServeur numerotation;

  /// Crée la commande et ses pièces (à l'étape Commande). Sur le Serveur le numéro
  /// est définitif tout de suite ; sur un poste hors ligne il est provisoire.
  Future<String> creer(SaisieCommande s, {required Acteur acteur, required bool surServeur}) => db.transaction(() async {
    if (s.clientId.isEmpty) throw const CommandeException(ErreurCommande.sansClient);
    if (s.lignes.isEmpty) throw const CommandeException(ErreurCommande.sansLigne);
    for (final l in s.lignes) {
      if (l.designation.trim().isEmpty) throw const CommandeException(ErreurCommande.designationVide);
      if (l.quantite <= 0) throw const CommandeException(ErreurCommande.quantiteInvalide);
    }
    final now = horloge.maintenant();
    final date = s.dateCommande ?? now;
    if (s.delai.isBefore(DateTime(date.year, date.month, date.day))) {
      throw const CommandeException(ErreurCommande.delaiAvantCommande);
    }
    String? provisoire;
    if (!surServeur) {
      final c = int.tryParse(await db.lireEtat('compteur_provisoire') ?? '0') ?? 0;
      await db.ecrireEtat('compteur_provisoire', '${c + 1}');
      final court = (acteur.appareilId ?? 'X').replaceAll('-', '');
      provisoire = Numerotation.provisoire(
        AppConfig.prefixeCommande,
        court.substring(0, court.length < 4 ? court.length : 4).toUpperCase(),
        c + 1,
      );
    }
    final id =
        (await db
                .into(db.commandes)
                .insertReturning(
                  CommandesCompanion.insert(
                    clientId: s.clientId,
                    contactId: Value(s.contactId),
                    dateCommande: date,
                    delai: s.delai,
                    matiereClient: Value(s.matiereClient),
                    bcClient: Value(s.bcClient?.trim().isEmpty ?? true ? null : s.bcClient!.trim()),
                    ouverte: Value(s.ouverte),
                    numeroProvisoire: Value(provisoire),
                    creeParId: Value(acteur.utilisateurId),
                    createdAt: Value(now),
                    updatedAt: Value(now),
                    appareilOrigine: Value(acteur.appareilId),
                  ),
                ))
            .id;
    for (final (i, l) in s.lignes.indexed) {
      final articleId = l.articleClientId ?? await _article(s.clientId, l, acteur, now);
      // Même article déjà commandé : on reprend son dernier plan (jamais une photo jointe : défaut, montage…).
      final plan =
          await (db.select(db.plans)
                ..where(
                  (p) =>
                      p.articleClientId.equals(articleId) &
                      p.supprime.equals(false) &
                      p.typeFichier.isNotValue('cao') &
                      p.indice.isNotValue(PlansRepository.indiceJoint),
                )
                ..orderBy([(p) => OrderingTerm.desc(p.date)])
                ..limit(1))
              .getSingleOrNull();
      await db
          .into(db.pieces)
          .insert(
            PiecesCompanion.insert(
              planId: Value(plan?.id),
              commandeId: id,
              ligne: i + 1,
              designation: l.designation.trim(),
              reference: Value(l.reference?.trim().isEmpty ?? true ? null : l.reference!.trim()),
              quantite: l.quantite,
              articleClientId: Value(articleId),
              priorite: Value(l.priorite),
              brut: Value(l.brut?.trim().isEmpty ?? true ? null : l.brut!.trim()),
              modeControle: Value(l.modeControle),
              reparation: Value(l.reparation),
              etatReception: Value(l.etatReception?.trim().isEmpty ?? true ? null : l.etatReception!.trim()),
              delai: Value(l.delai),
              prixConvenu: Value(l.prixConvenu),
              createdAt: Value(now),
              updatedAt: Value(now),
              appareilOrigine: Value(acteur.appareilId),
            ),
          );
    }
    if (surServeur) await numerotation.completer();
    await historique.journaliser(
      acteur: acteur,
      entite: 'commande',
      entiteId: id,
      action: 'creation',
      type: 'creation',
      details: {'lignes': s.lignes.length},
    );
    return id;
  });

  /// Mémorise la pièce dans les « articles » du client (suggestions des prochaines commandes).
  Future<String> _article(String clientId, SaisieLigne l, Acteur acteur, DateTime now) async {
    final existant =
        await (db.select(db.articlesClient)
              ..where((a) => a.clientId.equals(clientId) & a.designation.equals(l.designation.trim()) & a.supprime.equals(false))
              ..limit(1))
            .getSingleOrNull();
    if (existant != null) return existant.id;
    return (await db
            .into(db.articlesClient)
            .insertReturning(
              ArticlesClientCompanion.insert(
                clientId: clientId,
                designation: l.designation.trim(),
                reference: Value(l.reference?.trim().isEmpty ?? true ? null : l.reference!.trim()),
                brut: Value(l.brut?.trim().isEmpty ?? true ? null : l.brut!.trim()),
                createdAt: Value(now),
                updatedAt: Value(now),
                appareilOrigine: Value(acteur.appareilId),
              ),
            ))
        .id;
  }

  /// Pièces déjà faites pour ce client (suggestions à la saisie).
  Future<List<ArticlesClientData>> articlesDuClient(String clientId) =>
      (db.select(db.articlesClient)
            ..where((a) => a.clientId.equals(clientId) & a.supprime.equals(false))
            ..orderBy([(a) => OrderingTerm.asc(a.designation)]))
          .get();

  /// [periode] : date de commande dans la période.
  Stream<List<CommandeResume>> surveiller({
    String filtre = '',
    int limite = 200,
    String? clientId,
    bool enRetard = false,
    StatutCommandes statut = StatutCommandes.toutes,
    Periode? periode,
    bool parClient = true,
  }) {
    const active =
        "(c.statut <> 'annulee' AND EXISTS (SELECT 1 FROM piece p WHERE p.commande_id = c.id AND p.supprime = 0 AND +p.statut = 'active'))";
    // Recherche aussi dans les pièces (désignation, référence) et le n° de BC du client.
    final f = conditionRecherche(filtre, [
      'c.numero',
      'c.numero_provisoire',
      if (parClient) 'cl.societe',
      'c.bc_client',
      "(SELECT group_concat(p.designation || ' ' || IFNULL(p.reference, ''), ' ') FROM piece p WHERE p.commande_id = c.id AND p.supprime = 0)",
    ], premiere: 6);
    return db
        .customSelect(
          '''
SELECT c.*,
  (SELECT COUNT(*) FROM piece p WHERE p.commande_id = c.id AND p.supprime = 0) AS nb,
  (SELECT COUNT(*) FROM piece p WHERE p.commande_id = c.id AND p.supprime = 0 AND +p.etape_actuelle = 'commande' AND +p.statut = 'active') AS a_valider,
  (SELECT COUNT(*) FROM piece p WHERE p.commande_id = c.id AND p.supprime = 0 AND +p.statut = 'archivee') AS archivees,
  (SELECT COUNT(*) FROM piece p WHERE p.commande_id = c.id AND p.supprime = 0 AND +p.statut = 'active') AS actives
FROM (
  -- « +colonne » : passer par l'index des pièces DE la commande, pas par celui des statuts.
  -- Les [limite] commandes d'abord, les comptes ensuite : sinon SQLite compte les pièces
  -- de TOUTES les commandes avant de trier (1,5 s sur un an de travail).
  SELECT c.*, cl.societe AS societe FROM commande c JOIN client cl ON cl.id = c.client_id
  WHERE c.supprime = 0 AND (?1 IS NULL OR c.client_id = ?1)
    AND (?3 IS NULL OR EXISTS (SELECT 1 FROM piece p WHERE p.commande_id = c.id AND p.supprime = 0 AND +p.statut = 'active'
      AND +p.etape_actuelle NOT IN ('livraison','paiement','archive') AND IFNULL(p.delai, c.delai) < ?3))
    AND (?4 IS NULL OR c.date_commande >= ?4) AND (?5 IS NULL OR c.date_commande < ?5)
    ${switch (statut) {
            StatutCommandes.enCours => 'AND $active',
            StatutCommandes.terminees => 'AND NOT $active',
            StatutCommandes.toutes => '',
          }}
    AND (${f.sql})
  ORDER BY c.created_at DESC, IFNULL(c.numero, c.numero_provisoire) DESC LIMIT ?2
) c
ORDER BY c.created_at DESC, IFNULL(c.numero, c.numero_provisoire) DESC''',
          variables: [
            Variable<String>(clientId),
            Variable.withInt(limite),
            Variable<String>(enRetard ? debutJourLocal(horloge.maintenant()).toIso8601String() : null),
            Variable<String>(periode?.sqlDebut),
            Variable<String>(periode?.sqlFin),
            ...f.variables,
          ],
          readsFrom: {db.commandes, db.clients, db.pieces},
        )
        .watch()
        .map(
          (rows) => [
            for (final r in rows)
              CommandeResume(
                commande: db.commandes.map(r.data),
                societe: r.read<String>('societe'),
                nombrePieces: r.read<int>('nb'),
                piecesALaCommande: r.read<int>('a_valider'),
                piecesArchivees: r.read<int>('archivees'),
                piecesActives: r.read<int>('actives'),
              ),
          ],
        );
  }

  Future<List<Piece>> pieces(String commandeId) =>
      (db.select(db.pieces)
            ..where((p) => p.commandeId.equals(commandeId) & p.supprime.equals(false))
            ..orderBy([(p) => OrderingTerm.asc(p.ligne)]))
          .get();
}
