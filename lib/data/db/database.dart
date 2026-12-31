import 'package:drift/drift.dart';

import '../../core/util/ids.dart';
import 'seed.dart';
import 'tables/commercial.dart';
import 'tables/production.dart';
import 'tables/reference.dart';
import 'tables/systeme.dart';

export 'tables/commercial.dart';
export 'tables/production.dart';
export 'tables/reference.dart';
export 'tables/systeme.dart';

part 'database.g.dart';

/// Tables synchronisées, dans l'ordre des dépendances (parents avant enfants).
/// C'est l'ordre d'envoi et d'application lors d'une synchronisation.
const List<String> tablesSynchronisees = [
  'role',
  'utilisateur',
  'utilisateur_role',
  'machine',
  'utilisateur_machine',
  'client',
  'client_contact',
  'matiere',
  'article_stock',
  'etape',
  'motif',
  'niveau_priorite',
  'parametre',
  'preference_utilisateur',
  'appareil',
  'sequence',
  'methode_tarification',
  'article_client',
  'plan',
  'commande',
  'piece',
  'lot',
  'operation',
  'affectation',
  'pointage',
  'transfert_operation',
  'presence',
  'notification',
  'controle',
  'mesure',
  'achat',
  'commande_fournisseur',
  'mouvement_stock',
  'sous_traitance',
  'fiche_imprimee',
  'commentaire',
  'tarification',
  'livraison',
  'livraison_ligne',
  'facture',
  'paiement',
  'retour_client',
  'devis',
  'devis_ligne',
  'historique',
];

/// Tables envoyées aux TÉLÉPHONES (§ 7 : le téléphone ne garde que le nécessaire ;
/// pas de clients ; le prix des pièces est masqué, voir `ServeurLocal`).
const List<String> tablesReferenceTelephone = [
  'role',
  'utilisateur',
  'utilisateur_role',
  'machine',
  'utilisateur_machine',
  'etape',
  'motif',
  'niveau_priorite',
  // Travail de l'atelier : ce que l'ouvrier doit faire et ce qu'il a pointé.
  'commande',
  'plan',
  'piece',
  'operation',
  'affectation',
  'pointage',
  'transfert_operation',
  'presence',
  'notification',
];

@DriftDatabase(
  tables: [
    // Référence
    Roles, Utilisateurs, UtilisateurRoles, Machines, UtilisateurMachines, Clients, ClientContacts,
    Matieres, Etapes, Motifs, NiveauxPriorite, Parametres, PreferencesUtilisateur, Appareils,
    Sequences, MethodesTarification,
    // Production
    ArticlesClient, Plans, Commandes, Pieces, Lots, Operations, Affectations, Pointages, Controles,
    Mesures, Achats, SousTraitances, FichesImprimees, Commentaires, Presences,
    ArticlesStock, MouvementsStock, TransfertsOperation, NotificationsAtelier, CommandesFournisseur,
    // Commercial
    Tarifications, Livraisons, LivraisonLignes, Factures, Paiements, RetoursClient, DevisEntetes, DevisLignes,
    // Système
    Historiques, SyncFileAttente, SyncEtat,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e, {this.clesEtrangeres = true});

  /// Contraintes de clés étrangères actives (Serveur). Les appareils clients
  /// reçoivent les lignes du Serveur, qui fait autorité : ils les désactivent
  /// pour pouvoir appliquer une page de synchronisation dans n'importe quel ordre.
  final bool clesEtrangeres;

  /// Version du schéma. Toute modification de table = +1 ET une étape dans
  /// [migration] (jamais de modification silencieuse). Une sauvegarde est
  /// faite avant chaque migration (voir README).
  @override
  int get schemaVersion => 17;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    // Une seule transaction : une écriture sur le disque au lieu d'une par table (premier
    // démarrage lent sur un vieux disque), et rien à moitié créé si le courant est coupé.
    onCreate: (m) => transaction(() async {
      await m.createAll();
      await installerDeclencheursRevision();
      await ecrireEtat('rev_courante', '0');
      // Pas de données initiales ici : seul le Serveur les crée (activerModeServeur).
      // Un appareil client reçoit celles du Serveur, avec les mêmes identifiants.
    }),
    onUpgrade: (m, from, to) async {
      // v2 : déclencheurs de la file d'envoi (synchro montante) — aucune table modifiée.
      // v3 : fichiers joints à une pièce (plans, photos, CAO).
      if (from < 3) {
        await m.addColumn(plans, plans.pieceId);
        await m.addColumn(plans, plans.nomOriginal);
        await m.createIndex(Index('idx_plan_piece', 'CREATE INDEX IF NOT EXISTS idx_plan_piece ON plan (piece_id)'));
      }
      // v4 : présence des ouvriers (Début / Fin de journée).
      if (from < 4) {
        await m.createTable(presences);
        await m.createIndex(
          Index('idx_presence_ouvrier', 'CREATE INDEX IF NOT EXISTS idx_presence_ouvrier ON presence (ouvrier_id, debut)'),
        );
      }
      if (from < 5) {
        final cols = await customSelect('PRAGMA table_info(operation)').get();
        if (!cols.any((c) => c.read<String>('name') == 'minutes_estimees')) {
          await m.addColumn(operations, operations.minutesEstimees);
        }
      }
      if (from < 6) {
        final existe = (await customSelect("SELECT name FROM sqlite_master WHERE type = 'table' AND name = 'devis'").get()).isNotEmpty;
        if (!existe) {
          await m.createTable(devisEntetes);
          await m.createTable(devisLignes);
        }
        await m.createIndex(Index('idx_devis_client', 'CREATE INDEX IF NOT EXISTS idx_devis_client ON devis (client_id, date)'));
        await m.createIndex(Index('idx_devis_ligne', 'CREATE INDEX IF NOT EXISTS idx_devis_ligne ON devis_ligne (devis_id, ordre)'));
      }
      // v7 : provenance de la matière (achat / stock).
      if (from < 7) {
        final cols = await customSelect('PRAGMA table_info(achat)').get();
        if (!cols.any((c) => c.read<String>('name') == 'origine')) {
          await m.addColumn(achats, achats.origine);
        }
      }
      // v8 : magasin (articles + mouvements) et travail en flux entre opérations.
      if (from < 8) {
        await m.createTable(articlesStock);
        await m.createTable(mouvementsStock);
        await m.createTable(transfertsOperation);
        for (final i in [
          'CREATE INDEX IF NOT EXISTS idx_article_stock_matiere ON article_stock (matiere_id)',
          'CREATE INDEX IF NOT EXISTS idx_mouvement_stock_article ON mouvement_stock (article_id, date)',
          'CREATE INDEX IF NOT EXISTS idx_mouvement_stock_achat ON mouvement_stock (achat_id)',
          'CREATE INDEX IF NOT EXISTS idx_transfert_affectation ON transfert_operation (affectation_id, date)',
        ]) {
          await customStatement(i);
        }
      }
      // v9 : cas réels de l'atelier (urgence, réglage, 1ère pièce, contrôle
      // intermédiaire, rebut à refaire, dérogation, messages atelier ↔ bureau).
      if (from < 9) {
        Future<void> colonne(TableInfo<Table, dynamic> t, GeneratedColumn<Object> c) async {
          final cols = await customSelect('PRAGMA table_info(${t.actualTableName})').get();
          if (!cols.any((x) => x.read<String>('name') == c.name)) await m.addColumn(t, c);
        }

        await colonne(operations, operations.controlePremiere);
        await colonne(operations, operations.controleApres);
        await colonne(affectations, affectations.premiereStatut);
        await colonne(pointages, pointages.quantiteRebut);
        await colonne(pointages, pointages.motifRebut);
        await colonne(pieces, pieces.quantiteARefaire);
        await colonne(controles, controles.type);
        await colonne(controles, controles.operationId);
        await colonne(controles, controles.affectationId);
        await colonne(controles, controles.refaire);
        await colonne(controles, controles.derogationAccord);
        await m.createTable(notificationsAtelier);
        await customStatement('CREATE INDEX IF NOT EXISTS idx_notification_dest ON notification (destinataire_id, lu)');
        // Motif de pause « attente ingénieur » : créé par le Serveur seulement (les
        // appareils le reçoivent avec le même identifiant).
        if (await lireEtat('est_serveur') == '1') {
          final existe = await customSelect("SELECT 1 FROM motif WHERE type = 'pause' AND code = 'attente_ingenieur'").getSingleOrNull();
          if (existe == null) {
            await into(motifs).insert(MotifsCompanion.insert(type: 'pause', code: const Value('attente_ingenieur'), ordre: const Value(6)));
          }
        }
      }
      if (from < 10) {
        Future<void> colonne(TableInfo<Table, dynamic> t, GeneratedColumn<Object> c) async {
          final cols = await customSelect('PRAGMA table_info(${t.actualTableName})').get();
          if (!cols.any((x) => x.read<String>('name') == c.name)) await m.addColumn(t, c);
        }

        await colonne(operations, operations.nature);
        await colonne(operations, operations.externe);
        await colonne(operations, operations.fournisseur);
        for (final c in [
          sousTraitances.operationId,
          sousTraitances.quantite,
          sousTraitances.quantiteRecue,
          sousTraitances.quantiteRejetee,
          sousTraitances.motifRejet,
          sousTraitances.statut,
          sousTraitances.numeroBon,
        ]) {
          await colonne(sousTraitances, c);
        }
        await customStatement('CREATE INDEX IF NOT EXISTS idx_sous_traitance_op ON sous_traitance (operation_id, statut)');
      }
      if (from < 11) {
        Future<void> colonne(TableInfo<Table, dynamic> t, GeneratedColumn<Object> c) async {
          final cols = await customSelect('PRAGMA table_info(${t.actualTableName})').get();
          if (!cols.any((x) => x.read<String>('name') == c.name)) await m.addColumn(t, c);
        }

        await colonne(pieces, pieces.quantiteLancee);
        for (final c in [
          achats.nature,
          achats.designation,
          achats.dateLivraisonPrevue,
          achats.quantiteRecue,
          achats.quantiteNonConforme,
          achats.motifNonConforme,
          achats.numeroCoulee,
          achats.numeroCertificat,
          achats.commandeFournisseurId,
        ]) {
          await colonne(achats, c);
        }
        await m.createTable(commandesFournisseur);
      }
      if (from < 12) {
        final cols = await customSelect('PRAGMA table_info(piece)').get();
        for (final c in [pieces.reparation, pieces.etatReception]) {
          if (!cols.any((x) => x.read<String>('name') == c.name)) await m.addColumn(pieces, c);
        }
      }
      if (from < 13) {
        Future<void> colonnes(TableInfo<Table, dynamic> t, List<GeneratedColumn<Object>> cs) async {
          final cols = await customSelect('PRAGMA table_info(${t.actualTableName})').get();
          for (final c in cs) {
            if (!cols.any((x) => x.read<String>('name') == c.name)) await m.addColumn(t, c);
          }
        }

        await colonnes(commandes, [commandes.bcClient, commandes.bcClientFichier, commandes.ouverte]);
        await colonnes(pieces, [pieces.delai, pieces.prixConvenu]);
        await colonnes(devisEntetes, [
          devisEntetes.version,
          devisEntetes.remplaceId,
          devisEntetes.motifRefus,
          devisEntetes.motifRefusTexte,
          devisEntetes.derniereRelance,
        ]);
      }
      if (from < 14) {
        Future<void> colonnes(TableInfo<Table, dynamic> t, List<GeneratedColumn<Object>> cs) async {
          final cols = await customSelect('PRAGMA table_info(${t.actualTableName})').get();
          for (final c in cs) {
            if (!cols.any((x) => x.read<String>('name') == c.name)) await m.addColumn(t, c);
          }
        }

        await colonnes(livraisons, [livraisons.remise, livraisons.remiseMotif]);
        await colonnes(paiements, [paiements.commandeId, paiements.echeance, paiements.chequeStatut, paiements.groupeId]);
        await colonnes(retoursClient, [retoursClient.date, retoursClient.montantAvoir]);
        await colonnes(pieces, [pieces.quantiteSansFacture]);
      }
      if (from < 15) {
        final cols = await customSelect('PRAGMA table_info(sync_file_attente)').get();
        if (!cols.any((x) => x.read<String>('name') == 'utilisateur_id')) {
          await m.addColumn(syncFileAttente, syncFileAttente.utilisateurId);
        }
      }
      if (from < 16) {
        final cols = await customSelect('PRAGMA table_info(pointage)').get();
        if (!cols.any((x) => x.read<String>('name') == 'ecart_flux')) await m.addColumn(pointages, pointages.ecartFlux);
      }
      if (from < 17) {
        final cols = await customSelect('PRAGMA table_info(utilisateur)').get();
        if (!cols.any((x) => x.read<String>('name') == 'acces')) await m.addColumn(utilisateurs, utilisateurs.acces);
      }
      // Toujours : déclencheurs recréés avec les nouvelles colonnes.
      await installerDeclencheursRevision();
      // v17 — le bureau aussi se connecte au téléphone : les comptes repartent vers les téléphones.
      if (from < 17 && (await customSelect("SELECT valeur FROM sync_etat WHERE cle = 'est_serveur'").getSingleOrNull())?.read<String>('valeur') == '1') {
        await customStatement('UPDATE utilisateur SET actif = actif');
      }
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ${clesEtrangeres ? 'ON' : 'OFF'}');
      await customStatement('PRAGMA journal_mode = WAL');
      // Index ajoutés sans changer la version du schéma (PC et téléphones restent compatibles) :
      // sur un an de travail (12 000 commandes), « À encaisser » passait de 5,7 s à quelques ms.
      for (final i in indexPerformance) {
        await customStatement(i);
      }
      // Synchro : chaque page lit « rev > n » dans chaque table. Sans index sur rev, chaque
      // page relisait les tables entières (1ère synchro d'un poste sur un an : 2 minutes).
      for (final t in tablesSynchronisees) {
        await customStatement('CREATE INDEX IF NOT EXISTS idx_${t}_rev_sync ON $t (rev)');
      }
      await reparerClientsCaches();
    },
  );

  /// v0.3.36 — « Retirer la démo » (≤ v0.3.35) supprimait aussi un client de démo sur
  /// lequel l'utilisateur avait créé de vraies commandes : la commande gardait un client
  /// caché, absent de la liste Clients. Le retrait normal d'un client qui a des commandes
  /// l'archive (jamais supprime = 1) : un client supprimé encore utilisé ne peut venir que
  /// de là. Il est remis. Serveur seulement (les appareils le reçoivent par la synchro).
  Future<int> reparerClientsCaches() async {
    final serveur = await customSelect("SELECT valeur FROM sync_etat WHERE cle = 'est_serveur'").getSingleOrNull();
    if (serveur?.read<String>('valeur') != '1') return 0;
    final usages = <String>[];
    for (final t in tablesSynchronisees) {
      if (t == 'client' || t == 'client_contact') continue;
      for (final fk in await customSelect('PRAGMA foreign_key_list("$t")').get()) {
        if (fk.read<String>('table') == 'client') usages.add('SELECT "${fk.read<String>('from')}" FROM "$t" WHERE supprime = 0');
      }
    }
    if (usages.isEmpty) return 0;
    return customUpdate(
      'UPDATE client SET supprime = 0 WHERE supprime = 1 AND fusionne_dans IS NULL AND id IN (${usages.join(' UNION ')})',
      updates: {clients},
      updateKind: UpdateKind.update,
    );
  }

  /// Index de performance créés à l'ouverture (IF NOT EXISTS : rien à migrer).
  static const indexPerformance = [
    'CREATE INDEX IF NOT EXISTS idx_paiement_livraison ON paiement (livraison_id)',
    'CREATE INDEX IF NOT EXISTS idx_facture_livraison ON facture (livraison_id)',
    'CREATE INDEX IF NOT EXISTS idx_commande_creation ON commande (created_at)',
  ];

  /// Installe, pour chaque table synchronisée, les déclencheurs qui donnent une
  /// nouvelle `rev` à chaque écriture — uniquement quand cette base est celle du
  /// Serveur (`sync_etat.est_serveur = 1`). Sur un appareil client, `rev` vient
  /// du Serveur.
  Future<void> installerDeclencheursRevision() async {
    const estServeur = "(SELECT valeur FROM sync_etat WHERE cle = 'est_serveur') = '1'";
    // Appareil client : toute écriture LOCALE (pas celles reçues du Serveur) est mise
    // dans la file d'envoi. Une seule entrée par ligne : la plus récente.
    const ecritureLocale =
        "IFNULL((SELECT valeur FROM sync_etat WHERE cle = 'est_serveur'), '0') <> '1' "
        "AND IFNULL((SELECT valeur FROM sync_etat WHERE cle = 'application_distante'), '0') <> '1'";
    const prochaine = "UPDATE sync_etat SET valeur = CAST(valeur AS INTEGER) + 1 WHERE cle = 'rev_courante';";
    const courante = "(SELECT CAST(valeur AS INTEGER) FROM sync_etat WHERE cle = 'rev_courante')";
    for (final t in tablesSynchronisees) {
      // Colonnes qui déclenchent une nouvelle révision : toutes sauf `rev` et les
      // colonnes purement techniques (sinon chaque synchro renverrait l'appareil lui-même).
      final colonnes = (await customSelect(
        'PRAGMA table_info($t)',
      ).get()).map((r) => r.read<String>('name')).where((c) => !colonnesSansRevision.contains(c)).join(', ');
      await customStatement('DROP TRIGGER IF EXISTS trg_${t}_rev_ins');
      await customStatement('DROP TRIGGER IF EXISTS trg_${t}_rev_upd');
      await customStatement('''
CREATE TRIGGER trg_${t}_rev_ins AFTER INSERT ON $t WHEN $estServeur
BEGIN
  $prochaine
  UPDATE $t SET rev = $courante WHERE id = NEW.id;
END''');
      await customStatement('''
CREATE TRIGGER trg_${t}_rev_upd AFTER UPDATE OF $colonnes ON $t WHEN $estServeur AND NEW.rev = OLD.rev
BEGIN
  $prochaine
  UPDATE $t SET rev = $courante WHERE id = NEW.id;
END''');
      final file =
          '''
  DELETE FROM sync_file_attente WHERE nom_table = '$t' AND ligne_id = NEW.id;
  INSERT INTO sync_file_attente (nom_table, ligne_id, donnees, cree_le, tentatives, utilisateur_id)
  VALUES ('$t', NEW.id, '', strftime('%Y-%m-%dT%H:%M:%fZ', 'now'), 0,
    NULLIF((SELECT valeur FROM sync_etat WHERE cle = 'utilisateur_session'), ''));''';
      await customStatement('DROP TRIGGER IF EXISTS trg_${t}_file_ins');
      await customStatement('DROP TRIGGER IF EXISTS trg_${t}_file_upd');
      await customStatement('CREATE TRIGGER trg_${t}_file_ins AFTER INSERT ON $t WHEN $ecritureLocale BEGIN $file END');
      await customStatement('CREATE TRIGGER trg_${t}_file_upd AFTER UPDATE OF $colonnes ON $t WHEN $ecritureLocale BEGIN $file END');
    }
  }

  /// Colonnes dont la modification ne crée pas de nouvelle révision.
  static const colonnesSansRevision = {'rev', 'derniere_synchro'};

  // ------------------------------------------------------------ sync_etat
  Future<String?> lireEtat(String cle) async {
    final row = await (select(syncEtat)..where((t) => t.cle.equals(cle))).getSingleOrNull();
    return row?.valeur;
  }

  Future<void> ecrireEtat(String cle, String valeur) => into(syncEtat).insertOnConflictUpdate(SyncEtatData(cle: cle, valeur: valeur));

  /// « Époque » de la base du Serveur : change à chaque restauration d'une sauvegarde.
  /// Un appareil qui voit une autre époque renvoie ce qu'il a et reprend la synchro à zéro (R1).
  Future<String> epoque() async {
    final e = await lireEtat('epoque');
    if (e != null) return e;
    final n = nouvelId();
    await ecrireEtat('epoque', n);
    return n;
  }

  /// Après une restauration : nouvelle époque ; pendant `AppConfig.dureeRenvoiRestauration`
  /// le Serveur accepte que les appareils lui rendent les lignes perdues.
  Future<void> nouvelleEpoque(DateTime maintenant) async {
    await ecrireEtat('epoque', nouvelId());
    await ecrireEtat('epoque_depuis', maintenant.toUtc().toIso8601String());
  }

  /// Fait de cette base celle du Serveur : crée les données initiales, active
  /// les révisions et donne une rev unique à chaque ligne déjà présente.
  Future<void> activerModeServeur() => transaction(() async {
    if (await lireEtat('est_serveur') == '1') return;
    // D'abord le mode Serveur : les données initiales reçoivent leur rev par les
    // déclencheurs et ne passent pas par la file d'envoi (réservée aux appareils).
    await ecrireEtat('est_serveur', '1');
    await delete(syncFileAttente).go();
    // Base venue d'un poste client (copie de secours restaurée sur un nouveau Serveur) :
    // elle a déjà les données initiales, et les révisions doivent repartir au-dessus
    // de la plus haute connue des appareils.
    final dejaRemplie = (await customSelect('SELECT COUNT(*) AS n FROM etape').getSingle()).read<int>('n') > 0;
    if (await lireEtat('seed_fait') != '1' && !dejaRemplie) {
      await SeedInitial(this).executer();
    }
    await ecrireEtat('seed_fait', '1');
    var rev = int.tryParse(await lireEtat('rev_courante') ?? '') ?? 0;
    for (final t in tablesSynchronisees) {
      final max = (await customSelect('SELECT IFNULL(MAX(rev), 0) AS m FROM $t').getSingle()).read<int>('m');
      if (max > rev) rev = max;
    }
    for (final t in tablesSynchronisees) {
      final ids = await customSelect('SELECT id FROM $t WHERE rev = 0 ORDER BY created_at, id').get();
      for (final r in ids) {
        rev++;
        await customUpdate(
          'UPDATE $t SET rev = ? WHERE id = ?',
          variables: [Variable.withInt(rev), Variable.withString(r.read<String>('id'))],
        );
      }
    }
    await ecrireEtat('rev_courante', '$rev');
  });

  /// Active/désactive la vérification des clés étrangères (hors transaction).
  Future<void> definirClesEtrangeres(bool actif) => customStatement('PRAGMA foreign_keys = ${actif ? 'ON' : 'OFF'}');

  Future<bool> get estServeur async => await lireEtat('est_serveur') == '1';
}
