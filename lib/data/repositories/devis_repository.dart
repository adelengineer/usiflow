import 'package:drift/drift.dart';

import '../../core/config/app_config.dart';
import '../../core/util/horloge.dart';
import '../../core/util/periode.dart';
import '../../core/util/numerotation.dart';
import '../db/database.dart';
import 'clients_repository.dart';
import 'commandes_repository.dart';
import 'historique_repository.dart';
import 'sequences_repository.dart';
import 'tarification_repository.dart';

/// Une pièce déjà faite, servant de base au devis.
class ReferenceDevis {
  const ReferenceDevis({
    required this.pieceId,
    required this.numero,
    required this.designation,
    required this.societe,
    required this.date,
    required this.quantite,
    required this.minutes,
    required this.coutTemps,
    required this.matiere,
    this.exterieur = 0,
    required this.tauxManquant,
  });
  final String pieceId;
  final String numero;
  final String designation;
  final String societe;
  final DateTime date;

  /// Quantité FAITE (base du calcul par pièce).
  final int quantite;

  /// Temps réel pointé (min), coût du temps (DA, minutes / 60 × taux machine) et matière payée (DA).
  final double minutes;
  final double coutTemps;
  final double matiere;

  /// Sous-traitance payée pour la pièce (DA) : trempe, zingage…
  final double exterieur;

  /// Une machine utilisée n'a pas de taux horaire : le coût du temps est incomplet.
  final bool tauxManquant;

  double get minutesParPiece => minutes / quantite;
  double get coutTempsParPiece => coutTemps / quantite;
  double get matiereParPiece => matiere / quantite;
  double get exterieurParPiece => exterieur / quantite;
}

/// Proposition pour une ligne de devis (moyenne des dernières pièces identiques).
///
///   minutes / pièce   = moyenne des (temps réel / quantité faite)
///   coût temps / pièce = moyenne des (Σ minutes / 60 × taux machine DA/h) / quantité faite
///   matière / pièce   = moyenne des (Σ prix des achats DA) / quantité faite
///   sous-traitance / pièce = moyenne des (Σ coûts des envois DA) / quantité faite
///   prix unitaire     = (coût temps + matière + sous-traitance) / pièce × (1 + marge / 100)
/// La marge : celle du client, sinon celle de la méthode de tarification active, sinon 0.
class SuggestionDevis {
  const SuggestionDevis({
    required this.references,
    required this.minutesParPiece,
    required this.coutTempsParPiece,
    required this.matiereParPiece,
    this.exterieurParPiece,
    required this.margePct,
  });
  final List<ReferenceDevis> references;
  final double? minutesParPiece;
  final double? coutTempsParPiece;
  final double? matiereParPiece;
  final double? exterieurParPiece;
  final double margePct;

  double? get prixUnitaire =>
      coutTempsParPiece == null ? null : (coutTempsParPiece! + (matiereParPiece ?? 0) + (exterieurParPiece ?? 0)) * (1 + margePct / 100);

  /// Calcul pur (testé) à partir des références.
  static SuggestionDevis depuis(List<ReferenceDevis> refs, {required double margePct}) {
    final utiles = refs.where((r) => r.quantite > 0 && r.minutes > 0).toList();
    double? moyenne(double Function(ReferenceDevis) f) =>
        utiles.isEmpty ? null : utiles.fold<double>(0, (t, r) => t + f(r)) / utiles.length;
    return SuggestionDevis(
      references: refs,
      minutesParPiece: moyenne((r) => r.minutesParPiece),
      coutTempsParPiece: moyenne((r) => r.coutTempsParPiece),
      matiereParPiece: moyenne((r) => r.matiereParPiece),
      exterieurParPiece: moyenne((r) => r.exterieurParPiece),
      margePct: margePct,
    );
  }
}

class SaisieLigneDevis {
  const SaisieLigneDevis({
    required this.designation,
    this.reference,
    required this.quantite,
    required this.prixUnitaire,
    this.minutesParPiece,
    this.coutTempsParPiece,
    this.matiereParPiece,
    this.margePct,
  });
  final String designation;
  final String? reference;
  final int quantite;
  final double prixUnitaire;
  final double? minutesParPiece;
  final double? coutTempsParPiece;
  final double? matiereParPiece;
  final double? margePct;
}

class DevisDetail {
  const DevisDetail({required this.devis, required this.societe, required this.lignes});
  final DevisEntete devis;
  final String societe;
  final List<DevisLigne> lignes;
  double get totalHt => lignes.fold(0, (t, l) => t + l.prixUnitaire * l.quantite);
  String get numeroAffiche => devis.numero ?? '—';

  /// Peut être supprimé : un brouillon jamais envoyé, ou un devis de la démo ;
  /// jamais un devis déjà passé en commande.
  bool get supprimable => devis.commandeId == null && (devis.statut == 'brouillon' || (devis.numero ?? '').startsWith('DEMO-'));

  /// D2 — validité dépassée sans réponse (jour local fini).
  bool expire(DateTime maintenant) {
    if (devis.statut != 'envoye') return false;
    final fin = devis.date.toLocal().add(Duration(days: devis.validiteJours));
    final m = maintenant.toLocal();
    return DateTime(fin.year, fin.month, fin.day).isBefore(DateTime(m.year, m.month, m.day));
  }

  /// D2 — envoyé, sans réponse depuis [jours] jours (depuis l'envoi ou la dernière relance).
  bool aRelancer(DateTime maintenant, int jours) =>
      devis.statut == 'envoye' && !(devis.derniereRelance ?? devis.date).add(Duration(days: jours)).isAfter(maintenant);
}

enum ErreurDevis { sansClient, sansLigne, ligneInvalide, dejaConverti, motifRefusObligatoire, pasModifiable }

class DevisException implements Exception {
  const DevisException(this.erreur);
  final ErreurDevis erreur;
  @override
  String toString() => 'DevisException($erreur)';
}

/// Devis à partir des temps réels (V4 du cahier des charges).
class DevisRepository {
  DevisRepository(this.db, this.historique, {Horloge? horloge})
    : horloge = horloge ?? const HorlogeSysteme(),
      sequences = SequencesRepository(db, horloge: horloge);
  final AppDatabase db;
  final HistoriqueRepository historique;
  final Horloge horloge;
  final SequencesRepository sequences;

  static const statuts = ['brouillon', 'envoye', 'accepte', 'refuse', 'remplace'];

  /// D5 — pourquoi le client refuse (+ texte libre).
  static const motifsRefus = ['prix', 'delai', 'concurrent', 'projet_annule', 'sans_reponse', 'autre'];

  /// D2 — relance proposée après N jours sans réponse (Paramètres).
  static const cleJoursRelance = 'devis_relance_jours';
  static const joursRelanceDefaut = 7;

  /// Dernières pièces terminées de même désignation (même client d'abord), avec leurs temps réels.
  Future<List<ReferenceDevis>> references(String designation, {String? clientId, int limite = 5}) async {
    final cle = ClientsRepository.normaliser(designation);
    if (cle.isEmpty) return const [];
    final rows = await db
        .customSelect(
          '''
SELECT p.id, IFNULL(p.numero, '—') AS numero, p.designation, p.quantite_faite AS qf, cl.societe, c.date_commande AS d, c.client_id AS cid
FROM piece p JOIN commande c ON c.id = p.commande_id JOIN client cl ON cl.id = c.client_id
WHERE p.supprime = 0 AND p.quantite_faite > 0
ORDER BY CASE WHEN c.client_id = ?1 THEN 0 ELSE 1 END, c.date_commande DESC
LIMIT 400''',
          variables: [Variable<String>(clientId)],
          readsFrom: {db.pieces, db.commandes, db.clients},
        )
        .get();
    final tarif = TarificationRepository(db, historique, horloge: horloge);
    final res = <ReferenceDevis>[];
    for (final r in rows) {
      if (ClientsRepository.normaliser(r.read<String>('designation')) != cle) continue;
      final id = r.read<String>('id');
      final temps = await tarif.tempsParMachine(id);
      final minutes = temps.fold<double>(0, (t, x) => t + x.minutes);
      if (minutes <= 0) continue;
      final achats = await (db.select(
        db.achats,
      )..where((a) => a.pieceId.equals(id) & a.statut.equals('valide') & a.supprime.equals(false))).get();
      // Même règle que la Tarification : sans ce coût, le devis serait trop bas.
      final envois = await (db.select(
        db.sousTraitances,
      )..where((s) => s.pieceId.equals(id) & s.supprime.equals(false) & s.statut.equals('annule').not())).get();
      res.add(
        ReferenceDevis(
          pieceId: id,
          numero: r.read<String>('numero'),
          designation: r.read<String>('designation'),
          societe: r.read<String>('societe'),
          date: DateTime.parse(r.read<String>('d')),
          quantite: r.read<int>('qf'),
          minutes: minutes,
          coutTemps: temps.fold<double>(0, (t, x) => t + (x.tauxHoraire == null ? 0 : x.minutes / 60 * x.tauxHoraire!)),
          matiere: achats.fold<double>(0, (t, a) => t + (a.prix ?? 0)),
          exterieur: envois.fold<double>(0, (t, s) => t + (s.cout ?? 0)),
          tauxManquant: temps.any((x) => x.tauxHoraire == null && x.minutes > 0),
        ),
      );
      if (res.length >= limite) break;
    }
    return res;
  }

  Future<SuggestionDevis> suggerer(String designation, {required String clientId}) async {
    final client = await (db.select(db.clients)..where((c) => c.id.equals(clientId))).getSingleOrNull();
    final methode = await TarificationRepository(db, historique, horloge: horloge).methodeActive();
    return SuggestionDevis.depuis(
      await references(designation, clientId: clientId),
      margePct: client?.margePct ?? methode?.methode.margePct ?? 0,
    );
  }

  Future<String> _prefixe() async {
    final r = await (db.select(db.parametres)..where((p) => p.cle.equals('prefixe_devis'))).getSingleOrNull();
    final v = r?.valeur.replaceAll('"', '');
    return (v == null || v.isEmpty) ? AppConfig.prefixeDevis : v;
  }

  Future<String> _numero(DateTime date) async {
    final annee = date.toLocal().year;
    return Numerotation.serie(await _prefixe(), annee, await sequences.prochain('DEV', annee: annee));
  }

  Future<String> creer({
    required String clientId,
    required List<SaisieLigneDevis> lignes,
    int validiteJours = 30,
    String? note,
    required bool surServeur,
    required Acteur acteur,
  }) => db.transaction(() async {
    if (clientId.isEmpty) throw const DevisException(ErreurDevis.sansClient);
    if (lignes.isEmpty) throw const DevisException(ErreurDevis.sansLigne);
    for (final l in lignes) {
      if (l.designation.trim().isEmpty || l.quantite <= 0 || l.prixUnitaire < 0) throw const DevisException(ErreurDevis.ligneInvalide);
    }
    final now = horloge.maintenant();
    final id =
        (await db
                .into(db.devisEntetes)
                .insertReturning(
                  DevisEntetesCompanion.insert(
                    numero: Value(surServeur ? await _numero(now) : null),
                    clientId: clientId,
                    date: now,
                    validiteJours: Value(validiteJours),
                    note: Value(note == null || note.trim().isEmpty ? null : note.trim()),
                    createdAt: Value(now),
                    updatedAt: Value(now),
                    appareilOrigine: Value(acteur.appareilId),
                  ),
                ))
            .id;
    for (var i = 0; i < lignes.length; i++) {
      final l = lignes[i];
      await db
          .into(db.devisLignes)
          .insert(
            DevisLignesCompanion.insert(
              devisId: id,
              ordre: i + 1,
              designation: l.designation.trim(),
              reference: Value(l.reference == null || l.reference!.trim().isEmpty ? null : l.reference!.trim()),
              quantite: l.quantite,
              minutesParPiece: Value(l.minutesParPiece),
              coutTempsParPiece: Value(l.coutTempsParPiece),
              matiereParPiece: Value(l.matiereParPiece),
              margePct: Value(l.margePct),
              prixUnitaire: l.prixUnitaire,
              createdAt: Value(now),
              updatedAt: Value(now),
              appareilOrigine: Value(acteur.appareilId),
            ),
          );
    }
    await historique.journaliser(acteur: acteur, entite: 'devis', entiteId: id, action: 'devis_cree', details: {'lignes': lignes.length});
    return id;
  });

  /// Numéros des devis faits hors ligne (appelé sur le Serveur comme pour les commandes).
  Future<void> completer() => db.transaction(() async {
    final sans =
        await (db.select(db.devisEntetes)
              ..where((d) => d.numero.isNull() & d.supprime.equals(false))
              ..orderBy([(d) => OrderingTerm.asc(d.createdAt)]))
            .get();
    for (final d in sans) {
      await (db.update(db.devisEntetes)..where((x) => x.id.equals(d.id))).write(
        DevisEntetesCompanion(numero: Value(await _numero(d.date)), updatedAt: Value(horloge.maintenant())),
      );
    }
  });

  Future<void> changerStatut(String devisId, String statut, {required Acteur acteur}) async {
    final now = horloge.maintenant();
    await (db.update(db.devisEntetes)..where((d) => d.id.equals(devisId))).write(
      DevisEntetesCompanion(statut: Value(statut), updatedAt: Value(now), appareilOrigine: Value(acteur.appareilId)),
    );
    await historique.journaliser(acteur: acteur, entite: 'devis', entiteId: devisId, action: 'devis_$statut');
  }

  /// Devis accepté → commande, délai choisi. D3 : [quantites] = lignes retenues par le
  /// client (id de ligne → quantité ; absente ou 0 = refusée) ; null = tout.
  /// D4 : le prix du devis devient le prix convenu de chaque pièce.
  Future<String> convertirEnCommande(
    String devisId, {
    required DateTime delai,
    Map<String, int>? quantites,
    String? bcClient,
    required bool surServeur,
    required Acteur acteur,
  }) => db.transaction(() async {
    final d = await detail(devisId);
    if (d.devis.commandeId != null) throw const DevisException(ErreurDevis.dejaConverti);
    if (d.devis.statut == 'remplace' || d.devis.statut == 'refuse') throw const DevisException(ErreurDevis.pasModifiable);
    final retenues = [
      for (final l in d.lignes)
        if (quantites == null || (quantites[l.id] ?? 0) > 0) (ligne: l, quantite: quantites?[l.id] ?? l.quantite),
    ];
    if (retenues.isEmpty) throw const DevisException(ErreurDevis.sansLigne);
    final cmd = await CommandesRepository(db, historique, horloge: horloge).creer(
      SaisieCommande(
        clientId: d.devis.clientId,
        delai: delai,
        bcClient: bcClient,
        lignes: [
          for (final r in retenues)
            SaisieLigne(
              designation: r.ligne.designation,
              reference: r.ligne.reference,
              quantite: r.quantite,
              prixConvenu: r.ligne.prixUnitaire,
            ),
        ],
      ),
      acteur: acteur,
      surServeur: surServeur,
    );
    final now = horloge.maintenant();
    await (db.update(db.devisEntetes)..where((x) => x.id.equals(devisId))).write(
      DevisEntetesCompanion(
        statut: const Value('accepte'),
        commandeId: Value(cmd),
        updatedAt: Value(now),
        appareilOrigine: Value(acteur.appareilId),
      ),
    );
    await historique.journaliser(acteur: acteur, entite: 'devis', entiteId: devisId, action: 'devis_converti', details: {'commande': cmd});
    return cmd;
  });

  /// D1 — Nouvelle version : copie modifiable (DEV-…-v2), l'ancienne reste « remplacée ».
  Future<String> nouvelleVersion(String devisId, {required Acteur acteur}) => db.transaction(() async {
    final d = await detail(devisId);
    if (d.devis.commandeId != null || d.devis.statut == 'remplace') throw const DevisException(ErreurDevis.pasModifiable);
    final now = horloge.maintenant();
    final version = d.devis.version + 1;
    final base = d.devis.numero?.replaceFirst(RegExp(r'-v\d+$'), '');
    final id =
        (await db
                .into(db.devisEntetes)
                .insertReturning(
                  DevisEntetesCompanion.insert(
                    numero: Value(base == null ? null : '$base-v$version'),
                    clientId: d.devis.clientId,
                    date: now,
                    validiteJours: Value(d.devis.validiteJours),
                    note: Value(d.devis.note),
                    version: Value(version),
                    remplaceId: Value(d.devis.id),
                    createdAt: Value(now),
                    updatedAt: Value(now),
                    appareilOrigine: Value(acteur.appareilId),
                  ),
                ))
            .id;
    for (final l in d.lignes) {
      await db
          .into(db.devisLignes)
          .insert(
            DevisLignesCompanion.insert(
              devisId: id,
              ordre: l.ordre,
              designation: l.designation,
              reference: Value(l.reference),
              quantite: l.quantite,
              minutesParPiece: Value(l.minutesParPiece),
              coutTempsParPiece: Value(l.coutTempsParPiece),
              matiereParPiece: Value(l.matiereParPiece),
              margePct: Value(l.margePct),
              prixUnitaire: l.prixUnitaire,
              createdAt: Value(now),
              updatedAt: Value(now),
              appareilOrigine: Value(acteur.appareilId),
            ),
          );
    }
    await (db.update(db.devisEntetes)..where((x) => x.id.equals(devisId))).write(
      DevisEntetesCompanion(statut: const Value('remplace'), updatedAt: Value(now), appareilOrigine: Value(acteur.appareilId)),
    );
    await historique.journaliser(
      acteur: acteur,
      entite: 'devis',
      entiteId: id,
      action: 'devis_version',
      details: {'version': version, 'remplace': d.numeroAffiche},
    );
    return id;
  });

  /// Supprime un devis encore en brouillon (jamais envoyé, pas converti) ou un devis de démo. S'il remplaçait
  /// une version précédente, celle-ci redevient un brouillon modifiable. Le numéro n'est
  /// pas réutilisé (un devis n'est pas une pièce comptable : un trou dans la suite est admis).
  Future<void> supprimer(String devisId, {required Acteur acteur}) => db.transaction(() async {
    final d = await detail(devisId);
    if (!d.supprimable) throw const DevisException(ErreurDevis.pasModifiable);
    final now = horloge.maintenant();
    final efface = DevisEntetesCompanion(supprime: const Value(true), updatedAt: Value(now), appareilOrigine: Value(acteur.appareilId));
    await (db.update(db.devisEntetes)..where((x) => x.id.equals(devisId))).write(efface);
    await (db.update(db.devisLignes)..where((x) => x.devisId.equals(devisId))).write(
      DevisLignesCompanion(supprime: const Value(true), updatedAt: Value(now), appareilOrigine: Value(acteur.appareilId)),
    );
    final precedent = d.devis.remplaceId;
    if (precedent != null) {
      await (db.update(db.devisEntetes)..where((x) => x.id.equals(precedent) & x.statut.equals('remplace'))).write(
        DevisEntetesCompanion(statut: const Value('brouillon'), updatedAt: Value(now), appareilOrigine: Value(acteur.appareilId)),
      );
    }
    await historique.journaliser(
      acteur: acteur,
      entite: 'devis',
      entiteId: devisId,
      action: 'devis_supprime',
      details: {'numero': d.numeroAffiche},
    );
  });

  /// Modifier une ligne d'un devis en brouillon (nouvelle version : quantité, prix, délai…).
  Future<void> modifierLigne(String ligneId, {int? quantite, double? prixUnitaire, required Acteur acteur}) async {
    final l = await (db.select(db.devisLignes)..where((x) => x.id.equals(ligneId))).getSingle();
    final d = await (db.select(db.devisEntetes)..where((x) => x.id.equals(l.devisId))).getSingle();
    if (d.statut != 'brouillon') throw const DevisException(ErreurDevis.pasModifiable);
    if ((quantite ?? 1) <= 0 || (prixUnitaire ?? 0) < 0) throw const DevisException(ErreurDevis.ligneInvalide);
    await (db.update(db.devisLignes)..where((x) => x.id.equals(ligneId))).write(
      DevisLignesCompanion(
        quantite: quantite == null ? const Value.absent() : Value(quantite),
        prixUnitaire: prixUnitaire == null ? const Value.absent() : Value(prixUnitaire),
        updatedAt: Value(horloge.maintenant()),
        appareilOrigine: Value(acteur.appareilId),
      ),
    );
  }

  /// D5 — Refus du client : motif obligatoire (liste) + texte libre.
  Future<void> refuser(String devisId, {required String motif, String? texte, required Acteur acteur}) async {
    if (!motifsRefus.contains(motif) || (motif == 'autre' && (texte ?? '').trim().isEmpty)) {
      throw const DevisException(ErreurDevis.motifRefusObligatoire);
    }
    final now = horloge.maintenant();
    await (db.update(db.devisEntetes)..where((d) => d.id.equals(devisId))).write(
      DevisEntetesCompanion(
        statut: const Value('refuse'),
        motifRefus: Value(motif),
        motifRefusTexte: Value((texte ?? '').trim().isEmpty ? null : texte!.trim()),
        updatedAt: Value(now),
        appareilOrigine: Value(acteur.appareilId),
      ),
    );
    await historique.journaliser(
      acteur: acteur,
      entite: 'devis',
      entiteId: devisId,
      action: 'devis_refuse',
      motif: motif,
      details: {'texte': texte?.trim()},
    );
  }

  /// D2 — Le client a été relancé (la prochaine relance est proposée N jours après).
  Future<void> relancer(String devisId, {required Acteur acteur}) async {
    final now = horloge.maintenant();
    await (db.update(db.devisEntetes)..where((d) => d.id.equals(devisId))).write(
      DevisEntetesCompanion(derniereRelance: Value(now), updatedAt: Value(now), appareilOrigine: Value(acteur.appareilId)),
    );
    await historique.journaliser(acteur: acteur, entite: 'devis', entiteId: devisId, action: 'devis_relance');
  }

  /// D5 — Pourquoi on perd des devis : nombre de refus par motif.
  Future<Map<String, int>> refusParMotif() async => {
    for (final r
        in await db
            .customSelect(
              "SELECT motif_refus AS m, COUNT(*) AS n FROM devis WHERE supprime = 0 AND statut = 'refuse' AND motif_refus IS NOT NULL GROUP BY motif_refus",
            )
            .get())
      r.read<String>('m'): r.read<int>('n'),
  };

  Future<DevisDetail> detail(String devisId) async {
    final d = await (db.select(db.devisEntetes)..where((x) => x.id.equals(devisId))).getSingle();
    final c = await (db.select(db.clients)..where((x) => x.id.equals(d.clientId))).getSingle();
    final lignes =
        await (db.select(db.devisLignes)
              ..where((l) => l.devisId.equals(devisId) & l.supprime.equals(false))
              ..orderBy([(l) => OrderingTerm.asc(l.ordre)]))
            .get();
    return DevisDetail(devis: d, societe: c.societe, lignes: lignes);
  }

  Stream<List<DevisDetail>> surveiller({int limite = 300, Periode? periode}) =>
      (db.select(db.devisEntetes)
            ..where(
              (d) =>
                  d.supprime.equals(false) &
                  (periode == null
                      ? const Constant(true)
                      : d.date.isBiggerOrEqualValue(periode.debut.toUtc()) & d.date.isSmallerThanValue(periode.finExclue.toUtc())),
            )
            ..orderBy([(d) => OrderingTerm.desc(d.date)])
            ..limit(limite))
          .watch()
          .asyncMap((ds) async {
            if (ds.isEmpty) return const <DevisDetail>[];
            final ids = ds.map((d) => d.id).toList();
            final lignes =
                await (db.select(db.devisLignes)
                      ..where((l) => l.devisId.isIn(ids) & l.supprime.equals(false))
                      ..orderBy([(l) => OrderingTerm.asc(l.ordre)]))
                    .get();
            final clients = {
              for (final c in await (db.select(db.clients)..where((c) => c.id.isIn(ds.map((d) => d.clientId).toSet().toList()))).get())
                c.id: c.societe,
            };
            return [
              for (final d in ds)
                DevisDetail(
                  devis: d,
                  societe: clients[d.clientId] ?? '?',
                  lignes: [
                    for (final l in lignes)
                      if (l.devisId == d.id) l,
                  ],
                ),
            ];
          });
}
