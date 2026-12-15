import 'package:drift/drift.dart';

import '../../core/util/horloge.dart';
import '../../domain/etapes.dart';
import '../db/database.dart';
import 'commandes_repository.dart';
import 'flux_repository.dart';
import 'historique_repository.dart';

/// Pièce prête à livrer (acceptée au contrôle, pas encore toute livrée).
class PieceALivrer {
  const PieceALivrer({required this.piece, required this.clientId, required this.societe, required this.commandeNumero});
  final Piece piece;
  final String clientId;
  final String societe;
  final String commandeNumero;

  int get disponible => piece.quantiteAcceptee - piece.quantiteLivree;
}

class BonLivraison {
  const BonLivraison({required this.livraison, required this.societe, required this.lignes, this.derogations = const {}, this.tracabilite = const {}, this.bcClients = const []});
  final Livraison livraison;
  final String societe;
  final List<({String numero, String designation, int quantite, double? prixUnitaire})> lignes;

  /// Pièces acceptées sous dérogation client (par numéro de pièce) : mention sur le BL.
  final Map<String, ({int n, String qui})> derogations;

  /// Traçabilité matière (A6) par numéro de pièce : N° de coulée et de certificat.
  final Map<String, ({String? coulees, String? certificats})> tracabilite;

  /// C3 — N° des bons de commande du client des lignes livrées.
  final List<String> bcClients;

  /// Montant du BL en DA (lignes avec prix seulement).
  double get montant => lignes.fold(0, (s, l) => s + (l.prixUnitaire ?? 0) * l.quantite);
}

/// Livraison : bons de livraison (partiels possibles), numérotés par le Serveur.
class LivraisonsRepository {
  LivraisonsRepository(this.db, this.historique, this.flux, {Horloge? horloge})
      : horloge = horloge ?? const HorlogeSysteme(),
        numerotation = NumerotationServeur(db, horloge: horloge);

  final AppDatabase db;
  final HistoriqueRepository historique;
  final FluxRepository flux;
  final Horloge horloge;
  final NumerotationServeur numerotation;

  Stream<List<PieceALivrer>> surveillerALivrer() => db.customSelect(
        '''
SELECT p.*, c.client_id AS client_id, cl.societe AS societe, IFNULL(c.numero, c.numero_provisoire) AS cmd
FROM piece p JOIN commande c ON c.id = p.commande_id JOIN client cl ON cl.id = c.client_id
WHERE p.supprime = 0 AND p.statut = 'active' AND p.quantite_acceptee > p.quantite_livree
  -- Livraison partielle des pièces déjà acceptées, même si le reste est en retouche.
  AND p.etape_actuelle IN ('livraison', 'fabrication', 'controle', 'tarification')
ORDER BY cl.societe, p.numero''',
        readsFrom: {db.pieces, db.commandes, db.clients},
      ).watch().map((rows) => [
            for (final r in rows)
              PieceALivrer(
                piece: db.pieces.map(r.data),
                clientId: r.read<String>('client_id'),
                societe: r.read<String>('societe'),
                commandeNumero: r.readNullable<String>('cmd') ?? '—',
              ),
          ]);

  Stream<List<BonLivraison>> surveillerBons({int limite = 100}) => db.customSelect(
        '''
SELECT l.*, cl.societe AS societe FROM livraison l JOIN client cl ON cl.id = l.client_id
WHERE l.supprime = 0 ORDER BY l.date DESC LIMIT ?1''',
        variables: [Variable.withInt(limite)],
        readsFrom: {db.livraisons, db.clients, db.livraisonLignes, db.achats, db.commandes},
      ).watch().asyncMap((rows) async {
        final bons = <BonLivraison>[];
        for (final r in rows) {
          final l = db.livraisons.map(r.data);
          final lignes = await db.customSelect(
            '''
SELECT IFNULL(p.numero, '—') AS numero, p.designation, ll.quantite, ll.prix_unitaire,
  (SELECT SUM(c.quantite_rejetee) FROM controle c WHERE c.piece_id = p.id AND c.supprime = 0 AND c.resultat = 'derogation') AS derog,
  (SELECT group_concat(DISTINCT c.derogation_accord) FROM controle c WHERE c.piece_id = p.id AND c.supprime = 0 AND c.resultat = 'derogation') AS derog_qui,
  (SELECT group_concat(DISTINCT a.numero_coulee) FROM achat a WHERE a.piece_id = p.id AND a.supprime = 0 AND a.statut <> 'annule' AND a.numero_coulee IS NOT NULL) AS coulees,
  (SELECT group_concat(DISTINCT a.numero_certificat) FROM achat a WHERE a.piece_id = p.id AND a.supprime = 0 AND a.statut <> 'annule' AND a.numero_certificat IS NOT NULL) AS certificats
FROM livraison_ligne ll JOIN piece p ON p.id = ll.piece_id WHERE ll.livraison_id = ?1 AND ll.supprime = 0''',
            variables: [Variable.withString(l.id)],
          ).get();
          final bc = await db.customSelect(
            'SELECT DISTINCT c.bc_client AS bc FROM livraison_ligne ll JOIN piece p ON p.id = ll.piece_id JOIN commande c ON c.id = p.commande_id '
            'WHERE ll.livraison_id = ?1 AND ll.supprime = 0 AND c.bc_client IS NOT NULL ORDER BY c.bc_client',
            variables: [Variable.withString(l.id)],
          ).get();
          bons.add(BonLivraison(livraison: l, societe: r.read<String>('societe'), bcClients: [for (final x in bc) x.read<String>('bc')], derogations: {
            for (final x in lignes)
              if ((x.readNullable<int>('derog') ?? 0) > 0)
                x.read<String>('numero'): (n: x.read<int>('derog'), qui: x.readNullable<String>('derog_qui') ?? ''),
          }, tracabilite: {
            for (final x in lignes)
              if (x.readNullable<String>('coulees') != null || x.readNullable<String>('certificats') != null)
                x.read<String>('numero'): (
                  coulees: x.readNullable<String>('coulees')?.replaceAll(',', ', '),
                  certificats: x.readNullable<String>('certificats')?.replaceAll(',', ', '),
                ),
          }, lignes: [
            for (final x in lignes)
              (
                numero: x.read<String>('numero'),
                designation: x.read<String>('designation'),
                quantite: x.read<int>('quantite'),
                prixUnitaire: x.readNullable<double>('prix_unitaire'),
              ),
          ]));
        }
        return bons;
      });

  /// Crée un BL pour un client. Seul le Serveur numérote (pas de BL provisoire, § 7).
  Future<String> creerBl({
    required String clientId,
    required Map<String, int> quantites,
    String? recuPar,
    required bool surServeur,
    required Acteur acteur,
  }) =>
      db.transaction(() async {
        if (!surServeur) throw const FluxException(ErreurFlux.livraisonServeurSeul);
        final lignes = {for (final e in quantites.entries) if (e.value > 0) e.key: e.value};
        if (lignes.isEmpty) throw const FluxException(ErreurFlux.rienALivrer);
        final now = horloge.maintenant();
        final pieces = <Piece>[];
        for (final e in lignes.entries) {
          final p = await flux.piece(e.key);
          if (e.value > p.quantiteAcceptee - p.quantiteLivree) throw const FluxException(ErreurFlux.quantiteInvalide);
          pieces.add(p);
        }
        final numero = await numerotation.prochainBl();
        final id = (await db.into(db.livraisons).insertReturning(LivraisonsCompanion.insert(
          numeroBl: numero,
          clientId: clientId,
          date: now,
          recuPar: Value(recuPar?.trim().isEmpty ?? true ? null : recuPar!.trim()),
          createdAt: Value(now),
          updatedAt: Value(now),
          appareilOrigine: Value(acteur.appareilId),
        )))
            .id;
        for (final p in pieces) {
          final q = lignes[p.id]!;
          await db.into(db.livraisonLignes).insert(LivraisonLignesCompanion.insert(
                livraisonId: id,
                pieceId: p.id,
                quantite: q,
                prixUnitaire: Value(p.prixFinal),
                createdAt: Value(now),
                updatedAt: Value(now),
                appareilOrigine: Value(acteur.appareilId),
              ));
          final livree = p.quantiteLivree + q;
          await (db.update(db.pieces)..where((x) => x.id.equals(p.id)))
              .write(PiecesCompanion(quantiteLivree: Value(livree), updatedAt: Value(now), appareilOrigine: Value(acteur.appareilId)));
          await historique.journaliser(
              acteur: acteur, entite: 'piece', entiteId: p.id, pieceId: p.id, action: 'livraison', details: {'bl': numero, 'quantite': q});
          if (livree >= p.quantite - await flux.quantiteRebut(p.id) && p.etapeActuelle == EtapeCode.livraison.name) {
            await flux.avancer(p.id, acteur: acteur, details: {'bl': numero});
          }
        }
        return numero;
      });
}
