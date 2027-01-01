import 'dart:async';
import 'dart:math' show max;

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:material_ui/material_ui.dart';
import 'package:uuid/uuid.dart';

import '../../core/diagnostic/journal_erreurs.dart';
import '../../core/theme/app_theme.dart';
import '../../core/util/delais.dart';
import '../../data/repositories/clients_repository.dart' show ClientException;
import '../../data/repositories/devis_repository.dart' show DevisRepository;
import '../../data/repositories/encaissements_repository.dart' show modesPaiement;
import '../../domain/acces.dart';
import '../../domain/dimension_matiere.dart';
import '../../domain/permissions.dart';
import '../../domain/achat_propose.dart';
import '../../domain/etapes.dart';
import '../../domain/natures_operation.dart';
import '../../l10n/l10n.dart';
import '../../network/client_serveur.dart';
import '../../providers.dart';
import '../commun/filtres.dart';
import '../commun/widgets.dart';
import '../production/commun_production.dart';
import '../production/devis_page.dart' show libelleMotifRefus;
import '../production/etapes_pages.dart' show formaterQuantiteAchat;
import '../production/journee_page.dart' show formatDuree;
import '../production/livraison_actions.dart' show libelleModePaiement;
import '../production/plan_widgets.dart';
import '../production/stock_page.dart' show libelleForme, libelleOrigine, libelleUnite, libellesCotes, quantiteStock;
import '../settings/acces_dialog.dart';
import '../settings/clients_tab.dart' show messageErreurClient;
import '../commun/saisie_nombres.dart';

part 'ecrans_bureau_suite.dart';

typedef Donnees = Map<String, dynamic>;

IconData iconeEcran(EcranTelephone e) => switch (e) {
  EcranTelephone.suivi => Icons.insights_outlined,
  EcranTelephone.affectation => Icons.assignment_ind_outlined,
  EcranTelephone.preparation => Icons.architecture_outlined,
  EcranTelephone.achats => Icons.shopping_cart_outlined,
  EcranTelephone.controle => Icons.fact_check_outlined,
  EcranTelephone.livraison => Icons.local_shipping_outlined,
  EcranTelephone.commandes => Icons.receipt_long_outlined,
  EcranTelephone.clients => Icons.business_outlined,
  EcranTelephone.stock => Icons.inventory_2_outlined,
  EcranTelephone.sousTraitance => Icons.outbound_outlined,
  EcranTelephone.tarification => Icons.sell_outlined,
  EcranTelephone.paiement => Icons.payments_outlined,
  EcranTelephone.devis => Icons.request_quote_outlined,
  EcranTelephone.journee => Icons.today_outlined,
  EcranTelephone.archive => Icons.archive_outlined,
  EcranTelephone.utilisateurs => Icons.admin_panel_settings_outlined,
};

/// Couleur d'un écran : celle de son étape, comme sur le PC.
Color couleurEcran(EcranTelephone e) => switch (e) {
  EcranTelephone.suivi || EcranTelephone.affectation => AppColors.etapeFabrication,
  EcranTelephone.commandes || EcranTelephone.clients => AppColors.etapeCommande,
  EcranTelephone.preparation => AppColors.etapePreparation,
  EcranTelephone.achats || EcranTelephone.stock || EcranTelephone.sousTraitance => AppColors.etapeAchats,
  EcranTelephone.controle => AppColors.etapeControle,
  EcranTelephone.livraison => AppColors.etapeLivraison,
  EcranTelephone.tarification || EcranTelephone.devis => AppColors.etapeTarification,
  EcranTelephone.paiement => AppColors.etapePaiement,
  EcranTelephone.journee || EcranTelephone.archive => AppColors.etapeArchive,
  EcranTelephone.utilisateurs => AppColors.bleuNuit,
};

/// Rond de couleur avec un nombre.
class RondNombre extends StatelessWidget {
  const RondNombre(this.n, this.couleur, {super.key, this.petit = false});
  final int n;
  final Color couleur;
  final bool petit;
  @override
  Widget build(BuildContext context) {
    final cote = petit ? 21.0 : 30.0;
    return Container(
      height: cote,
      constraints: BoxConstraints(minWidth: cote),
      padding: const EdgeInsets.symmetric(horizontal: 6),
      decoration: BoxDecoration(color: couleur, borderRadius: BorderRadius.circular(999)),
      alignment: Alignment.center,
      child: Text(
        n > 999 ? '999+' : '$n',
        textScaler: TextScaler.noScaling,
        style: TextStyle(color: Colors.white, fontSize: petit ? 12 : 15, fontWeight: FontWeight.w700),
      ),
    );
  }
}

String nomEcran(AppLocalizations l, EcranTelephone e) => switch (e) {
  EcranTelephone.suivi => l.telSuivi,
  EcranTelephone.affectation => l.navAffectation,
  EcranTelephone.preparation => l.etape(EtapeCode.ingenieur),
  EcranTelephone.achats => l.etape(EtapeCode.achats),
  EcranTelephone.controle => l.etape(EtapeCode.controle),
  EcranTelephone.livraison => l.etape(EtapeCode.livraison),
  EcranTelephone.commandes => l.navCommandes,
  EcranTelephone.clients => l.ongletClients,
  EcranTelephone.stock => l.navStock,
  EcranTelephone.sousTraitance => l.navSousTraitance,
  EcranTelephone.tarification => l.etape(EtapeCode.tarification),
  EcranTelephone.paiement => l.etape(EtapeCode.paiement),
  EcranTelephone.devis => l.navDevis,
  EcranTelephone.journee => l.navJournee,
  EcranTelephone.archive => l.navArchive,
  EcranTelephone.utilisateurs => l.telPersonnes,
};

/// Ce qu'il y a à faire sur un écran (« À préparer ») ; son nom pour les autres.
String titreAFaire(AppLocalizations l, EcranTelephone e) => switch (e) {
  EcranTelephone.affectation => l.telTitreAffectation,
  EcranTelephone.preparation => l.telTitrePreparation,
  EcranTelephone.achats => l.telTitreAchats,
  EcranTelephone.controle => l.telTitreControle,
  EcranTelephone.livraison => l.telTitreLivraison,
  EcranTelephone.tarification => l.telTitreTarification,
  EcranTelephone.paiement => l.telTitrePaiement,
  _ => nomEcran(l, e),
};

/// Dernière liste reçue de chaque écran, pour la personne connectée : visible tout de suite
/// en revenant, et quand le PC ne répond plus. En mémoire seulement, jamais sur le disque.
class _DernieresVues extends Notifier<Map<EcranTelephone, (Donnees, DateTime)>> {
  @override
  Map<EcranTelephone, (Donnees, DateTime)> build() {
    ref.watch(sessionProvider.select((s) => s?.id));
    return const {};
  }

  void garder(EcranTelephone e, Donnees d, DateTime t) => state = {...state, e: (d, t)};
  void oublier(EcranTelephone e) => state = {...state}..remove(e);
}

final _vuesProvider = NotifierProvider<_DernieresVues, Map<EcranTelephone, (Donnees, DateTime)>>(_DernieresVues.new);

/// [pcAncien] : le Serveur n'a pas encore la version de ce téléphone ; il refuse ce qu'il ne connaît pas.
String _messageReseau(AppLocalizations l, ReseauException e, {bool action = false, bool pcAncien = false}) => switch (e.detail) {
  'droits_refuses' || 'requete_invalide' || 'erreur_serveur' when pcAncien => l.telMiseAJourPc,
  'droits_refuses' => l.telDroitRefuse,
  'deja_fait' => l.telDejaFait,
  'modifiee' => l.telModifiee,
  'session_expiree' => l.telReconnecter,
  'licence_expiree' => l.telLicenceExpiree,
  'erreur_serveur' || 'requete_invalide' => l.erreurInattendue('PC'),
  _ when e.erreur == ErreurReseau.injoignable => action ? l.telReponsePerdue : l.telHorsLigneVide,
  _ when e.erreur == ErreurReseau.nonAutorise => l.appareilDesactive,
  _ => l.telMiseAJourPc,
};

/// Un écran du bureau sur téléphone : demandé au Serveur, qui vérifie les droits de la personne.
class EcranBureau extends ConsumerStatefulWidget {
  const EcranBureau({super.key, required this.ecran, required this.niveau, this.chercher = false, this.mot = '', this.onRetour});
  final EcranTelephone ecran;
  final Niveau niveau;

  /// Ouvrir le clavier de recherche en arrivant.
  final bool chercher;

  /// Recherche déjà remplie (numéro lu sur une fiche).
  final String mot;

  /// Flèche de retour (écran ouvert depuis l'accueil ou « Mes écrans ») ; null : pas de flèche.
  final VoidCallback? onRetour;

  /// Rafraîchissement automatique tant que l'écran est affiché.
  static const intervalle = Duration(seconds: 20);

  @override
  ConsumerState<EcranBureau> createState() => _EcranBureauState();
}

class _EcranBureauState extends ConsumerState<EcranBureau> {
  Timer? _tic;
  late String _recherche = widget.mot;
  ReseauException? _erreur;
  int _demande = 0;

  /// Une action vient d'être faite : la liste affichée date d'avant elle.
  bool _perimee = false;

  /// Résultat d'une recherche (jamais gardé comme « dernière liste »).
  Donnees? _trouve;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _charger());
    _tic = Timer.periodic(EcranBureau.intervalle, (_) {
      // Une fenêtre est ouverte par-dessus : ne rien changer dessous.
      if (mounted && (ModalRoute.of(context)?.isCurrent ?? true)) _charger();
    });
  }

  @override
  void dispose() {
    _tic?.cancel();
    super.dispose();
  }

  Future<void> _charger() async {
    final acces = ref.read(accesBureauProvider);
    if (!mounted || acces == null) return;
    final n = ++_demande;
    final recherche = _recherche;
    try {
      final d = await acces.vue(widget.ecran, recherche: recherche);
      if (!mounted || n != _demande) return; // une demande plus récente est partie
      setState(() {
        _erreur = null;
        _trouve = recherche.isEmpty ? null : d;
      });
      if (recherche.isEmpty) ref.read(_vuesProvider.notifier).garder(widget.ecran, d, DateTime.now());
    } on ReseauException catch (e) {
      if (!mounted || n != _demande) return;
      if (e.detail == 'droits_refuses') ref.read(_vuesProvider.notifier).oublier(widget.ecran);
      setState(() => _erreur = e);
    } catch (e, pile) {
      // Réponse illisible (versions différentes) : le dire, pas une attente sans fin.
      journalErreurs.noter('bureau', e, pile);
      if (mounted && n == _demande) setState(() => _erreur = const ReseauException(ErreurReseau.reponseInvalide));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final gardee = ref.watch(_vuesProvider)[widget.ecran];
    final d = _recherche.isEmpty ? gardee?.$1 : _trouve;
    final e = _erreur;
    final pcAncien = ref.watch(pcAncienProvider);
    final horsLigne = e != null && gardee != null && _recherche.isEmpty;
    // Le Serveur a le dernier mot sur le niveau (droit retiré depuis la dernière synchro).
    final modifier = d?['niveau'] == Niveau.modifier.name && widget.niveau == Niveau.modifier;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: EdgeInsetsDirectional.fromSTEB(widget.onRetour == null ? 18 : 6, 8, 18, 0),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 44),
            child: Row(
              children: [
                if (widget.onRetour != null)
                  IconButton(
                    key: const Key('retour-ecran'),
                    tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                    constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
                    onPressed: widget.onRetour,
                    icon: const Icon(Icons.arrow_back, color: AppColors.bleuNuit),
                  ),
                Icon(iconeEcran(widget.ecran), size: 26, color: couleurEcran(widget.ecran)),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    titreAFaire(l, widget.ecran),
                    key: const Key('titre-ecran-tel'),
                    style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w700, color: AppColors.bleuNuit),
                  ),
                ),
                if (_recherche.isEmpty && _total(d) > 0) RondNombre(_total(d), couleurEcran(widget.ecran)),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 6, 16, 8),
          child: ChampRechercheListe(
            cleChamp: const Key('recherche-tel'),
            autofocus: widget.chercher,
            valeur: _recherche,
            aide: switch (widget.ecran) {
              EcranTelephone.clients => l.rechercherClient,
              EcranTelephone.stock => l.rechercherStock,
              EcranTelephone.sousTraitance => l.rechercherSousTraitance,
              EcranTelephone.devis => l.rechercherDevis,
              EcranTelephone.journee || EcranTelephone.utilisateurs => l.nom,
              _ => null,
            },
            largeur: null,
            attente: const Duration(milliseconds: 350),
            onChange: (t) {
              setState(() {
                _recherche = t;
                _trouve = null;
              });
              _charger();
            },
          ),
        ),
        if (horsLigne)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Bandeau.alerte(
              e.erreur == ErreurReseau.injoignable
                  ? l.telHorsLigne(ltr(DateFormat.Hm('fr').format(gardee.$2)))
                  : _messageReseau(l, e, pcAncien: pcAncien),
            ),
          ),
        SizedBox(height: 3, child: _perimee ? const LinearProgressIndicator() : null),
        Expanded(
          child: AbsorbPointer(
            absorbing: _perimee,
            child: RefreshIndicator(
              onRefresh: _charger,
              child: d == null
                  ? ListView(
                      padding: const EdgeInsets.all(16),
                      children: [
                        if (e != null)
                          Bandeau.erreur(_messageReseau(l, e, pcAncien: pcAncien), key: const Key('erreur-bureau'))
                        else
                          const Padding(
                            padding: EdgeInsets.only(top: 80),
                            child: Center(child: CircularProgressIndicator()),
                          ),
                        if (e != null) ...[
                          const SizedBox(height: 12),
                          FilledButton.icon(
                            style: _grand(context),
                            onPressed: _charger,
                            icon: const Icon(Icons.refresh),
                            label: Text(l.actionReessayer),
                          ),
                        ],
                      ],
                    )
                  : ListView(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                      children: [
                        if (!modifier && !widget.ecran.lectureSeule) ...[
                          Text(l.telLectureSeule, style: const TextStyle(fontSize: 13, color: AppColors.texteSecondaire)),
                          const SizedBox(height: 10),
                        ],
                        ..._contenu(context, d, modifier),
                      ],
                    ),
            ),
          ),
        ),
      ],
    );
  }

  /// Nombre de pièces qui attendent, à côté du titre (écrans de travail seulement).
  int _total(Donnees? d) => switch (widget.ecran) {
    _ when d == null => 0,
    EcranTelephone.affectation ||
    EcranTelephone.preparation ||
    EcranTelephone.achats ||
    EcranTelephone.controle ||
    EcranTelephone.tarification => (d['total'] as int?) ?? _liste(d['pieces']).length,
    EcranTelephone.livraison => [for (final c in _liste(d['clients'])) _liste(c['pieces']).length].fold(0, (a, b) => a + b),
    _ => 0,
  };

  List<Widget> _contenu(BuildContext context, Donnees d, bool modifier) {
    final l = context.l10n;
    final pieces = _liste(d['pieces']);
    List<Widget> cartes(Widget Function(Donnees p) f) => pieces.isEmpty ? [const _Vide()] : [for (final p in pieces) f(p)];
    // Renvoyer à l'étape d'avant : seulement si le Serveur a donné les motifs (droit de la personne).
    _Action? retour(Donnees p) => !modifier || d['motifsRetour'] is! List
        ? null
        : _Action(const ValueKey('reculer'), Icons.undo, l.retourArriere, () => _ouvrir(_FeuilleRetour(p, d, widget.ecran)));
    return switch (widget.ecran) {
      EcranTelephone.suivi => [
        for (final m in _liste(d['machines'])) _CarteMachine(m),
        if (_recherche.isEmpty) ...[const SizedBox(height: 10), _Titre(l.telEnRetard(pieces.length))],
        if (pieces.isEmpty)
          _recherche.isEmpty ? _Vide(texte: l.telAucunRetard, icone: Icons.check_circle_outline) : const _Vide()
        else
          for (final p in pieces) _CartePiece(p: p, etape: true),
      ],
      EcranTelephone.affectation => cartes(
        (p) => _CartePiece(
          p: p,
          infos: [
            [
              if (p['operation'] is String) nomOperation(l, p['operation'] as String),
              if (p['typeMachine'] is String && p['typeMachine'] != '') p['typeMachine'] as String,
              if ((p['operations'] as int? ?? 1) > 1) ltr('${p['rang']}/${p['operations']}'),
            ].join(' · '),
            if (p['partielle'] == true) l.telReste(p['reste'] as int),
          ],
          action: !modifier
              ? null
              : _Action(const ValueKey('affecter'), Icons.assignment_ind_outlined, l.affecter, () => _ouvrir(_FeuilleAffecter(p, d))),
          autres: [?retour(p)],
        ),
      ),
      EcranTelephone.preparation => cartes(
        (p) => _CartePiece(
          p: p,
          suite: [
            for (final c in _liste(p['commentaires']))
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text('${c['auteur'] ?? '—'} : ${c['texte']}', style: const TextStyle(fontSize: 14)),
              ),
          ],
          infos: [
            [if (_matiere(d, p['matiereId']) case final String m) m, if (p['brut'] != null) ltr('${p['brut']}')].join(' · '),
            for (final (i, o) in _liste(p['gamme']).indexed)
              '${i + 1}. ${nomOperation(l, o['description'] as String)}${o['type'] == null ? '' : ' · ${o['type']}'}',
          ],
          // Le bouton plein est la suite logique : d'abord la gamme, puis l'envoi.
          action: !modifier ? null : (_liste(p['gamme']).isEmpty ? _gamme(p, d) : _envoyerSuite(p)),
          action2: !modifier ? null : (_liste(p['gamme']).isEmpty ? _envoyerSuite(p) : _gamme(p, d)),
          autres: !modifier
              ? const []
              : [
                  _Action(const ValueKey('photo-plan'), Icons.document_scanner_outlined, l.telPhotoPlan, () => _photo(p, plan: true)),
                  _Action(const ValueKey('photo'), Icons.photo_camera_outlined, l.telPhotoPiece, () => _photo(p)),
                  _Action(
                    const ValueKey('commenter'),
                    Icons.mode_comment_outlined,
                    l.telCommentaire,
                    () => _ouvrir(_FeuilleCommentaire(p)),
                  ),
                  _Action(const ValueKey('besoin'), Icons.add_shopping_cart, l.besoinAAcheter, () => _ouvrir(_FeuilleBesoin(p))),
                  ?retour(p),
                ],
        ),
      ),
      EcranTelephone.achats => cartes(
        (p) => _CartePiece(
          p: p,
          infos: [
            [if (p['matiere'] != null) '${p['matiere']}', if (p['brut'] != null) '${p['brut']}'].join(' · '),
          ],
          action: !modifier
              ? null
              : _Action(const ValueKey('acheter'), Icons.shopping_cart_checkout, l.telMatierePrete, () => _ouvrir(_FeuilleAchat(p, d))),
          autres: [?retour(p)],
        ),
      ),
      EcranTelephone.controle => cartes(
        (p) => _CartePiece(
          p: p,
          infos: [l.telAControler(_aControler(p))],
          action: !modifier
              ? null
              : _Action(const ValueKey('controler'), Icons.fact_check_outlined, l.telControler, () => _ouvrir(_FeuilleControle(p, d))),
          autres: [?retour(p)],
        ),
      ),
      EcranTelephone.livraison => [
        if (_liste(d['clients']).isEmpty) const _Vide(),
        for (final c in _liste(d['clients']))
          Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    c['nom'] as String? ?? l.telClientMasque,
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.bleuNuit),
                  ),
                  if (modifier) ...[
                    // En haut de la carte : avec beaucoup de pièces, le bouton restait loin en bas.
                    const SizedBox(height: 10),
                    FilledButton.icon(
                      key: Key('livrer-${c['id']}'),
                      style: _grand(context),
                      onPressed: () => _ouvrir(_FeuilleLivraison(c)),
                      icon: const Icon(Icons.local_shipping_outlined),
                      label: Text(l.telLivrer),
                    ),
                  ],
                  for (final p in _liste(c['pieces'])) ...[
                    const Divider(height: 20),
                    _EnteteActions(p, [?retour(p)]),
                    Text(l.telPretes(p['pretes'] as int), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                  ],
                ],
              ),
            ),
          ),
      ],
      _ => _suite(context, d, modifier, retour),
    };
  }

  static String? _matiere(Donnees d, Object? id) => _liste(d['matieres']).where((m) => m['id'] == id).firstOrNull?['nom'] as String?;

  _Action _gamme(Donnees p, Donnees d) => _Action(
    const ValueKey('preparer'),
    Icons.architecture_outlined,
    _liste(p['gamme']).isEmpty ? context.l10n.telPreparer : context.l10n.telModifierGamme,
    () => _ouvrir(_FeuilleGamme(p, d), longue: true),
  );

  _Action _envoyerSuite(Donnees p) =>
      _Action(const ValueKey('avancer'), Icons.arrow_forward, context.l10n.telEnvoyerSuite, () => _ouvrir(_FeuilleEnvoyer(p)));

  Future<void> _photo(Donnees p, {bool plan = false}) async {
    final l = context.l10n;
    final id = await envoyerPhoto(context, ref, EcranTelephone.preparation, p['id'] as String, plan: plan);
    if (id == null || !mounted) return;
    afficherMessage(context, plan ? l.telPlanAjoute : l.telPhotoAjoutee);
    await _charger();
  }

  /// Ouvre une fenêtre d'action, puis relit la liste.
  /// [longue] : une saisie longue ne se perd pas en touchant à côté ou en glissant.
  Future<void> _ouvrir(Widget feuille, {bool longue = false}) async {
    final fait = await _montrerFeuille(context, feuille, longue: longue);
    if (!mounted) return;
    // L'action est passée : l'ancienne liste ne doit plus être touchée avant la nouvelle.
    if (fait) setState(() => _perimee = true);
    await _charger();
    if (mounted && _perimee) setState(() => _perimee = false);
  }
}

/// Vrai si l'action a été faite (fenêtre fermée par le Serveur, pas par la personne).
Future<bool> _montrerFeuille(BuildContext context, Widget feuille, {bool longue = false}) async {
  final fait = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: !longue,
    isDismissible: !longue,
    enableDrag: !longue,
    builder: (c) => Padding(
      padding: EdgeInsets.fromLTRB(16, 0, 16, 16 + MediaQuery.viewInsetsOf(c).bottom),
      child: SingleChildScrollView(child: feuille),
    ),
  );
  return fait ?? false;
}

/// Texte des gros boutons : celui du thème agrandi (une TextStyle seule perdrait la police).
TextStyle _texteGrand(BuildContext context) => Theme.of(context).textTheme.labelLarge!.copyWith(fontSize: 18, fontWeight: FontWeight.w700);

ButtonStyle _grand(BuildContext context, {Color? fond}) =>
    FilledButton.styleFrom(minimumSize: const Size.fromHeight(54), textStyle: _texteGrand(context), backgroundColor: fond);

List<Donnees> _liste(Object? v) => [for (final x in v as List? ?? const []) (x as Map).cast<String, dynamic>()];

int _aControler(Donnees p) {
  final r = (p['quantite'] as int) - (p['acceptee'] as int);
  return r > 0 ? r : p['quantite'] as int;
}

class _Titre extends StatelessWidget {
  const _Titre(this.texte);
  final String texte;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Text(
      texte,
      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.bleuNuit),
    ),
  );
}

class _Vide extends StatelessWidget {
  const _Vide({this.texte, this.icone = Icons.inbox_outlined});
  final String? texte;
  final IconData icone;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 36),
    child: Column(
      children: [
        Icon(icone, size: 52, color: AppColors.bordureChamp),
        const SizedBox(height: 10),
        Text(
          texte ?? context.l10n.telRien,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 16, color: AppColors.texteSecondaire),
        ),
      ],
    ),
  );
}

class _CarteMachine extends StatelessWidget {
  const _CarteMachine(this.m);
  final Donnees m;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final (texte, couleur) = switch (m['etat']) {
      'panne' => (l.machineEnPanne, AppColors.rouge),
      'marche' => (l.enMarche, AppColors.vert),
      'pause' => (l.enPause, AppColors.orange),
      _ => (l.telMachineLibre, AppColors.texteSecondaire),
    };
    final depuis = m['depuis'] == null || m['etat'] == 'libre' ? null : depuisQuand(DateTime.parse(m['depuis'] as String));
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Icon(Icons.precision_manufacturing_outlined, color: couleur, size: 30),
        title: Text('${m['nom']}', style: const TextStyle(fontWeight: FontWeight.w700)),
        subtitle: m['piece'] == null
            ? null
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // « N° · désignation » : le N° reste entier, même avec un texte agrandi.
                  for (final (i, t) in '${m['piece']}'.split(' · ').indexed)
                    if (i == 0) FittedBox(fit: BoxFit.scaleDown, child: Text(ltr(t), maxLines: 1)) else Text(t),
                  if (m['ouvrier'] != null) Text('${m['ouvrier']}'),
                ],
              ),
        isThreeLine: m['piece'] != null && m['ouvrier'] != null,
        trailing: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              texte,
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: couleur),
            ),
            if (depuis != null) Text(ltr(depuis), style: const TextStyle(fontSize: 13, color: AppColors.texteSecondaire)),
          ],
        ),
      ),
    );
  }
}

/// Délai en clair : « En retard de 1 jour », « Aujourd'hui », « Dans 2 jours » ; la date au-delà de deux semaines.
class PastilleDelai extends ConsumerWidget {
  const PastilleDelai(this.delai, {super.key});
  final DateTime delai;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final j = joursAvant(delai, ref.watch(horlogeProvider).maintenant());
    final (fond, couleur) = j < 0
        ? (AppColors.erreurFond, AppColors.rouge)
        : j <= 3
        ? (AppColors.alerteFond, AppColors.alerteTexte)
        : (AppColors.succesFond, AppColors.vert);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: fond, borderRadius: BorderRadius.circular(999)),
      child: Text(
        j < 0
            ? l.telRetardJours(-j)
            : j == 0
            ? l.telAujourdhui
            : j <= 14
            ? l.telDansJours(j)
            : dateCourte(context, delai),
        style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: couleur),
      ),
    );
  }
}

/// Petite icône et son texte (quantité, client, date).
class _Detail extends StatelessWidget {
  const _Detail(this.icone, this.texte);
  final IconData icone;
  final String texte;
  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(icone, size: 18, color: AppColors.texteSecondaire),
      const SizedBox(width: 5),
      Flexible(
        child: Text(texte, style: const TextStyle(fontSize: 15, color: AppColors.texteSecondaire)),
      ),
    ],
  );
}

class _Entete extends StatelessWidget {
  const _Entete(this.p);
  final Donnees p;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final delai = DateTime.parse(p['delai'] as String);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 4,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(ltr('${p['numero']}'), style: const TextStyle(fontSize: 14, color: AppColors.texteSecondaire)),
            PastilleDelai(delai),
            if (p['priorite'] == 'urgente') const EtiquettePriorite('urgente'),
          ],
        ),
        const SizedBox(height: 4),
        Text('${p['designation']}', style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w700)),
        const SizedBox(height: 4),
        Wrap(
          spacing: 14,
          runSpacing: 4,
          children: [
            _Detail(Icons.inventory_2_outlined, l.telNbPieces(p['quantite'] as int)),
            _Detail(Icons.event_outlined, dateCourte(context, delai)),
            if (p['client'] != null) _Detail(Icons.business_outlined, '${p['client']}'),
          ],
        ),
      ],
    );
  }
}

/// En-tête d'une pièce, avec « ⋮ » s'il y a d'autres actions.
class _EnteteActions extends StatelessWidget {
  const _EnteteActions(this.p, this.autres);
  final Donnees p;
  final List<_Action> autres;

  @override
  Widget build(BuildContext context) => autres.isEmpty
      ? _Entete(p)
      : Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: _Entete(p)),
            IconButton(
              key: Key('plus-${p['id']}'),
              tooltip: context.l10n.plusDActions,
              iconSize: 28,
              constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
              icon: const Icon(Icons.more_vert),
              onPressed: () async {
                final a = await showModalBottomSheet<_Action>(
                  context: context,
                  isScrollControlled: true,
                  useSafeArea: true,
                  showDragHandle: true,
                  builder: (c) => SafeArea(
                    child: SingleChildScrollView(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          for (final a in autres)
                            ListTile(
                              key: Key('${a.cle.value}-${p['id']}'),
                              minTileHeight: 58,
                              leading: Icon(a.icone, size: 28),
                              title: Text(a.texte, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
                              onTap: () => Navigator.of(c).pop(a),
                            ),
                        ],
                      ),
                    ),
                  ),
                );
                a?.faire();
              },
            ),
          ],
        );
}

class _Action {
  const _Action(this.cle, this.icone, this.texte, this.faire);
  final ValueKey<String> cle;
  final IconData icone;
  final String texte;
  final VoidCallback faire;
}

class _CartePiece extends StatelessWidget {
  const _CartePiece({
    required this.p,
    this.infos = const [],
    this.suite = const [],
    this.etape = false,
    this.action,
    this.action2,
    this.autres = const [],
  });
  final Donnees p;
  final List<String> infos;
  final List<Widget> suite;
  final bool etape;
  final _Action? action, action2;

  /// Actions moins courantes, derrière « ⋮ ».
  final List<_Action> autres;

  @override
  Widget build(BuildContext context) {
    final id = p['id'] as String;
    Widget bouton(_Action a, {required bool plein}) {
      final cle = Key('${a.cle.value}-$id');
      return plein
          ? FilledButton.icon(key: cle, style: _grand(context), onPressed: a.faire, icon: Icon(a.icone), label: Text(a.texte))
          : OutlinedButton.icon(
              key: cle,
              style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(54), textStyle: _texteGrand(context)),
              onPressed: a.faire,
              icon: Icon(a.icone),
              label: Text(a.texte),
            );
    }

    return Card(
      key: Key('piece-tel-$id'),
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _EnteteActions(p, autres),
            if (etape) ...[
              const SizedBox(height: 6),
              Align(alignment: AlignmentDirectional.centerStart, child: EtiquetteEtape(p['etape'] as String)),
            ],
            for (final i in infos.where((i) => i.isNotEmpty))
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(i, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
              ),
            ...suite,
            // Le plan (PDF, photo) s'ouvre en grand ; rien n'est affiché s'il n'y en a pas.
            if (p['plan'] != null)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: BoutonPlan(pieceId: id, grand: true),
              ),
            BoutonPhotos(pieceId: id),
            if (action != null) ...[const SizedBox(height: 10), bouton(action!, plein: true)],
            if (action2 != null) ...[const SizedBox(height: 8), bouton(action2!, plein: false)],
          ],
        ),
      ),
    );
  }
}

// -------------------------------------------------------------------- photo
/// Appareil photo ou galerie ; remplacé dans les tests.
final prendrePhotoProvider = Provider<Future<(String, Uint8List)?> Function(bool camera)>(
  (ref) => (camera) async {
    // Réduite à l'envoi : lisible en grand, quelques centaines de Ko.
    final f = await ImagePicker().pickImage(
      source: camera ? ImageSource.camera : ImageSource.gallery,
      maxWidth: 2000,
      maxHeight: 2000,
      imageQuality: 82,
    );
    return f == null ? null : (f.name, await f.readAsBytes());
  },
);

/// Prend (ou choisit) une photo et la joint à la pièce ; rend l'identifiant du fichier.
Future<String?> envoyerPhoto(BuildContext context, WidgetRef ref, EcranTelephone ecran, String pieceId, {bool plan = false}) async {
  final l = context.l10n;
  final camera = await showModalBottomSheet<bool>(
    context: context,
    showDragHandle: true,
    builder: (c) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final (v, icone, texte) in [
            (true, Icons.photo_camera_outlined, l.telPrendrePhoto),
            (false, Icons.photo_library_outlined, l.telChoisirPhoto),
          ])
            ListTile(
              key: Key(v ? 'photo-camera' : 'photo-galerie'),
              minTileHeight: 60,
              leading: Icon(icone, size: 28),
              title: Text(texte, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
              onTap: () => Navigator.of(c).pop(v),
            ),
        ],
      ),
    ),
  );
  if (camera == null || !context.mounted) return null;
  final (String, Uint8List)? photo;
  try {
    photo = await ref.read(prendrePhotoProvider)(camera);
  } on PlatformException {
    if (context.mounted) afficherMessage(context, l.telPhotoImpossible, erreur: true);
    return null;
  }
  if (photo == null || !context.mounted) return null;
  final (nom, contenu) = photo;
  String? id;
  await _agir(context, () async => id = await ref.read(accesBureauProvider)!.photo(ecran, pieceId, nom, contenu, plan: plan));
  return id;
}

/// Fait une demande au Serveur ; message clair si elle est refusée ou perdue.
Future<bool> _agir(BuildContext context, Future<void> Function() f, {String? succes, void Function(String? code)? refus}) async {
  final l = context.l10n;
  try {
    return await executer(context, f, succes: succes);
  } on ClientException catch (e) {
    if (context.mounted) afficherMessage(context, messageErreurClient(l, e.erreur), erreur: true);
    return false;
  } on ReseauException catch (e) {
    refus?.call(e.detail);
    if (context.mounted) {
      final pcAncien = ProviderScope.containerOf(context, listen: false).read(pcAncienProvider);
      afficherMessage(context, _messageReseau(l, e, action: true, pcAncien: pcAncien), erreur: true);
    }
    return false;
  }
}

// -------------------------------------------------------------------- fenêtres d'action
/// Base des fenêtres : un identifiant par fenêtre (jamais fait deux fois si la réponse se
/// perd), bouton bloqué pendant l'envoi, fermée seulement quand le Serveur a dit oui.
mixin _Feuille<T extends ConsumerStatefulWidget> on ConsumerState<T> {
  String _demande = const Uuid().v4();
  String? _dernierEnvoi;
  bool envoi = false;

  /// Raison du dernier refus du Serveur (« modifiee »…).
  String? refus;

  Future<void> envoyer(String action, Map<String, Object?> donnees, String Function(Donnees r) succes) async {
    // Autre contenu que l'essai précédent : c'est une autre demande.
    if (_dernierEnvoi != null && _dernierEnvoi != '$donnees') _demande = const Uuid().v4();
    _dernierEnvoi = '$donnees';
    setState(() => envoi = true);
    unawaited(HapticFeedback.mediumImpact());
    Donnees? r;
    final ok = await _agir(context, () async {
      r = await ref.read(accesBureauProvider)!.agir(action, {...donnees, 'demande': _demande});
    }, refus: (code) => refus = code);
    if (!mounted) return;
    setState(() => envoi = false);
    if (!ok) return;
    afficherMessage(context, succes(r!));
    Navigator.of(context).pop(true);
  }

  Widget valider(String texte, IconData icone, VoidCallback? f, {bool rouge = false}) => Padding(
    padding: const EdgeInsets.only(top: 16),
    child: FilledButton.icon(
      key: const Key('feuille-valider'),
      style: _grand(context, fond: rouge ? AppColors.rouge : null),
      onPressed: envoi ? null : f,
      icon: envoi ? const SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2)) : Icon(icone),
      label: Text(texte),
    ),
  );
}

class _TitreFeuille extends StatelessWidget {
  const _TitreFeuille(this.titre, [this.p]);
  final String titre;
  final Donnees? p;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                titre,
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: AppColors.bleuNuit),
              ),
              if (p != null) Text('${ltr('${p!['numero']}')} · ${p!['designation']}', style: const TextStyle(fontSize: 15)),
            ],
          ),
        ),
        // Une fenêtre qui remplit l'écran n'a plus de bord à toucher pour la fermer.
        IconButton(
          key: const Key('tel-fermer'),
          tooltip: context.l10n.actionFermer,
          constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(Icons.close),
        ),
      ],
    ),
  );
}

/// Quantité entière avec – et + (gros boutons).
class _Quantite extends StatelessWidget {
  const _Quantite({super.key, required this.c, required this.libelle, required this.max, required this.onChange, this.min = 0});
  final TextEditingController c;
  final String libelle;
  final int min, max;
  final VoidCallback onChange;

  void _bouger(int d) {
    c.text = '${((lireEntier(c.text) ?? 0) + d).clamp(min, max)}';
    onChange();
  }

  @override
  Widget build(BuildContext context) => Row(
    children: [
      IconButton.filledTonal(iconSize: 28, constraints: _carre, onPressed: () => _bouger(-1), icon: const Icon(Icons.remove)),
      const SizedBox(width: 8),
      Expanded(
        child: TextField(
          controller: c,
          textAlign: TextAlign.center,
          keyboardType: TextInputType.number,
          inputFormatters: [const ChiffresLatins(), FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(6)],
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
          decoration: InputDecoration(labelText: libelle),
          onChanged: (_) => onChange(),
        ),
      ),
      const SizedBox(width: 8),
      IconButton.filledTonal(iconSize: 28, constraints: _carre, onPressed: () => _bouger(1), icon: const Icon(Icons.add)),
    ],
  );
  static const _carre = BoxConstraints(minWidth: 54, minHeight: 54);
}

class _FeuilleAffecter extends ConsumerStatefulWidget {
  const _FeuilleAffecter(this.p, this.d);
  final Donnees p, d;
  @override
  ConsumerState<_FeuilleAffecter> createState() => _FeuilleAffecterState();
}

class _FeuilleAffecterState extends ConsumerState<_FeuilleAffecter> with _Feuille {
  late final int _reste = widget.p['reste'] as int;
  late final _q = TextEditingController(text: '$_reste');
  late final List<Donnees> _machines = () {
    // Les machines du bon type d'abord.
    final type = normaliser('${widget.p['typeMachine'] ?? ''}');
    final l = _liste(widget.d['machines']);
    bool bon(Donnees m) => type.isNotEmpty && normaliser('${m['type']}') == type;
    return [...l.where(bon), ...l.where((m) => !bon(m))];
  }();
  late String? _machine = _machines.firstOrNull?['id'] as String?;
  late String? _ouvrier = _seul();

  List<Donnees> get _ouvriers => _liste(_machines.where((m) => m['id'] == _machine).firstOrNull?['ouvriers']);
  String? _seul() => _ouvriers.length == 1 ? _ouvriers.first['id'] as String : null;

  @override
  void dispose() {
    _q.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final q = lireEntier(_q.text) ?? 0;
    final ouvriers = _ouvriers;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _TitreFeuille(l.telAffecterA, widget.p),
        if (_machines.isEmpty) Bandeau.alerte(l.telAucuneMachine),
        if (_machines.isNotEmpty) ...[
          DropdownButtonFormField<String>(
            key: const Key('tel-machine'),
            initialValue: _machine,
            isExpanded: true,
            itemHeight: null, // la machine, et ses ouvriers dessous
            selectedItemBuilder: (_) => [for (final m in _machines) Text('${m['nom']}', overflow: TextOverflow.ellipsis)],
            decoration: InputDecoration(labelText: l.machine),
            items: [
              for (final m in _machines)
                DropdownMenuItem(
                  value: m['id'] as String,
                  child: MachineEtOuvriers(
                    machine: '${m['nom']} · ${m['type']}',
                    ouvriers: [for (final o in _liste(m['ouvriers'])) '${o['nom']}'],
                  ),
                ),
            ],
            onChanged: (v) => setState(() {
              _machine = v;
              _ouvrier = _seul();
            }),
          ),
          const SizedBox(height: 14),
          // Bouton encore éteint : dire ce qui manque.
          if (ouvriers.isEmpty)
            Bandeau.alerte(l.telAucunOuvrierAide)
          else
            Text(
              _ouvrier == null ? l.telChoisirOuvrier : l.ouvrier,
              style: TextStyle(fontWeight: FontWeight.w700, color: _ouvrier == null ? AppColors.orange : null),
            ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final o in ouvriers)
                ChoiceChip(
                  key: Key('tel-ouvrier-${o['id']}'),
                  materialTapTargetSize: MaterialTapTargetSize.padded,
                  padding: const EdgeInsets.all(10),
                  showCheckmark: false,
                  avatar: const Icon(Icons.person, color: AppColors.ouvrier),
                  label: Text('${o['nom']}', style: const TextStyle(fontSize: 16)),
                  selected: _ouvrier == o['id'],
                  onSelected: (_) => setState(() => _ouvrier = o['id'] as String),
                ),
            ],
          ),
          const SizedBox(height: 14),
          _Quantite(c: _q, libelle: l.quantite, min: 1, max: _reste, onChange: () => setState(() {})),
        ],
        valider(
          l.affecter,
          Icons.check,
          _machine == null || _ouvrier == null || q < 1 || q > _reste
              ? null
              : () => envoyer(
                  'affecter',
                  {'piece': widget.p['id'], 'machine': _machine, 'ouvrier': _ouvrier, 'operation': widget.p['operationId'], 'quantite': q},
                  (_) => l.telAffectee(
                    ltr('${widget.p['numero']}'),
                    '${ouvriers.where((o) => o['id'] == _ouvrier).firstOrNull?['nom'] ?? ''}',
                  ),
                ),
        ),
      ],
    );
  }
}

class _FeuilleCommentaire extends ConsumerStatefulWidget {
  const _FeuilleCommentaire(this.p);
  final Donnees p;
  @override
  ConsumerState<_FeuilleCommentaire> createState() => _FeuilleCommentaireState();
}

class _FeuilleCommentaireState extends ConsumerState<_FeuilleCommentaire> with _Feuille {
  final _t = TextEditingController();
  @override
  void dispose() {
    _t.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _TitreFeuille(l.telCommentaire, widget.p),
        TextField(
          key: const Key('tel-commentaire'),
          controller: _t,
          autofocus: true,
          minLines: 3,
          maxLines: 6,
          maxLength: 2000,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(labelText: l.telCommentaire, counterText: ''),
          onChanged: (_) => setState(() {}),
        ),
        valider(
          l.actionEnregistrer,
          Icons.check,
          _t.text.trim().isEmpty
              ? null
              : () => envoyer('commenter', {'piece': widget.p['id'], 'texte': _t.text.trim()}, (_) => l.telCommentaireAjoute),
        ),
      ],
    );
  }
}

/// Une opération en cours de saisie.
class _Op {
  _Op([Donnees o = const {}])
    : description = TextEditingController(text: o['description'] as String? ?? ''),
      minutes = TextEditingController(text: o['minutes'] == null ? '' : formaterQuantiteAchat((o['minutes'] as num).toDouble())),
      fournisseur = TextEditingController(text: o['fournisseur'] as String? ?? ''),
      type = o['type'] as String?,
      nature = o['nature'] as String? ?? NaturesOperation.usinage,
      externe = o['externe'] == true,
      premiere = o['premiere'] == true,
      controleApres = o['controleApres'] == true;
  final TextEditingController description, minutes, fournisseur;
  String? type;
  String nature;
  bool externe, premiere, controleApres;

  Donnees get donnees => {
    'description': description.text.trim(),
    'type': type,
    'minutes': lireNombre(minutes.text),
    'premiere': premiere,
    'controleApres': controleApres,
    'nature': nature,
    'externe': externe,
    'fournisseur': fournisseur.text.trim(),
  };

  void dispose() {
    for (final c in [description, minutes, fournisseur]) {
      c.dispose();
    }
  }
}

/// La gamme entière sur téléphone : brut, matière, opérations dans l'ordre avec leurs réglages.
class _FeuilleGamme extends ConsumerStatefulWidget {
  const _FeuilleGamme(this.p, this.d);
  final Donnees p, d;
  @override
  ConsumerState<_FeuilleGamme> createState() => _FeuilleGammeState();
}

class _FeuilleGammeState extends ConsumerState<_FeuilleGamme> with _Feuille {
  late final _brut = TextEditingController(text: widget.p['brut'] as String? ?? '');
  late String? _matiere = widget.p['matiereId'] as String?;
  late final _faites = _liste(widget.p['gamme']).where((o) => o['statut'] != 'a_faire').toList();
  late final _ops = [for (final o in _liste(widget.p['gamme']).where((o) => o['statut'] == 'a_faire')) _Op(o)];
  late final List<NatureOperation> _natures = NaturesOperation.depuisJson(widget.d['natures']);

  @override
  void initState() {
    super.initState();
    if (_ops.isEmpty && _faites.isEmpty) _ops.add(_Op());
  }

  @override
  void dispose() {
    _brut.dispose();
    for (final o in _ops) {
      o.dispose();
    }
    super.dispose();
  }

  Future<void> _enregistrer({bool quandMeme = false}) async {
    final l = context.l10n;
    await envoyer('preparer', {
      'piece': widget.p['id'],
      'brut': _brut.text.trim(),
      'matiere': _matiere,
      'operations': [for (final o in _ops) o.donnees],
      'lu': widget.d['lu'],
      'quandMeme': quandMeme,
    }, (_) => l.gammeEnregistree);
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final types = [for (final t in widget.d['types'] as List? ?? const []) '$t'];
    final matieres = _liste(widget.d['matieres']);
    Widget operation(int i) {
      final o = _ops[i];
      return Card(
        key: ObjectKey(o),
        margin: const EdgeInsets.only(bottom: 12),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 4, 12, 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      l.telOperationN(_faites.length + i + 1),
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.bleuNuit),
                    ),
                  ),
                  IconButton(
                    key: Key('tel-op-supprimer-$i'),
                    tooltip: l.actionSupprimer,
                    constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
                    onPressed: () => setState(() => _ops.removeAt(i)),
                    icon: const Icon(Icons.delete_outline),
                  ),
                ],
              ),
              TextField(
                key: Key('tel-op-$i'),
                controller: o.description,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(labelText: l.telQueFaire, hintText: l.operationExemple),
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String?>(
                key: Key('tel-op-type-$i'),
                initialValue: types.contains(o.type) ? o.type : null,
                isExpanded: true,
                decoration: InputDecoration(labelText: l.typeMachine),
                items: [
                  DropdownMenuItem(child: Text(l.indifferent)),
                  for (final t in types)
                    DropdownMenuItem(
                      value: t,
                      child: Text(t, overflow: TextOverflow.ellipsis),
                    ),
                ],
                onChanged: (v) => setState(() => o.type = v),
              ),
              const SizedBox(height: 12),
              TextField(
                key: Key('tel-op-min-$i'),
                controller: o.minutes,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: [
                  const ChiffresLatins(),
                  FilteringTextInputFormatter.allow(RegExp('[0-9.,]')),
                  LengthLimitingTextInputFormatter(8),
                ],
                decoration: InputDecoration(labelText: l.minParPiece),
              ),
              ExpansionTile(
                key: Key('tel-op-plus-$i'),
                tilePadding: EdgeInsets.zero,
                shape: const Border(),
                title: Text(l.telPlusOptions, style: const TextStyle(fontSize: 15, color: AppColors.bleuAcier)),
                initiallyExpanded: o.externe || o.premiere || o.controleApres || o.nature != NaturesOperation.usinage,
                childrenPadding: const EdgeInsets.only(top: 6, bottom: 8),
                children: [
                  DropdownButtonFormField<String>(
                    key: Key('tel-op-nature-$i'),
                    initialValue: _natures.any((n) => n.code == o.nature) ? o.nature : NaturesOperation.usinage,
                    isExpanded: true,
                    decoration: InputDecoration(labelText: l.natureLabel),
                    items: [
                      for (final n in _natures.where((n) => n.actif || n.code == o.nature))
                        DropdownMenuItem(
                          value: n.code,
                          child: Text(libelleNature(l, n.code, _natures), overflow: TextOverflow.ellipsis),
                        ),
                    ],
                    onChanged: (v) => setState(() {
                      final n = _natures.firstWhere((x) => x.code == v);
                      // Description vide ou égale à l'ancien type : on met le nouveau (comme sur le PC).
                      if (o.description.text.trim().isEmpty || o.description.text.trim() == libelleNature(l, o.nature, _natures)) {
                        o.description.text = n.code == NaturesOperation.usinage ? '' : libelleNature(l, n.code, _natures);
                      }
                      o
                        ..nature = n.code
                        ..externe = n.externe;
                      if (n.externe && o.fournisseur.text.trim().isEmpty) o.fournisseur.text = n.fournisseur ?? '';
                    }),
                  ),
                  SwitchListTile(
                    key: Key('tel-op-externe-$i'),
                    contentPadding: EdgeInsets.zero,
                    title: Text(l.chezSousTraitant),
                    value: o.externe,
                    onChanged: (v) => setState(() => o.externe = v),
                  ),
                  if (o.externe)
                    TextField(
                      controller: o.fournisseur,
                      decoration: InputDecoration(labelText: l.sousTraitantLabel),
                    ),
                  SwitchListTile(
                    key: Key('tel-op-premiere-$i'),
                    contentPadding: EdgeInsets.zero,
                    title: Text(l.optPremiere),
                    subtitle: Text(l.optPremiereAide),
                    value: o.premiere,
                    onChanged: (v) => setState(() => o.premiere = v),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(l.optControleApres),
                    subtitle: Text(l.optControleApresAide),
                    value: o.controleApres,
                    onChanged: (v) => setState(() => o.controleApres = v),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 16),
        _TitreFeuille(l.gamme, widget.p),
        TextField(
          key: const Key('tel-brut'),
          controller: _brut,
          decoration: InputDecoration(labelText: l.brut, helperText: l.brutAide, helperMaxLines: 2),
        ),
        const SizedBox(height: 12),
        DropdownButtonFormField<String?>(
          key: const Key('tel-matiere'),
          initialValue: matieres.any((m) => m['id'] == _matiere) ? _matiere : null,
          isExpanded: true,
          decoration: InputDecoration(labelText: l.matiere),
          items: [
            DropdownMenuItem(child: Text(l.aucune)),
            for (final m in matieres)
              DropdownMenuItem(
                value: m['id'] as String,
                child: Text('${m['nom']}', overflow: TextOverflow.ellipsis),
              ),
          ],
          onChanged: (v) => setState(() => _matiere = v),
        ),
        const SizedBox(height: 16),
        for (final (i, o) in _faites.indexed)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.lock_outline),
            title: Text('${i + 1}. ${nomOperation(l, o['description'] as String)}'),
            subtitle: Text(o['statut'] == 'terminee' ? l.operationTerminee : l.operationEnCours),
          ),
        for (var i = 0; i < _ops.length; i++) operation(i),
        OutlinedButton.icon(
          key: const Key('tel-op-ajouter'),
          style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(50)),
          onPressed: () => setState(() => _ops.add(_Op())),
          icon: const Icon(Icons.add),
          label: Text(l.ajouterOperation),
        ),
        if (refus == 'modifiee') ...[const SizedBox(height: 12), Bandeau.alerte(l.telModifiee)],
        if (refus == 'modifiee')
          valider(l.enregistrerQuandMeme, Icons.check, () => _enregistrer(quandMeme: true))
        else
          valider(l.actionEnregistrer, Icons.check, _enregistrer),
        const SizedBox(height: 8),
        TextButton(
          key: const Key('tel-annuler'),
          style: TextButton.styleFrom(minimumSize: const Size.fromHeight(50)),
          onPressed: envoi ? null : () => Navigator.of(context).pop(),
          child: Text(l.actionAnnuler),
        ),
      ],
    );
  }
}

class _FeuilleEnvoyer extends ConsumerStatefulWidget {
  const _FeuilleEnvoyer(this.p);
  final Donnees p;
  @override
  ConsumerState<_FeuilleEnvoyer> createState() => _FeuilleEnvoyerState();
}

class _FeuilleEnvoyerState extends ConsumerState<_FeuilleEnvoyer> with _Feuille {
  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _TitreFeuille(l.telEnvoyerSuite, widget.p),
        if (_liste(widget.p['gamme']).isEmpty) Bandeau.alerte(l.telSansGamme),
        valider(
          l.envoyer,
          Icons.arrow_forward,
          () => envoyer('avancer', {'piece': widget.p['id']}, (_) => l.telEnvoyee(ltr('${widget.p['numero']}'))),
        ),
      ],
    );
  }
}

class _FeuilleBesoin extends ConsumerStatefulWidget {
  const _FeuilleBesoin(this.p);
  final Donnees p;
  @override
  ConsumerState<_FeuilleBesoin> createState() => _FeuilleBesoinState();
}

class _FeuilleBesoinState extends ConsumerState<_FeuilleBesoin> with _Feuille {
  final _designation = TextEditingController(), _q = TextEditingController(text: '1');
  bool _matiere = false;
  String _unite = 'piece';

  @override
  void dispose() {
    _designation.dispose();
    _q.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final q = lireNombre(_q.text) ?? 0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _TitreFeuille(l.besoinAAcheter, widget.p),
        SegmentedButton<bool>(
          segments: [
            ButtonSegment(value: false, label: Text(l.outillage)),
            ButtonSegment(value: true, label: Text(l.matiere)),
          ],
          selected: {_matiere},
          onSelectionChanged: (s) => setState(() => _matiere = s.first),
        ),
        const SizedBox(height: 12),
        TextField(
          key: const Key('tel-besoin'),
          controller: _designation,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(labelText: l.designation, hintText: l.besoinExemple),
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _q,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: [
            const ChiffresLatins(),
            FilteringTextInputFormatter.allow(RegExp('[0-9.,]')),
            LengthLimitingTextInputFormatter(10),
          ],
          decoration: InputDecoration(labelText: l.quantite),
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 12),
        SegmentedButton<String>(
          segments: [
            ButtonSegment(value: 'piece', label: Text(l.unitePiece)),
            ButtonSegment(value: 'kg', label: Text(l.uniteKg)),
            ButtonSegment(value: 'm', label: Text(l.uniteM)),
          ],
          selected: {_unite},
          onSelectionChanged: (s) => setState(() => _unite = s.first),
        ),
        valider(
          l.actionEnregistrer,
          Icons.check,
          q <= 0 || _designation.text.trim().isEmpty
              ? null
              : () => envoyer('besoin', {
                  'piece': widget.p['id'],
                  'matiere': _matiere,
                  'designation': _designation.text.trim(),
                  'quantite': q,
                  'unite': _unite,
                }, (_) => l.besoinNote),
        ),
      ],
    );
  }
}

/// Retour à l'étape d'avant : motif obligatoire, et les mêmes questions que sur le PC.
class _FeuilleRetour extends ConsumerStatefulWidget {
  const _FeuilleRetour(this.p, this.d, this.ecran);
  final Donnees p, d;
  final EcranTelephone ecran;
  @override
  ConsumerState<_FeuilleRetour> createState() => _FeuilleRetourState();
}

class _FeuilleRetourState extends ConsumerState<_FeuilleRetour> with _Feuille {
  final _texte = TextEditingController();
  String? _motif;

  /// null : pas encore répondu.
  late bool? _rendue = widget.p['matiereStock'] == true ? null : true;

  @override
  void dispose() {
    _texte.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final auTravail = widget.p['auTravail'] == true;
    Widget choix(String cle, String texte, bool actif, VoidCallback f) => ChoiceChip(
      key: Key(cle),
      materialTapTargetSize: MaterialTapTargetSize.padded,
      padding: const EdgeInsets.all(12),
      label: Text(texte, style: const TextStyle(fontSize: 15)),
      selected: actif,
      onSelected: (_) => setState(f),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _TitreFeuille(l.retourArriere, widget.p),
        Text('${l.telMotifRetour} *', style: const TextStyle(fontWeight: FontWeight.w700)),
        const SizedBox(height: 6),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final m in _liste(widget.d['motifsRetour']))
              choix(
                'tel-retour-${m['id']}',
                l.libelleMotifDe(m['libelle'] as String?, m['code'] as String?),
                _motif == m['id'],
                () => _motif = _motif == m['id'] ? null : m['id'] as String,
              ),
          ],
        ),
        const SizedBox(height: 12),
        TextField(
          key: const Key('tel-retour-texte'),
          controller: _texte,
          decoration: InputDecoration(labelText: l.precision),
          onChanged: (_) => setState(() {}),
        ),
        if (widget.p['matiereStock'] == true) ...[
          const SizedBox(height: 14),
          Text(l.matiereRevientAuStock, style: const TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              choix('tel-rendue-oui', l.matiereRemiseAuStock, _rendue == true, () => _rendue = true),
              choix('tel-rendue-non', l.matiereDejaUtilisee, _rendue == false, () => _rendue = false),
            ],
          ),
        ],
        if (auTravail) ...[const SizedBox(height: 12), Bandeau.alerte(l.machineAuTravailConfirmer)],
        valider(
          auTravail ? l.reculerQuandMeme : l.retourArriere,
          Icons.undo,
          (_motif == null && _texte.text.trim().isEmpty) || _rendue == null
              ? null
              : () => envoyer('reculer', {
                  'piece': widget.p['id'],
                  'ecran': widget.ecran.name,
                  'motif': _motif,
                  'texte': _texte.text.trim().isEmpty ? null : _texte.text.trim(),
                  'forcer': auTravail,
                  'matiereRendue': _rendue,
                }, (_) => l.retourFait),
          rouge: true,
        ),
      ],
    );
  }
}

class _FeuilleAchat extends ConsumerStatefulWidget {
  const _FeuilleAchat(this.p, this.d);
  final Donnees p, d;
  @override
  ConsumerState<_FeuilleAchat> createState() => _FeuilleAchatState();
}

class _FeuilleAchatState extends ConsumerState<_FeuilleAchat> with _Feuille {
  final _q = TextEditingController(), _qStock = TextEditingController();
  String _fournisseur = '';
  late final String? _brut = widget.p['brut'] as String?;
  late String _unite = AchatPropose.longueurDuBrut(_brut) != null ? 'm' : 'kg';
  late final List<Donnees> _articles = _liste(widget.d['articles']);

  /// D'où vient la matière : achetée, du stock, ou les deux (comme sur le PC).
  bool _achat = true, _stock = false;
  late String? _article = widget.p['article'] as String?;

  @override
  void dispose() {
    _q.dispose();
    _qStock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    double lire(TextEditingController c) => lireNombre(c.text) ?? 0;
    final q = lire(_q), qs = lire(_qStock);
    final connus = [for (final f in widget.d['fournisseurs'] as List? ?? const []) '$f'];
    final article = _articles.where((a) => a['id'] == _article).firstOrNull;
    final manque = _stock && article != null && qs > (article['disponible'] as num) + 1e-9;
    final propose = AchatPropose.calculer(quantitePieces: widget.p['quantite'] as int, unite: _unite, brut: _brut);
    Widget nombre(Key cle, TextEditingController c, String libelle, {String? erreur, String? suffixe}) => TextField(
      key: cle,
      controller: c,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      inputFormatters: [const ChiffresLatins(), FilteringTextInputFormatter.allow(RegExp('[0-9.,]')), LengthLimitingTextInputFormatter(10)],
      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
      decoration: InputDecoration(labelText: libelle, errorText: erreur, suffixText: suffixe),
      onChanged: (_) => setState(() {}),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _TitreFeuille(l.telMatierePrete, widget.p),
        Text(l.provenanceMatiere, style: const TextStyle(fontWeight: FontWeight.w700)),
        const SizedBox(height: 6),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final (cle, texte, achat, stock) in [
              ('achat', l.provenanceAchat, true, false),
              ('stock', l.provenanceStock, false, true),
              ('deux', l.provenanceLesDeux, true, true),
            ])
              ChoiceChip(
                key: Key('tel-provenance-$cle'),
                materialTapTargetSize: MaterialTapTargetSize.padded,
                padding: const EdgeInsets.all(10),
                label: Text(texte, style: const TextStyle(fontSize: 16)),
                selected: _achat == achat && _stock == stock,
                onSelected: (_) => setState(() {
                  _achat = achat;
                  _stock = stock;
                }),
              ),
          ],
        ),
        const SizedBox(height: 14),
        if (_stock) ...[
          DropdownButtonFormField<String?>(
            key: const Key('tel-article'),
            initialValue: _articles.any((a) => a['id'] == _article) ? _article : null,
            isExpanded: true,
            decoration: InputDecoration(labelText: l.articleStock),
            items: [
              DropdownMenuItem(child: Text(l.articleNonSuivi, overflow: TextOverflow.ellipsis)),
              for (final a in _articles)
                if ((a['disponible'] as num) > 0)
                  DropdownMenuItem(
                    value: a['id'] as String,
                    child: Text('${a['libelle']}', overflow: TextOverflow.ellipsis),
                  ),
            ],
            onChanged: (v) => setState(() => _article = v),
          ),
          if (article != null)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                l.disponibleStock(quantiteStock(l, (article['disponible'] as num).toDouble(), article['unite'] as String)),
                style: const TextStyle(color: AppColors.texteSecondaire),
              ),
            ),
          const SizedBox(height: 12),
          nombre(
            const Key('tel-quantite-stock'),
            _qStock,
            l.quantiteStock,
            erreur: manque ? l.erreurStockInsuffisant : null,
            suffixe: article == null ? null : libelleUnite(l, article['unite'] as String),
          ),
          const SizedBox(height: 12),
        ],
        if (_achat) ...[nombre(const Key('tel-quantite-achat'), _q, l.quantiteAchetee), const SizedBox(height: 12)],
        // L'article du magasin a déjà son unité.
        if (_achat || article == null) ...[
          SegmentedButton<String>(
            segments: [
              ButtonSegment(value: 'kg', label: Text(l.uniteKg)),
              ButtonSegment(value: 'm', label: Text(l.uniteM)),
              ButtonSegment(value: 'piece', label: Text(l.unitePiece)),
            ],
            selected: {_unite},
            onSelectionChanged: (s) => setState(() => _unite = s.first),
          ),
          const SizedBox(height: 12),
        ],
        if (_achat && !_stock && propose != null) ...[
          OutlinedButton.icon(
            key: const Key('tel-proposition'),
            style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(50)),
            onPressed: () => setState(() => _q.text = formaterQuantiteAchat(propose.quantite)),
            icon: const Icon(Icons.lightbulb_outline),
            label: Text(l.quantiteProposee(ltr('${formaterQuantiteAchat(propose.quantite)} ${libelleUnite(l, _unite)}'))),
          ),
          const SizedBox(height: 12),
        ],
        if (_achat)
          Autocomplete<String>(
            optionsBuilder: (v) => v.text.trim().isEmpty ? connus : connus.where((f) => correspond(v.text, [f])),
            onSelected: (f) => _fournisseur = f,
            fieldViewBuilder: (context, c, focus, _) => TextField(
              key: const Key('tel-fournisseur'),
              controller: c,
              focusNode: focus,
              decoration: InputDecoration(labelText: l.fournisseur),
              onChanged: (f) => _fournisseur = f,
            ),
          ),
        valider(
          l.telMatierePrete,
          Icons.check,
          (_achat && q <= 0) || (_stock && qs <= 0) || manque
              ? null
              : () => envoyer('acheter', {
                  'piece': widget.p['id'],
                  'quantite': _achat ? q : 0,
                  'quantiteStock': _stock ? qs : 0,
                  'article': _stock ? _article : null,
                  'unite': _unite,
                  'fournisseur': !_achat || _fournisseur.trim().isEmpty ? null : _fournisseur.trim(),
                }, (_) => l.telEnvoyee(ltr('${widget.p['numero']}'))),
        ),
      ],
    );
  }
}

enum _Sort { retouche, rebut, refaire }

class _FeuilleControle extends ConsumerStatefulWidget {
  const _FeuilleControle(this.p, this.d);
  final Donnees p, d;
  @override
  ConsumerState<_FeuilleControle> createState() => _FeuilleControleState();
}

class _FeuilleControleState extends ConsumerState<_FeuilleControle> with _Feuille {
  late final _controlee = TextEditingController(text: '${_aControler(widget.p)}');
  final _rejetee = TextEditingController(text: '0');
  final _texte = TextEditingController();
  String? _motif, _photo;
  _Sort _sort = _Sort.retouche;

  @override
  void dispose() {
    for (final c in [_controlee, _rejetee, _texte]) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final controlee = lireEntier(_controlee.text) ?? 0, rejet = lireEntier(_rejetee.text) ?? 0;
    final reste = _aControler(widget.p) - controlee;
    void maj() => setState(() {});
    final valable =
        controlee > 0 &&
        controlee <= _aControler(widget.p) &&
        rejet <= controlee &&
        (rejet == 0 || _motif != null || _texte.text.trim().isNotEmpty);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _TitreFeuille(l.telControler, widget.p),
        Text(
          l.faiteAcceptee(widget.p['faite'] as int, widget.p['acceptee'] as int),
          style: const TextStyle(color: AppColors.texteSecondaire),
        ),
        const SizedBox(height: 14),
        _Quantite(c: _controlee, libelle: l.quantiteControlee, min: 1, max: _aControler(widget.p), onChange: maj),
        const SizedBox(height: 14),
        _Quantite(key: const Key('tel-rejetee'), c: _rejetee, libelle: l.quantiteRejetee, max: controlee, onChange: maj),
        if (rejet > 0) ...[
          const SizedBox(height: 14),
          Text('${l.motifRejet} *', style: const TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final m in _liste(widget.d['motifs']))
                ChoiceChip(
                  key: Key('tel-motif-${m['id']}'),
                  materialTapTargetSize: MaterialTapTargetSize.padded,
                  label: Text(l.libelleMotifDe(m['libelle'] as String?, m['code'] as String?), style: const TextStyle(fontSize: 15)),
                  selected: _motif == m['id'],
                  onSelected: (v) => setState(() => _motif = v ? m['id'] as String : null),
                ),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _texte,
            decoration: InputDecoration(labelText: l.precision),
            onChanged: (_) => maj(),
          ),
          const SizedBox(height: 12),
          SegmentedButton<_Sort>(
            showSelectedIcon: false,
            segments: [
              ButtonSegment(
                value: _Sort.retouche,
                label: Text(l.decisionRetouche, textAlign: TextAlign.center),
              ),
              ButtonSegment(
                value: _Sort.rebut,
                label: Text(l.decisionRebut, textAlign: TextAlign.center),
              ),
              ButtonSegment(
                value: _Sort.refaire,
                label: Text(l.decisionRefaire, textAlign: TextAlign.center),
              ),
            ],
            selected: {_sort},
            onSelectionChanged: (s) => setState(() => _sort = s.first),
          ),
          const SizedBox(height: 10),
          Bandeau.alerte(switch (_sort) {
            _Sort.retouche => l.rejetRetoucheAide(rejet, controlee - rejet),
            _Sort.rebut => l.rejetRebutAide(rejet, controlee - rejet),
            _Sort.refaire => l.rejetRefaireAide(rejet),
          }),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            key: const Key('tel-photo-defaut'),
            style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(54)),
            onPressed: envoi
                ? null
                : () async {
                    final id = await envoyerPhoto(context, ref, EcranTelephone.controle, widget.p['id'] as String);
                    if (id != null && mounted) setState(() => _photo = id);
                  },
            icon: Icon(_photo == null ? Icons.photo_camera_outlined : Icons.check_circle, color: _photo == null ? null : AppColors.vert),
            label: Text(_photo == null ? l.telPhotoDefaut : l.telPhotoPrete, style: const TextStyle(fontSize: 17)),
          ),
        ],
        valider(
          rejet > 0 ? l.rejeter : l.valider,
          rejet > 0 ? Icons.close : Icons.check,
          !valable
              ? null
              : () => envoyer(
                  'controler',
                  {
                    'piece': widget.p['id'],
                    'controlee': controlee,
                    'rejetee': rejet,
                    'motif': rejet > 0 ? _motif : null,
                    'texte': rejet > 0 ? _texte.text.trim() : null,
                    'mode': widget.p['mode'],
                    'rebut': rejet > 0 && _sort != _Sort.retouche,
                    'refaire': rejet > 0 && _sort == _Sort.refaire,
                    'photo': rejet > 0 ? _photo : null,
                  },
                  (_) => rejet == 0
                      ? (reste > 0 ? l.controleReste(controlee, reste) : l.controleConforme)
                      : (_sort == _Sort.retouche ? l.controleRejete : l.controleRebut(rejet)),
                ),
          rouge: rejet > 0,
        ),
      ],
    );
  }
}

class _FeuilleLivraison extends ConsumerStatefulWidget {
  const _FeuilleLivraison(this.c);
  final Donnees c;
  @override
  ConsumerState<_FeuilleLivraison> createState() => _FeuilleLivraisonState();
}

class _FeuilleLivraisonState extends ConsumerState<_FeuilleLivraison> with _Feuille {
  late final List<Donnees> _pieces = _liste(widget.c['pieces']);
  late final _q = {for (final p in _pieces) p['id'] as String: TextEditingController(text: '${p['pretes']}')};
  final _recu = TextEditingController();

  @override
  void dispose() {
    for (final c in [..._q.values, _recu]) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final quantites = {
      for (final e in _q.entries)
        if ((lireEntier(e.value.text) ?? 0) > 0) e.key: lireEntier(e.value.text)!,
    };
    final valable = quantites.isNotEmpty && _pieces.every((p) => (quantites[p['id']] ?? 0) <= (p['pretes'] as int));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _TitreFeuille(l.telLivrerTitre),
        Text(widget.c['nom'] as String? ?? l.telClientMasque, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
        for (final p in _pieces) ...[
          const SizedBox(height: 14),
          Text('${ltr('${p['numero']}')} · ${p['designation']}', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          _Quantite(
            key: Key('tel-livrer-${p['id']}'),
            c: _q[p['id']]!,
            libelle: l.telPretes(p['pretes'] as int),
            max: p['pretes'] as int,
            onChange: () => setState(() {}),
          ),
        ],
        const SizedBox(height: 14),
        TextField(
          key: const Key('tel-recu-par'),
          controller: _recu,
          decoration: InputDecoration(labelText: l.recuPar),
        ),
        valider(
          l.telLivrer,
          Icons.local_shipping_outlined,
          !valable
              ? null
              : () => envoyer('livrer', {
                  'client': widget.c['id'],
                  'quantites': quantites,
                  'recuPar': _recu.text.trim().isEmpty ? null : _recu.text.trim(),
                }, (r) => l.blCree('${r['numero']}')),
        ),
      ],
    );
  }
}
