import 'dart:io';
import 'dart:math';

import 'package:drift/drift.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../core/security/hachage.dart';
import '../../core/util/horloge.dart';
import '../../data/db/database.dart';
import '../../data/repositories/atelier_repository.dart';
import '../../data/repositories/clients_repository.dart';
import '../../data/repositories/commandes_repository.dart';
import '../../data/repositories/devis_repository.dart';
import '../../data/repositories/flux_repository.dart';
import '../../data/repositories/historique_repository.dart';
import '../../data/repositories/journee_repository.dart';
import '../../data/repositories/listes_repository.dart';
import '../../data/repositories/machines_repository.dart';
import '../../data/repositories/matieres_repository.dart';
import '../../data/repositories/plans_repository.dart';
import '../../data/repositories/roles_repository.dart';
import '../../data/repositories/tarification_repository.dart';
import '../../data/repositories/utilisateurs_repository.dart';
import '../dimension_matiere.dart';
import '../etapes.dart';
import '../permissions.dart';

import 'demo_service.dart';

/// « Grande démo » (test de charge, demande d'Adel 2026-12-12) : un atelier fictif
/// rempli comme après deux mois de travail.
///
/// - 32 machines, 40 ouvriers + 6 personnes de bureau, 25 clients complets, 13 matières ;
/// - 520 commandes réparties sur 46 jours ouvrés (vendredi = repos) ;
/// - chaque pièce suit le vrai flux par les repositories : préparation (gamme + temps
///   estimés + plan PDF), achat, affectation dans les files des machines, DÉBUT /
///   PAUSE (motif) / REPRISE / FIN, contrôle (rejets → retouche), tarification, BL
///   (parfois partiel), paiements (parfois en deux fois), archive ;
/// - aujourd'hui : machines en marche ou en pause à l'heure actuelle.
///
/// Toutes les valeurs (taux horaires, prix matière, temps) sont des EXEMPLES de démo,
/// pas des références. Numéros « DEMO-… » : la numérotation réelle n'est jamais consommée.
class SimulationGrandeDemo {
  SimulationGrandeDemo(this.db, {required this.hachage, required this.reel, this.dossierPlans, this.progression, int graine = 2026})
    : _r = Random(graine);

  final AppDatabase db;
  final Hachage hachage;
  final DateTime reel;
  final Directory? dossierPlans;
  final void Function(int fait, int total)? progression;
  final Random _r;

  static const appareil = 'demo';
  static const pin = DemoService.pinOuvriers;
  static const motDePasseBureau = DemoService.motDePasse;
  static const nombreCommandes = 520;
  static const joursOuvres = 46;

  late final HorlogeFixe h = HorlogeFixe(reel);
  late final _historique = HistoriqueRepository(db, horloge: h);
  late final _roles = RolesRepository(db, _historique, horloge: h);
  late final _utilisateurs = UtilisateursRepository(db, _historique, _roles, hachage: hachage, horloge: h);
  late final _clients = ClientsRepository(db, _historique, horloge: h);
  late final _machinesRepo = MachinesRepository(db, _historique, horloge: h);
  late final _matieres = MatieresRepository(db, _historique, horloge: h);
  late final _commandes = CommandesRepository(db, _historique, horloge: h);
  late final _flux = FluxRepository(db, _historique, horloge: h);
  late final _atelier = AtelierRepository(db, _historique, _flux, horloge: h);
  late final _journee = JourneeRepository(db, _historique, horloge: h);
  late final _listes = ListesRepository(db, _historique);
  late final _tarifs = TarificationRepository(db, _historique, horloge: h);
  late final _devis = DevisRepository(db, _historique, horloge: h);
  late final _plans = PlansRepository(db, _historique, dossier: dossierPlans, horloge: h);

  // ------------------------------------------------------------------ état
  final _machines = <_Machine>[];
  final _ouvriers = <String>[];
  final _papier = <String>{};
  final _absents = <String>{};
  final _clientsIds = <String>[];
  final _contacts = <String, List<String>>{};
  final _matiereIds = <String, String>{};
  final _articleStock = <String, String>{};
  final _pieces = <_Piece>[];
  final _bls = <_Bl>[];
  final _plansPdf = <String, Uint8List>{};
  late Acteur _resp, _ing, _ach, _liv, _compta;
  late List<Acteur> _controleurs;
  late Map<String, String> _motifPause, _motifRejet, _motifRetour;
  var _numCmd = 0, _numBl = 0, _numDevis = 0;
  late DateTime _ws, _we;
  late bool _aujourdhui;

  T _choix<T>(List<T> l) => l[_r.nextInt(l.length)];
  int _entre(int a, int b) => a + _r.nextInt(b - a + 1);
  double _reelEntre(double a, double b) => a + _r.nextDouble() * (b - a);
  Duration _min(num m) => Duration(seconds: (m * 60).round());
  Acteur _a(String id) => Acteur(utilisateurId: id, appareilId: appareil);

  Future<void> executer() async {
    final jours = _jours();
    await _preparerReferentiel(jours.first);
    // Répartition des commandes sur les jours (un peu plus en fin de période).
    final parJour = List.filled(jours.length, 0);
    for (var i = 0; i < nombreCommandes; i++) {
      parJour[min(jours.length - 1, (sqrt(_r.nextDouble()) * jours.length).floor())]++;
    }
    for (var j = 0; j < jours.length; j++) {
      await db.transaction(() => _jour(jours[j], parJour[j], dernier: j == jours.length - 1));
      progression?.call(j + 1, jours.length);
    }
    // Une machine en panne en ce moment (sans travail en cours).
    final panne = _machines.where((m) => m.type == 'Fraiseuse' && !m.enCours).firstOrNull;
    if (panne != null) {
      h.valeur = reel.subtract(const Duration(minutes: 90));
      await _machinesRepo.definirEnPanne(panne.id, true, acteur: _resp);
    }
  }

  List<DateTime> _jours() {
    final l = reel.toLocal();
    final auj = DateTime(l.year, l.month, l.day);
    final res = <DateTime>[auj];
    var d = auj;
    while (res.length <= joursOuvres) {
      d = DateTime(d.year, d.month, d.day - 1);
      if (d.weekday != DateTime.friday) res.add(d);
    }
    return res.reversed.toList();
  }

  // ================================================================ Référentiel
  Future<void> _preparerReferentiel(DateTime premierJour) async {
    h.valeur = DateTime(premierJour.year, premierJour.month, premierJour.day - 3, 9).toUtc();
    const sys = Acteur(appareilId: appareil);
    Future<String> role(ModeleRole m) async =>
        (await (db.select(db.roles)..where((r) => r.modele.equals(m.name) & r.supprime.equals(false))).get()).first.id;

    Future<Acteur> bureau(String nom, String identifiant, String fonction, ModeleRole m) async {
      final ident = await DemoService.identifiantLibre(db, identifiant, maintenant: reel);
      final id = await _utilisateurs.creer(
        SaisieUtilisateur(
          nom: nom,
          identifiant: ident,
          motDePasse: motDePasseBureau,
          pin: pin,
          fonction: fonction,
          roleIds: {await role(m)},
        ),
        acteur: sys,
      );
      await _utilisateurs.definirAcces(id, DemoService.accesTelephone(m.name), acteur: sys);
      return _a(id);
    }

    final comptes = <ModeleRole, Acteur>{};
    for (final x in DemoService.comptesBureau) {
      final m = ModeleRole.values.byName(x.role);
      comptes[m] = await bureau(x.nom, x.identifiant, x.fonction, m);
    }
    _resp = comptes[ModeleRole.responsable]!;
    _ing = comptes[ModeleRole.ingenieur]!;
    _ach = comptes[ModeleRole.achats]!;
    _controleurs = [
      comptes[ModeleRole.controle]!,
      await bureau('Hakim Ferhat', 'demo.controle.b', 'Contrôleur qualité', ModeleRole.controle),
    ];
    _compta = comptes[ModeleRole.facturation]!;
    _liv = comptes[ModeleRole.livraison]!;

    // --- Ouvriers (40)
    final roleOuvrier = await role(ModeleRole.ouvrier);
    for (var i = 0; i < _nomsOuvriers.length; i++) {
      final papier = i % 13 == 7; // quelques ouvriers sans téléphone : fiche papier saisie au PC
      final id = await _utilisateurs.creer(
        SaisieUtilisateur(
          nom: _nomsOuvriers[i],
          pin: pin,
          fonction: i < 32 ? 'Opérateur' : 'Opérateur polyvalent',
          langue: i % 3 == 0 ? 'ar' : 'fr',
          fichePapierDefaut: papier,
          roleIds: {roleOuvrier},
        ),
        acteur: sys,
      );
      _ouvriers.add(id);
      if (papier) _papier.add(id);
    }

    // --- Machines (32) : ouvrier principal + 8 machines à deux opérateurs
    for (var i = 0; i < _parcMachines.length; i++) {
      final (nom, type, cn, taux) = _parcMachines[i];
      final ouv = [_ouvriers[i], if (i < 8) _ouvriers[32 + i]];
      final id = await DemoService.machine(
        db,
        _machinesRepo,
        SaisieMachine(nom: nom, type: type, commandeNum: cn, tauxHoraire: taux, ouvrierIds: ouv.toSet()),
        acteur: _resp,
      );
      _machines.add(_Machine(id, type, taux, ouv));
    }

    // --- Matières
    for (final (nom, forme, prix) in _matieresDemo) {
      final ici = await DemoService.dejaLa(db, 'matiere', nom);
      _matiereIds[nom] = await _matieres.enregistrer(
        id: ici,
        nom: ici == null ? await DemoService.nomLibre(db, 'matiere', nom) : nom,
        forme: forme,
        prixUnitaire: prix,
        acteur: _resp,
      );
    }
    // --- Magasin : un article (en kg) par matière ET par diamètre / section, comme dans un vrai
    // rack ; stock de départ + un reste de commande.
    final sections = <(String, String)>{for (final a in _articles) (a.matiere, _section(a.brut))};
    for (final (i, (nom, section)) in sections.indexed) {
      // Matière reprise d'une ancienne démo : son article peut être encore là.
      final ici =
          (await (db.select(
                db.articlesStock,
              )..where((a) => a.supprime.equals(false) & a.unite.equals('kg') & a.matiereId.equals(_matiereIds[nom]!))).get())
              .where((a) => DimensionMatiere.lire(a.dimension) == DimensionMatiere.lire(section))
              .firstOrNull;
      final id = await _flux.stock.enregistrer(
        id: ici?.id,
        matiereId: _matiereIds[nom],
        dimension: section,
        unite: 'kg',
        emplacement: 'Rack ${String.fromCharCode(65 + i % 6)}',
        acteur: _resp,
      );
      _articleStock['$nom|$section'] = id;
      await _flux.stock.entree(id, quantite: 150.0 + 25 * (i % 5), origine: 'initial', acteur: _resp);
      if (i.isEven) await _flux.stock.entree(id, quantite: 12.5, origine: 'reste', note: 'Chutes de barres', acteur: _resp);
    }

    // --- Clients (25), tous les champs
    for (var i = 0; i < _clientsDemo.length; i++) {
      final (societe, ville) = _clientsDemo[i];
      final tel =
          '0${[5, 6, 7][i % 3]}${(50 + i).toString().padLeft(2, '0')} 00 ${(10 + i).toString().padLeft(2, '0')} ${(20 + i * 3 % 70).toString().padLeft(2, '0')}';
      String chiffres(int n) => List.generate(n, (_) => _r.nextInt(10)).join();
      final id = await DemoService.client(
        db,
        _clients,
        (societe) => SaisieClient(
          societe: societe,
          telephone: tel,
          adresse: 'Zone industrielle, lot ${_entre(1, 120)}, $ville',
          nif: chiffres(15),
          nis: chiffres(15),
          rc: '${_entre(1, 48).toString().padLeft(2, '0')}/00-${chiffres(7)}B${_entre(10, 24)}',
          articleImposition: chiffres(11),
          margePct: i % 5 == 0 ? 20 : null,
          contacts: [
            SaisieContact(
              nom: _choix(_prenomsContacts),
              telephone: tel.replaceRange(tel.length - 2, tel.length, '9${i % 10}'),
              email: 'achats@client${i + 1}.exemple.dz',
            ),
            SaisieContact(nom: _choix(_prenomsContacts), email: 'methodes@client${i + 1}.exemple.dz'),
          ],
        ),
        societe,
        acteur: _resp,
      );
      _clientsIds.add(id);
      _contacts[id] = [
        for (final c in await (db.select(db.clientContacts)..where((c) => c.clientId.equals(id) & c.supprime.equals(false))).get()) c.id,
      ];
    }

    // --- Motifs par code
    Future<Map<String, String>> motifs(TypeMotif t) async => {for (final m in await _listes.motifs(t)) m.code ?? m.id: m.id};
    _motifPause = await motifs(TypeMotif.pause);
    _motifRejet = await motifs(TypeMotif.rejet);
    _motifRetour = await motifs(TypeMotif.retour);

    // --- Plans PDF (un par article)
    for (final art in _articles) {
      _plansPdf[art.ref] = await _planPdf(art);
    }
    _numCmd = await DemoService.dernierNumero(db, 'commande', 'numero', 'DEMO-');
    _numBl = await DemoService.dernierNumero(db, 'livraison', 'numero_bl', 'DEMO-BL-');
    _numDevis = await DemoService.dernierNumero(db, 'devis', 'numero', 'DEMO-DEV-');
  }

  // ================================================================ Une journée
  DateTime _at(double f) => _ws.add(Duration(seconds: (_we.difference(_ws).inSeconds * f).round()));

  /// Heure d'une action prête à [pret], vers la fraction [f] de la journée ; null si trop tard.
  DateTime? _quand(DateTime pret, double f) {
    final t = _at(f).isAfter(pret) ? _at(f) : pret.add(_min(_entre(5, 40)));
    return t.isBefore(_we) ? t : null;
  }

  Future<void> _jour(DateTime jour, int nbCommandes, {required bool dernier}) async {
    _aujourdhui = dernier;
    if (dernier) {
      _we = reel;
      _ws = reel.subtract(const Duration(hours: 9));
    } else {
      _ws = DateTime(jour.year, jour.month, jour.day, 7, 30).toUtc();
      _we = DateTime(jour.year, jour.month, jour.day, 16, 30).toUtc();
    }
    for (final m in _machines) {
      m.finJour = false;
    }

    // 1. Début de journée (quelques absents)
    _absents
      ..clear()
      ..addAll(_ouvriers.where((_) => _r.nextDouble() < 0.04));
    final fin = <String, DateTime>{};
    for (final o in _ouvriers.where((o) => !_absents.contains(o))) {
      h.valeur = _ws.subtract(_min(_entre(0, 20)));
      await _journee.commencerJournee(o, acteur: _a(o), source: _papier.contains(o) ? 'pc' : 'application');
      fin[o] = _we;
    }

    // 2. Nouvelles commandes, devis
    for (var k = 0; k < nbCommandes; k++) {
      h.valeur = _at(0.03 + 0.3 * k / max(1, nbCommandes));
      await _nouvelleCommande();
    }
    if (_r.nextDouble() < 0.9) {
      h.valeur = _at(0.2);
      await _nouveauDevis(jour, dernier: dernier);
    }

    // 3. Préparation (méthodes) → 4. Achats → 5. Affectation
    for (final p in _pieces.where((p) => p.etape == EtapeCode.commande).toList()) {
      final t = _quand(p.pret, 0.25);
      if (t == null) continue;
      h.valeur = t;
      await _flux.avancer(p.id, acteur: _resp);
      p
        ..etape = EtapeCode.ingenieur
        ..pret = t.add(_min(_entre(20, 60 * 20)));
    }
    for (final p in _pieces.where((p) => p.etape == EtapeCode.ingenieur).toList()) {
      final t = _quand(p.pret, 0.3);
      if (t == null) continue;
      h.valeur = t;
      await _preparer(p);
    }
    for (final p in _pieces.where((p) => p.etape == EtapeCode.achats).toList()) {
      final t = _quand(p.pret, 0.4);
      if (t == null) continue;
      h.valeur = t;
      final kg = double.parse((p.quantite * p.art.kgParPiece * 1.1).toStringAsFixed(1));
      final prix = (kg * _prixMatiere(p.art.matiere)).roundToDouble();
      // Matière du magasin : une pièce sur 5 entièrement du stock, une sur 7 en partie
      // (sans tirage au sort supplémentaire : la suite de la démo reste identique).
      final rang = _pieces.indexOf(p);
      final fournisseur = _choix(_fournisseurs);
      if (rang % 5 == 0) {
        // Du magasin quand il en reste assez (sinon : matière de stock non suivie).
        final article = _articleStock['${p.art.matiere}|${_section(p.art.brut)}'];
        final suivi = article != null && await _flux.stock.disponible(article) >= kg;
        await _flux.confirmerAchat(p.id, quantiteStock: kg, prixStock: prix, articleStockId: suivi ? article : null, acteur: _ach);
      } else if (rang % 7 == 3) {
        final stock = double.parse((kg * 0.4).toStringAsFixed(1));
        final achete = double.parse((kg - stock).toStringAsFixed(1));
        final prixStock = (prix * 0.4).roundToDouble();
        await _flux.confirmerAchat(
          p.id,
          quantite: achete,
          quantiteStock: stock,
          fournisseur: fournisseur,
          prix: prix - prixStock,
          prixStock: prixStock,
          acteur: _ach,
        );
      } else {
        await _flux.confirmerAchat(p.id, quantite: kg, fournisseur: fournisseur, prix: prix, acteur: _ach);
      }
      p
        ..coutMatiere = prix
        ..etape = EtapeCode.fabrication
        ..pret = t
        ..aAffecter = true;
    }
    for (final p in _pieces.where((p) => p.etape == EtapeCode.fabrication && p.aAffecter).toList()) {
      final t = _quand(p.pret, 0.45);
      if (t == null) continue;
      // Aujourd'hui, une partie reste « À affecter » pour le répartiteur.
      if (dernier && _r.nextDouble() < 0.5) continue;
      await _assigner(p, t);
    }

    // 6. Atelier : les machines travaillent (événements dans l'ordre du temps)
    await _atelierDuJour(fin);

    // 7. Contrôle
    final aControler = _pieces.where((p) => p.etape == EtapeCode.controle).toList()..sort((a, b) => a.pret.compareTo(b.pret));
    for (final p in aControler) {
      final t = p.pret.add(_min(_entre(30, 360)));
      if (!t.isBefore(_we.subtract(const Duration(minutes: 5)))) continue;
      h.valeur = t;
      await _controler(p);
    }

    // 8. Tarification
    for (final p in _pieces.where((p) => p.etape == EtapeCode.tarification).toList()) {
      final t = _quand(p.pret, 0.5);
      if (t == null) continue;
      h.valeur = t;
      await _tarifer(p);
    }

    // 9. Livraison (un BL par client, parfois partiel)
    final aLivrer = <String, List<_Piece>>{};
    for (final p in _pieces.where((p) => p.etape == EtapeCode.livraison)) {
      if (_quand(p.pret, 0.7) != null) (aLivrer[p.clientId] ??= []).add(p);
    }
    var k = 0;
    for (final e in aLivrer.entries) {
      h.valeur =
          _quand(e.value.map((p) => p.pret).reduce((a, b) => a.isAfter(b) ? a : b), 0.7 + 0.002 * k++) ??
          _we.subtract(const Duration(minutes: 1));
      await _livrer(e.key, e.value);
    }

    // 10. Paiements reçus
    for (final bl in _bls.where((b) => !b.solde && b.echeances.isNotEmpty).toList()) {
      while (bl.echeances.isNotEmpty) {
        final (quand, part) = bl.echeances.first;
        final t = _quand(quand, 0.8);
        if (t == null) break;
        bl.echeances.removeAt(0);
        h.valeur = t;
        await _payer(bl, part);
      }
    }

    // 11. Fin de journée (sauf aujourd'hui : l'atelier tourne encore)
    if (!dernier) {
      for (final e in fin.entries) {
        h.valeur = e.value.add(_min(_entre(5, 25)));
        await _journee.terminerJournee(e.key, acteur: _a(e.key));
      }
    }
  }

  // ================================================================ Commandes
  Future<void> _nouvelleCommande() async {
    final ci = _r.nextDouble() < 0.6 ? _entre(0, 7) : _entre(0, _clientsIds.length - 1); // quelques gros clients
    final clientId = _clientsIds[ci];
    final urgente = _r.nextDouble() < 0.08;
    final nb = _r.nextDouble() < 0.55 ? 1 : (_r.nextDouble() < 0.7 ? 2 : 3);
    final arts = <_Article>[];
    while (arts.length < nb) {
      final a = _articles[(ci * 3 + _entre(0, 9)) % _articles.length];
      if (!arts.contains(a)) arts.add(a);
    }
    final matiereClient = _r.nextDouble() < 0.1;
    final now = h.valeur;
    final lignes = [
      for (final a in arts)
        SaisieLigne(
          designation: a.designation,
          reference: a.ref,
          quantite: _entre(a.qMin, a.qMax) * 2, // atelier chargé : séries doublées
          priorite: urgente ? 'urgente' : (_r.nextDouble() < 0.1 ? 'basse' : 'normale'),
          brut: a.brut,
          modeControle: a.qMax > 40 ? 'echantillon' : '100',
        ),
    ];
    final cmd = await _commandes.creer(
      SaisieCommande(
        clientId: clientId,
        contactId: _contacts[clientId]!.isEmpty ? null : _contacts[clientId]!.first,
        dateCommande: now,
        delai: now.add(Duration(days: urgente ? _entre(3, 6) : _entre(9, 30))),
        matiereClient: matiereClient,
        lignes: lignes,
      ),
      acteur: _resp,
      surServeur: false,
    );
    _numCmd++;
    final l = now.toLocal();
    final numero = 'DEMO-${l.year}-${_numCmd.toString().padLeft(5, '0')}';
    await (db.update(db.commandes)..where((c) => c.id.equals(cmd))).write(CommandesCompanion(numero: Value(numero)));
    final pieces = await _commandes.pieces(cmd);
    for (var i = 0; i < pieces.length; i++) {
      final pn = '$numero-${(i + 1).toString().padLeft(2, '0')}';
      await (db.update(db.pieces)..where((p) => p.id.equals(pieces[i].id))).write(PiecesCompanion(numero: Value(pn)));
      _pieces.add(
        _Piece(pieces[i].id, clientId, arts[i], pieces[i].quantite, urgente, matiereClient)..pret = now.add(_min(_entre(10, 60 * 30))),
      );
    }
  }

  Future<void> _preparer(_Piece p) async {
    Future<void> gamme() => _flux.definirPreparation(
      p.id,
      operations: [for (final o in p.art.ops) (description: o.description, typeMachine: o.type)],
      minutesEstimees: [for (final o in p.art.ops) o.minutes],
      brut: p.art.brut,
      matiereId: _matiereIds[p.art.matiere],
      acteur: _ing,
    );
    await gamme();
    if (_r.nextDouble() < 0.7) {
      await _plans.ajouter(pieceId: p.id, nomFichier: '${p.art.ref}.pdf', contenu: _plansPdf[p.art.ref]!, acteur: _ing);
    }
    if (_r.nextDouble() < 0.1) await _commenter(p, _ing.utilisateurId!, _choix(_commentairesMethodes));
    await _flux.avancer(p.id, acteur: _ing);
    // Retour arrière occasionnel (motif obligatoire, journalisé), puis reprise.
    if (_r.nextDouble() < 0.03) {
      h.avancer(_min(_entre(10, 60)));
      await _flux.reculer(p.id, acteur: _resp, motifId: _motifRetour['demande_client'] ?? _motifRetour.values.first);
      h.avancer(_min(_entre(10, 40)));
      await gamme();
      await _flux.avancer(p.id, acteur: _ing);
    }
    if (p.matiereClient) {
      p
        ..etape = EtapeCode.fabrication
        ..aAffecter = true
        ..pret = h.valeur;
    } else {
      p
        ..etape = EtapeCode.achats
        ..pret = h.valeur.add(_min(_entre(30, 60 * 40)));
    }
  }

  Future<void> _commenter(_Piece p, String auteur, String texte) async {
    final now = h.valeur;
    await db
        .into(db.commentaires)
        .insert(
          CommentairesCompanion.insert(
            pieceId: p.id,
            auteurId: auteur,
            texte: texte,
            date: now,
            createdAt: Value(now),
            updatedAt: Value(now),
            appareilOrigine: const Value(appareil),
          ),
        );
  }

  /// Dimension de l'article du magasin pour un brut (« Ø45 × 320 » → « Ø45 »).
  static String _section(String brut) => DimensionMatiere.duBrut(brut)?.libelle ?? brut;

  double _prixMatiere(String nom) => _matieresDemo.firstWhere((m) => m.$1 == nom).$3;

  // ================================================================ Atelier
  /// Met l'opération en cours de la pièce dans la file de la machine la moins chargée.
  Future<void> _assigner(_Piece p, DateTime quand, {int? quantiteRetouche}) async {
    final op = p.art.ops[p.opIndex];
    final candidates = _machines.where((m) => m.type == op.type).toList();
    _Machine m;
    if (quantiteRetouche != null && p.derniereMachine != null) {
      m = p.derniereMachine!;
    } else {
      DateTime charge(_Machine m) {
        var t = m.curseur.isAfter(quand) ? m.curseur : quand;
        for (final j in m.file) {
          t = t.add(j.duree);
        }
        return t;
      }

      candidates.sort((a, b) => charge(a).compareTo(charge(b)));
      m = candidates.first;
    }
    final q = quantiteRetouche ?? p.quantite;
    final parLot = quantiteRetouche != null ? q : max(1, (380 / op.minutes).floor());
    final lots = <int>[];
    for (var reste = q; reste > 0; reste -= parLot) {
      lots.add(min(parLot, reste));
    }
    h.valeur = quand;
    var premier = true;
    for (final qte in lots) {
      final ouvrier = m.ouvriers[m.alt++ % m.ouvriers.length];
      final id = await _atelier.affecter(
        pieceId: p.id,
        machineId: m.id,
        ouvrierId: ouvrier,
        quantite: qte,
        enPremier: p.urgente,
        acteur: _resp,
      );
      final travail = qte * op.minutes * _reelEntre(0.85, 1.3) + (premier ? _entre(10, 35) : _entre(3, 10));
      final pause = _r.nextDouble() < 0.3 ? (apres: travail * _reelEntre(0.2, 0.8), duree: _entre(10, 75).toDouble()) : null;
      final job = _Job(
        id,
        p,
        qte,
        ouvrier,
        quand,
        _min(travail),
        pause == null ? null : (apres: _min(pause.apres), duree: _min(pause.duree)),
        retouche: quantiteRetouche != null,
      );
      if (p.urgente) {
        m.file.insert(0, job);
      } else {
        m.file.add(job);
      }
      premier = false;
    }
    p
      ..lotsRestants = lots.length
      ..aAffecter = false
      ..derniereMachine = m;
  }

  Future<void> _atelierDuJour(Map<String, DateTime> finOuvrier) async {
    while (true) {
      _Machine? m;
      DateTime? debut;
      for (final x in _machines) {
        if (x.finJour || x.file.isEmpty) continue;
        final j = x.file.first;
        if (_absents.contains(j.ouvrier)) continue;
        var t = x.curseur.isAfter(j.pret) ? x.curseur : j.pret;
        if (t.isBefore(_ws)) t = _ws.add(_min(_entre(5, 25)));
        if (!t.isBefore(_we)) continue;
        if (debut == null || t.isBefore(debut)) {
          m = x;
          debut = t;
        }
      }
      if (m == null || debut == null) break;
      final j = m.file.first;
      final total = j.duree + (j.pause?.duree ?? Duration.zero);
      final finPrevue = debut.add(total);
      if (!_aujourdhui && finPrevue.isAfter(_we.add(const Duration(minutes: 60)))) {
        m.finJour = true; // pas assez de temps : demain matin
        continue;
      }
      final papier = _papier.contains(j.ouvrier) && !_aujourdhui;
      final acteur = papier ? _resp : _a(j.ouvrier);
      h.valeur = debut;
      await _atelier.debut(j.id, acteur: acteur, horodatage: papier ? debut : null, saisie: papier);
      if (_aujourdhui && !finPrevue.isBefore(_we)) {
        await _enCoursMaintenant(m, j, debut);
        continue;
      }
      if (j.pause != null && !papier) {
        h.valeur = debut.add(j.pause!.apres);
        await _atelier.pause(j.id, motifId: _motifPauseHasard(), acteur: acteur);
        h.valeur = h.valeur.add(j.pause!.duree);
        await _atelier.debut(j.id, acteur: acteur);
      }
      final fin = papier ? debut.add(j.duree) : finPrevue;
      h.valeur = fin;
      await _atelier.fin(j.id, quantite: j.quantite, acteur: acteur, horodatage: papier ? fin : null, saisie: papier);
      m.file.removeAt(0);
      m.curseur = fin.add(_min(_entre(5, 15)));
      final p = j.piece;
      p.coutTemps += (fin.difference(debut).inSeconds / 3600) * (m.taux ?? 0);
      if (finOuvrier[j.ouvrier] == null || fin.isAfter(finOuvrier[j.ouvrier]!)) finOuvrier[j.ouvrier] = fin;
      if (--p.lotsRestants > 0) continue;
      if (j.retouche || p.opIndex == p.art.ops.length - 1) {
        p
          ..etape = EtapeCode.controle
          ..pret = fin;
      } else {
        p.opIndex++;
        await _assigner(p, fin.add(_min(_entre(5, 20))));
      }
    }
  }

  /// Aujourd'hui : le travail en cours à l'heure actuelle (machine verte, ou en pause).
  Future<void> _enCoursMaintenant(_Machine m, _Job j, DateTime debut) async {
    m
      ..finJour = true
      ..enCours = true;
    final acteur = _a(j.ouvrier);
    final pause = j.pause;
    if (pause != null && debut.add(pause.apres).isBefore(_we)) {
      h.valeur = debut.add(pause.apres);
      await _atelier.pause(j.id, motifId: _motifPauseHasard(), acteur: acteur);
      final reprise = h.valeur.add(pause.duree);
      if (reprise.isBefore(_we)) {
        h.valeur = reprise;
        await _atelier.debut(j.id, acteur: acteur);
      }
    } else if (_r.nextDouble() < 0.2) {
      final t = _we.subtract(_min(_entre(4, 30)));
      if (t.isAfter(debut)) {
        h.valeur = t;
        await _atelier.pause(j.id, motifId: _motifPauseHasard(), acteur: acteur);
      }
    }
  }

  String _motifPauseHasard() {
    final x = _r.nextDouble();
    final code = x < 0.15
        ? 'panne'
        : x < 0.32
        ? 'manque_matiere'
        : x < 0.65
        ? 'reglage'
        : x < 0.8
        ? 'attente_controle'
        : x < 0.95
        ? 'pause'
        : 'coupure';
    return _motifPause[code] ?? _motifPause.values.first;
  }

  // ================================================================ Contrôle → archive
  Future<void> _controler(_Piece p) async {
    final ctl = _controleurs[_r.nextInt(_controleurs.length)];
    final reste = p.quantite - p.acceptee;
    final rejet = !p.dejaRetouchee && _r.nextDouble() < 0.07 ? _entre(1, min(3, reste)) : 0;
    await _flux.enregistrerControle(
      p.id,
      quantiteControlee: reste,
      quantiteRejetee: rejet,
      motifId: rejet > 0 ? _motifRejet.values.elementAt(_r.nextInt(_motifRejet.length)) : null,
      mode: p.art.qMax > 40 ? 'echantillon' : '100',
      acteur: ctl,
    );
    p.acceptee += reste - rejet;
    if (rejet > 0) {
      p
        ..dejaRetouchee = true
        ..etape = EtapeCode.fabrication;
      if (_r.nextDouble() < 0.5) await _commenter(p, ctl.utilisateurId!, _choix(_commentairesControle));
      await _assigner(p, h.valeur.add(_min(_entre(10, 40))), quantiteRetouche: rejet);
    } else {
      p
        ..etape = EtapeCode.tarification
        ..pret = h.valeur.add(_min(_entre(20, 60 * 30)));
    }
  }

  Future<void> _tarifer(_Piece p) async {
    final methode = await _tarifs.methodeActive();
    double? propose;
    Map<String, Object?>? detail;
    if (methode != null) {
      final prop = await _tarifs.proposer(p.id);
      if (prop != null && prop.manques.isEmpty) propose = prop.unitaire;
    }
    if (propose == null) {
      // Exemple de démo : (temps × taux machine + matière) × 1,30, par pièce.
      propose = (p.coutTemps + p.coutMatiere) * 1.3 / p.quantite;
      detail = {'demo': 'temps x taux + matiere, marge 30 %'};
    }
    final prix = max(50.0, (propose / 10).round() * 10.0);
    await _flux.fixerPrix(p.id, prixUnitaire: prix, prixPropose: double.parse(propose.toStringAsFixed(2)), detail: detail, acteur: _compta);
    p
      ..prix = prix
      ..etape = EtapeCode.livraison
      ..pret = h.valeur.add(_min(_entre(30, 60 * 40)));
  }

  Future<void> _livrer(String clientId, List<_Piece> pieces) async {
    final now = h.valeur;
    _numBl++;
    final l = now.toLocal();
    final numero = 'DEMO-BL-${l.year}-${_numBl.toString().padLeft(5, '0')}';
    final id =
        (await db
                .into(db.livraisons)
                .insertReturning(
                  LivraisonsCompanion.insert(
                    numeroBl: numero,
                    clientId: clientId,
                    date: now,
                    recuPar: Value(_choix(_prenomsContacts)),
                    createdAt: Value(now),
                    updatedAt: Value(now),
                    appareilOrigine: const Value(appareil),
                  ),
                ))
            .id;
    final bl = _Bl(id, clientId);
    for (final p in pieces) {
      final reste = p.acceptee - p.livree;
      final q = p.livree == 0 && reste > 4 && _r.nextDouble() < 0.15 ? (reste / 2).ceil() : reste;
      await db
          .into(db.livraisonLignes)
          .insert(
            LivraisonLignesCompanion.insert(
              livraisonId: id,
              pieceId: p.id,
              quantite: q,
              prixUnitaire: Value(p.prix),
              createdAt: Value(now),
              updatedAt: Value(now),
              appareilOrigine: const Value(appareil),
            ),
          );
      p.livree += q;
      await (db.update(db.pieces)..where((x) => x.id.equals(p.id))).write(
        PiecesCompanion(quantiteLivree: Value(p.livree), updatedAt: Value(now), appareilOrigine: const Value(appareil)),
      );
      await _historique.journaliser(
        acteur: _liv,
        entite: 'piece',
        entiteId: p.id,
        pieceId: p.id,
        action: 'livraison',
        details: {'bl': numero, 'quantite': q},
      );
      bl.montant += q * (p.prix ?? 0);
      bl.pieces.add(p);
      p.bls.add(bl);
      if (p.livree >= p.quantite) {
        await _flux.avancer(p.id, acteur: _liv, details: {'bl': numero});
        p.etape = EtapeCode.paiement;
      } else {
        p.pret = now.add(Duration(days: _entre(2, 5)));
      }
    }
    // Échéances : la plupart payent en une fois, certains en deux, quelques-uns pas encore.
    final x = _r.nextDouble();
    if (x < 0.75) {
      bl.echeances.add((now.add(Duration(days: _entre(0, 8))), 1.0));
    } else if (x < 0.88) {
      bl.echeances
        ..add((now.add(Duration(days: _entre(0, 3))), 0.5))
        ..add((now.add(Duration(days: _entre(6, 15))), 0.5));
    }
    _bls.add(bl);
  }

  Future<void> _payer(_Bl bl, double part) async {
    final now = h.valeur;
    final montant = (bl.montant * part).roundToDouble();
    await db
        .into(db.paiements)
        .insert(
          PaiementsCompanion.insert(
            clientId: bl.clientId,
            livraisonId: Value(bl.id),
            montant: montant,
            date: now,
            mode: _choix(const ['especes', 'cheque', 'virement', 'virement']),
            note: Value(part < 1 ? 'Acompte ${(part * 100).round()} %' : null),
            createdAt: Value(now),
            updatedAt: Value(now),
            appareilOrigine: const Value(appareil),
          ),
        );
    await _historique.journaliser(acteur: _compta, entite: 'livraison', entiteId: bl.id, action: 'paiement', details: {'montant': montant});
    bl.paye += part;
    if (bl.paye < 0.999) return;
    bl.solde = true;
    for (final p in bl.pieces) {
      if (p.etape == EtapeCode.paiement && p.bls.every((b) => b.solde)) {
        await _flux.avancer(p.id, acteur: _compta, details: {'solde': true});
        p.etape = EtapeCode.archive;
      }
    }
  }

  Future<void> _nouveauDevis(DateTime jour, {required bool dernier}) async {
    final clientId = _choix(_clientsIds);
    final arts = {for (var i = 0; i < _entre(1, 3); i++) _choix(_articles)}.toList();
    final id = await _devis.creer(
      clientId: clientId,
      lignes: [
        for (final a in arts)
          () {
            final q = _entre(a.qMin, a.qMax);
            final minutes = a.ops.fold<double>(0, (s, o) => s + o.minutes);
            final matiere = a.kgParPiece * _prixMatiere(a.matiere);
            final prix = ((minutes / 60 * 3500 + matiere) * 1.3 / 10).round() * 10.0;
            return SaisieLigneDevis(
              designation: a.designation,
              reference: a.ref,
              quantite: q,
              prixUnitaire: prix,
              minutesParPiece: minutes,
              matiereParPiece: matiere,
              margePct: 30,
            );
          }(),
      ],
      note: 'Délai indicatif : 2 à 3 semaines après accord.',
      surServeur: false,
      acteur: _resp,
    );
    _numDevis++;
    final l = h.valeur.toLocal();
    await (db.update(db.devisEntetes)..where((d) => d.id.equals(id))).write(
      DevisEntetesCompanion(numero: Value('DEMO-DEV-${l.year}-${_numDevis.toString().padLeft(4, '0')}')),
    );
    final x = _r.nextDouble();
    final statut = dernier
        ? (x < 0.5 ? null : 'envoye')
        : x < 0.15
        ? null
        : x < 0.45
        ? 'envoye'
        : x < 0.8
        ? 'accepte'
        : 'refuse';
    if (statut != null) await _devis.changerStatut(id, statut, acteur: _resp);
  }

  // ================================================================ Plans PDF
  Future<Uint8List> _planPdf(_Article a) async {
    final doc = pw.Document(title: a.designation);
    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4.landscape,
        margin: const pw.EdgeInsets.all(24),
        build: (c) => pw.Container(
          decoration: pw.BoxDecoration(border: pw.Border.all(width: 1.5)),
          padding: const pw.EdgeInsets.all(16),
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.stretch,
            children: [
              pw.Expanded(
                child: pw.Center(
                  child: pw.CustomPaint(
                    size: const PdfPoint(520, 260),
                    painter: (canvas, size) {
                      canvas
                        ..setStrokeColor(PdfColors.black)
                        ..setLineWidth(1.6);
                      // Profil simplifié : épaulements successifs.
                      const etages = [(0.0, 0.25, 0.55), (0.25, 0.6, 0.85), (0.6, 0.85, 0.65), (0.85, 1.0, 0.4)];
                      for (final (x0, x1, d) in etages) {
                        final w = size.x * 0.85;
                        final ox = size.x * 0.075;
                        final hh = size.y * d;
                        canvas
                          ..drawRect(ox + x0 * w, (size.y - hh) / 2, (x1 - x0) * w, hh)
                          ..strokePath();
                      }
                      canvas
                        ..setLineDashPattern([6, 3, 1, 3])
                        ..setLineWidth(0.6)
                        ..moveTo(0, size.y / 2)
                        ..lineTo(size.x, size.y / 2)
                        ..strokePath();
                    },
                  ),
                ),
              ),
              pw.Table(
                border: pw.TableBorder.all(width: 0.8),
                columnWidths: const {
                  0: pw.FlexColumnWidth(3),
                  1: pw.FlexColumnWidth(2),
                  2: pw.FlexColumnWidth(2),
                  3: pw.FlexColumnWidth(2),
                },
                children: [
                  pw.TableRow(
                    children: [
                      for (final t in ['Désignation', 'Référence', 'Matière', 'Brut'])
                        pw.Padding(
                          padding: const pw.EdgeInsets.all(4),
                          child: pw.Text(t, style: const pw.TextStyle(fontSize: 8)),
                        ),
                    ],
                  ),
                  pw.TableRow(
                    children: [
                      for (final t in [a.designation, a.ref, a.matiere, a.brut])
                        pw.Padding(
                          padding: const pw.EdgeInsets.all(4),
                          child: pw.Text(t, style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold)),
                        ),
                    ],
                  ),
                ],
              ),
              pw.SizedBox(height: 4),
              pw.Text(
                'Plan d\'exemple (démo UsiFlow) - tolérances générales ISO 2768-m - indice A',
                style: const pw.TextStyle(fontSize: 8),
              ),
            ],
          ),
        ),
      ),
    );
    return doc.save();
  }
}

// ==================================================================== Modèle interne
class _Machine {
  _Machine(this.id, this.type, this.taux, this.ouvriers);
  final String id;
  final String type;
  final double? taux;
  final List<String> ouvriers;
  final file = <_Job>[];
  DateTime curseur = DateTime.utc(2000);
  int alt = 0;
  bool finJour = false;
  bool enCours = false;
}

class _Job {
  _Job(this.id, this.piece, this.quantite, this.ouvrier, this.pret, this.duree, this.pause, {required this.retouche});
  final String id;
  final _Piece piece;
  final int quantite;
  final String ouvrier;
  final DateTime pret;
  final Duration duree;
  final ({Duration apres, Duration duree})? pause;
  final bool retouche;
}

class _Piece {
  _Piece(this.id, this.clientId, this.art, this.quantite, this.urgente, this.matiereClient);
  final String id;
  final String clientId;
  final _Article art;
  final int quantite;
  final bool urgente;
  final bool matiereClient;
  EtapeCode etape = EtapeCode.commande;
  DateTime pret = DateTime.utc(2000);
  bool aAffecter = false;
  int opIndex = 0;
  int lotsRestants = 0;
  _Machine? derniereMachine;
  int acceptee = 0;
  int livree = 0;
  bool dejaRetouchee = false;
  double coutTemps = 0;
  double coutMatiere = 0;
  double? prix;
  final bls = <_Bl>[];
}

class _Bl {
  _Bl(this.id, this.clientId);
  final String id;
  final String clientId;
  double montant = 0;
  double paye = 0;
  bool solde = false;
  final pieces = <_Piece>[];
  final echeances = <(DateTime, double)>[];
}

class _Op {
  const _Op(this.description, this.type, this.minutes);
  final String description;
  final String type;

  /// Minutes estimées par pièce (exemple de démo).
  final double minutes;
}

class _Article {
  const _Article(this.designation, this.ref, this.matiere, this.brut, this.kgParPiece, this.qMin, this.qMax, this.ops);
  final String designation;
  final String ref;
  final String matiere;
  final String brut;
  final double kgParPiece;
  final int qMin;
  final int qMax;
  final List<_Op> ops;
}

// ==================================================================== Données d'exemple
const _tcn = 'Tour CN', _cu = 'Centre d\'usinage', _tour = 'Tour', _fr = 'Fraiseuse', _rec = 'Rectifieuse';
const _per = 'Perceuse', _ero = 'Électroérosion', _scie = 'Scie';

/// (nom, type, commande numérique, taux DA/h) — taux = exemples de démo.
const _parcMachines = <(String, String, String?, double?)>[
  ('Tour CN 1 - Doosan Lynx 220', _tcn, 'Fanuc 0i-TF', 3800),
  ('Tour CN 2 - Doosan Lynx 220', _tcn, 'Fanuc 0i-TF', 3800),
  ('Tour CN 3 - Mazak QT 200', _tcn, 'Mazatrol', 4000),
  ('Tour CN 4 - Haas ST-20', _tcn, 'Haas', 3600),
  ('Tour CN 5 - Haas ST-30', _tcn, 'Haas', 3900),
  ('Tour CN 6 - DMG CTX 310', _tcn, 'Siemens 840D', 4200),
  ('Tour CN 7 - Okuma LB3000', _tcn, 'Okuma OSP', 4100),
  ('Tour CN 8 - Doosan Puma 2600', _tcn, 'Fanuc 0i-TF', 4300),
  ('Centre 1 - Haas VF-2', _cu, 'Haas', 4200),
  ('Centre 2 - Haas VF-3', _cu, 'Haas', 4400),
  ('Centre 3 - DMG DMU 50 (5 axes)', _cu, 'Heidenhain TNC 640', 6500),
  ('Centre 4 - Doosan DNM 4500', _cu, 'Fanuc 0i-MF', 4300),
  ('Centre 5 - Mazak VCN 430', _cu, 'Mazatrol', 4500),
  ('Centre 6 - Hurco VM10', _cu, 'Hurco WinMax', 3900),
  ('Centre 7 - Fanuc Robodrill', _cu, 'Fanuc 31i', 4000),
  ('Tour conventionnel 1 - TOS SN40', _tour, null, 1800),
  ('Tour conventionnel 2 - TOS SN50', _tour, null, 1900),
  ('Tour conventionnel 3 - Cazeneuve HB 575', _tour, null, 1800),
  ('Tour conventionnel 4 - Ernault', _tour, null, 1700),
  ('Tour conventionnel 5 - Weiler', _tour, null, 2000),
  ('Fraiseuse 1 - Huron', _fr, null, 1900),
  ('Fraiseuse 2 - FU 251', _fr, null, 1800),
  ('Fraiseuse 3 - Deckel FP4', _fr, null, 2100),
  ('Fraiseuse 4 - Bridgeport', _fr, null, 1700),
  ('Rectifieuse plane - Jones & Shipman', _rec, null, 2600),
  ('Rectifieuse cylindrique - Studer', _rec, 'Fanuc 0i-GD', 3200),
  ('Perceuse radiale 1', _per, null, 1200),
  ('Perceuse radiale 2', _per, null, 1200),
  ('Électroérosion à fil - Charmilles', _ero, 'Charmilles', 3500),
  ('Scie à ruban 1', _scie, null, 900),
  ('Scie à ruban 2', _scie, null, 900),
  ('Taraudeuse / Perceuse colonne', _per, null, 1100),
];

/// (nom, forme, prix DA/kg) — prix = exemples de démo.
const _matieresDemo = <(String, String, double)>[
  ('Acier C45', 'Rond', 260),
  ('Acier 42CrMo4', 'Rond', 420),
  ('Acier S235', 'Plat', 210),
  ('Inox 304L', 'Rond', 980),
  ('Inox 316L', 'Rond', 1250),
  ('Alu 2017A', 'Rond', 1100),
  ('Alu 6061', 'Plat', 950),
  ('Laiton CuZn39Pb3', 'Rond', 1600),
  ('Bronze CuSn12', 'Tube', 2100),
  ('Fonte GS 400', 'Brut de fonderie', 320),
  ('PEHD', 'Plaque', 700),
  ('POM (Delrin)', 'Rond', 1400),
  ('Acier 100Cr6', 'Rond', 520),
];

const _articles = <_Article>[
  _Article('Arbre de transmission Ø40', 'ARB-040', 'Acier 42CrMo4', 'Ø45 × 320', 4.0, 4, 20, [
    _Op('Débit', _scie, 1.5),
    _Op('Tournage ébauche + finition', _tcn, 9),
    _Op('Fraisage clavette', _cu, 4),
    _Op('Rectification portées', _rec, 5),
  ]),
  _Article('Pignon Z24 m2', 'PIG-224', 'Acier 42CrMo4', 'Ø60 × 30', 0.7, 10, 40, [
    _Op('Tournage', _tcn, 5),
    _Op('Taillage / fraisage dentures', _cu, 12),
  ]),
  _Article('Douille bronze Ø35', 'DOU-035', 'Bronze CuSn12', 'Tube 40 × 8 × 50', 0.35, 10, 60, [_Op('Tournage + alésage', _tcn, 4)]),
  _Article('Bride Ø120 PN16', 'BRI-120', 'Acier S235', 'Plat 130 × 20', 1.8, 4, 24, [
    _Op('Débit', _scie, 1),
    _Op('Tournage', _tour, 12),
    _Op('Perçage 8 trous', _per, 3),
  ]),
  _Article('Axe Ø20 traité', 'AXE-020', 'Acier C45', 'Ø22 × 1000', 0.3, 20, 80, [_Op('Débit', _scie, 0.5), _Op('Tournage', _tcn, 3)]),
  _Article('Support moteur', 'SUP-M01', 'Acier S235', 'Plat 150 × 15', 2.2, 4, 16, [
    _Op('Fraisage contour', _cu, 14),
    _Op('Perçage + taraudage', _per, 4),
  ]),
  _Article('Plaque de fixation', 'PLQ-080', 'Alu 6061', 'Plat 80 × 20', 0.5, 10, 50, [_Op('Fraisage + perçage', _cu, 6)]),
  _Article('Entretoise Ø30', 'ENT-030', 'Acier C45', 'Ø32 × 1000', 0.15, 30, 100, [_Op('Tournage', _tcn, 2)]),
  _Article('Moyeu de roue', 'MOY-110', 'Fonte GS 400', 'Fonderie Ø115 × 75', 3.5, 4, 20, [
    _Op('Tournage', _tcn, 11),
    _Op('Perçage fixations', _per, 3),
  ]),
  _Article('Galet de convoyeur', 'GAL-060', 'POM (Delrin)', 'Ø65 × 50', 0.2, 20, 80, [_Op('Tournage', _tour, 6)]),
  _Article('Bague d\'usure', 'BAG-050', 'Acier 100Cr6', 'Ø55 × 40', 0.4, 10, 40, [_Op('Tournage', _tcn, 4), _Op('Rectification', _rec, 6)]),
  _Article('Raccord hydraulique 1/2"', 'RAC-012', 'Laiton CuZn39Pb3', 'Hexagone 27', 0.15, 30, 100, [_Op('Décolletage', _tcn, 2.5)]),
  _Article('Corps de vanne', 'VAN-025', 'Inox 316L', 'Ø60 × 90', 2.0, 4, 16, [
    _Op('Tournage', _tcn, 14),
    _Op('Fraisage + perçage', _cu, 10),
  ]),
  _Article('Matrice d\'emboutissage', 'MAT-200', 'Acier 42CrMo4', 'Bloc 200 × 150 × 60', 14.0, 1, 3, [
    _Op('Fraisage ébauche', _cu, 90),
    _Op('Découpe fil', _ero, 120),
    _Op('Rectification', _rec, 45),
  ]),
  _Article('Poinçon Ø12', 'POI-012', 'Acier 100Cr6', 'Ø16 × 80', 0.12, 6, 30, [_Op('Tournage', _tcn, 4), _Op('Rectification', _rec, 5)]),
  _Article('Chape de vérin', 'CHA-030', 'Acier C45', 'Plat 60 × 40', 0.6, 6, 30, [
    _Op('Fraisage', _fr, 15),
    _Op('Perçage + alésage', _per, 4),
  ]),
  _Article('Couvercle de palier', 'COU-090', 'Alu 2017A', 'Ø95 × 30', 0.5, 8, 40, [_Op('Tournage', _tcn, 6), _Op('Perçage', _per, 2)]),
  _Article('Glissière', 'GLI-300', 'Acier C45', 'Plat 50 × 25 × 300', 3.0, 2, 10, [
    _Op('Fraisage', _fr, 30),
    _Op('Rectification plane', _rec, 20),
  ]),
  _Article('Écrou spécial M30', 'ECR-030', 'Acier C45', 'Hexagone 46', 0.25, 20, 60, [_Op('Tournage + filetage', _tour, 7)]),
  _Article('Tige filetée M16', 'TIG-016', 'Inox 304L', 'Ø16 × 1000', 0.4, 10, 50, [_Op('Débit', _scie, 0.5), _Op('Filetage', _tour, 5)]),
  _Article('Poulie à gorge Ø150', 'POU-150', 'Fonte GS 400', 'Fonderie Ø155 × 50', 4.0, 2, 12, [
    _Op('Tournage', _tour, 22),
    _Op('Fraisage clavette', _fr, 8),
  ]),
  _Article('Accouplement élastique', 'ACC-045', 'Acier C45', 'Ø80 × 60', 1.8, 4, 20, [_Op('Tournage', _tcn, 10), _Op('Perçage', _per, 3)]),
  _Article('Platine de montage', 'PLT-250', 'Alu 6061', 'Plat 250 × 15', 2.2, 2, 12, [_Op('Fraisage + perçages', _cu, 25)]),
  _Article('Bielle', 'BIE-180', 'Acier 42CrMo4', 'Plat 200 × 40 × 30', 2.0, 2, 10, [
    _Op('Fraisage profil', _cu, 35),
    _Op('Alésage', _fr, 12),
  ]),
  _Article('Fourreau', 'FOU-055', 'Acier 100Cr6', 'Ø60 × 150', 2.5, 4, 16, [_Op('Tournage', _tcn, 12), _Op('Rectification', _rec, 10)]),
  _Article('Butée réglable', 'BUT-025', 'Acier C45', 'Ø30 × 1000', 0.2, 20, 60, [
    _Op('Tournage', _tcn, 3),
    _Op('Perçage + taraudage', _per, 1.5),
  ]),
  _Article('Bague PEHD', 'BAP-070', 'PEHD', 'Plaque 20 mm', 0.1, 20, 100, [_Op('Tournage', _tour, 4)]),
  _Article('Carter réducteur', 'CAR-200', 'Fonte GS 400', 'Brut de fonderie', 12.0, 1, 4, [
    _Op('Fraisage faces', _cu, 60),
    _Op('Alésages', _cu, 45),
    _Op('Perçage + taraudage', _per, 20),
  ]),
  _Article('Arbre cannelé', 'ARC-035', 'Acier 42CrMo4', 'Ø40 × 260', 2.6, 4, 16, [
    _Op('Tournage', _tcn, 10),
    _Op('Fraisage cannelures', _cu, 18),
  ]),
  _Article('Goupille épaulée', 'GOU-010', 'Acier C45', 'Ø12 × 1000', 0.03, 50, 150, [_Op('Décolletage', _tcn, 1)]),
  _Article('Came de commande', 'CAM-080', 'Acier 42CrMo4', 'Plat 90 × 25', 1.0, 2, 10, [
    _Op('Découpe fil', _ero, 40),
    _Op('Rectification', _rec, 10),
  ]),
  _Article('Rondelle d\'appui Ø60', 'RON-060', 'Acier S235', 'Plat 65 × 8', 0.15, 30, 100, [_Op('Tournage', _tour, 3)]),
  _Article('Mors de serrage', 'MOR-100', 'Acier C45', 'Plat 100 × 30', 1.2, 3, 12, [_Op('Fraisage', _fr, 25), _Op('Perçage', _per, 3)]),
  _Article('Embout de vérin', 'EMB-040', 'Inox 304L', 'Ø45 × 80', 0.9, 4, 24, [_Op('Tournage + filetage', _tcn, 7)]),
  _Article('Pièce de rechange pompe', 'POM-075', 'Inox 316L', 'Ø80 × 60', 2.0, 2, 10, [
    _Op('Tournage', _tcn, 15),
    _Op('Fraisage', _cu, 12),
  ]),
  _Article('Bouchon fileté 3/4"', 'BOU-034', 'Laiton CuZn39Pb3', 'Hexagone 32', 0.2, 20, 80, [_Op('Décolletage', _tcn, 2.5)]),
  _Article('Équerre renforcée', 'EQU-120', 'Acier S235', 'Cornière 120 × 120 × 10', 1.5, 6, 30, [
    _Op('Débit', _scie, 2),
    _Op('Perçage', _per, 4),
  ]),
  _Article('Noix de vis trapézoïdale', 'NOI-030', 'Bronze CuSn12', 'Ø50 × 60', 0.8, 4, 16, [_Op('Tournage + filetage Tr30', _tour, 25)]),
  _Article('Plaque à trous (gabarit)', 'GAB-300', 'Alu 6061', 'Plat 300 × 20', 4.0, 1, 4, [_Op('Fraisage + perçages', _cu, 50)]),
  _Article('Rouleau d\'entraînement', 'ROU-090', 'Acier C45', 'Ø95 × 400', 22.0, 2, 8, [
    _Op('Tournage', _tcn, 25),
    _Op('Rectification', _rec, 20),
  ]),
];

const _clientsDemo = <(String, String)>[
  ('SARL Méca Précision Blida', 'Blida'),
  ('EURL Hydro Mitidja', 'Boufarik'),
  ('SPA Agro Pièces', 'Médéa'),
  ('SARL Atlas Industrie', 'Rouiba'),
  ('EURL Tipaza Maintenance', 'Tipaza'),
  ('SARL Sidi Abdallah Mécanique', 'Alger'),
  ('SPA Cimenterie du Centre', 'Meftah'),
  ('SARL Boumerdès Hydraulique', 'Boumerdès'),
  ('EURL Mitidja Emballage', 'Larbaâ'),
  ('SARL Chréa Engineering', 'Blida'),
  ('SPA Boissons de l\'Atlas', 'Oued El Alleug'),
  ('SARL Oued Smar Plast', 'Alger'),
  ('EURL Ouled Yaïch Usinage', 'Ouled Yaïch'),
  ('SARL Carrières du Sahel', 'Koléa'),
  ('SPA Minoterie de la Mitidja', 'Mouzaïa'),
  ('SARL Rouiba Véhicules Services', 'Rouiba'),
  ('EURL Djurdjura Équipements', 'Tizi Ouzou'),
  ('SARL Hamadi Robinetterie', 'Hamadi'),
  ('SPA Papeterie Baba Ali', 'Baba Ali'),
  ('SARL Médéa Agricole', 'Médéa'),
  ('EURL Chiffa Conserverie', 'Chiffa'),
  ('SARL Khemis Textile', 'Khemis Miliana'),
  ('SPA Énergie Maintenance Centre', 'Bou Ismaïl'),
  ('SARL Bougara Pompes', 'Bougara'),
  ('EURL Soumaâ Tôlerie', 'Soumaâ'),
];

const _nomsOuvriers = [
  'Karim Benali',
  'Yacine Boudiaf',
  'Samir Mansouri',
  'Mohamed Cherif',
  'Abdelkader Haddad',
  'Rabah Meziane',
  'Fouad Laib',
  'Nabil Saadi',
  'Hamza Belkacem',
  'Lotfi Zerrouki',
  'Walid Brahimi',
  'Ali Benyahia',
  'Amine Hadj',
  'Bilal Kaddour',
  'Redouane Slimani',
  'Tarek Amrani',
  'Djamel Bouzid',
  'Omar Touati',
  'Mustapha Rezig',
  'Sofiane Gharbi',
  'Islam Bensaid',
  'Riad Lounes',
  'Farid Ait Ali',
  'Khaled Djebbar',
  'Ahmed Bouras',
  'Mehdi Benaissa',
  'Adel Kherbouche',
  'Zoheir Mokrani',
  'Nassim Ferroukhi',
  'Hichem Bekkouche',
  'Salim Rahal',
  'Yahia Benamar',
  'Ismail Merabet',
  'Anis Bendjedid',
  'Kamel Hamdi',
  'Larbi Mebarki',
  'Toufik Sahraoui',
  'Abderrahmane Ziani',
  'Said Boukhalfa',
  'Noureddine Lakehal',
];

const _prenomsContacts = ['M. Benmoussa', 'Mme Hadjadj', 'M. Larbi', 'Mme Ouadah', 'M. Chaib', 'M. Ferrah', 'Mme Bouchama', 'M. Aouadi'];
const _fournisseurs = ['Métaux de la Mitidja', 'Aciers du Centre', 'Inox Distribution DZ', 'Alu Service Rouiba', 'Bronze & Laiton Alger'];
const _commentairesMethodes = [
  'Attention : plan indice A, vérifier la cote Ø avec le client avant série.',
  'Prévoir mors doux pour la reprise.',
  'Première pièce à faire valider par le contrôle.',
  'Matière livrée en barres de 3 m.',
];
const _commentairesControle = [
  'Cote hors tolérance de 0,03 mm sur le Ø principal : retouche demandée.',
  'Rayures sur la face d\'appui : reprendre la finition.',
  'Bavures sur les perçages.',
];
