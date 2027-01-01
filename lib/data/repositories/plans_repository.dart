import 'dart:io';

import 'package:drift/drift.dart';

import '../../core/util/horloge.dart';
import '../../core/util/ids.dart';
import '../db/database.dart';
import 'historique_repository.dart';
import 'notifications_repository.dart';

enum ErreurPlan { formatNonSupporte, fichierVide, fichierTropGros, pieceInconnue }

class PlanException implements Exception {
  const PlanException(this.erreur);
  final ErreurPlan erreur;
  @override
  String toString() => 'PlanException($erreur)';
}

/// Plans (PDF) et photos des pièces.
///
/// Le fichier est copié dans le dossier des plans (`<données>/Plans/<id>.<ext>`),
/// hors base de données ; la base garde le nom, le type et l'indice (A, B, …).
/// Remplacer un plan crée un nouvel indice : l'ancien fichier reste conservé.
/// Les appareils reçoivent la ligne par la synchronisation puis téléchargent
/// le fichier au Serveur la première fois qu'on l'ouvre.
class PlansRepository {
  PlansRepository(this.db, this.historique, {required this.dossier, Horloge? horloge}) : horloge = horloge ?? const HorlogeSysteme();

  final AppDatabase db;
  final HistoriqueRepository historique;
  final Horloge horloge;

  /// Dossier local des fichiers (null en test sans disque).
  final Directory? dossier;

  static const extensionsPdf = {'pdf'};
  static const extensionsImage = {'jpg', 'jpeg', 'png', 'webp', 'bmp', 'gif'};

  /// Fichiers CAO / FAO : gardés et ouverts avec le logiciel du PC (pas d'aperçu).
  static const extensionsCao = {
    'dxf', 'dwg', 'step', 'stp', 'igs', 'iges', 'stl', 'x_t', 'x_b', 'sat', '3mf', //
    'sldprt', 'sldasm', 'slddrw', 'ipt', 'iam', 'idw', 'catpart', 'catproduct', 'prt', 'f3d', 'nc', 'tap', 'mpf',
  };
  static List<String> get extensionsAcceptees => [...extensionsPdf, ...extensionsImage, ...extensionsCao];

  /// 50 Mo : un plan scanné ou une photo de téléphone tient largement dessous.
  static const tailleMax = 50 * 1024 * 1024;

  static String? typeDe(String nomFichier) {
    final i = nomFichier.lastIndexOf('.');
    if (i < 0) return null;
    final ext = nomFichier.substring(i + 1).toLowerCase();
    if (extensionsPdf.contains(ext)) return 'pdf';
    if (extensionsImage.contains(ext)) return 'image';
    if (extensionsCao.contains(ext)) return 'cao';
    return null;
  }

  static String _extension(String nomFichier) => nomFichier.substring(nomFichier.lastIndexOf('.') + 1).toLowerCase();

  /// Indice d'un fichier joint (photo, CAO) : ce n'est pas un plan.
  static const indiceJoint = '-';
  static bool estPhotoJointe(Plan p) => p.typeFichier == 'image' && p.indice == indiceJoint;

  static String indiceSuivant(String? indice) {
    if (indice == null || indice.isEmpty) return 'A';
    final c = indice.codeUnitAt(indice.length - 1);
    if (c >= 0x41 && c < 0x5A) return indice.substring(0, indice.length - 1) + String.fromCharCode(c + 1);
    return '${indice}A';
  }

  File? fichierLocal(Plan p) => dossier == null ? null : File('${dossier!.path}${Platform.pathSeparator}${p.fichier}');

  /// Plan actuel de la pièce.
  Stream<Plan?> surveillerPourPiece(String pieceId) {
    final q = db.select(db.plans).join([innerJoin(db.pieces, db.pieces.planId.equalsExp(db.plans.id))])
      ..where(db.pieces.id.equals(pieceId) & db.plans.supprime.equals(false));
    return q.watchSingleOrNull().map((r) => r?.readTable(db.plans));
  }

  /// Tous les fichiers joints à la pièce (plans de tous indices, photos, CAO), du plus récent au plus ancien.
  Stream<List<Plan>> surveillerFichiersPiece(String pieceId) =>
      (db.select(db.plans)
            ..where((p) => p.pieceId.equals(pieceId) & p.supprime.equals(false))
            ..orderBy([(p) => OrderingTerm.desc(p.date)]))
          .watch();

  Future<Plan?> parId(String id) => (db.select(db.plans)..where((p) => p.id.equals(id))).getSingleOrNull();

  /// Dernier plan de cet article du client (proposé pour une nouvelle commande du même article).
  Future<Plan?> dernierPourArticle(String articleClientId) =>
      (db.select(db.plans)
            ..where(
              (p) =>
                  p.articleClientId.equals(articleClientId) &
                  p.supprime.equals(false) &
                  p.typeFichier.isNotValue('cao') &
                  p.indice.isNotValue(indiceJoint),
            )
            ..orderBy([(p) => OrderingTerm.desc(p.date)])
            ..limit(1))
          .getSingleOrNull();

  /// Attache un plan (PDF ou image) à la pièce. Remplace le précédent (nouvel indice).
  /// [joint] : photo ajoutée à la pièce (défaut, montage…) sans toucher à son plan.
  Future<Plan> ajouter({
    required String pieceId,
    required String nomFichier,
    required Uint8List contenu,
    bool joint = false,
    required Acteur acteur,
  }) async {
    final type = typeDe(nomFichier);
    if (type == null) throw const PlanException(ErreurPlan.formatNonSupporte);
    if (contenu.isEmpty) throw const PlanException(ErreurPlan.fichierVide);
    if (contenu.length > tailleMax) throw const PlanException(ErreurPlan.fichierTropGros);
    final piece = await (db.select(db.pieces)..where((p) => p.id.equals(pieceId))).getSingleOrNull();
    if (piece == null) throw const PlanException(ErreurPlan.pieceInconnue);
    // Un fichier CAO est joint à la pièce sans remplacer son plan affiché (PDF / photo).
    final cao = joint || type == 'cao';
    final ancien = cao || piece.planId == null ? null : await parId(piece.planId!);

    final now = horloge.maintenant();
    final id = nouvelId();
    final nom = '$id.${_extension(nomFichier)}';
    if (dossier != null) {
      await dossier!.create(recursive: true);
      final tmp = File('${dossier!.path}${Platform.pathSeparator}$nom.tmp');
      await tmp.writeAsBytes(contenu, flush: true);
      await tmp.rename('${dossier!.path}${Platform.pathSeparator}$nom');
    }
    return db.transaction(() async {
      final plan = await db
          .into(db.plans)
          .insertReturning(
            PlansCompanion.insert(
              id: Value(id),
              articleClientId: Value(piece.articleClientId),
              pieceId: Value(pieceId),
              nomOriginal: Value(nomFichier),
              fichier: nom,
              typeFichier: type,
              indice: Value(cao ? indiceJoint : indiceSuivant(ancien?.indice)),
              date: now,
              createdAt: Value(now),
              updatedAt: Value(now),
              appareilOrigine: Value(acteur.appareilId),
            ),
          );
      if (!cao) {
        await (db.update(db.pieces)..where((p) => p.id.equals(pieceId))).write(
          PiecesCompanion(planId: Value(plan.id), updatedAt: Value(now), appareilOrigine: Value(acteur.appareilId)),
        );
      }
      await historique.journaliser(
        acteur: acteur,
        entite: 'piece',
        entiteId: pieceId,
        pieceId: pieceId,
        action: joint
            ? 'photo_ajoutee'
            : cao
            ? 'fichier_cao_ajoute'
            : (ancien == null ? 'plan_ajoute' : 'plan_remplace'),
        details: {'planId': plan.id, 'indice': plan.indice, 'nom': nomFichier},
      );
      // Nouvel indice : les ouvriers qui ont la pièce dans leur file sont prévenus.
      if (!cao && ancien != null) {
        await NotificationsRepository(
          db,
          historique,
          horloge: horloge,
        ).envoyerAuxOuvriersDeLaPiece(pieceId, TypeNotification.planModifie, texte: '${ancien.indice} → ${plan.indice}', acteur: acteur);
      }
      return plan;
    });
  }

  /// Lit le fichier local s'il est là (Serveur, ou déjà téléchargé).
  Future<Uint8List?> lireLocal(Plan p) async {
    final f = fichierLocal(p);
    if (f == null || !await f.exists()) return null;
    return f.readAsBytes();
  }

  /// Garde en cache un fichier reçu du Serveur.
  Future<void> enregistrerCache(Plan p, Uint8List contenu) async {
    final f = fichierLocal(p);
    if (f == null) return;
    await f.parent.create(recursive: true);
    final tmp = File('${f.path}.tmp');
    await tmp.writeAsBytes(contenu, flush: true);
    await tmp.rename(f.path);
  }
}
