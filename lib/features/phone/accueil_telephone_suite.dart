part of 'accueil_telephone_page.dart';

/// Rôles de la personne (noms affichés) et machines qu'elle sait utiliser : sous son nom, en haut.
final _metierProvider = StreamProvider.autoDispose<({List<Role> roles, List<String> machines})>((ref) {
  final id = ref.watch(sessionProvider.select((s) => s?.id));
  if (id == null) return Stream.value((roles: const [], machines: const []));
  final db = ref.watch(databaseProvider);
  final roles =
      (db.select(db.roles).join([innerJoin(db.utilisateurRoles, db.utilisateurRoles.roleId.equalsExp(db.roles.id))])
            ..where(
              db.utilisateurRoles.utilisateurId.equals(id) & db.utilisateurRoles.supprime.equals(false) & db.roles.supprime.equals(false),
            )
            ..orderBy([OrderingTerm.asc(db.roles.createdAt)]))
          .watch();
  return roles.asyncMap((r) async {
    final m =
        await (db.select(db.machines).join([innerJoin(db.utilisateurMachines, db.utilisateurMachines.machineId.equalsExp(db.machines.id))])
              ..where(
                db.utilisateurMachines.utilisateurId.equals(id) &
                    db.utilisateurMachines.supprime.equals(false) &
                    db.machines.supprime.equals(false),
              )
              ..orderBy([OrderingTerm.asc(db.machines.nom)]))
            .get();
    return (roles: [for (final x in r) x.readTable(db.roles)], machines: [for (final x in m) x.readTable(db.machines).nom]);
  });
});

/// En-tête du téléphone : qui est connecté, et si le PC répond.
class _EnTete extends ConsumerWidget {
  const _EnTete({required this.onglet});
  final OngletTelephone onglet;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final u = ref.watch(sessionProvider)!.utilisateur;
    final metier = ref.watch(_metierProvider).value;
    final roles = [for (final r in metier?.roles ?? const <Role>[]) l.libelleRole(nom: r.nom, modele: r.modele)];
    final machines = metier?.machines ?? const <String>[];
    final fonction = (u.fonction ?? '').trim();
    final titre = switch (onglet) {
      OngletTelephone.accueil => l.telBonjour(u.nom.trim().split(RegExp(r'\s+')).first),
      OngletTelephone.tous => l.telMesEcrans,
      _ => u.nom,
    };
    final sousTitre = onglet == OngletTelephone.tous
        ? l.telMesEcransAide
        : [
            if (fonction.isNotEmpty) fonction else ?roles.firstOrNull,
            if (roles.length > 1) l.telAutresRoles(roles.length - 1) else if (machines.length == 1) machines.single,
          ].join(' · ');
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Material(
        color: AppColors.bleuNuit,
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(26)),
        child: SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(14, 10, 4, 14),
            child: Row(
              children: [
                Expanded(
                  child: InkWell(
                    key: const Key('mon-compte'),
                    borderRadius: BorderRadius.circular(12),
                    onTap: () => _monCompte(context, ref),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 24,
                          backgroundColor: AppColors.ambre,
                          child: Text(
                            initiales(u.nom),
                            textScaler: TextScaler.noScaling,
                            style: const TextStyle(color: AppColors.bleuNuit, fontSize: 17, fontWeight: FontWeight.w800),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Un nom long passe sur deux lignes : toujours lisible, jamais minuscule.
                              Text(
                                titre,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: titre.length > 16 ? 15 : 19,
                                  height: 1.2,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                              if (sousTitre.isNotEmpty)
                                Text(
                                  sousTitre,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(fontSize: 13, color: AppColors.navTexte),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                const _Connexion(),
                IconButton(
                  key: const Key('changer-utilisateur'),
                  tooltip: l.changerUtilisateur,
                  iconSize: 26,
                  constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
                  onPressed: () => ref.read(sessionProvider.notifier).fermer(),
                  icon: const Icon(Icons.switch_account_outlined, color: Colors.white),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Langue et changement de personne, en touchant son nom.
  Future<void> _monCompte(BuildContext context, WidgetRef ref) => showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (c) => SafeArea(
      child: SingleChildScrollView(
        child: Consumer(
          builder: (c, ref, _) {
            final u = ref.watch(sessionProvider)?.utilisateur;
            final l = c.l10n;
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final langue in const ['fr', 'ar', 'en'])
                  ListTile(
                    key: Key('langue-$langue'),
                    minTileHeight: 54,
                    leading: const Icon(Icons.language),
                    title: Text(
                      l.nomLangue(langue),
                      style: const TextStyle(
                        fontFamily: AppFonts.latin,
                        fontFamilyFallback: [AppFonts.arabe],
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    trailing: u?.langue == langue ? const Icon(Icons.check, color: AppColors.vert) : null,
                    onTap: () {
                      Navigator.of(c).pop();
                      ref.read(sessionProvider.notifier).changerLangue(langue);
                    },
                  ),
              ],
            );
          },
        ),
      ),
    ),
  );
}

/// « ● Connecté », « Hors ligne », « 3 à envoyer » ; toucher = synchroniser et dire l'état en clair.
class _Connexion extends ConsumerWidget {
  const _Connexion();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final etat = ref.watch(etatSynchroProvider).value ?? const EtatSynchro();
    final enLigne = etat.connexion == EtatConnexion.connecte;
    final texte = etat.enAttente > 0
        ? l.telAEnvoyer(etat.enAttente)
        : enLigne
        ? l.telConnecte
        : l.horsLigne.split(' (').first; // place courte : le détail est dans la bulle
    // Petit écran ou grand texte : le nom de la personne passe avant ; le point suffit s'il est vert.
    final place = MediaQuery.sizeOf(context).width / MediaQuery.textScalerOf(context).scale(1) >= 350;
    final clair = switch (etat.connexion) {
      EtatConnexion.connecte => l.connecteAuPc,
      EtatConnexion.refuse => l.appareilDesactive,
      _ => l.horsLigne,
    };
    final detail = '$clair · ${etat.enAttente == 0 ? l.toutEstEnvoye : l.actionsEnAttente(etat.enAttente)}';
    return Semantics(
      button: true,
      label: detail,
      excludeSemantics: true,
      child: InkWell(
        key: const Key('etat-connexion'),
        borderRadius: BorderRadius.circular(999),
        onTap: () {
          unawaited(ref.read(syncServiceProvider)?.synchroniser().catchError((_) => 0));
          afficherMessage(context, detail, erreur: !enLigne);
        },
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48, minWidth: 48),
          child: Center(
            widthFactor: 1,
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: place || !enLigne ? 11 : 9, vertical: 7),
              decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(999)),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    enLigne ? Icons.circle : Icons.wifi_off,
                    size: enLigne ? 10 : 15,
                    color: enLigne ? AppColors.enLigne : AppColors.ambre,
                  ),
                  if (place || etat.enAttente > 0) ...[
                    const SizedBox(width: 6),
                    Text(
                      texte,
                      style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: Colors.white),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Derniers nombres reçus de l'accueil, pour la personne connectée (en mémoire seulement).
class _Nombres extends Notifier<Donnees?> {
  @override
  Donnees? build() {
    ref.watch(sessionProvider.select((s) => s?.id));
    return null;
  }

  Future<void> charger() async {
    final acces = ref.read(accesBureauProvider);
    final qui = ref.read(sessionProvider)?.id;
    if (acces == null || qui == null) return;
    try {
      final d = await acces.accueil();
      if (ref.mounted && ref.read(sessionProvider)?.id == qui) state = d;
    } on ReseauException {
      // PC injoignable ou plus ancien : les derniers nombres restent, l'en-tête dit « Hors ligne ».
    } catch (e, pile) {
      journalErreurs.noter('accueil', e, pile);
    }
  }
}

final _nombresProvider = NotifierProvider<_Nombres, Donnees?>(_Nombres.new);

int _compte(Donnees? d, EcranTelephone e) => ((d?['comptes'] as Map?)?[e.name] as num?)?.toInt() ?? 0;

/// Relit les nombres en arrivant, puis régulièrement tant que la page est affichée.
class _AvecNombres extends ConsumerStatefulWidget {
  const _AvecNombres({required this.builder});
  final Widget Function(BuildContext context, Donnees? d) builder;

  @override
  ConsumerState<_AvecNombres> createState() => _AvecNombresState();
}

class _AvecNombresState extends ConsumerState<_AvecNombres> {
  Timer? _tic;
  Future<void> _charger() async {
    if (mounted) await ref.read(_nombresProvider.notifier).charger();
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _charger());
    _tic = Timer.periodic(EcranBureau.intervalle, (_) => _charger());
  }

  @override
  void dispose() {
    _tic?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RefreshIndicator(onRefresh: _charger, child: widget.builder(context, ref.watch(_nombresProvider)));
}

class _TitreBloc extends StatelessWidget {
  const _TitreBloc(this.texte);
  final String texte;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(4, 18, 4, 8),
    child: Text(
      texte,
      style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: AppColors.bleuNuit),
    ),
  );
}

/// Icône dans un carré arrondi de la couleur de l'écran.
class _Vignette extends StatelessWidget {
  const _Vignette(this.icone, this.couleur, {this.cote = 44});
  final IconData icone;
  final Color couleur;
  final double cote;
  @override
  Widget build(BuildContext context) => Container(
    width: cote,
    height: cote,
    decoration: BoxDecoration(color: couleur.withValues(alpha: 0.09), borderRadius: BorderRadius.circular(cote * 0.27)),
    child: Icon(icone, color: couleur, size: cote * 0.54),
  );
}

/// Accueil de qui a beaucoup d'écrans : ce qui attend, et l'atelier en un coup d'œil.
class _Accueil extends ConsumerWidget {
  const _Accueil({required this.ecrans, required this.onOuvrir, required this.onChercher});
  final Map<EcranTelephone, Niveau> ecrans;
  final ValueChanged<EcranTelephone> onOuvrir;
  final VoidCallback onChercher;

  static const _ordre = [
    EcranTelephone.commandes,
    EcranTelephone.affectation,
    EcranTelephone.preparation,
    EcranTelephone.achats,
    EcranTelephone.sousTraitance,
    EcranTelephone.controle,
    EcranTelephone.tarification,
    EcranTelephone.livraison,
    EcranTelephone.paiement,
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) => _AvecNombres(
    builder: (context, d) {
      final l = context.l10n;
      final retard = (d?['retard'] as Map?)?.cast<String, dynamic>();
      final retards = (retard?['n'] as num?)?.toInt() ?? 0;
      final delai = DateTime.tryParse('${retard?['delai']}');
      final jours = delai == null ? 0 : -joursAvant(delai, ref.read(horlogeProvider).maintenant());
      final machines = (d?['machines'] as Map?)?.cast<String, dynamic>();
      int m(String etat) => (machines?[etat] as num?)?.toInt() ?? 0;
      final lignes = [
        if (retards > 0)
          _LigneAFaire(
            key: const Key('afaire-retard'),
            icone: Icons.warning_amber_rounded,
            couleur: AppColors.rouge,
            titre: l.telRetards,
            aide: jours > 0 ? l.telPlusAncienne(jours) : null,
            n: retards,
            onTap: () => onOuvrir(EcranTelephone.suivi),
          ),
        // Seulement ce que la personne peut faire elle-même.
        for (final e in _ordre)
          if (ecrans[e] == Niveau.modifier && _compte(d, e) > 0)
            _LigneAFaire(
              key: Key('afaire-${e.name}'),
              icone: iconeEcran(e),
              couleur: couleurEcran(e),
              titre: e == EcranTelephone.commandes ? l.telTitreCommandes : titreAFaire(l, e),
              aide: _aide(l, e),
              n: _compte(d, e),
              onTap: () => onOuvrir(e),
            ),
      ];
      return ListView(
        key: const Key('accueil-tel'),
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
        children: [
          if (ecrans.containsKey(EcranTelephone.suivi))
            Material(
              color: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
                side: const BorderSide(color: AppColors.bordureChamp),
              ),
              child: InkWell(
                key: const Key('accueil-recherche'),
                borderRadius: BorderRadius.circular(14),
                onTap: onChercher,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
                  child: Row(
                    children: [
                      const Icon(Icons.search, color: AppColors.texteSecondaire),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(l.telChercherPiece, style: const TextStyle(fontSize: 16, color: AppColors.texteSecondaire)),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          _TitreBloc(l.telAFaire),
          Card(
            clipBehavior: Clip.antiAlias,
            child: d == null
                ? const Padding(
                    padding: EdgeInsets.all(28),
                    child: Center(child: _Attente()),
                  )
                : lignes.isEmpty
                ? Padding(
                    padding: const EdgeInsets.all(22),
                    child: Row(
                      children: [
                        const Icon(Icons.check_circle_outline, color: AppColors.vert, size: 32),
                        const SizedBox(width: 12),
                        Expanded(child: Text(l.telToutFait, style: const TextStyle(fontSize: 16))),
                      ],
                    ),
                  )
                : Column(
                    children: [
                      for (final (i, x) in lignes.indexed) ...[if (i > 0) const Divider(), x],
                    ],
                  ),
          ),
          if (machines != null) ...[
            _TitreBloc(l.telAtelierMaintenant),
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final (i, (n, texte, couleur)) in [
                    (m('marche'), l.telEnMarche, AppColors.vert),
                    (m('pause'), l.telEnPauseMin, AppColors.orange),
                    (m('libre'), l.telLibres, AppColors.neutreTexte),
                    if (m('panne') > 0) (m('panne'), l.telEnPanne, AppColors.rouge),
                  ].indexed) ...[
                    if (i > 0) const SizedBox(width: 8),
                    Expanded(
                      child: _Chiffre(
                        '$n',
                        texte,
                        couleur: couleur,
                        onTap: ecrans.containsKey(EcranTelephone.suivi) ? () => onOuvrir(EcranTelephone.suivi) : null,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ],
      );
    },
  );

  static String? _aide(AppLocalizations l, EcranTelephone e) => switch (e) {
    EcranTelephone.commandes => l.telAideCommandes,
    EcranTelephone.affectation => l.telAideAffectation,
    EcranTelephone.preparation => l.telAidePreparation,
    EcranTelephone.achats => l.telAideAchats,
    EcranTelephone.sousTraitance => l.telAideSousTraitance,
    EcranTelephone.controle => l.telAideControle,
    EcranTelephone.tarification => l.telAideTarification,
    EcranTelephone.livraison => l.telAideLivraison,
    EcranTelephone.paiement => l.telAidePaiement,
    _ => null,
  };
}

/// Attente des premiers nombres ; si le PC ne répond pas, le dire au lieu de tourner sans fin.
class _Attente extends StatefulWidget {
  const _Attente();
  @override
  State<_Attente> createState() => _AttenteState();
}

class _AttenteState extends State<_Attente> {
  bool _long = false;
  late final _t = Timer(const Duration(seconds: 6), () {
    if (mounted) setState(() => _long = true);
  });

  @override
  void initState() {
    super.initState();
    _t;
  }

  @override
  void dispose() {
    _t.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _long
      ? Text(context.l10n.telHorsLigneVide, textAlign: TextAlign.center, style: const TextStyle(fontSize: 15))
      : const CircularProgressIndicator();
}

class _LigneAFaire extends StatelessWidget {
  const _LigneAFaire({
    super.key,
    required this.icone,
    required this.couleur,
    required this.titre,
    required this.aide,
    required this.n,
    required this.onTap,
  });
  final IconData icone;
  final Color couleur;
  final String titre;
  final String? aide;
  final int n;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.transparent,
    child: InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
        child: Row(
          children: [
            _Vignette(icone, couleur),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(titre, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
                  if (aide != null) Text(aide!, style: const TextStyle(fontSize: 13.5, color: AppColors.texteSecondaire)),
                ],
              ),
            ),
            const SizedBox(width: 8),
            RondNombre(n, couleur),
            const SizedBox(width: 4),
            const Icon(Icons.chevron_right, color: AppColors.bordureChamp),
          ],
        ),
      ),
    ),
  );
}

/// Un grand nombre et son nom (machines, carte de l'ouvrier).
class _Chiffre extends StatelessWidget {
  const _Chiffre(this.valeur, this.nom, {this.couleur = AppColors.texte, this.onTap});
  final String valeur, nom;
  final Color couleur;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Card(
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 12),
        child: Column(
          children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                valeur,
                style: TextStyle(fontSize: 25, fontWeight: FontWeight.w800, color: couleur),
              ),
            ),
            Text(
              nom,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 13, color: AppColors.texteSecondaire),
            ),
          ],
        ),
      ),
    ),
  );
}

/// Tous les écrans ouverts à la personne, rangés par métier.
class _TousLesEcrans extends StatelessWidget {
  const _TousLesEcrans({required this.ecrans, required this.enBas, required this.onOuvrir});
  final Map<EcranTelephone, Niveau> ecrans;

  /// Écran déjà dans le menu du bas (sa tuile a une autre clé).
  final EcranTelephone? enBas;
  final ValueChanged<EcranTelephone> onOuvrir;

  @override
  Widget build(BuildContext context) => _AvecNombres(
    builder: (context, d) {
      final l = context.l10n;
      final groupes = [
        (l.telGroupeAtelier, const [EcranTelephone.suivi, EcranTelephone.affectation, EcranTelephone.controle, EcranTelephone.journee]),
        (
          l.telGroupeCommandes,
          const [
            EcranTelephone.commandes,
            EcranTelephone.clients,
            EcranTelephone.preparation,
            EcranTelephone.achats,
            EcranTelephone.stock,
            EcranTelephone.sousTraitance,
            EcranTelephone.livraison,
            EcranTelephone.archive,
          ],
        ),
        (l.telGroupeArgent, const [EcranTelephone.devis, EcranTelephone.tarification, EcranTelephone.paiement]),
        (l.telGroupeReglages, const [EcranTelephone.utilisateurs]),
      ];
      return SingleChildScrollView(
        key: const Key('tous-les-ecrans'),
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        physics: const AlwaysScrollableScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (nom, liste) in groupes)
              if (liste.where(ecrans.containsKey).toList() case final ouverts when ouverts.isNotEmpty) ...[
                _TitreBloc(nom),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: LayoutBuilder(
                      builder: (context, c) {
                        // Autant de colonnes que les noms le permettent (grand texte, petit téléphone).
                        final colonnes = (c.maxWidth / MediaQuery.textScalerOf(context).scale(80)).floor().clamp(2, 4);
                        return Wrap(
                          children: [
                            for (final e in ouverts)
                              SizedBox(
                                width: c.maxWidth / colonnes,
                                child: _Tuile(
                                  key: Key(e == enBas ? 'tuile-${e.name}' : 'menu-tel-${e.name}'),
                                  e: e,
                                  n: ecrans[e] == Niveau.modifier ? _compte(d, e) : 0,
                                  onTap: () => onOuvrir(e),
                                ),
                              ),
                          ],
                        );
                      },
                    ),
                  ),
                ),
              ],
          ],
        ),
      );
    },
  );
}

class _Tuile extends StatelessWidget {
  const _Tuile({super.key, required this.e, required this.n, required this.onTap});
  final EcranTelephone e;
  final int n;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    borderRadius: BorderRadius.circular(14),
    onTap: onTap,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 8),
      child: Column(
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              _Vignette(iconeEcran(e), couleurEcran(e), cote: 54),
              if (n > 0) PositionedDirectional(top: -6, end: -8, child: RondNombre(n, AppColors.rouge, petit: true)),
            ],
          ),
          const SizedBox(height: 6),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2),
            // « المراقبة (Contrôle) » : le terme français passe dessous, même taille pour toutes les tuiles.
            child: Column(
              children: [
                for (final (i, t) in nomEcran(context.l10n, e).split(' (').indexed)
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      i == 0 ? t : t.replaceAll(')', ''),
                      maxLines: 1,
                      style: i == 0
                          ? const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)
                          : const TextStyle(fontSize: 11, color: AppColors.texteSecondaire),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}
