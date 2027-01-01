import 'package:drift/drift.dart';

import '../../core/util/horloge.dart';
import '../../domain/etapes.dart';
import '../db/database.dart';
import 'commandes_repository.dart' show NumerotationServeur;
import 'flux_repository.dart';
import 'historique_repository.dart';

/// Ligne d'achat en cours (à commander ou commandée, pas encore toute reçue), avec sa pièce.
class AchatEnCours {
  const AchatEnCours({required this.achat, this.numero, this.designationPiece, this.etapePiece, this.bcf});
  final Achat achat;
  final String? numero;
  final String? designationPiece;
  final String? etapePiece;

  /// Numéro du bon de commande fournisseur (BCF-…), s'il y en a un.
  final String? bcf;

  double get resteARecevoir => (achat.quantite - achat.quantiteRecue).clamp(0, double.infinity);

  /// Date promise par le fournisseur dépassée (jour local fini).
  bool enRetard(DateTime maintenant) {
    final d = achat.dateLivraisonPrevue?.toLocal();
    if (d == null || achat.statut != 'commande') return false;
    final m = maintenant.toLocal();
    return DateTime(d.year, d.month, d.day).isBefore(DateTime(m.year, m.month, m.day));
  }
}

/// Manque de matière signalé à la machine (PAUSE « manque matière » en cours).
class ManqueMatiere {
  const ManqueMatiere({
    required this.pieceId,
    required this.numero,
    required this.designation,
    required this.machine,
    required this.ouvrier,
    required this.depuis,
  });
  final String pieceId;
  final String numero;
  final String designation;
  final String machine;
  final String ouvrier;
  final DateTime depuis;
}

/// Achats au-delà de « matière prête » (§ cas réels A2–A7, P5) : besoins, commande au
/// fournisseur avec date promise, réceptions partielles ou non conformes, certificat
/// et N° de coulée, bon de commande fournisseur, lancement avec la matière reçue.
class AchatsRepository {
  AchatsRepository(this.db, this.historique, this.flux, {Horloge? horloge})
    : horloge = horloge ?? const HorlogeSysteme(),
      numerotation = NumerotationServeur(db, horloge: horloge);

  final AppDatabase db;
  final HistoriqueRepository historique;
  final FluxRepository flux;
  final Horloge horloge;
  final NumerotationServeur numerotation;

  Future<Achat> _achat(String id) => (db.select(db.achats)..where((a) => a.id.equals(id))).getSingle();

  /// Besoin à acheter (outillage pour la pièce, matière manquante…) : statut `besoin`.
  Future<String> creerBesoin({
    String? pieceId,
    String nature = 'matiere',
    required String designation,
    double quantite = 1,
    String unite = 'u',
    required Acteur acteur,
  }) async {
    if (designation.trim().isEmpty) throw const FluxException(ErreurFlux.motifObligatoire);
    if (quantite <= 0) throw const FluxException(ErreurFlux.quantiteInvalide);
    final now = horloge.maintenant();
    String? matiereId;
    if (pieceId != null && nature == 'matiere') matiereId = (await flux.piece(pieceId)).matiereId;
    final a = await db
        .into(db.achats)
        .insertReturning(
          AchatsCompanion.insert(
            pieceId: Value(pieceId),
            matiereId: Value(matiereId),
            quantite: quantite,
            unite: Value(unite),
            statut: const Value('besoin'),
            nature: Value(nature),
            designation: Value(designation.trim()),
            createdAt: Value(now),
            updatedAt: Value(now),
            appareilOrigine: Value(acteur.appareilId),
          ),
        );
    await historique.journaliser(
      acteur: acteur,
      entite: 'achat',
      entiteId: a.id,
      pieceId: pieceId,
      action: 'achat_besoin',
      details: {'nature': nature, 'designation': designation.trim(), 'quantite': quantite, 'unite': unite},
    );
    return a.id;
  }

  /// Commande au fournisseur, avec la date promise. [besoinId] : le besoin commandé
  /// (sinon une nouvelle ligne de matière pour [pieceId]).
  Future<String> commander({
    String? besoinId,
    String? pieceId,
    required double quantite,
    String unite = 'kg',
    required String fournisseur,
    double? prix,
    DateTime? dateLivraisonPrevue,
    String? designation,
    required Acteur acteur,
  }) => db.transaction(() async {
    if (quantite <= 0 || (prix ?? 0) < 0) throw const FluxException(ErreurFlux.quantiteInvalide);
    if (fournisseur.trim().isEmpty) throw const FluxException(ErreurFlux.fournisseurObligatoire);
    final now = horloge.maintenant();
    String id;
    if (besoinId != null) {
      final b = await _achat(besoinId);
      if (b.statut != 'besoin') throw const FluxException(ErreurFlux.affectationTerminee);
      await (db.update(db.achats)..where((a) => a.id.equals(besoinId))).write(
        AchatsCompanion(
          statut: const Value('commande'),
          quantite: Value(quantite),
          unite: Value(unite),
          fournisseur: Value(fournisseur.trim()),
          prix: Value(prix),
          dateLivraisonPrevue: Value(dateLivraisonPrevue),
          updatedAt: Value(now),
          appareilOrigine: Value(acteur.appareilId),
        ),
      );
      id = besoinId;
      pieceId = b.pieceId;
    } else {
      final pid = pieceId;
      if (pid == null) throw const FluxException(ErreurFlux.quantiteInvalide);
      final p = await flux.piece(pid);
      id =
          (await db
                  .into(db.achats)
                  .insertReturning(
                    AchatsCompanion.insert(
                      pieceId: Value(pid),
                      matiereId: Value(p.matiereId),
                      fournisseur: Value(fournisseur.trim()),
                      quantite: quantite,
                      unite: Value(unite),
                      prix: Value(prix),
                      statut: const Value('commande'),
                      designation: Value(designation?.trim().isEmpty ?? true ? null : designation!.trim()),
                      dateLivraisonPrevue: Value(dateLivraisonPrevue),
                      createdAt: Value(now),
                      updatedAt: Value(now),
                      appareilOrigine: Value(acteur.appareilId),
                    ),
                  ))
              .id;
    }
    await historique.journaliser(
      acteur: acteur,
      entite: 'achat',
      entiteId: id,
      pieceId: pieceId,
      action: 'achat_commande',
      details: {
        'fournisseur': fournisseur.trim(),
        'quantite': quantite,
        'unite': unite,
        if (dateLivraisonPrevue != null) 'prevue': dateLivraisonPrevue.toIso8601String(),
      },
    );
    return id;
  });

  /// Réception (A2, A3, A6) : [conforme] entre ; [nonConforme] est refusée avec son
  /// motif (le fournisseur la remplace : elle reste à recevoir). Quand toute la matière
  /// commandée de la pièce est reçue, la pièce passe en Fabrication (ou sa fabrication
  /// n'est plus limitée si elle avait été lancée avec une partie de la matière).
  Future<void> recevoir(
    String achatId, {
    required double conforme,
    double nonConforme = 0,
    String? motifNonConforme,
    String? numeroCoulee,
    String? numeroCertificat,
    double? prix,
    required Acteur acteur,
  }) => db.transaction(() async {
    final a = await _achat(achatId);
    if (a.statut != 'commande') throw const FluxException(ErreurFlux.affectationTerminee);
    if (conforme < 0 || nonConforme < 0 || conforme + nonConforme <= 0) throw const FluxException(ErreurFlux.quantiteInvalide);
    if (nonConforme > 0 && (motifNonConforme == null || motifNonConforme.trim().isEmpty)) {
      throw const FluxException(ErreurFlux.motifObligatoire);
    }
    final now = horloge.maintenant();
    final recue = a.quantiteRecue + conforme;
    final soldee = recue >= a.quantite - 1e-9;
    String? txt(String? v, String? ancien) => v == null || v.trim().isEmpty ? ancien : v.trim();
    await (db.update(db.achats)..where((x) => x.id.equals(achatId))).write(
      AchatsCompanion(
        quantiteRecue: Value(recue),
        quantiteNonConforme: Value(a.quantiteNonConforme + nonConforme),
        motifNonConforme: Value(nonConforme > 0 ? motifNonConforme!.trim() : a.motifNonConforme),
        numeroCoulee: Value(txt(numeroCoulee, a.numeroCoulee)),
        numeroCertificat: Value(txt(numeroCertificat, a.numeroCertificat)),
        prix: Value(prix ?? a.prix),
        statut: Value(soldee ? 'valide' : 'commande'),
        dateReception: Value(now),
        updatedAt: Value(now),
        appareilOrigine: Value(acteur.appareilId),
      ),
    );
    await historique.journaliser(
      acteur: acteur,
      entite: 'achat',
      entiteId: achatId,
      pieceId: a.pieceId,
      action: nonConforme > 0 ? 'achat_reception_non_conforme' : 'achat_reception',
      motif: nonConforme > 0 ? motifNonConforme!.trim() : null,
      details: {'conforme': conforme, if (nonConforme > 0) 'non_conforme': nonConforme, 'reste': a.quantite - recue},
    );
    if (a.pieceId != null && a.nature == 'matiere') await _matiereComplete(a.pieceId!, acteur);
  });

  /// Toute la matière commandée de la pièce est là : Achats → Fabrication, ou fin de
  /// la limite « lancée avec une partie de la matière ».
  Future<void> _matiereComplete(String pieceId, Acteur acteur) async {
    final attente = await db
        .customSelect(
          "SELECT COUNT(*) AS n FROM achat WHERE piece_id = ?1 AND supprime = 0 AND nature = 'matiere' AND statut IN ('besoin','commande')",
          variables: [Variable.withString(pieceId)],
        )
        .getSingle();
    if (attente.read<int>('n') > 0) return;
    final p = await flux.piece(pieceId);
    final now = horloge.maintenant();
    if (p.etapeActuelle == EtapeCode.achats.name) {
      await (db.update(db.pieces)..where((x) => x.id.equals(pieceId))).write(
        PiecesCompanion(matiereDisponible: const Value(true), updatedAt: Value(now), appareilOrigine: Value(acteur.appareilId)),
      );
      await flux.avancer(pieceId, acteur: acteur, details: {'matiere': 'recue'});
    } else if (p.quantiteLancee != null) {
      await (db.update(db.pieces)..where((x) => x.id.equals(pieceId))).write(
        PiecesCompanion(quantiteLancee: const Value(null), updatedAt: Value(now), appareilOrigine: Value(acteur.appareilId)),
      );
      await historique.journaliser(acteur: acteur, entite: 'piece', entiteId: pieceId, pieceId: pieceId, action: 'lancement_complet');
    }
  }

  /// A3 — Lancer la fabrication avec la matière déjà reçue : seules [quantite] pièces
  /// partent en Fabrication ; les autres attendent la matière (libérées à la réception).
  Future<void> lancerPartiel(String pieceId, {required int quantite, required Acteur acteur}) => db.transaction(() async {
    final p = await flux.piece(pieceId);
    if (p.etapeActuelle != EtapeCode.achats.name) throw const FluxException(ErreurFlux.affectationTerminee);
    if (quantite <= 0 || quantite >= p.quantite) throw const FluxException(ErreurFlux.quantiteInvalide);
    final now = horloge.maintenant();
    await (db.update(db.pieces)..where((x) => x.id.equals(pieceId))).write(
      PiecesCompanion(
        quantiteLancee: Value(quantite),
        matiereDisponible: const Value(true),
        updatedAt: Value(now),
        appareilOrigine: Value(acteur.appareilId),
      ),
    );
    await flux.avancer(pieceId, acteur: acteur, details: {'lancee': quantite, 'sur': p.quantite});
  });

  /// Libérer d'autres pièces (matière trouvée ailleurs) ; null = toute la quantité.
  Future<void> libererLancement(String pieceId, {int? quantite, required Acteur acteur}) async {
    final p = await flux.piece(pieceId);
    if (quantite != null && (quantite <= (p.quantiteLancee ?? 0) || quantite > p.quantite)) {
      throw const FluxException(ErreurFlux.quantiteInvalide);
    }
    await (db.update(db.pieces)..where((x) => x.id.equals(pieceId))).write(
      PiecesCompanion(
        quantiteLancee: Value(quantite == null || quantite == p.quantite ? null : quantite),
        updatedAt: Value(horloge.maintenant()),
        appareilOrigine: Value(acteur.appareilId),
      ),
    );
    await historique.journaliser(acteur: acteur, entite: 'piece', entiteId: pieceId, pieceId: pieceId, action: 'lancement_complet');
  }

  /// Annuler une ligne (besoin inutile, commande annulée chez le fournisseur).
  Future<void> annuler(String achatId, {required String motif, required Acteur acteur}) async {
    if (motif.trim().isEmpty) throw const FluxException(ErreurFlux.motifObligatoire);
    final a = await _achat(achatId);
    if (a.statut != 'besoin' && a.statut != 'commande') throw const FluxException(ErreurFlux.affectationTerminee);
    await (db.update(db.achats)..where((x) => x.id.equals(achatId))).write(
      AchatsCompanion(statut: const Value('annule'), updatedAt: Value(horloge.maintenant()), appareilOrigine: Value(acteur.appareilId)),
    );
    await historique.journaliser(
      acteur: acteur,
      entite: 'achat',
      entiteId: achatId,
      pieceId: a.pieceId,
      action: 'achat_annule',
      motif: motif.trim(),
    );
  }

  /// A7 — Bon de commande fournisseur : regroupe des lignes commandées chez [fournisseur].
  /// Numéro BCF-AAAA-NNNNN donné par le Serveur.
  Future<String> creerBonCommande(List<String> achatIds, {String? note, required Acteur acteur}) => db.transaction(() async {
    if (achatIds.isEmpty) throw const FluxException(ErreurFlux.quantiteInvalide);
    final lignes = await (db.select(db.achats)..where((a) => a.id.isIn(achatIds))).get();
    final fournisseurs = {for (final a in lignes) (a.fournisseur ?? '').trim().toLowerCase()};
    if (lignes.length != achatIds.length || fournisseurs.length != 1 || fournisseurs.single.isEmpty) {
      throw const FluxException(ErreurFlux.fournisseurObligatoire);
    }
    if (lignes.any((a) => a.statut != 'commande' || a.commandeFournisseurId != null)) {
      throw const FluxException(ErreurFlux.affectationTerminee);
    }
    final now = horloge.maintenant();
    final numero = await numerotation.prochainBcf(
      demo: lignes.every((a) => a.pieceId != null) && await numerotation.toutDemo([for (final a in lignes) a.pieceId!]),
    );
    final bc = await db
        .into(db.commandesFournisseur)
        .insertReturning(
          CommandesFournisseurCompanion.insert(
            numero: numero,
            fournisseur: lignes.first.fournisseur!.trim(),
            date: now,
            note: Value(note?.trim().isEmpty ?? true ? null : note!.trim()),
            createdAt: Value(now),
            updatedAt: Value(now),
            appareilOrigine: Value(acteur.appareilId),
          ),
        );
    await (db.update(db.achats)..where((a) => a.id.isIn(achatIds))).write(
      AchatsCompanion(commandeFournisseurId: Value(bc.id), updatedAt: Value(now), appareilOrigine: Value(acteur.appareilId)),
    );
    await historique.journaliser(
      acteur: acteur,
      entite: 'commande_fournisseur',
      entiteId: bc.id,
      action: 'bcf_cree',
      details: {'numero': numero, 'lignes': achatIds.length},
    );
    return bc.id;
  });

  Future<(CommandeFournisseur, List<AchatEnCours>)> bonCommande(String id) async {
    final bc = await (db.select(db.commandesFournisseur)..where((x) => x.id.equals(id))).getSingle();
    final rows = await db
        .customSelect('$_select AND a.commande_fournisseur_id = ?1 ORDER BY a.created_at', variables: [Variable.withString(id)])
        .get();
    return (bc, [for (final r in rows) _ligne(r)]);
  }

  static const _select = '''
SELECT a.*, p.numero AS p_numero, p.designation AS p_designation, p.etape_actuelle AS p_etape, bc.numero AS bcf
FROM achat a LEFT JOIN piece p ON p.id = a.piece_id
LEFT JOIN commande_fournisseur bc ON bc.id = a.commande_fournisseur_id
WHERE a.supprime = 0''';

  AchatEnCours _ligne(QueryRow r) => AchatEnCours(
    achat: db.achats.map(r.data),
    numero: r.readNullable<String>('p_numero'),
    designationPiece: r.readNullable<String>('p_designation'),
    etapePiece: r.readNullable<String>('p_etape'),
    bcf: r.readNullable<String>('bcf'),
  );

  /// Besoins à commander et lignes commandées pas encore reçues (date promise d'abord).
  Stream<List<AchatEnCours>> surveillerEnCours() => db
      .customSelect(
        "$_select AND a.statut IN ('besoin','commande') "
        "ORDER BY CASE a.statut WHEN 'besoin' THEN 0 ELSE 1 END, a.date_livraison_prevue IS NULL, a.date_livraison_prevue, a.created_at",
        readsFrom: {db.achats, db.pieces, db.commandesFournisseur},
      )
      .watch()
      .map((rows) => [for (final r in rows) _ligne(r)]);

  /// A4 — Machines arrêtées sur « manque matière » (pause en cours avec ce motif).
  Stream<List<ManqueMatiere>> surveillerManquesMatiere() => db
      .customSelect(
        '''
SELECT p.id AS piece_id, IFNULL(p.numero, '—') AS numero, p.designation, m.nom AS machine, IFNULL(u.nom, '—') AS ouvrier, pt.horodatage AS depuis
FROM affectation a
JOIN operation o ON o.id = a.operation_id JOIN piece p ON p.id = o.piece_id JOIN machine m ON m.id = a.machine_id
LEFT JOIN utilisateur u ON u.id = a.ouvrier_id
JOIN pointage pt ON pt.id = (SELECT x.id FROM pointage x WHERE x.affectation_id = a.id AND x.supprime = 0 ORDER BY x.horodatage DESC LIMIT 1)
JOIN motif mo ON mo.id = pt.motif_pause_id
WHERE a.supprime = 0 AND a.statut = 'en_cours' AND pt.type = 'pause' AND mo.code = 'manque_matiere'
ORDER BY pt.horodatage''',
        readsFrom: {db.affectations, db.operations, db.pieces, db.machines, db.utilisateurs, db.pointages, db.motifs},
      )
      .watch()
      .map(
        (rows) => [
          for (final r in rows)
            ManqueMatiere(
              pieceId: r.read<String>('piece_id'),
              numero: r.read<String>('numero'),
              designation: r.read<String>('designation'),
              machine: r.read<String>('machine'),
              ouvrier: r.read<String>('ouvrier'),
              depuis: DateTime.parse(r.read<String>('depuis')),
            ),
        ],
      );

  /// A6 — Coulées et certificats de la matière d'une pièce (pour le BL).
  Future<List<({String coulee, String? certificat})>> tracabilite(String pieceId) async => [
    for (final a
        in await (db.select(db.achats)..where(
              (a) => a.pieceId.equals(pieceId) & a.supprime.equals(false) & a.statut.equals('annule').not() & a.numeroCoulee.isNotNull(),
            ))
            .get())
      (coulee: a.numeroCoulee!, certificat: a.numeroCertificat),
  ];
}
