import 'dart:convert';

import 'package:drift/drift.dart';

import '../../core/util/horloge.dart';
import '../db/database.dart';

/// Paramètres de l'atelier (clé → valeur JSON). Clés connues :
/// `nom_atelier`, `prefixe_commande`, `prefixe_bl`, `prefixe_facture`, `sauvegardes_conservees`.
class ParametresRepository {
  ParametresRepository(this.db, {Horloge? horloge}) : horloge = horloge ?? const HorlogeSysteme();
  final AppDatabase db;
  final Horloge horloge;

  Future<T?> lire<T>(String cle) async {
    final p = await (db.select(db.parametres)..where((x) => x.cle.equals(cle))).getSingleOrNull();
    return p == null ? null : jsonDecode(p.valeur) as T?;
  }

  Stream<T?> surveiller<T>(String cle) => (db.select(
    db.parametres,
  )..where((x) => x.cle.equals(cle))).watchSingleOrNull().map((p) => p == null ? null : jsonDecode(p.valeur) as T?);

  Future<void> ecrire(String cle, Object? valeur, {String? appareilId}) async {
    final now = horloge.maintenant();
    final existant = await (db.select(db.parametres)..where((x) => x.cle.equals(cle))).getSingleOrNull();
    if (existant == null) {
      await db
          .into(db.parametres)
          .insert(
            ParametresCompanion.insert(
              cle: cle,
              valeur: jsonEncode(valeur),
              createdAt: Value(now),
              updatedAt: Value(now),
              appareilOrigine: Value(appareilId),
            ),
          );
    } else {
      await (db.update(db.parametres)..where((x) => x.id.equals(existant.id))).write(
        ParametresCompanion(valeur: Value(jsonEncode(valeur)), updatedAt: Value(now), appareilOrigine: Value(appareilId)),
      );
    }
  }
}
