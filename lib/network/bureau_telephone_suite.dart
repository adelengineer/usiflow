part of 'bureau_telephone.dart';

/// Suite des écrans sur téléphone (0.3.44) : commandes, clients, stock, sous-traitance, journée,
/// archive, prix et accès. Mêmes règles : droits relus à chaque demande, et un prix ne part que
/// sur un écran [EcranTelephone.avecPrix] ouvert à la personne par le responsable.
extension BureauTelephoneSuite on BureauTelephone {
  CommandesRepository get _commandesRepo => CommandesRepository(db, historique, horloge: horloge);
  ClientsRepository get _clientsRepo => ClientsRepository(db, historique, horloge: horloge);
  DevisRepository get _devisRepo => DevisRepository(db, historique, horloge: horloge);
  TarificationRepository get _tarifs => TarificationRepository(db, historique, horloge: horloge);
  EncaissementsRepository get _encaissements => EncaissementsRepository(db, historique, flux, horloge: horloge);

  /// Licence expirée : plus de nouvelles commandes ni de devis, comme sur le PC.
  Future<bool> _licenceExpiree() async =>
      etatDepuisJson(await ParametresRepository(db, horloge: horloge).lire<Object>(LicenceService.cleEtat))?.lectureSeule ?? false;

  static String? _iso(DateTime? d) => d?.toUtc().toIso8601String();

  Future<List<Map<String, Object?>>> _listeClients() async => [
    for (final c in await _clientsRepo.lister()) {'id': c.client.id, 'nom': c.client.societe},
  ];

  // ---------------------------------------------------------------- écrans
  /// Sans recherche : les commandes en cours. Avec : toutes, terminées comprises.
  Future<Map<String, Object?>> _vueCommandes(String recherche, bool clients, {required bool modifier}) async {
    final liste = await _commandesRepo
        .surveiller(
          filtre: recherche,
          limite: BureauTelephone.limite,
          parClient: clients,
          statut: recherche.trim().isEmpty ? StatutCommandes.enCours : StatutCommandes.toutes,
        )
        .first;
    final pieces = <String, List<Piece>>{};
    if (liste.isNotEmpty) {
      final q = db.select(db.pieces)
        ..where((p) => p.supprime.equals(false) & p.commandeId.isIn([for (final c in liste) c.commande.id]))
        ..orderBy([(p) => OrderingTerm.asc(p.ligne)]);
      for (final p in await q.get()) {
        (pieces[p.commandeId] ??= []).add(p);
      }
    }
    final now = horloge.maintenant();
    return {
      'expiree': await _licenceExpiree(),
      'commandes': [
        for (final c in liste)
          {
            'id': c.commande.id,
            'numero': c.numeroAffiche,
            'client': clients ? c.societe : null,
            'date': _iso(c.commande.dateCommande),
            'delai': _iso(c.commande.delai),
            'retard': c.piecesArchivees < c.nombrePieces && c.commande.statut != 'annulee' && delaiDepasse(c.commande.delai, now),
            'bc': c.commande.bcClient,
            'matiereClient': c.commande.matiereClient,
            'annulee': c.commande.statut == 'annulee',
            'terminee': c.nombrePieces > 0 && c.piecesArchivees == c.nombrePieces,
            'aValider': c.commande.statut == 'annulee' ? 0 : c.piecesALaCommande,
            'pieces': [
              for (final p in pieces[c.commande.id] ?? const <Piece>[])
                {'id': p.id, 'ligne': p.ligne, 'designation': p.designation, 'quantite': p.quantite, 'etape': p.etapeActuelle},
            ],
          },
      ],
      // Pour choisir le client d'une nouvelle commande ; rien si ses noms sont cachés à la personne.
      if (modifier && clients) 'clients': await _listeClients(),
    };
  }

  Future<Map<String, Object?>> _vueClients(String recherche, bool clients) async {
    if (!clients) return const {'masque': true, 'clients': <Object>[]};
    final liste = await _clientsRepo.lister(filtre: recherche);
    return {
      'clients': [
        for (final c in liste.take(200))
          {
            'id': c.client.id,
            'nom': c.client.societe,
            'telephone': c.client.telephone,
            'adresse': c.client.adresse,
            'commandes': c.nombreCommandes,
            'contacts': [
              for (final x in c.contacts) {'nom': x.nom, 'telephone': x.telephone},
            ],
          },
      ],
    };
  }

  /// Magasin : quantités seulement, jamais de prix.
  Future<Map<String, Object?>> _vueStock(String recherche) async => {
    'articles': [
      for (final a in await flux.stock.surveiller().first)
        if (correspond(recherche, [a.libelle, a.article.emplacement, a.article.note]))
          {
            'id': a.article.id,
            'libelle': a.libelle,
            'disponible': a.disponible,
            'unite': a.article.unite,
            'emplacement': a.article.emplacement,
          },
    ],
    'matieres': await _matieres(),
  };

  Future<Map<String, Object?>> _vueSousTraitance(String recherche, bool clients) async {
    bool ok(List<String?> champs) => correspond(recherche, champs);
    final now = horloge.maintenant();
    return {
      'aEnvoyer': [
        for (final p in await atelier.surveillerAEnvoyer().first)
          if (ok([p.piece.numero, p.piece.designation, p.operation, if (clients) p.societe]))
            {
              ..._piece(p.piece, numero: p.piece.numero ?? '—', delai: p.delai, societe: clients ? p.societe : null),
              'operationId': p.operationId,
              'operation': p.operation,
              'envoyables': p.envoyables,
              'fournisseur': p.fournisseurPrevu,
            },
      ],
      'envois': [
        for (final e in await atelier.surveillerEnvois().first)
          if (ok([e.numero, e.designation, e.operation, e.envoi.fournisseur, e.envoi.numeroBon, if (clients) e.societe]))
            {
              'id': e.envoi.id,
              'numero': e.numero,
              'designation': e.designation,
              'operation': e.operation,
              'fournisseur': e.envoi.fournisseur,
              'quantite': e.envoi.quantite,
              'parti': _iso(e.envoi.dateSortie),
              'retour': _iso(e.envoi.retourPrevu),
              'retard': e.enRetard(now),
            },
      ],
      'fournisseurs': await atelier.sousTraitantsConnus(),
    };
  }

  /// Aujourd'hui : qui est là, et les arrêts.
  Future<Map<String, Object?>> _vueJournee(String recherche) async {
    final repo = JourneeRepository(db, historique, horloge: horloge);
    final now = horloge.maintenant();
    final arrets = await repo.arretsDuJour(now);
    return {
      'presences': [
        for (final p in await repo.presencesDuJour(now))
          if (correspond(recherche, [p.nom])) {'nom': p.nom, 'debut': _iso(p.debut), 'fin': _iso(p.fin), 'minutes': p.duree.inMinutes},
      ],
      'totalArrets': arrets.total.inMinutes,
      'arrets': [
        for (final a in arrets.arrets.reversed)
          if (correspond(recherche, [a.ouvrierNom, a.machineNom, a.pieceNumero, a.designation]))
            {
              'ouvrier': a.ouvrierNom,
              'machine': a.machineNom,
              'piece': '${a.pieceNumero} · ${a.designation}',
              'motif': a.motif?.libelle,
              'motifCode': a.motif?.code,
              'debut': _iso(a.debut),
              'enCours': a.enCours,
              'minutes': a.duree.inMinutes,
            },
      ],
    };
  }

  /// Les dernières pièces terminées ; la recherche regarde toute l'archive.
  Future<Map<String, Object?>> _vueArchive(String recherche, bool clients) async => {
    'pieces': [
      for (final p
          in await suivi
              .surveiller(
                etape: EtapeCode.archive.name,
                filtre: recherche,
                inclureArchives: true,
                recentesDAbord: true,
                limite: BureauTelephone.limite,
                parClient: clients,
              )
              .first)
        {..._ligne(p, clients), 'retard': false, 'livree': _iso(p.livreeLe)},
    ],
  };

  // ------------------------------------------------------ écrans avec prix (ouverts par le responsable)
  Future<Map<String, Object?>> _vueTarification(String recherche, bool clients) async => {
    'pieces': [
      for (final p in await _pieces(etape: EtapeCode.tarification.name, recherche: recherche, clients: clients))
        {..._ligne(p, clients), 'convenu': p.piece.prixConvenu, 'rebut': await flux.quantiteRebut(p.piece.id)},
    ],
  };

  Future<Map<String, Object?>> _vuePaiement(String recherche, bool clients) async {
    // Client masqué : la recherche du dépôt regarde son nom, on filtre donc ici sur le n° seul.
    final liste = clients
        ? await _encaissements.surveillerAEncaisser(filtre: recherche).first
        : [
            for (final b in await _encaissements.surveillerAEncaisser().first)
              if (correspond(recherche, [b.livraison.numeroBl, b.facture?.numero])) b,
          ];
    return {
      'total': liste.fold<double>(0, (t, b) => t + b.reste),
      'bls': [
        for (final b in liste.take(BureauTelephone.limite))
          {
            'id': b.livraison.id,
            'numero': b.livraison.numeroBl,
            'facture': b.facture?.numero,
            'client': clients ? b.societe : null,
            'date': _iso(b.livraison.date),
            'aPayer': b.aPayer,
            'paye': b.paye,
            'reste': b.reste,
          },
      ],
    };
  }

  Future<Map<String, Object?>> _vueDevis(String recherche, bool clients, {required bool modifier}) async {
    final now = horloge.maintenant();
    final liste = [
      for (final d in await _devisRepo.surveiller(limite: 1000).first)
        if (correspond(recherche, [d.numeroAffiche, if (clients) d.societe, for (final x in d.lignes) x.designation])) d,
    ];
    return {
      'expiree': await _licenceExpiree(),
      'devis': [
        for (final d in liste.take(BureauTelephone.limite))
          {
            'id': d.devis.id,
            'numero': d.numeroAffiche,
            'client': clients ? d.societe : null,
            'date': _iso(d.devis.date),
            'statut': d.devis.statut,
            'expire': d.expire(now),
            'commande': d.devis.commandeId != null,
            'total': d.totalHt,
            'lignes': [
              for (final x in d.lignes) {'designation': x.designation, 'quantite': x.quantite, 'prix': x.prixUnitaire},
            ],
          },
      ],
      if (modifier && clients) 'clients': await _listeClients(),
    };
  }

  // ---------------------------------------------------------------- accès des personnes
  Future<Map<String, Object?>> _vueUtilisateurs(String recherche) async => {
    'personnes': [
      for (final u in await utilisateurs.lister())
        if (correspond(recherche, [
          u.utilisateur.nom,
          u.utilisateur.fonction,
          for (final r in u.roles) ...[r.nom, r.modele],
        ]))
          {
            'id': u.utilisateur.id,
            'nom': u.utilisateur.nom,
            'fonction': u.utilisateur.fonction,
            'roles': [
              for (final r in u.roles) {'nom': r.nom, 'modele': r.modele},
            ],
            'pin': u.aPin,
            'role': (await roles.permissionsDesRoles(u.utilisateur.id)).toJson(),
            'acces': u.utilisateur.acces,
          },
    ],
  };

  Future<List<Map<String, Object?>>> _matieres() async => [
    for (final m in await (db.select(db.matieres)..where((m) => m.supprime.equals(false) & m.actif.equals(true))).get())
      {'id': m.id, 'nom': m.nom},
  ];

  // ---------------------------------------------------------------- actions
  /// Écran dont dépend l'action, et s'il suffit de le VOIR (lecture). null : action inconnue.
  static (EcranTelephone, bool)? _ecranDe(String action, Map<String, dynamic> d) => switch (action) {
    'creerClient' => switch (EcranTelephone.depuisCode(d['ecran'])) {
      // Aussi depuis une nouvelle commande ou un devis.
      final EcranTelephone e when e == EcranTelephone.clients || e == EcranTelephone.commandes || e == EcranTelephone.devis => (e, false),
      _ => null,
    },
    'modifierClient' => (EcranTelephone.clients, false),
    'articlesClient' || 'creerCommande' || 'validerCommande' || 'delaiCommande' => (EcranTelephone.commandes, false),
    'mouvements' => (EcranTelephone.stock, true),
    'stock' || 'creerArticle' => (EcranTelephone.stock, false),
    'envoyerSousTraitance' || 'recevoirSousTraitance' => (EcranTelephone.sousTraitance, false),
    'proposerPrix' => (EcranTelephone.tarification, true),
    'fixerPrix' => (EcranTelephone.tarification, false),
    'encaisser' => (EcranTelephone.paiement, false),
    'calculerDevis' || 'creerDevis' || 'statutDevis' || 'refuserDevis' || 'convertirDevis' => (EcranTelephone.devis, false),
    'acces' => (EcranTelephone.utilisateurs, false),
    _ => null,
  };

  Future<Map<String, Object?>> _agirSuite(
    String action,
    Map<String, dynamic> d, {
    required Permissions droits,
    required Acteur acteur,
  }) async {
    T lire<T>(String k) => switch (d[k]) {
      final T v => v,
      _ => throw BureauException.requete,
    };
    double nombre(String k) {
      final v = lire<num>(k).toDouble();
      return v.isFinite ? v : throw BureauException.requete;
    }

    // Jour choisi sur le téléphone : « 2027-01-31 », sans heure ni fuseau.
    DateTime? jour(String k) {
      final t = lire<String?>(k);
      if (t == null) return null;
      final v = DateTime.tryParse(t);
      return v == null ? throw BureauException.requete : DateTime(v.year, v.month, v.day, 12);
    }

    DateTime delai() => delaiDuJour(jour('delai') ?? (throw BureauException.requete));

    List<Map<String, dynamic>> lignes() => [
      for (final x in lire<List<dynamic>>('lignes')) x is Map<String, dynamic> ? x : throw BureauException.requete,
    ];
    T champ<T>(Map<String, dynamic> x, String k) => x[k] is T ? x[k] as T : throw BureauException.requete;
    // Choisir ou créer un client demande de voir les noms.
    void voirClients() {
      if (!droits.a(Droit.voirClients)) throw BureauException.droit;
    }

    Future<void> licence() async {
      if (await _licenceExpiree()) throw const BureauException('licence_expiree');
    }

    Future<void> existe<T extends Table, R>(TableInfo<T, R> table, String id) async {
      final r = await db
          .customSelect('SELECT 1 FROM "${table.actualTableName}" WHERE id = ?1 AND supprime = 0', variables: [Variable(id)])
          .get();
      if (r.isEmpty) throw const BureauException('deja_fait');
    }

    switch (action) {
      case 'creerClient':
        voirClients();
        final contact = lire<String?>('contact')?.trim() ?? '';
        final nom = lire<String>('societe').trim();
        final id = await _clientsRepo.creer(
          SaisieClient(
            societe: nom,
            telephone: lire<String?>('telephone'),
            adresse: lire<String?>('adresse'),
            contacts: [if (contact.isNotEmpty) SaisieContact(nom: contact)],
          ),
          acteur: acteur,
        );
        return {'id': id, 'nom': nom};
      case 'modifierClient':
        voirClients();
        final id = lire<String>('client');
        final c = (await _clientsRepo.lister()).where((c) => c.client.id == id).firstOrNull;
        if (c == null) throw const BureauException('deja_fait');
        // Ce que le téléphone ne montre pas (NIF, marge, contacts…) reste tel quel.
        await _clientsRepo.modifier(
          id,
          SaisieClient(
            societe: lire('societe'),
            telephone: lire<String?>('telephone'),
            adresse: lire<String?>('adresse'),
            nif: c.client.nif,
            rc: c.client.rc,
            nis: c.client.nis,
            articleImposition: c.client.articleImposition,
            margePct: c.client.margePct,
            contacts: [for (final x in c.contacts) SaisieContact(id: x.id, nom: x.nom, telephone: x.telephone, email: x.email)],
          ),
          acteur: acteur,
        );
      case 'articlesClient':
        voirClients();
        return {
          'articles': [
            for (final a in await _commandesRepo.articlesDuClient(lire('client')))
              {'designation': a.designation, 'reference': a.reference, 'brut': a.brut},
          ],
        };
      case 'creerCommande':
        voirClients();
        await licence();
        final client = lire<String>('client');
        await existe(db.clients, client);
        final connus = {for (final a in await _commandesRepo.articlesDuClient(client)) a.designation: a};
        final toutes = lignes();
        if (toutes.length > 200) throw BureauException.requete;
        // Tout ou rien : refusée à mi-chemin, elle serait créée une deuxième fois au prochain appui.
        final id = await db.transaction(() async {
          final id = await _commandesRepo.creer(
            SaisieCommande(
              clientId: client,
              delai: delai(),
              bcClient: lire<String?>('bc'),
              matiereClient: lire('matiereClient'),
              lignes: [
                for (final x in toutes)
                  SaisieLigne(
                    designation: champ(x, 'designation'),
                    quantite: champ(x, 'quantite'),
                    reference: champ<String?>(x, 'reference') ?? connus[champ<String>(x, 'designation').trim()]?.reference,
                    brut: connus[champ<String>(x, 'designation').trim()]?.brut,
                    priorite: champ<bool>(x, 'urgente') ? 'urgente' : 'normale',
                    reparation: champ(x, 'reparation'),
                  ),
              ],
            ),
            acteur: acteur,
            surServeur: true,
          );
          // « Enregistrer et envoyer » : les pièces passent tout de suite à l'étape suivante.
          if (lire<bool>('valider')) {
            for (final p in await _commandesRepo.pieces(id)) {
              await flux.avancer(p.id, acteur: acteur);
            }
          }
          return id;
        });
        final c = await (db.select(db.commandes)..where((x) => x.id.equals(id))).getSingle();
        return {'numero': c.numero ?? c.numeroProvisoire ?? '—'};
      case 'validerCommande':
        final pieces = [
          for (final p in await _commandesRepo.pieces(lire('commande')))
            if (p.etapeActuelle == EtapeCode.commande.name && p.statut == 'active') p,
        ];
        if (pieces.isEmpty) throw const BureauException('deja_fait');
        await db.transaction(() async {
          for (final p in pieces) {
            await flux.avancer(p.id, acteur: acteur);
          }
        });
      case 'delaiCommande':
        final id = lire<String>('commande');
        await existe(db.commandes, id);
        await ChangementsCommandeRepository(
          db,
          historique,
          flux,
          atelier,
          horloge: horloge,
        ).modifierDelaiCommande(id, jour('delai') ?? (throw BureauException.requete), motif: lire('motif'), acteur: acteur);
      case 'mouvements':
        return {
          'mouvements': [
            for (final m in (await flux.stock.surveillerMouvements(lire('article')).first).take(50))
              {
                'date': _iso(m.mouvement.date),
                'quantite': m.mouvement.quantite,
                'origine': m.mouvement.origine,
                'auteur': m.auteur,
                'piece': m.pieceNumero,
                'note': m.mouvement.note,
              },
          ],
        };
      case 'stock':
        final article = lire<String>('article'), q = nombre('quantite'), note = lire<String?>('note');
        await existe(db.articlesStock, article);
        switch (lire<String>('type')) {
          case 'entree':
            await flux.stock.entree(article, quantite: q, note: note, acteur: acteur);
          case 'sortie':
            await flux.stock.sortie(article, quantite: q, note: note, acteur: acteur);
          case 'inventaire':
            await flux.stock.inventaire(article, quantiteComptee: q, note: note, acteur: acteur);
          default:
            throw BureauException.requete;
        }
        return {'disponible': await flux.stock.disponible(article)};
      case 'creerArticle':
        final unite = lire<String>('unite');
        if (!const {'m', 'kg', 'piece'}.contains(unite)) throw BureauException.requete;
        await db.transaction(() async {
          final id = await flux.stock.enregistrer(
            matiereId: lire<String?>('matiere'),
            dimension: lire('dimension'),
            unite: unite,
            emplacement: lire<String?>('emplacement'),
            acteur: acteur,
          );
          final q = nombre('quantite');
          if (q != 0) await flux.stock.entree(id, quantite: q, origine: 'initial', acteur: acteur);
        });
      case 'envoyerSousTraitance':
        await atelier.envoyerSousTraitance(
          pieceId: lire('piece'),
          operationId: lire('operation'),
          fournisseur: lire('fournisseur'),
          quantite: lire('quantite'),
          retourPrevu: jour('retour')?.toUtc(),
          numeroBon: lire<String?>('bon'),
          acteur: acteur,
        );
      case 'recevoirSousTraitance':
        await existe(db.sousTraitances, lire('envoi'));
        await atelier.recevoirSousTraitance(
          lire('envoi'),
          bonnes: lire('bonnes'),
          refusees: lire('refusees'),
          motifRefus: lire<String?>('motif'),
          acteur: acteur,
        );
      case 'proposerPrix':
        final id = lire<String>('piece');
        await existe(db.pieces, id);
        final p = await _tarifs.proposer(id);
        return {
          'minutes': await flux.tempsReelMinutes(id),
          'proposition': p == null
              ? null
              : {
                  'temps': p.coutTemps,
                  'matiere': p.coutMatiere,
                  'exterieur': p.fraisExterieurs,
                  'marge': p.total - p.cout - p.totalFraisDivers,
                  'margePct': p.margePct,
                  'total': p.total,
                  'unitaire': p.unitaire,
                  'calcule': p.cout > 0,
                  'manques': [for (final m in p.manques) m.name],
                },
        };
      case 'fixerPrix':
        final id = lire<String>('piece');
        final piece = await (db.select(db.pieces)..where((p) => p.id.equals(id))).getSingleOrNull();
        if (piece == null || piece.supprime || piece.statut != 'active' || piece.etapeActuelle != EtapeCode.tarification.name) {
          throw const BureauException('deja_fait');
        }
        final m = await _tarifs.methodeActive();
        final pr = m == null ? null : await _tarifs.proposer(id);
        await flux.fixerPrix(
          id,
          prixUnitaire: nombre('prix'),
          prixPropose: pr?.unitaire,
          methodeId: m?.id,
          methodeVersion: m?.version,
          detail: pr?.toJson(),
          acteur: acteur,
        );
      case 'encaisser':
        final bl = lire<String>('bl'), mode = lire<String>('mode');
        if (!modesPaiement.contains(mode)) throw BureauException.requete;
        await existe(db.livraisons, bl);
        await _encaissements.enregistrer(
          livraisonId: bl,
          montant: nombre('montant'),
          mode: mode,
          note: lire<String?>('note'),
          echeance: jour('echeance')?.toUtc(),
          acteur: acteur,
        );
      case 'calculerDevis':
        voirClients();
        final s = await _devisRepo.suggerer(lire('designation'), clientId: lire('client'));
        return {'prix': s.prixUnitaire, 'references': s.references.length, 'tauxManquant': s.references.any((r) => r.tauxManquant)};
      case 'creerDevis':
        voirClients();
        await licence();
        final client = lire<String>('client');
        await existe(db.clients, client);
        final toutes = lignes();
        if (toutes.length > 200) throw BureauException.requete;
        final saisies = <SaisieLigneDevis>[];
        for (final x in toutes) {
          // Le détail du calcul est gardé avec la ligne, comme sur le PC.
          final s = champ<bool>(x, 'calcule') ? await _devisRepo.suggerer(champ(x, 'designation'), clientId: client) : null;
          saisies.add(
            SaisieLigneDevis(
              designation: champ(x, 'designation'),
              quantite: champ(x, 'quantite'),
              prixUnitaire: champ<num>(x, 'prix').toDouble(),
              minutesParPiece: s?.minutesParPiece,
              coutTempsParPiece: s?.coutTempsParPiece,
              matiereParPiece: s?.matiereParPiece,
              margePct: s?.margePct,
            ),
          );
        }
        final id = await _devisRepo.creer(
          clientId: client,
          lignes: saisies,
          validiteJours: lire('validite'),
          note: lire<String?>('note'),
          surServeur: true,
          acteur: acteur,
        );
        return {'numero': (await _devisRepo.detail(id)).numeroAffiche};
      case 'statutDevis' || 'refuserDevis' || 'convertirDevis':
        final id = lire<String>('devis');
        await existe(db.devisEntetes, id);
        final statut = (await _devisRepo.detail(id)).devis;
        // Changé entre-temps au PC : converti, refusé ou remplacé.
        if (statut.commandeId != null || statut.statut == 'refuse' || statut.statut == 'remplace') throw const BureauException('deja_fait');
        switch (action) {
          case 'statutDevis':
            final s = lire<String>('statut');
            if (s != 'envoye' && s != 'accepte') throw BureauException.requete;
            await _devisRepo.changerStatut(id, s, acteur: acteur);
          case 'refuserDevis':
            await _devisRepo.refuser(id, motif: lire('motif'), texte: lire<String?>('texte'), acteur: acteur);
          default:
            await licence();
            final cmd = await _devisRepo.convertirEnCommande(id, delai: delai(), surServeur: true, acteur: acteur);
            final c = await (db.select(db.commandes)..where((x) => x.id.equals(cmd))).getSingle();
            return {'numero': c.numero ?? '—'};
        }
      case 'acces':
        final id = lire<String>('personne');
        final u = await (db.select(db.utilisateurs)..where((u) => u.id.equals(id))).getSingleOrNull();
        if (u == null || u.supprime) throw const BureauException('deja_fait');
        // Réglé au PC pendant ce temps : ne pas l'écraser sans le voir.
        if (u.acces != lire<String?>('avant')) throw const BureauException('modifiee');
        await utilisateurs.definirAcces(id, AccesPersonne.fromJson(lire<String?>('acces')), acteur: acteur);
      default:
        throw BureauException.requete;
    }
    return const {};
  }
}
