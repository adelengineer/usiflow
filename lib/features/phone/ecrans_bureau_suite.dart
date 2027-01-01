part of 'ecrans_bureau.dart';

/// Écrans ajoutés en 0.3.44 : presque tout le PC depuis le téléphone.
extension _ContenuSuite on _EcranBureauState {
  List<Widget> _suite(BuildContext context, Donnees d, bool modifier, _Action? Function(Donnees p) retour) {
    final l = context.l10n;
    Widget nouveau(String cle, IconData icone, String texte, VoidCallback f) => Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: FilledButton.icon(key: Key(cle), style: _grand(context), onPressed: f, icon: Icon(icone), label: Text(texte)),
    );
    // Nouvelle commande ou devis : il faut voir le nom des clients, et une licence valable.
    List<Widget> creation(Widget bouton) => [
      if (d['expiree'] == true)
        Padding(padding: const EdgeInsets.only(bottom: 12), child: Bandeau.alerte(l.telLicenceExpiree))
      else if (modifier && d['clients'] is List)
        bouton,
    ];
    return switch (widget.ecran) {
      EcranTelephone.commandes => [
        ...creation(
          nouveau(
            'tel-nouvelle-commande',
            Icons.add,
            l.nouvelleCommande,
            () => _ouvrir(_FeuilleCommande(_liste(d['clients'])), longue: true),
          ),
        ),
        if (_recherche.isEmpty) _Titre(l.commandesEnCours),
        if (_liste(d['commandes']).isEmpty) const _Vide(),
        for (final c in _liste(d['commandes'])) _CarteCommande(c, modifier: modifier, ouvrir: _ouvrir),
      ],
      EcranTelephone.clients => [
        if (d['masque'] == true)
          Bandeau.alerte(l.telClientsMasques)
        else ...[
          if (modifier)
            nouveau('tel-nouveau-client', Icons.add, l.nouveauClient, () => _ouvrir(const _FeuilleClient(ecran: EcranTelephone.clients))),
          if (_liste(d['clients']).isEmpty) const _Vide(),
          for (final c in _liste(d['clients']))
            Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                key: Key('client-tel-${c['id']}'),
                title: Text('${c['nom']}', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
                subtitle: Text(
                  [
                    if (c['telephone'] != null) ltr('${c['telephone']}'),
                    if (c['adresse'] != null) '${c['adresse']}',
                    for (final x in _liste(c['contacts'])) [x['nom'], if (x['telephone'] != null) ltr('${x['telephone']}')].join(' · '),
                    l.nombreCommandes(c['commandes'] as int),
                  ].join('\n'),
                ),
                trailing: modifier ? const Icon(Icons.edit_outlined) : null,
                onTap: modifier ? () => _ouvrir(_FeuilleClient(ecran: EcranTelephone.clients, client: c)) : null,
              ),
            ),
        ],
      ],
      EcranTelephone.stock => [
        if (modifier)
          nouveau('tel-nouvel-article', Icons.add, l.nouvelArticle, () => _ouvrir(_FeuilleArticle(_liste(d['matieres'])), longue: true)),
        if (_liste(d['articles']).isEmpty) const _Vide(),
        for (final a in _liste(d['articles']))
          Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: ListTile(
              key: Key('article-tel-${a['id']}'),
              minTileHeight: 60,
              title: Text('${a['libelle']}', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
              subtitle: a['emplacement'] == null ? null : Text('${a['emplacement']}'),
              trailing: Text(
                ltr(quantiteStock(l, (a['disponible'] as num).toDouble(), '${a['unite']}')),
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: (a['disponible'] as num) > 0 ? AppColors.bleuNuit : AppColors.rouge,
                ),
              ),
              onTap: () => _ouvrir(_FeuilleStock(a, modifier: modifier)),
            ),
          ),
      ],
      EcranTelephone.sousTraitance => [
        if (_liste(d['aEnvoyer']).isEmpty && _liste(d['envois']).isEmpty) const _Vide(),
        if (_liste(d['aEnvoyer']).isNotEmpty) _Titre(l.telAPreparer),
        for (final p in _liste(d['aEnvoyer']))
          _CartePiece(
            p: p,
            infos: [
              [nomOperation(l, '${p['operation'] ?? ''}'), if (p['fournisseur'] != null) '${p['fournisseur']}'].join(' · '),
              l.envoyablesTexte(p['envoyables'] as int),
            ],
            action: !modifier
                ? null
                : _Action(const ValueKey('envoyer-st'), Icons.outbound_outlined, l.envoyer, () => _ouvrir(_FeuilleEnvoiST(p, d))),
          ),
        if (_liste(d['envois']).isNotEmpty) ...[const SizedBox(height: 8), _Titre(l.telAvecSousTraitant)],
        for (final e in _liste(d['envois']))
          _CarteSimple(
            titre: '${e['designation']}  × ${e['quantite']}',
            sur: ltr('${e['numero']}'),
            lignes: [
              [nomOperation(l, '${e['operation']}'), '${e['fournisseur']}'].where((x) => x.isNotEmpty).join(' · '),
              l.partiLe(_jour(context, e['parti'])!),
            ],
            alerte: e['retour'] == null ? null : l.retourLe(_jour(context, e['retour'])!),
            rouge: e['retard'] == true,
            actions: [
              if (modifier)
                _Action(ValueKey('recevoir-${e['id']}'), Icons.move_to_inbox_outlined, l.reception, () => _ouvrir(_FeuilleReceptionST(e))),
            ],
          ),
      ],
      EcranTelephone.journee => [
        _Titre(l.presenceTitre),
        if (_liste(d['presences']).isEmpty) _Vide(texte: l.aucunePresence, icone: Icons.people_outline),
        for (final p in _liste(d['presences']))
          Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: ListTile(
              leading: Icon(Icons.person_outline, size: 30, color: p['fin'] == null ? AppColors.vert : AppColors.texteSecondaire),
              title: Text('${p['nom']}', style: const TextStyle(fontWeight: FontWeight.w700)),
              subtitle: Text(
                p['fin'] == null
                    ? l.presentDepuis(depuisQuand(DateTime.parse(p['debut'] as String)))
                    : ltr('${_heure(p['debut'])} – ${_heure(p['fin'])}'),
              ),
              trailing: Text(formatDuree(Duration(minutes: p['minutes'] as int)), style: const TextStyle(fontSize: 15)),
            ),
          ),
        const SizedBox(height: 10),
        _Titre(l.arretsDuJour),
        if (_liste(d['arrets']).isEmpty)
          _Vide(texte: l.aucunArret, icone: Icons.check_circle_outline)
        else ...[
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(l.totalArrets(formatDuree(Duration(minutes: d['totalArrets'] as int)))),
          ),
          for (final a in _liste(d['arrets']))
            _CarteSimple(
              titre: '${a['ouvrier']} · ${a['machine']}',
              lignes: [
                '${a['piece']}',
                if (l.libelleMotifDe(a['motif'] as String?, a['motifCode'] as String?) case final m when m.isNotEmpty) m,
                '${_heure(a['debut'])} · ${formatDuree(Duration(minutes: a['minutes'] as int))}',
              ],
              alerte: a['enCours'] == true ? l.enCours : null,
            ),
        ],
      ],
      EcranTelephone.archive => [
        if (_liste(d['pieces']).isEmpty) const _Vide(),
        for (final p in _liste(d['pieces'])) _CartePiece(p: p, infos: [if (_jour(context, p['livree']) case final String j) l.livreeLe(j)]),
      ],
      EcranTelephone.tarification => [
        if (_liste(d['pieces']).isEmpty) const _Vide(),
        for (final p in _liste(d['pieces']))
          _CartePiece(
            p: p,
            infos: [if (p['convenu'] is num) '${l.prixConvenu} : ${montantDa(context, (p['convenu'] as num).toDouble())}'],
            action: !modifier ? null : _Action(const ValueKey('prix'), Icons.sell_outlined, l.fixerPrix, () => _ouvrir(_FeuillePrix(p))),
            autres: [?retour(p)],
          ),
      ],
      EcranTelephone.paiement => [
        if (_liste(d['bls']).isEmpty)
          _Vide(texte: _recherche.isEmpty ? l.telAucunPaiement : null, icone: Icons.check_circle_outline)
        else
          _Titre(l.telResteTotal(montantDa(context, (d['total'] as num).toDouble()))),
        for (final b in _liste(d['bls']))
          _CarteSimple(
            sur: [ltr('${b['numero']}'), if (b['facture'] != null) ltr('${b['facture']}')].join(' · '),
            titre: b['client'] as String? ?? l.telClientMasque,
            lignes: [
              _jour(context, b['date'])!,
              if ((b['paye'] as num) > 0)
                l.telPayeSur(montantDa(context, (b['paye'] as num).toDouble()), montantDa(context, (b['aPayer'] as num).toDouble())),
            ],
            alerte: l.resteAPayer(montantDa(context, (b['reste'] as num).toDouble())),
            actions: [
              if (modifier)
                _Action(ValueKey('encaisser-${b['id']}'), Icons.payments_outlined, l.encaisser, () => _ouvrir(_FeuilleEncaisser(b))),
            ],
          ),
      ],
      EcranTelephone.devis => [
        ...creation(
          nouveau('tel-nouveau-devis', Icons.add, l.nouveauDevis, () => _ouvrir(_FeuilleDevis(_liste(d['clients'])), longue: true)),
        ),
        if (_liste(d['devis']).isEmpty) const _Vide(),
        for (final x in _liste(d['devis'])) _CarteDevis(x, modifier: modifier, licence: d['expiree'] != true, ouvrir: _ouvrir),
      ],
      EcranTelephone.utilisateurs => [
        if (_liste(d['personnes']).isEmpty) const _Vide(),
        for (final u in _liste(d['personnes']))
          Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: ListTile(
              key: Key('personne-tel-${u['id']}'),
              title: Text('${u['nom']}', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
              subtitle: Text(
                [for (final r in _liste(u['roles'])) l.libelleRole(nom: r['nom'] as String?, modele: r['modele'] as String?)].join(' · '),
              ),
              trailing: modifier ? const Icon(Icons.admin_panel_settings_outlined) : null,
              onTap: modifier ? () => _acces(u) : null,
            ),
          ),
      ],
      _ => const [],
    };
  }

  /// Accès d'une personne, réglés depuis le téléphone du responsable : la fenêtre du PC.
  Future<void> _acces(Donnees u) async {
    await showDialog<bool>(
      context: context,
      builder: (_) => AccesDialog(
        nom: '${u['nom']}',
        role: Permissions.fromJson(u['role'] as String?),
        acces: AccesPersonne.fromJson(u['acces'] as String?),
        sansPin: u['pin'] != true,
        enregistrer: (a) => _agir(
          context,
          () => ref.read(accesBureauProvider)!.agir('acces', {'personne': u['id'], 'avant': u['acces'], 'acces': a.toJson()}),
        ),
      ),
    );
    if (mounted) await _charger();
  }
}

String? _jour(BuildContext context, Object? iso) => iso is String ? dateCourte(context, DateTime.parse(iso)) : null;
String _heure(Object? iso) => iso is String ? ltr(DateFormat.Hm('fr').format(DateTime.parse(iso).toLocal())) : '—';

/// « 2027-01-31 » : un jour, sans heure ni fuseau.
String _jourIso(DateTime d) => DateFormat('yyyy-MM-dd', 'en').format(d);

double? _nombre(TextEditingController c) => lireNombre(c.text);

typedef _Ouvrir = Future<void> Function(Widget feuille, {bool longue});

/// Carte d'une ligne qui n'est pas une pièce (lot, BL, commande, devis).
class _CarteSimple extends StatelessWidget {
  const _CarteSimple({
    required this.titre,
    this.sur,
    this.lignes = const [],
    this.alerte,
    this.rouge = false,
    this.suite = const [],
    this.actions = const [],
  });
  final String titre;
  final String? sur, alerte;
  final List<String> lignes;
  final bool rouge;
  final List<Widget> suite;

  /// La première est le gros bouton plein.
  final List<_Action> actions;

  @override
  Widget build(BuildContext context) => Card(
    margin: const EdgeInsets.only(bottom: 12),
    child: Padding(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (sur != null)
            Text(
              sur!,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.bleuAcier),
            ),
          Text(titre, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
          for (final x in lignes) Text(x, style: const TextStyle(fontSize: 14, color: AppColors.texteSecondaire)),
          if (alerte != null)
            Text(
              alerte!,
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: rouge ? AppColors.rouge : AppColors.bleuNuit),
            ),
          ...suite,
          for (final (i, a) in actions.indexed)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: i == 0
                  ? FilledButton.icon(
                      key: Key(a.cle.value),
                      style: _grand(context),
                      onPressed: a.faire,
                      icon: Icon(a.icone),
                      label: Text(a.texte),
                    )
                  : OutlinedButton.icon(
                      key: Key(a.cle.value),
                      style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(50)),
                      onPressed: a.faire,
                      icon: Icon(a.icone),
                      label: Text(a.texte),
                    ),
            ),
        ],
      ),
    ),
  );
}

class _CarteCommande extends StatelessWidget {
  const _CarteCommande(this.c, {required this.modifier, required this.ouvrir});
  final Donnees c;
  final bool modifier;
  final _Ouvrir ouvrir;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final n = c['aValider'] as int;
    final finie = c['terminee'] == true || c['annulee'] == true;
    return _CarteSimple(
      sur: ltr('${c['numero']}'),
      titre: c['client'] as String? ?? l.telClientMasque,
      lignes: [
        l.commandeeLe(_jour(context, c['date'])!),
        if (c['bc'] != null) ltr(bcAffiche(l, '${c['bc']}')),
        if (c['matiereClient'] == true) l.matiereClientCourt,
        if (c['annulee'] == true) l.commandeAnnuleeCourt else if (c['terminee'] == true) l.commandeTerminee,
      ],
      alerte: finie ? null : '${l.delai} : ${_jour(context, c['delai'])}',
      rouge: c['retard'] == true,
      suite: [
        for (final p in _liste(c['pieces']))
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              runSpacing: 4,
              children: [
                Text('${p['designation']}  × ${p['quantite']}', style: const TextStyle(fontSize: 15)),
                EtiquetteEtape('${p['etape']}'),
              ],
            ),
          ),
      ],
      actions: [
        if (modifier && n > 0)
          _Action(
            ValueKey('valider-${c['id']}'),
            Icons.arrow_forward,
            l.validerCommande(n),
            () => ouvrir(
              _FeuilleConfirmer(
                titre: l.validerCommande(n),
                sous: '${ltr('${c['numero']}')} · ${c['client'] ?? l.telClientMasque}',
                action: 'validerCommande',
                donnees: {'commande': c['id']},
                succes: (_) => l.commandeValidee(ltr('${c['numero']}')),
              ),
            ),
          ),
        if (modifier && !finie)
          _Action(ValueKey('delai-${c['id']}'), Icons.edit_calendar_outlined, l.telChangerDelai, () => ouvrir(_FeuilleDelai(c))),
      ],
    );
  }
}

class _CarteDevis extends StatelessWidget {
  const _CarteDevis(this.x, {required this.modifier, required this.licence, required this.ouvrir});
  final Donnees x;
  final bool modifier, licence;
  final _Ouvrir ouvrir;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final statut = '${x['statut']}';
    final ouvert = modifier && x['commande'] != true && statut != 'refuse' && statut != 'remplace';
    _Action marquer(String s, IconData i, String texte) => _Action(
      ValueKey('devis-$s-${x['id']}'),
      i,
      texte,
      () => ouvrir(
        _FeuilleConfirmer(
          titre: texte,
          sous: '${ltr('${x['numero']}')} · ${x['client'] ?? l.telClientMasque}',
          action: 'statutDevis',
          donnees: {'devis': x['id'], 'statut': s},
          succes: (_) => l.devisEnregistre,
        ),
      ),
    );
    return _CarteSimple(
      sur: ltr('${x['numero']}'),
      titre: x['client'] as String? ?? l.telClientMasque,
      lignes: [
        [
          _jour(context, x['date'])!,
          switch (statut) {
            'envoye' => x['expire'] == true ? l.devisExpire : l.devisEnvoye,
            'accepte' => l.devisAccepte,
            'refuse' => l.devisRefuse,
            'remplace' => l.devisRemplace,
            _ => l.devisBrouillon,
          },
        ].join(' · '),
        for (final y in _liste(x['lignes']))
          '${y['designation']}  × ${y['quantite']} · ${montantDa(context, (y['prix'] as num).toDouble())}',
      ],
      alerte: '${l.totalHt} : ${montantDa(context, (x['total'] as num).toDouble())}',
      actions: [
        if (ouvert && statut == 'brouillon') marquer('envoye', Icons.send_outlined, l.devisMarquerEnvoye),
        if (ouvert && statut == 'envoye') marquer('accepte', Icons.check, l.devisMarquerAccepte),
        if (ouvert && statut != 'brouillon' && licence)
          _Action(
            ValueKey('devis-commande-${x['id']}'),
            Icons.receipt_long_outlined,
            l.devisVersCommande,
            () => ouvrir(_FeuilleConvertir(x)),
          ),
        if (ouvert && statut == 'envoye')
          _Action(ValueKey('devis-refuse-${x['id']}'), Icons.close, l.devisMarquerRefuse, () => ouvrir(_FeuilleRefus(x))),
      ],
    );
  }
}

// -------------------------------------------------------------------- éléments de saisie
/// Gros bouton qui choisit une date.
class _ChoixDate extends StatelessWidget {
  const _ChoixDate({super.key, required this.libelle, required this.valeur, required this.onChange, this.passe = false});
  final String libelle;
  final DateTime? valeur;
  final ValueChanged<DateTime> onChange;
  final bool passe;

  @override
  Widget build(BuildContext context) => OutlinedButton.icon(
    style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(54), alignment: AlignmentDirectional.centerStart),
    onPressed: () async {
      final now = DateUtils.dateOnly(DateTime.now());
      final premier = passe ? DateTime(now.year - 1) : now;
      final depart = valeur ?? now.add(const Duration(days: 7));
      final d = await showDatePicker(
        context: context,
        firstDate: premier,
        lastDate: DateTime(now.year + 5),
        initialDate: depart.isBefore(premier) ? premier : depart,
      );
      if (d != null) onChange(d);
    },
    icon: const Icon(Icons.event_outlined),
    label: Text(valeur == null ? libelle : '$libelle : ${dateCourte(context, valeur!)}', style: const TextStyle(fontSize: 16)),
  );
}

/// Choix d'un client dans une liste avec recherche, ou création d'un nouveau.
class _ChoixClient extends StatelessWidget {
  const _ChoixClient({required this.clients, required this.choisi, required this.ecran, required this.onChange});
  final List<Donnees> clients;
  final Donnees? choisi;
  final EcranTelephone ecran;
  final ValueChanged<Donnees> onChange;

  @override
  Widget build(BuildContext context) => OutlinedButton.icon(
    key: const Key('tel-choisir-client'),
    style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(54), alignment: AlignmentDirectional.centerStart),
    onPressed: () async {
      final c = await showModalBottomSheet<Donnees>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        builder: (_) => _ListeClients(clients, ecran),
      );
      if (c != null) onChange(c);
    },
    icon: const Icon(Icons.business_outlined),
    label: Text(choisi == null ? '${context.l10n.telChoisirClient} *' : '${choisi!['nom']}', style: const TextStyle(fontSize: 16)),
  );
}

class _ListeClients extends StatefulWidget {
  const _ListeClients(this.clients, this.ecran);
  final List<Donnees> clients;
  final EcranTelephone ecran;
  @override
  State<_ListeClients> createState() => _ListeClientsState();
}

class _ListeClientsState extends State<_ListeClients> {
  String _q = '';

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final liste = [
      for (final c in widget.clients)
        if (correspond(_q, ['${c['nom']}'])) c,
    ];
    return Padding(
      padding: EdgeInsets.fromLTRB(16, 16, 16, MediaQuery.viewInsetsOf(context).bottom),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _TitreFeuille(l.telChoisirClient),
          ChampRechercheListe(
            cleChamp: const Key('tel-client-recherche'),
            valeur: _q,
            largeur: null,
            onChange: (t) => setState(() => _q = t),
          ),
          const SizedBox(height: 8),
          ListTile(
            key: const Key('tel-client-nouveau'),
            minTileHeight: 56,
            leading: const Icon(Icons.add, color: AppColors.bleuAcier),
            title: Text(
              l.nouveauClient,
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: AppColors.bleuAcier),
            ),
            onTap: () async {
              Donnees? cree;
              await _montrerFeuille(context, _FeuilleClient(ecran: widget.ecran, nom: _q.trim(), onCree: (r) => cree = r));
              if (cree != null && context.mounted) Navigator.of(context).pop(cree);
            },
          ),
          Expanded(
            child: ListView.builder(
              itemCount: liste.length,
              itemBuilder: (context, i) => ListTile(
                key: Key('tel-client-${liste[i]['id']}'),
                minTileHeight: 54,
                title: Text('${liste[i]['nom']}', style: const TextStyle(fontSize: 17)),
                onTap: () => Navigator.of(context).pop(liste[i]),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Montants et quantités décimales.
class _ChampNombre extends StatelessWidget {
  const _ChampNombre({super.key, required this.c, required this.libelle, required this.onChange, this.suffixe});
  final TextEditingController c;
  final String libelle;
  final String? suffixe;
  final VoidCallback onChange;
  @override
  Widget build(BuildContext context) => TextField(
    controller: c,
    keyboardType: const TextInputType.numberWithOptions(decimal: true),
    inputFormatters: [const ChiffresLatins(), FilteringTextInputFormatter.allow(RegExp('[0-9.,]')), LengthLimitingTextInputFormatter(13)],
    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
    decoration: InputDecoration(labelText: libelle, suffixText: suffixe),
    onChanged: (_) => onChange(),
  );
}

const _ecart = SizedBox(height: 12);

// -------------------------------------------------------------------- fenêtres
/// Une action sans rien à saisir : on relit, on confirme.
class _FeuilleConfirmer extends ConsumerStatefulWidget {
  const _FeuilleConfirmer({required this.titre, required this.sous, required this.action, required this.donnees, required this.succes});
  final String titre, sous, action;
  final Map<String, Object?> donnees;
  final String Function(Donnees r) succes;
  @override
  ConsumerState<_FeuilleConfirmer> createState() => _FeuilleConfirmerState();
}

class _FeuilleConfirmerState extends ConsumerState<_FeuilleConfirmer> with _Feuille {
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      _TitreFeuille(widget.titre),
      Text(widget.sous, style: const TextStyle(fontSize: 16)),
      valider(context.l10n.actionConfirmer, Icons.check, () => envoyer(widget.action, widget.donnees, widget.succes)),
    ],
  );
}

class _FeuilleClient extends ConsumerStatefulWidget {
  const _FeuilleClient({required this.ecran, this.client, this.nom = '', this.onCree});
  final EcranTelephone ecran;
  final Donnees? client;
  final String nom;
  final ValueChanged<Donnees>? onCree;
  @override
  ConsumerState<_FeuilleClient> createState() => _FeuilleClientState();
}

class _FeuilleClientState extends ConsumerState<_FeuilleClient> with _Feuille {
  late final _nom = TextEditingController(text: widget.client?['nom'] as String? ?? widget.nom);
  late final _tel = TextEditingController(text: widget.client?['telephone'] as String? ?? '');
  late final _adresse = TextEditingController(text: widget.client?['adresse'] as String? ?? '');
  final _contact = TextEditingController();

  @override
  void dispose() {
    for (final c in [_nom, _tel, _adresse, _contact]) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final id = widget.client?['id'];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _TitreFeuille(id == null ? l.nouveauClient : l.modifierClient),
        TextField(
          key: const Key('tel-client-nom'),
          controller: _nom,
          textCapitalization: TextCapitalization.words,
          decoration: InputDecoration(labelText: '${l.societe} *'),
          onChanged: (_) => setState(() {}),
        ),
        _ecart,
        TextField(
          controller: _tel,
          keyboardType: TextInputType.phone,
          decoration: InputDecoration(labelText: l.telephone),
        ),
        _ecart,
        TextField(
          controller: _adresse,
          decoration: InputDecoration(labelText: l.adresse),
        ),
        if (id == null) ...[
          _ecart,
          TextField(
            controller: _contact,
            textCapitalization: TextCapitalization.words,
            decoration: InputDecoration(labelText: l.contact),
          ),
        ],
        valider(
          l.actionEnregistrer,
          Icons.check,
          _nom.text.trim().isEmpty
              ? null
              : () => envoyer(
                  id == null ? 'creerClient' : 'modifierClient',
                  {
                    'ecran': widget.ecran.name,
                    'client': ?id,
                    'societe': _nom.text.trim(),
                    'telephone': _tel.text.trim(),
                    'adresse': _adresse.text.trim(),
                    'contact': _contact.text.trim(),
                  },
                  (r) {
                    widget.onCree?.call(r);
                    return l.clientEnregistre(_nom.text.trim());
                  },
                ),
        ),
      ],
    );
  }
}

/// Une ligne de commande ou de devis en cours de saisie.
class _LigneTel {
  final designation = TextEditingController(), quantite = TextEditingController(text: '1'), prix = TextEditingController();
  bool urgente = false, reparation = false;

  /// Désignation pour laquelle le prix a été proposé (le détail du calcul est gardé).
  String? calcule;
  String? aide;
  String get nom => designation.text.trim();
  int get q => lireEntier(quantite.text) ?? 0;
  void dispose() {
    designation.dispose();
    quantite.dispose();
    prix.dispose();
  }
}

class _FeuilleCommande extends ConsumerStatefulWidget {
  const _FeuilleCommande(this.clients);
  final List<Donnees> clients;
  @override
  ConsumerState<_FeuilleCommande> createState() => _FeuilleCommandeState();
}

class _FeuilleCommandeState extends ConsumerState<_FeuilleCommande> with _Feuille {
  Donnees? _client;
  DateTime? _delai;
  final _bc = TextEditingController();
  bool _matiereClient = false;
  final _lignes = [_LigneTel()];
  List<String> _connues = const [];

  @override
  void dispose() {
    _bc.dispose();
    for (final x in _lignes) {
      x.dispose();
    }
    super.dispose();
  }

  Future<void> _choisir(Donnees c) async {
    setState(() {
      _client = c;
      _connues = const [];
    });
    try {
      final r = await ref.read(accesBureauProvider)!.agir('articlesClient', {'client': c['id']});
      if (mounted && _client == c) setState(() => _connues = [for (final a in _liste(r['articles'])) '${a['designation']}']);
    } on ReseauException {
      // Seulement des suggestions : la saisie continue sans elles.
    }
  }

  Future<void> _enregistrer({required bool valider}) => envoyer('creerCommande', {
    'client': _client!['id'],
    'delai': _jourIso(_delai!),
    'bc': _bc.text.trim(),
    'matiereClient': _matiereClient,
    'valider': valider,
    'lignes': [
      for (final x in _lignes) {'designation': x.nom, 'quantite': x.q, 'reference': null, 'urgente': x.urgente, 'reparation': x.reparation},
    ],
  }, (r) => context.l10n.telCommandeCreee(ltr('${r['numero']}')));

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final pret = _client != null && _delai != null && _lignes.isNotEmpty && _lignes.every((x) => x.nom.isNotEmpty && x.q > 0);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 16),
        _TitreFeuille(l.nouvelleCommande),
        _ChoixClient(clients: widget.clients, choisi: _client, ecran: EcranTelephone.commandes, onChange: _choisir),
        _ecart,
        _ChoixDate(
          key: const Key('tel-cmd-delai'),
          libelle: _delai == null ? '${l.telDateLivraison} *' : l.telDateLivraison,
          valeur: _delai,
          onChange: (d) => setState(() => _delai = d),
        ),
        const SizedBox(height: 16),
        for (final (i, x) in _lignes.indexed)
          Card(
            key: ObjectKey(x),
            margin: const EdgeInsets.only(bottom: 12),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _EnteteLigne(i, seule: _lignes.length == 1, retirer: () => setState(() => _lignes.removeAt(i).dispose())),
                  TextField(
                    key: Key('tel-ligne-$i'),
                    controller: x.designation,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: InputDecoration(labelText: '${l.designation} *'),
                    onChanged: (_) => setState(() {}),
                  ),
                  _Suggestions(
                    titre: l.telPiecesDuClient,
                    saisie: x.nom,
                    choix: _connues,
                    onChoisir: (s) => setState(() => x.designation.text = s),
                  ),
                  _ecart,
                  _Quantite(c: x.quantite, libelle: l.quantite, min: 1, max: 999999, onChange: () => setState(() {})),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(l.prioriteUrgente),
                    value: x.urgente,
                    onChanged: (v) => setState(() => x.urgente = v),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(l.telReparation),
                    value: x.reparation,
                    onChanged: (v) => setState(() => x.reparation = v),
                  ),
                ],
              ),
            ),
          ),
        OutlinedButton.icon(
          key: const Key('tel-ligne-ajouter'),
          style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(50)),
          onPressed: () => setState(() => _lignes.add(_LigneTel())),
          icon: const Icon(Icons.add),
          label: Text(l.ajouterPiece),
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _bc,
          decoration: InputDecoration(labelText: l.bcClientNumero),
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(l.matiereClient),
          value: _matiereClient,
          onChanged: (v) => setState(() => _matiereClient = v),
        ),
        valider(l.telEnregistrerEnvoyer, Icons.arrow_forward, pret ? () => _enregistrer(valider: true) : null),
        const SizedBox(height: 8),
        OutlinedButton(
          key: const Key('tel-cmd-garder'),
          style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(50)),
          onPressed: pret && !envoi ? () => _enregistrer(valider: false) : null,
          child: Text(l.telEnregistrerSeul),
        ),
      ],
    );
  }
}

class _EnteteLigne extends StatelessWidget {
  const _EnteteLigne(this.i, {required this.seule, required this.retirer});
  final int i;
  final bool seule;
  final VoidCallback retirer;
  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Text(
            context.l10n.telPieceN(i + 1),
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.bleuNuit),
          ),
        ),
      ),
      if (!seule)
        IconButton(
          key: Key('tel-ligne-supprimer-$i'),
          tooltip: context.l10n.actionSupprimer,
          constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
          onPressed: retirer,
          icon: const Icon(Icons.delete_outline),
        ),
    ],
  );
}

/// Pièces déjà faites pour ce client : un appui au lieu de tout retaper.
class _Suggestions extends StatelessWidget {
  const _Suggestions({required this.titre, required this.saisie, required this.choix, required this.onChoisir});
  final String titre, saisie;
  final List<String> choix;
  final ValueChanged<String> onChoisir;

  @override
  Widget build(BuildContext context) {
    final liste = [
      for (final c in choix)
        if (c != saisie && correspond(saisie, [c])) c,
    ].take(4).toList();
    if (liste.isEmpty || choix.contains(saisie)) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(titre, style: const TextStyle(fontSize: 13, color: AppColors.texteSecondaire)),
          Wrap(
            spacing: 8,
            children: [
              for (final c in liste)
                ActionChip(
                  materialTapTargetSize: MaterialTapTargetSize.padded,
                  padding: const EdgeInsets.all(10),
                  label: Text(c, overflow: TextOverflow.ellipsis),
                  onPressed: () => onChoisir(c),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _FeuilleDelai extends ConsumerStatefulWidget {
  const _FeuilleDelai(this.c);
  final Donnees c;
  @override
  ConsumerState<_FeuilleDelai> createState() => _FeuilleDelaiState();
}

class _FeuilleDelaiState extends ConsumerState<_FeuilleDelai> with _Feuille {
  late DateTime _delai = DateTime.parse(widget.c['delai'] as String).toLocal();
  final _motif = TextEditingController();
  @override
  void dispose() {
    _motif.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _TitreFeuille(l.telChangerDelai),
        Text(ltr('${widget.c['numero']}'), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
        _ecart,
        _ChoixDate(key: const Key('tel-delai'), libelle: l.telDateLivraison, valeur: _delai, onChange: (d) => setState(() => _delai = d)),
        _ecart,
        TextField(
          key: const Key('tel-delai-motif'),
          controller: _motif,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(labelText: '${l.telPourquoiDelai} *'),
          onChanged: (_) => setState(() {}),
        ),
        valider(
          l.actionEnregistrer,
          Icons.check,
          _motif.text.trim().isEmpty
              ? null
              : () => envoyer('delaiCommande', {
                  'commande': widget.c['id'],
                  'delai': _jourIso(_delai),
                  'motif': _motif.text.trim(),
                }, (_) => l.nouveauDelai(dateCourte(context, _delai))),
        ),
      ],
    );
  }
}

/// Entrée, sortie, inventaire d'un article, et ses derniers mouvements.
class _FeuilleStock extends ConsumerStatefulWidget {
  const _FeuilleStock(this.a, {required this.modifier});
  final Donnees a;
  final bool modifier;
  @override
  ConsumerState<_FeuilleStock> createState() => _FeuilleStockState();
}

class _FeuilleStockState extends ConsumerState<_FeuilleStock> with _Feuille {
  String _type = 'entree';
  final _q = TextEditingController(), _note = TextEditingController();
  List<Donnees>? _mouvements;

  String get _unite => '${widget.a['unite']}';
  double get _dispo => (widget.a['disponible'] as num).toDouble();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await _agir(context, () async {
        final r = await ref.read(accesBureauProvider)!.agir('mouvements', {'article': widget.a['id']});
        if (mounted) setState(() => _mouvements = _liste(r['mouvements']));
      });
    });
  }

  @override
  void dispose() {
    _q.dispose();
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final q = _nombre(_q);
    final ok = q != null && (_type == 'inventaire' ? q >= 0 : q > 0) && (_type != 'sortie' || q <= _dispo + 1e-9);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _TitreFeuille('${widget.a['libelle']}'),
        Text(l.disponibleStock(ltr(quantiteStock(l, _dispo, _unite))), style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
        if (widget.modifier) ...[
          _ecart,
          SegmentedButton<String>(
            key: const Key('tel-stock-type'),
            showSelectedIcon: false,
            segments: [
              ButtonSegment(value: 'entree', label: Text(l.stockEntree)),
              ButtonSegment(value: 'sortie', label: Text(l.stockSortie)),
              ButtonSegment(value: 'inventaire', label: Text(l.stockInventaire)),
            ],
            selected: {_type},
            onSelectionChanged: (s) => setState(() => _type = s.first),
          ),
          _ecart,
          _ChampNombre(
            key: const Key('tel-stock-q'),
            c: _q,
            libelle: _type == 'inventaire' ? l.quantiteComptee : l.quantite,
            suffixe: libelleUnite(l, _unite),
            onChange: () => setState(() {}),
          ),
          if (_type == 'sortie' && q != null && q > _dispo + 1e-9) ...[const SizedBox(height: 8), Bandeau.alerte(l.erreurStockInsuffisant)],
          _ecart,
          TextField(
            controller: _note,
            decoration: InputDecoration(labelText: l.note),
          ),
          valider(
            l.actionEnregistrer,
            Icons.check,
            !ok
                ? null
                : () => envoyer('stock', {
                    'article': widget.a['id'],
                    'type': _type,
                    'quantite': q,
                    'note': _note.text.trim(),
                  }, (r) => l.telStockEnregistre(ltr(quantiteStock(l, (r['disponible'] as num).toDouble(), _unite)))),
          ),
        ],
        const SizedBox(height: 18),
        _Titre(l.stockMouvements),
        if (_mouvements == null) const LinearProgressIndicator(),
        for (final m in _mouvements ?? const <Donnees>[])
          ListTile(
            dense: true,
            contentPadding: EdgeInsets.zero,
            title: Text(libelleOrigine(l, '${m['origine']}'), style: const TextStyle(fontSize: 15)),
            subtitle: Text(
              [
                _jour(context, m['date'])!,
                if (m['auteur'] != null) '${m['auteur']}',
                if (m['piece'] != null) ltr('${m['piece']}'),
                if (m['note'] != null) '${m['note']}',
              ].join(' · '),
            ),
            trailing: Text(
              ltr('${(m['quantite'] as num) >= 0 ? '+' : '−'}${quantiteStock(l, (m['quantite'] as num).abs().toDouble(), _unite)}'),
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: (m['quantite'] as num) >= 0 ? AppColors.vert : AppColors.orange,
              ),
            ),
          ),
      ],
    );
  }
}

class _FeuilleArticle extends ConsumerStatefulWidget {
  const _FeuilleArticle(this.matieres);
  final List<Donnees> matieres;
  @override
  ConsumerState<_FeuilleArticle> createState() => _FeuilleArticleState();
}

class _FeuilleArticleState extends ConsumerState<_FeuilleArticle> with _Feuille {
  String? _matiere;
  FormeMatiere _forme = FormeMatiere.rond;
  String _unite = 'm';
  final _libre = TextEditingController(), _emplacement = TextEditingController(), _q = TextEditingController();
  final _cotes = [TextEditingController(), TextEditingController()];

  @override
  void dispose() {
    for (final c in [_libre, _emplacement, _q, ..._cotes]) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    void maj() => setState(() {});
    final dimension = DimensionMatiere(
      _forme,
      texte: _libre.text,
      cotes: [for (var i = 0; i < _forme.nombreCotes; i++) _nombre(_cotes[i]) ?? 0],
    );
    final q = _q.text.trim().isEmpty ? 0.0 : _nombre(_q);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 16),
        _TitreFeuille(l.nouvelArticle),
        DropdownButtonFormField<String?>(
          key: const Key('tel-article-matiere'),
          isExpanded: true,
          decoration: InputDecoration(labelText: l.matiere),
          items: [
            DropdownMenuItem(child: Text(l.aucune)),
            for (final m in widget.matieres)
              DropdownMenuItem(
                value: m['id'] as String,
                child: Text('${m['nom']}', overflow: TextOverflow.ellipsis),
              ),
          ],
          onChanged: (v) => setState(() => _matiere = v),
        ),
        _ecart,
        DropdownButtonFormField<FormeMatiere>(
          key: const Key('tel-article-forme'),
          initialValue: _forme,
          isExpanded: true,
          decoration: InputDecoration(labelText: l.formeStock),
          items: [for (final f in FormeMatiere.values) DropdownMenuItem(value: f, child: Text(libelleForme(l, f)))],
          onChanged: (v) => setState(() => _forme = v ?? _forme),
        ),
        for (final (i, nom) in libellesCotes(l, _forme).indexed) ...[
          _ecart,
          _ChampNombre(key: Key('tel-article-cote-$i'), c: _cotes[i], libelle: '$nom *', onChange: maj),
        ],
        if (_forme == FormeMatiere.autre) ...[
          _ecart,
          TextField(
            controller: _libre,
            decoration: InputDecoration(labelText: '${l.dimensionLibre} *', helperText: l.dimensionLibreAide),
            onChanged: (_) => maj(),
          ),
        ],
        _ecart,
        SegmentedButton<String>(
          showSelectedIcon: false,
          segments: [
            ButtonSegment(value: 'm', label: Text(l.uniteM)),
            ButtonSegment(value: 'kg', label: Text(l.uniteKg)),
            ButtonSegment(value: 'piece', label: Text(l.unitePiece)),
          ],
          selected: {_unite},
          onSelectionChanged: (s) => setState(() => _unite = s.first),
        ),
        _ecart,
        _ChampNombre(key: const Key('tel-article-q'), c: _q, libelle: l.telQuantiteDepart, suffixe: libelleUnite(l, _unite), onChange: maj),
        _ecart,
        TextField(
          controller: _emplacement,
          decoration: InputDecoration(labelText: l.emplacement),
        ),
        valider(
          l.actionEnregistrer,
          Icons.check,
          !dimension.complete || q == null
              ? null
              : () => envoyer('creerArticle', {
                  'matiere': _matiere,
                  'dimension': dimension.libelle,
                  'unite': _unite,
                  'emplacement': _emplacement.text.trim(),
                  'quantite': q,
                }, (_) => l.telStockEnregistre(dimension.libelle)),
        ),
      ],
    );
  }
}

class _FeuilleEnvoiST extends ConsumerStatefulWidget {
  const _FeuilleEnvoiST(this.p, this.d);
  final Donnees p, d;
  @override
  ConsumerState<_FeuilleEnvoiST> createState() => _FeuilleEnvoiSTState();
}

class _FeuilleEnvoiSTState extends ConsumerState<_FeuilleEnvoiST> with _Feuille {
  late final _chez = TextEditingController(text: widget.p['fournisseur'] as String? ?? '');
  late final _q = TextEditingController(text: '${widget.p['envoyables']}');
  final _bon = TextEditingController();
  DateTime? _retour;
  late final _connus = [for (final f in widget.d['fournisseurs'] as List? ?? const []) '$f'];

  @override
  void dispose() {
    for (final c in [_chez, _q, _bon]) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final max = widget.p['envoyables'] as int, q = lireEntier(_q.text) ?? 0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _TitreFeuille(l.envoyerTitre, widget.p),
        TextField(
          key: const Key('tel-st-chez'),
          controller: _chez,
          decoration: InputDecoration(labelText: '${l.sousTraitantLabel} *'),
          onChanged: (_) => setState(() {}),
        ),
        _Suggestions(
          titre: l.fournisseursConnus,
          saisie: _chez.text.trim(),
          choix: _connus,
          onChoisir: (s) => setState(() => _chez.text = s),
        ),
        _ecart,
        _Quantite(c: _q, libelle: l.quantite, min: 1, max: max, onChange: () => setState(() {})),
        _ecart,
        _ChoixDate(libelle: l.retourPrevu, valeur: _retour, onChange: (d) => setState(() => _retour = d)),
        _ecart,
        TextField(
          controller: _bon,
          decoration: InputDecoration(labelText: l.numeroBon),
        ),
        valider(
          l.envoyer,
          Icons.outbound_outlined,
          _chez.text.trim().isEmpty || q < 1 || q > max
              ? null
              : () => envoyer('envoyerSousTraitance', {
                  'piece': widget.p['id'],
                  'operation': widget.p['operationId'],
                  'fournisseur': _chez.text.trim(),
                  'quantite': q,
                  'retour': _retour == null ? null : _jourIso(_retour!),
                  'bon': _bon.text.trim(),
                }, (_) => l.envoiFait),
        ),
      ],
    );
  }
}

class _FeuilleReceptionST extends ConsumerStatefulWidget {
  const _FeuilleReceptionST(this.e);
  final Donnees e;
  @override
  ConsumerState<_FeuilleReceptionST> createState() => _FeuilleReceptionSTState();
}

class _FeuilleReceptionSTState extends ConsumerState<_FeuilleReceptionST> with _Feuille {
  late final int _total = widget.e['quantite'] as int;
  late final _bonnes = TextEditingController(text: '$_total');
  final _refusees = TextEditingController(text: '0'), _motif = TextEditingController();

  @override
  void dispose() {
    for (final c in [_bonnes, _refusees, _motif]) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final b = lireEntier(_bonnes.text) ?? 0, r = lireEntier(_refusees.text) ?? 0;
    final reste = _total - b - r;
    void maj() => setState(() {});
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _TitreFeuille(l.receptionTitre, widget.e),
        Text('${widget.e['fournisseur']}', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
        _ecart,
        _Quantite(c: _bonnes, libelle: l.recuesBonnes, max: _total, onChange: maj),
        _ecart,
        _Quantite(key: const Key('tel-st-refusees'), c: _refusees, libelle: l.refuseesARenvoyer, max: _total, onChange: maj),
        if (r > 0) ...[
          _ecart,
          TextField(
            key: const Key('tel-st-motif'),
            controller: _motif,
            decoration: InputDecoration(labelText: '${l.defautConstate} *'),
            onChanged: (_) => maj(),
          ),
        ],
        if (reste > 0) ...[_ecart, Bandeau(l.resteChezSousTraitant(reste))],
        if (reste < 0) ...[_ecart, Bandeau.alerte(l.erreurQuantite)],
        valider(
          l.reception,
          Icons.move_to_inbox_outlined,
          b + r == 0 || reste < 0 || (r > 0 && _motif.text.trim().isEmpty)
              ? null
              : () => envoyer('recevoirSousTraitance', {
                  'envoi': widget.e['id'],
                  'bonnes': b,
                  'refusees': r,
                  'motif': r > 0 ? _motif.text.trim() : null,
                }, (_) => l.receptionFaite),
        ),
      ],
    );
  }
}

/// Prix d'une pièce : proposé par le calcul de l'atelier, décidé par la personne.
class _FeuillePrix extends ConsumerStatefulWidget {
  const _FeuillePrix(this.p);
  final Donnees p;
  @override
  ConsumerState<_FeuillePrix> createState() => _FeuillePrixState();
}

class _FeuillePrixState extends ConsumerState<_FeuillePrix> with _Feuille {
  final _prix = TextEditingController();
  late final int _rebut = (widget.p['rebut'] as num? ?? 0).toInt();

  /// Pièces livrables (sans le rebut) : le prix pour toute la quantité est pour elles.
  late final int _q = max(1, (widget.p['quantite'] as int) - _rebut);
  bool _total = false, _lu = false;
  Donnees? _pr;
  double _minutes = 0;
  String? _departTexte;

  @override
  void initState() {
    super.initState();
    // Déjà tarifée (pièce rendue par le client, retour arrière) : son prix est repris.
    final depart = (widget.p['fixe'] ?? widget.p['convenu']) as num?;
    if (depart != null) _prix.text = _departTexte = depart.toStringAsFixed(2);
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await _agir(context, () async {
        final r = await ref.read(accesBureauProvider)!.agir('proposerPrix', {'piece': widget.p['id']});
        if (!mounted) return;
        setState(() {
          _minutes = (r['minutes'] as num).toDouble();
          _pr = (r['proposition'] as Map?)?.cast<String, dynamic>();
          if (_prix.text.isEmpty && _pr?['calcule'] == true) {
            _prix.text = ((_pr!['unitaire'] as num).toDouble() * (_total ? _q : 1)).toStringAsFixed(2);
          }
        });
      });
      if (mounted) setState(() => _lu = true);
    });
  }

  @override
  void dispose() {
    _prix.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final v = _nombre(_prix);
    // Prix repris et pas retapé : sa valeur exacte (un prix venu d'un total a plus de 2 décimales).
    final repris = !_total && _prix.text == _departTexte ? (widget.p['fixe'] as num?)?.toDouble() : null;
    final unitaire = repris ?? (v == null ? null : (_total ? v / _q : v));
    String da(Object? x) => montantDa(context, (x as num).toDouble());
    Widget ligne(String a, String b, {bool gras = false}) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Expanded(
            child: Text(a, style: TextStyle(fontSize: 15, fontWeight: gras ? FontWeight.w700 : null)),
          ),
          const SizedBox(width: 8),
          Text(b, style: TextStyle(fontSize: 15, fontWeight: gras ? FontWeight.w800 : FontWeight.w600)),
        ],
      ),
    );
    final pr = _pr;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _TitreFeuille(l.fixerPrix, widget.p),
        if (!_lu) const LinearProgressIndicator(),
        if (_lu) ligne(l.tempsReel, formatDuree(Duration(minutes: _minutes.round()))),
        if (_lu && pr == null) Text(l.aucuneMethodeTarif, style: const TextStyle(color: AppColors.texteSecondaire)),
        if (pr != null) ...[
          ligne(l.elementTemps, da(pr['temps'])),
          ligne(l.elementMatiere, da(pr['matiere'])),
          ligne(l.elementExterieur, da(pr['exterieur'])),
          ligne(l.margeLibelle((pr['margePct'] as num).toStringAsFixed(1)), da(pr['marge'])),
          const Divider(),
          ligne(l.prixPropose, da(pr['unitaire']), gras: true),
          for (final m in pr['manques'] as List)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Bandeau.alerte(switch (m) {
                'tauxMachine' => l.manqueTaux,
                'tempsNonSaisi' => l.manqueTemps,
                _ => l.manquePrixMatiere,
              }),
            ),
        ],
        if (widget.p['convenu'] is num) ligne(l.prixConvenu, da(widget.p['convenu']), gras: true),
        _ecart,
        if (_rebut > 0)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(l.prixRebutDeduit(_rebut, _q), style: const TextStyle(color: AppColors.texteSecondaire)),
          ),
        if (_q > 1) ...[
          SegmentedButton<bool>(
            key: const Key('tel-prix-mode'),
            showSelectedIcon: false,
            segments: [
              ButtonSegment(value: false, label: Text(l.prixParPiece, textAlign: TextAlign.center)),
              ButtonSegment(value: true, label: Text(l.prixQuantiteTotale(_q), textAlign: TextAlign.center)),
            ],
            selected: {_total},
            onSelectionChanged: (s) => setState(() {
              _total = s.first;
              if (unitaire != null) _prix.text = (_total ? unitaire * _q : unitaire).toStringAsFixed(2);
            }),
          ),
          _ecart,
        ],
        _ChampNombre(
          key: const Key('tel-prix'),
          c: _prix,
          libelle: _total ? l.prixTotalHt : l.prixUnitaire,
          onChange: () => setState(() {}),
        ),
        if (_q > 1 && unitaire != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              _total ? l.prixSoitUnitaire(montantDa(context, unitaire), _q) : l.prixSoitTotal(montantDa(context, unitaire * _q), _q),
              style: const TextStyle(fontWeight: FontWeight.w600, color: AppColors.bleuNuit),
            ),
          ),
        valider(
          l.actionConfirmer,
          Icons.check,
          unitaire == null
              ? null
              : () => envoyer('fixerPrix', {'piece': widget.p['id'], 'prix': unitaire}, (_) => l.telPrixFixe(ltr('${widget.p['numero']}'))),
        ),
      ],
    );
  }
}

class _FeuilleEncaisser extends ConsumerStatefulWidget {
  const _FeuilleEncaisser(this.b);
  final Donnees b;
  @override
  ConsumerState<_FeuilleEncaisser> createState() => _FeuilleEncaisserState();
}

class _FeuilleEncaisserState extends ConsumerState<_FeuilleEncaisser> with _Feuille {
  late final double _reste = (widget.b['reste'] as num).toDouble();
  late final _montant = TextEditingController(text: _reste.toStringAsFixed(2));
  final _note = TextEditingController();
  String _mode = modesPaiement.first;
  DateTime? _echeance;

  @override
  void dispose() {
    _montant.dispose();
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final v = _nombre(_montant);
    final trop = v != null && v > _reste + 0.5;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _TitreFeuille(l.encaisser),
        Text('${ltr('${widget.b['numero']}')} · ${widget.b['client'] ?? l.telClientMasque}', style: const TextStyle(fontSize: 16)),
        Text(l.resteAPayer(montantDa(context, _reste)), style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
        _ecart,
        _ChampNombre(key: const Key('tel-montant'), c: _montant, libelle: l.montant, onChange: () => setState(() {})),
        if (trop) ...[const SizedBox(height: 8), Bandeau.alerte(l.erreurDepasseReste)],
        _ecart,
        Text(l.modePaiement, style: const TextStyle(fontWeight: FontWeight.w700)),
        const SizedBox(height: 6),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final m in modesPaiement)
              ChoiceChip(
                key: Key('tel-mode-$m'),
                materialTapTargetSize: MaterialTapTargetSize.padded,
                padding: const EdgeInsets.all(10),
                label: Text(libelleModePaiement(l, m), style: const TextStyle(fontSize: 15)),
                selected: _mode == m,
                onSelected: (_) => setState(() => _mode = m),
              ),
          ],
        ),
        if (_mode == 'cheque') ...[
          _ecart,
          _ChoixDate(libelle: l.telEcheanceCheque, valeur: _echeance, passe: true, onChange: (d) => setState(() => _echeance = d)),
        ],
        _ecart,
        TextField(
          controller: _note,
          decoration: InputDecoration(labelText: l.note),
        ),
        valider(
          l.encaisser,
          Icons.payments_outlined,
          v == null || v <= 0 || trop
              ? null
              : () => envoyer('encaisser', {
                  'bl': widget.b['id'],
                  'montant': v,
                  'mode': _mode,
                  'note': _note.text.trim(),
                  'echeance': _mode == 'cheque' && _echeance != null ? _jourIso(_echeance!) : null,
                }, (_) => l.paiementEnregistre(montantDa(context, v))),
        ),
      ],
    );
  }
}

class _FeuilleDevis extends ConsumerStatefulWidget {
  const _FeuilleDevis(this.clients);
  final List<Donnees> clients;
  @override
  ConsumerState<_FeuilleDevis> createState() => _FeuilleDevisState();
}

class _FeuilleDevisState extends ConsumerState<_FeuilleDevis> with _Feuille {
  Donnees? _client;
  final _lignes = [_LigneTel()];
  final _validite = TextEditingController(text: '30'), _note = TextEditingController();
  bool _calcul = false;

  @override
  void dispose() {
    _validite.dispose();
    _note.dispose();
    for (final x in _lignes) {
      x.dispose();
    }
    super.dispose();
  }

  Future<void> _calculer(_LigneTel x) async {
    final l = context.l10n, nom = x.nom;
    setState(() => _calcul = true);
    await _agir(context, () async {
      final r = await ref.read(accesBureauProvider)!.agir('calculerDevis', {'client': _client!['id'], 'designation': nom});
      if (!mounted) return;
      setState(() {
        final prix = r['prix'] as num?;
        x.calcule = prix == null ? null : nom;
        if (prix != null) x.prix.text = prix.toStringAsFixed(2);
        x.aide = [
          prix == null ? l.devisAucuneReference : l.devisBase(r['references'] as int),
          if (r['tauxManquant'] == true) l.devisTauxManquant,
        ].join(' · ');
      });
    });
    if (mounted) setState(() => _calcul = false);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    void maj() => setState(() {});
    final validite = lireEntier(_validite.text) ?? 0;
    final pret = _client != null && validite > 0 && _lignes.every((x) => x.nom.isNotEmpty && x.q > 0 && _nombre(x.prix) != null);
    final total = _lignes.fold<double>(0, (t, x) => t + x.q * (_nombre(x.prix) ?? 0));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 16),
        _TitreFeuille(l.nouveauDevis),
        _ChoixClient(clients: widget.clients, choisi: _client, ecran: EcranTelephone.devis, onChange: (c) => setState(() => _client = c)),
        const SizedBox(height: 16),
        for (final (i, x) in _lignes.indexed)
          Card(
            key: ObjectKey(x),
            margin: const EdgeInsets.only(bottom: 12),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _EnteteLigne(i, seule: _lignes.length == 1, retirer: () => setState(() => _lignes.removeAt(i).dispose())),
                  TextField(
                    key: Key('tel-ligne-$i'),
                    controller: x.designation,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: InputDecoration(labelText: '${l.designation} *'),
                    onChanged: (_) => maj(),
                  ),
                  _ecart,
                  _Quantite(c: x.quantite, libelle: l.quantite, min: 1, max: 999999, onChange: maj),
                  _ecart,
                  OutlinedButton.icon(
                    key: Key('tel-calculer-$i'),
                    style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(50)),
                    onPressed: _client == null || x.nom.isEmpty || _calcul ? null : () => _calculer(x),
                    icon: const Icon(Icons.calculate_outlined),
                    label: Text(l.telCalculerPrix),
                  ),
                  if (x.aide != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Text(x.aide!, style: const TextStyle(fontSize: 13, color: AppColors.texteSecondaire)),
                    ),
                  _ecart,
                  _ChampNombre(key: Key('tel-ligne-prix-$i'), c: x.prix, libelle: '${l.prixUnitaire} *', onChange: maj),
                ],
              ),
            ),
          ),
        OutlinedButton.icon(
          key: const Key('tel-ligne-ajouter'),
          style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(50)),
          onPressed: () => setState(() => _lignes.add(_LigneTel())),
          icon: const Icon(Icons.add),
          label: Text(l.ajouterLigne),
        ),
        _ecart,
        TextField(
          controller: _validite,
          keyboardType: TextInputType.number,
          inputFormatters: [const ChiffresLatins(), FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(3)],
          decoration: InputDecoration(labelText: l.devisValidite, suffixText: l.jours),
          onChanged: (_) => maj(),
        ),
        _ecart,
        TextField(
          controller: _note,
          decoration: InputDecoration(labelText: l.note),
        ),
        _ecart,
        Text('${l.totalHt} : ${montantDa(context, total)}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
        valider(
          l.actionEnregistrer,
          Icons.check,
          !pret
              ? null
              : () => envoyer('creerDevis', {
                  'client': _client!['id'],
                  'validite': validite,
                  'note': _note.text.trim(),
                  'lignes': [
                    for (final x in _lignes)
                      {'designation': x.nom, 'quantite': x.q, 'prix': _nombre(x.prix), 'calcule': x.calcule == x.nom},
                  ],
                }, (r) => l.telDevisCree(ltr('${r['numero']}'))),
        ),
      ],
    );
  }
}

class _FeuilleConvertir extends ConsumerStatefulWidget {
  const _FeuilleConvertir(this.x);
  final Donnees x;
  @override
  ConsumerState<_FeuilleConvertir> createState() => _FeuilleConvertirState();
}

class _FeuilleConvertirState extends ConsumerState<_FeuilleConvertir> with _Feuille {
  DateTime? _delai;
  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _TitreFeuille(l.devisVersCommande),
        Text('${ltr('${widget.x['numero']}')} · ${widget.x['client'] ?? l.telClientMasque}', style: const TextStyle(fontSize: 16)),
        _ecart,
        _ChoixDate(
          key: const Key('tel-devis-delai'),
          libelle: _delai == null ? '${l.telDateLivraison} *' : l.telDateLivraison,
          valeur: _delai,
          onChange: (d) => setState(() => _delai = d),
        ),
        valider(
          l.devisVersCommande,
          Icons.receipt_long_outlined,
          _delai == null
              ? null
              : () => envoyer('convertirDevis', {
                  'devis': widget.x['id'],
                  'delai': _jourIso(_delai!),
                }, (r) => l.telCommandeCreee(ltr('${r['numero']}'))),
        ),
      ],
    );
  }
}

class _FeuilleRefus extends ConsumerStatefulWidget {
  const _FeuilleRefus(this.x);
  final Donnees x;
  @override
  ConsumerState<_FeuilleRefus> createState() => _FeuilleRefusState();
}

class _FeuilleRefusState extends ConsumerState<_FeuilleRefus> with _Feuille {
  String? _motif;
  final _texte = TextEditingController();
  @override
  void dispose() {
    _texte.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _TitreFeuille(l.devisMarquerRefuse),
        Text(ltr('${widget.x['numero']}'), style: const TextStyle(fontSize: 16)),
        _ecart,
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final m in DevisRepository.motifsRefus)
              ChoiceChip(
                key: Key('tel-refus-$m'),
                materialTapTargetSize: MaterialTapTargetSize.padded,
                padding: const EdgeInsets.all(10),
                label: Text(libelleMotifRefus(l, m), style: const TextStyle(fontSize: 15)),
                selected: _motif == m,
                onSelected: (_) => setState(() => _motif = m),
              ),
          ],
        ),
        _ecart,
        TextField(
          controller: _texte,
          decoration: InputDecoration(labelText: _motif == 'autre' ? '${l.precision} *' : l.precision),
          onChanged: (_) => setState(() {}),
        ),
        valider(
          l.devisMarquerRefuse,
          Icons.close,
          _motif == null || (_motif == 'autre' && _texte.text.trim().isEmpty)
              ? null
              : () => envoyer('refuserDevis', {
                  'devis': widget.x['id'],
                  'motif': _motif,
                  'texte': _texte.text.trim(),
                }, (_) => l.devisEnregistre),
          rouge: true,
        ),
      ],
    );
  }
}
