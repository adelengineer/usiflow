import 'dart:io';
import 'dart:isolate';

import 'package:drift/drift.dart';

import '../../data/db/database.dart';
import '../util/horloge.dart';
import 'xlsx.dart';

/// Instantané des tables lues pour l'export (objets simples, transmissibles à un isolate).
class _DonneesExport {
  const _DonneesExport({
    required this.clients,
    required this.matieres,
    required this.commandes,
    required this.pieces,
    required this.plans,
    required this.livraisons,
    required this.lignesBl,
    required this.paiements,
  });
  final Map<String, Client> clients;
  final Map<String, String> matieres;
  final List<Commande> commandes;
  final List<Piece> pieces;
  final List<Plan> plans;
  final Map<String, Livraison> livraisons;
  final List<LivraisonLigne> lignesBl;
  final List<Paiement> paiements;
}

/// Résultat d'un export : fichiers écrits, fichiers ouverts dans Excel (non remplacés).
class ResultatExport {
  const ResultatExport({required this.dossier, required this.classeurs, required this.fichiersCopies, required this.verrouilles});
  final Directory dossier;
  final int classeurs;
  final int fichiersCopies;
  final List<String> verrouilles;
}

/// Export Excel organisé par société, lisible SANS UsiFlow (si le programme ou le PC tombe en panne).
///
/// ```
/// <dossier>/
///   UsiFlow - Toutes les commandes.xlsx
///   <Société>/
///     <Société> - Commandes.xlsx      (Commandes, Livraisons, Paiements)
///     Fichiers/<N° pièce> - <désignation> - <indice ou nom>.<ext>
/// ```
/// Les plans, photos et fichiers CAO sont copiés dans `Fichiers` et liés depuis Excel.
class ExportExcelService {
  ExportExcelService(this.db, {required this.dossier, this.dossierPlans, Map<String, String>? libellesEtapes, Horloge? horloge})
    : libellesEtapes = libellesEtapes ?? libellesFr,
      horloge = horloge ?? const HorlogeSysteme();

  final AppDatabase db;
  final Directory dossier;
  final Directory? dossierPlans;
  final Map<String, String> libellesEtapes;
  final Horloge horloge;

  static const nomGlobal = 'UsiFlow - Toutes les commandes.xlsx';
  static const libellesFr = {
    'commande': 'Commande',
    'ingenieur': 'Préparation',
    'achats': 'Achats',
    'fabrication': 'Fabrication',
    'controle': 'Contrôle',
    'tarification': 'Tarification',
    'livraison': 'Livraison',
    'paiement': 'Paiement',
    'archive': 'Archivée (payée)',
  };

  /// Nom de dossier / fichier Windows valide.
  static String nomSur(String s) {
    var r = s.replaceAll(RegExp(r'[<>:"/\\|?*\x00-\x1F]'), ' ').replaceAll(RegExp(r'\s+'), ' ').trim();
    r = r.replaceAll(RegExp(r'[. ]+$'), '');
    if (r.isEmpty) r = 'Sans nom';
    if (RegExp(r'^(CON|PRN|AUX|NUL|COM\d|LPT\d)$', caseSensitive: false).hasMatch(r)) r = '_$r';
    return r.length > 80 ? r.substring(0, 80).trim() : r;
  }

  static const _entetesCommandes = [
    'N° commande',
    'Date commande',
    'N° pièce',
    'Désignation',
    'Référence',
    'Quantité',
    'État',
    'Délai', //
    'Qté faite',
    'Qté acceptée',
    'Qté livrée',
    'Matière',
    'Brut',
    'Priorité',
    'Prix unitaire (DA)',
    'Montant (DA)',
    'BL', 'Payé le', 'Plan', 'Fichiers CAO',
  ];
  static const _largeurs = <double>[16, 13, 18, 30, 16, 9, 16, 12, 9, 11, 10, 18, 16, 10, 15, 14, 22, 12, 22, 30];

  /// Lit la base (requêtes SQL dans l'isolate de drift), puis construit les classeurs, copie les
  /// fichiers et compresse les .xlsx dans un ISOLATE séparé : l'écran du PC ne se fige plus
  /// pendant l'export (4 à 7 s sur une grosse base, mesuré en v0.3.33).
  Future<ResultatExport> exporter() async {
    final donnees = await _lire();
    final cheminDossier = dossier.path;
    final cheminPlans = dossierPlans?.path;
    final libelles = libellesEtapes;
    final (classeurs, copies, verrouilles) = await Isolate.run(
      () => _construire(donnees, cheminDossier, cheminPlans, libelles),
      debugName: 'export-excel',
    );
    return ResultatExport(dossier: dossier, classeurs: classeurs, fichiersCopies: copies, verrouilles: verrouilles);
  }

  Future<_DonneesExport> _lire() async => _DonneesExport(
    clients: {for (final c in await db.select(db.clients).get()) c.id: c},
    matieres: {for (final m in await db.select(db.matieres).get()) m.id: m.nom},
    commandes:
        await (db.select(db.commandes)
              ..where((c) => c.supprime.equals(false))
              ..orderBy([(c) => OrderingTerm.asc(c.dateCommande)]))
            .get(),
    pieces: await (db.select(db.pieces)..where((p) => p.supprime.equals(false))).get(),
    plans: await (db.select(db.plans)..where((p) => p.supprime.equals(false))).get(),
    livraisons: {
      for (final l in await (db.select(db.livraisons)..where((l) => l.supprime.equals(false) & l.statut.equals('valide'))).get()) l.id: l,
    },
    lignesBl: await (db.select(db.livraisonLignes)..where((l) => l.supprime.equals(false))).get(),
    paiements:
        await (db.select(db.paiements)
              ..where((p) => p.supprime.equals(false) & p.statut.equals('valide'))
              ..orderBy([(p) => OrderingTerm.asc(p.date)]))
            .get(),
  );

  /// Tourne dans un isolate : pas d'accès à la base ni à `this`, seulement aux [d]onnées lues.
  static Future<(int, int, List<String>)> _construire(
    _DonneesExport d,
    String cheminDossier,
    String? cheminPlans,
    Map<String, String> libellesEtapes,
  ) async {
    final dossier = Directory(cheminDossier);
    final dossierPlans = cheminPlans == null ? null : Directory(cheminPlans);
    await dossier.create(recursive: true);
    final clients = d.clients;
    final matieres = d.matieres;
    final commandes = d.commandes;
    final parCommande = <String, List<Piece>>{};
    for (final p in d.pieces) {
      (parCommande[p.commandeId] ??= []).add(p);
    }
    final plansParId = {for (final p in d.plans) p.id: p};
    final caoParPiece = <String, List<Plan>>{};
    for (final p in d.plans.where((p) => p.typeFichier == 'cao' && p.pieceId != null)) {
      (caoParPiece[p.pieceId!] ??= []).add(p);
    }
    final livraisons = d.livraisons;
    final blParPiece = <String, List<LivraisonLigne>>{};
    for (final l in d.lignesBl.where((l) => livraisons.containsKey(l.livraisonId))) {
      (blParPiece[l.pieceId] ??= []).add(l);
    }
    final paiements = d.paiements;
    final payeParBl = <String, DateTime>{};
    for (final p in paiements.where((p) => p.livraisonId != null)) {
      payeParBl[p.livraisonId!] = p.date;
    }

    final globale = FeuilleXlsx('Toutes les commandes', ['Société', ..._entetesCommandes], largeurs: <double>[24, ..._largeurs]);
    var classeurs = 0;
    var copies = 0;
    final verrouilles = <String>[];
    final parClient = <String, List<Commande>>{};
    for (final c in commandes) {
      (parClient[c.clientId] ??= []).add(c);
    }

    for (final MapEntry(key: clientId, value: cmds) in parClient.entries) {
      final client = clients[clientId];
      final societe = client?.societe ?? clientId;
      final dossierSociete = Directory('${dossier.path}${Platform.pathSeparator}${nomSur(societe)}');
      final dossierFichiers = Directory('${dossierSociete.path}${Platform.pathSeparator}Fichiers');
      await dossierSociete.create(recursive: true);

      final fCmd = FeuilleXlsx('Commandes', _entetesCommandes, largeurs: _largeurs);
      final fBl = FeuilleXlsx(
        'Livraisons',
        ['N° BL', 'Date', 'N° pièce', 'Désignation', 'Quantité', 'Prix unitaire (DA)', 'Montant (DA)', 'Reçu par'],
        largeurs: <double>[20, 12, 18, 30, 10, 15, 14, 18],
      );
      final fPay = FeuilleXlsx('Paiements', ['Date', 'Montant (DA)', 'Mode', 'BL', 'Note'], largeurs: <double>[12, 14, 14, 20, 40]);

      for (final c in cmds) {
        final numCmd = c.numero ?? c.numeroProvisoire ?? '';
        final ps = (parCommande[c.id] ?? const <Piece>[])..sort((a, b) => a.ligne.compareTo(b.ligne));
        for (final p in ps) {
          final numPiece = p.numero ?? '$numCmd-${p.ligne.toString().padLeft(2, '0')}';
          final bls = blParPiece[p.id] ?? const <LivraisonLigne>[];
          final payes = [for (final b in bls) payeParBl[b.livraisonId]].whereType<DateTime>().toList()..sort();
          final toutPaye = bls.isNotEmpty && bls.every((b) => payeParBl.containsKey(b.livraisonId));

          Future<Lien?> lier(Plan plan, String suffixe) async {
            final source = dossierPlans == null ? null : File('${dossierPlans.path}${Platform.pathSeparator}${plan.fichier}');
            if (source == null || !await source.exists()) return null;
            final ext = plan.fichier.contains('.') ? plan.fichier.substring(plan.fichier.lastIndexOf('.')) : '';
            final nom = nomSur('$numPiece - ${p.designation} - $suffixe');
            final cible = File('${dossierFichiers.path}${Platform.pathSeparator}$nom$ext');
            if (!await cible.exists() || await cible.length() != await source.length()) {
              await dossierFichiers.create(recursive: true);
              await source.copy(cible.path);
              copies++;
            }
            return Lien(suffixe, 'Fichiers/$nom$ext');
          }

          final plan = p.planId == null ? null : plansParId[p.planId!];
          final lienPlan = plan == null ? null : await lier(plan, 'Plan indice ${plan.indice}');
          final liensCao = <Lien>[];
          for (final f in caoParPiece[p.id] ?? const <Plan>[]) {
            final nomOriginal = f.nomOriginal ?? f.fichier;
            final base = nomOriginal.contains('.') ? nomOriginal.substring(0, nomOriginal.lastIndexOf('.')) : nomOriginal;
            final l = await lier(f, base);
            if (l != null) liensCao.add(l);
          }
          final prix = p.prixFinal;
          final ligne = <CelluleXlsx?>[
            Texte(numCmd),
            Jour(c.dateCommande.toLocal()),
            Texte(numPiece),
            Texte(p.designation),
            if (p.reference != null) Texte(p.reference!) else null,
            Nombre(p.quantite),
            Texte(p.statut == 'annulee' ? 'Annulée' : (libellesEtapes[p.etapeActuelle] ?? p.etapeActuelle)),
            Jour(c.delai.toLocal()),
            Nombre(p.quantiteFaite),
            Nombre(p.quantiteAcceptee),
            Nombre(p.quantiteLivree),
            if (c.matiereClient)
              const Texte('Fournie par le client')
            else if (p.matiereId != null)
              Texte(matieres[p.matiereId] ?? '')
            else
              null,
            if (p.brut != null) Texte(p.brut!) else null,
            Texte(p.priorite),
            if (prix != null) Nombre(prix, decimales: true) else null,
            if (prix != null) Nombre(prix * p.quantite, decimales: true) else null,
            if (bls.isNotEmpty) Texte({for (final b in bls) livraisons[b.livraisonId]!.numeroBl}.join(', ')) else null,
            if (toutPaye) Jour(payes.last.toLocal()) else if (payes.isNotEmpty) Texte('Partiel (${_jj(payes.last)})') else null,
            lienPlan,
            if (liensCao.isNotEmpty) liensCao.first else null,
          ];
          fCmd.lignes.add(ligne);
          // Autres fichiers CAO : une ligne de lien chacun sous la pièce.
          for (final l in liensCao.skip(1)) {
            fCmd.lignes.add([...List<CelluleXlsx?>.filled(_entetesCommandes.length - 1, null), l]);
          }
          globale.lignes.add([Texte(societe), ...ligne.map((x) => x is Lien ? Lien(x.texte, '${nomSur(societe)}/${x.cible}') : x)]);

          for (final b in bls) {
            final bl = livraisons[b.livraisonId]!;
            fBl.lignes.add([
              Texte(bl.numeroBl),
              Jour(bl.date.toLocal()),
              Texte(numPiece),
              Texte(p.designation),
              Nombre(b.quantite),
              if (b.prixUnitaire != null) Nombre(b.prixUnitaire!, decimales: true) else null,
              if (b.prixUnitaire != null) Nombre(b.prixUnitaire! * b.quantite, decimales: true) else null,
              if (bl.recuPar != null) Texte(bl.recuPar!) else null,
            ]);
          }
        }
      }
      for (final pay in paiements.where((x) => x.clientId == clientId)) {
        fPay.lignes.add([
          Jour(pay.date.toLocal()),
          Nombre(pay.montant, decimales: true),
          Texte(pay.mode),
          if (pay.livraisonId != null && livraisons[pay.livraisonId] != null) Texte(livraisons[pay.livraisonId]!.numeroBl) else null,
          if (pay.note != null) Texte(pay.note!) else null,
        ]);
      }
      fBl.lignes.sort((a, b) => (a[1] as Jour).valeur.compareTo((b[1] as Jour).valeur));
      final f = File('${dossierSociete.path}${Platform.pathSeparator}${nomSur(societe)} - Commandes.xlsx');
      if (await _ecrire(f, Xlsx.ecrire([fCmd, fBl, fPay]))) {
        classeurs++;
      } else {
        verrouilles.add(f.path);
      }
    }
    final g = File('${dossier.path}${Platform.pathSeparator}$nomGlobal');
    if (await _ecrire(g, Xlsx.ecrire([globale]))) {
      classeurs++;
    } else {
      verrouilles.add(g.path);
    }
    return (classeurs, copies, verrouilles);
  }

  static String _jj(DateTime d) {
    final l = d.toLocal();
    return '${l.day.toString().padLeft(2, '0')}/${l.month.toString().padLeft(2, '0')}/${l.year}';
  }

  /// Écriture atomique ; renvoie false si le fichier est ouvert dans Excel (Windows le verrouille).
  static Future<bool> _ecrire(File f, Uint8List octets) async {
    final tmp = File('${f.path}.tmp');
    await tmp.writeAsBytes(octets, flush: true);
    try {
      await tmp.rename(f.path);
      return true;
    } on FileSystemException {
      try {
        await tmp.delete();
      } on FileSystemException {
        // Rien à nettoyer.
      }
      return false;
    }
  }
}
