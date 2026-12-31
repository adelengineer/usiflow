import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:material_ui/material_ui.dart';
import 'package:uuid/uuid.dart';

import '../../core/diagnostic/journal_erreurs.dart';
import '../../core/theme/app_theme.dart';
import '../../domain/acces.dart';
import '../../domain/etapes.dart';
import '../../l10n/l10n.dart';
import '../../network/client_serveur.dart';
import '../../providers.dart';
import '../commun/filtres.dart';
import '../commun/widgets.dart';
import '../production/commun_production.dart';
import '../production/plan_widgets.dart';

typedef Donnees = Map<String, dynamic>;

IconData iconeEcran(EcranTelephone e) => switch (e) {
  EcranTelephone.suivi => Icons.insights_outlined,
  EcranTelephone.affectation => Icons.assignment_ind_outlined,
  EcranTelephone.preparation => Icons.architecture_outlined,
  EcranTelephone.achats => Icons.shopping_cart_outlined,
  EcranTelephone.controle => Icons.fact_check_outlined,
  EcranTelephone.livraison => Icons.local_shipping_outlined,
};

String nomEcran(AppLocalizations l, EcranTelephone e) => switch (e) {
  EcranTelephone.suivi => l.telSuivi,
  EcranTelephone.affectation => l.navAffectation,
  EcranTelephone.preparation => l.etape(EtapeCode.ingenieur),
  EcranTelephone.achats => l.etape(EtapeCode.achats),
  EcranTelephone.controle => l.etape(EtapeCode.controle),
  EcranTelephone.livraison => l.etape(EtapeCode.livraison),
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

String _messageReseau(AppLocalizations l, ReseauException e, {bool action = false}) => switch (e.detail) {
  'droits_refuses' => l.telDroitRefuse,
  'deja_fait' => l.telDejaFait,
  'session_expiree' => l.telReconnecter,
  'erreur_serveur' || 'requete_invalide' => l.erreurInattendue('PC'),
  _ when e.erreur == ErreurReseau.injoignable => action ? l.telReponsePerdue : l.telHorsLigneVide,
  _ when e.erreur == ErreurReseau.nonAutorise => l.appareilDesactive,
  _ => l.telMiseAJourPc,
};

/// Un écran du bureau sur téléphone : demandé au Serveur, qui vérifie les droits de la personne.
class EcranBureau extends ConsumerStatefulWidget {
  const EcranBureau({super.key, required this.ecran, required this.niveau});
  final EcranTelephone ecran;
  final Niveau niveau;

  /// Rafraîchissement automatique tant que l'écran est affiché.
  static const intervalle = Duration(seconds: 20);

  @override
  ConsumerState<EcranBureau> createState() => _EcranBureauState();
}

class _EcranBureauState extends ConsumerState<EcranBureau> {
  Timer? _tic;
  String _recherche = '';
  ReseauException? _erreur;
  int _demande = 0;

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
    final horsLigne = e != null && gardee != null && _recherche.isEmpty;
    // Le Serveur a le dernier mot sur le niveau (droit retiré depuis la dernière synchro).
    final modifier = d?['niveau'] == Niveau.modifier.name && widget.niveau == Niveau.modifier;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: ChampRechercheListe(
            cleChamp: const Key('recherche-tel'),
            valeur: _recherche,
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
              e.erreur == ErreurReseau.injoignable ? l.telHorsLigne(ltr(DateFormat.Hm('fr').format(gardee.$2))) : _messageReseau(l, e),
            ),
          ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: _charger,
            child: d == null
                ? ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      if (e != null)
                        Bandeau.erreur(_messageReseau(l, e), key: const Key('erreur-bureau'))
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
      ],
    );
  }

  List<Widget> _contenu(BuildContext context, Donnees d, bool modifier) {
    final l = context.l10n;
    final pieces = _liste(d['pieces']);
    List<Widget> cartes(Widget Function(Donnees p) f) => pieces.isEmpty ? [const _Vide()] : [for (final p in pieces) f(p)];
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
          action: !modifier
              ? null
              : _Action(const ValueKey('commenter'), Icons.mode_comment_outlined, l.telCommentaire, () => _ouvrir(_FeuilleCommentaire(p))),
          action2: !modifier
              ? null
              : _Action(const ValueKey('photo'), Icons.photo_camera_outlined, l.telPhoto, () async {
                  final id = await envoyerPhoto(context, ref, EcranTelephone.preparation, p['id'] as String);
                  if (id != null && context.mounted) afficherMessage(context, l.telPhotoAjoutee);
                }),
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
              : _Action(const ValueKey('acheter'), Icons.shopping_cart_checkout, l.telConfirmerAchat, () => _ouvrir(_FeuilleAchat(p, d))),
        ),
      ),
      EcranTelephone.controle => cartes(
        (p) => _CartePiece(
          p: p,
          infos: [l.telAControler(_aControler(p))],
          action: !modifier
              ? null
              : _Action(const ValueKey('controler'), Icons.fact_check_outlined, l.telControler, () => _ouvrir(_FeuilleControle(p, d))),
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
                    _Entete(p),
                    Text(l.telPretes(p['pretes'] as int), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                  ],
                ],
              ),
            ),
          ),
      ],
    };
  }

  /// Ouvre une fenêtre d'action, puis relit la liste.
  Future<void> _ouvrir(Widget feuille) async {
    await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (c) => Padding(
        padding: EdgeInsets.fromLTRB(16, 0, 16, 16 + MediaQuery.viewInsetsOf(c).bottom),
        child: SingleChildScrollView(child: feuille),
      ),
    );
    if (mounted) await _charger();
  }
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
    final depuis = m['depuis'] == null || m['etat'] == 'libre'
        ? null
        : DateFormat.Hm('fr').format(DateTime.parse(m['depuis'] as String).toLocal());
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Icon(Icons.precision_manufacturing_outlined, color: couleur, size: 30),
        title: Text('${m['nom']}', style: const TextStyle(fontWeight: FontWeight.w700)),
        subtitle: m['piece'] == null ? null : Text([m['piece'], if (m['ouvrier'] != null) m['ouvrier']].join('\n')),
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

class _Entete extends StatelessWidget {
  const _Entete(this.p);
  final Donnees p;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final retard = p['retard'] == true;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          ltr('${p['numero']}'),
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.bleuAcier),
        ),
        Text('${p['designation']}  × ${p['quantite']}', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
        if (p['client'] != null) Text('${p['client']}', style: const TextStyle(fontSize: 14)),
        Text(
          '${l.delai} : ${dateCourte(context, DateTime.parse(p['delai'] as String))}',
          style: TextStyle(
            fontSize: 14,
            fontWeight: retard ? FontWeight.w700 : FontWeight.w400,
            color: retard ? AppColors.rouge : AppColors.texteSecondaire,
          ),
        ),
      ],
    );
  }
}

class _Action {
  const _Action(this.cle, this.icone, this.texte, this.faire);
  final ValueKey<String> cle;
  final IconData icone;
  final String texte;
  final VoidCallback faire;
}

class _CartePiece extends StatelessWidget {
  const _CartePiece({required this.p, this.infos = const [], this.suite = const [], this.etape = false, this.action, this.action2});
  final Donnees p;
  final List<String> infos;
  final List<Widget> suite;
  final bool etape;
  final _Action? action, action2;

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
            _Entete(p),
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
Future<String?> envoyerPhoto(BuildContext context, WidgetRef ref, EcranTelephone ecran, String pieceId) async {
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
  await _agir(context, () async => id = await ref.read(accesBureauProvider)!.photo(ecran, pieceId, nom, contenu));
  return id;
}

/// Fait une demande au Serveur ; message clair si elle est refusée ou perdue.
Future<bool> _agir(BuildContext context, Future<void> Function() f, {String? succes}) async {
  final l = context.l10n;
  try {
    return await executer(context, f, succes: succes);
  } on ReseauException catch (e) {
    if (context.mounted) afficherMessage(context, _messageReseau(l, e, action: true), erreur: true);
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

  Future<void> envoyer(String action, Map<String, Object?> donnees, String Function(Donnees r) succes) async {
    // Autre contenu que l'essai précédent : c'est une autre demande.
    if (_dernierEnvoi != null && _dernierEnvoi != '$donnees') _demande = const Uuid().v4();
    _dernierEnvoi = '$donnees';
    setState(() => envoi = true);
    unawaited(HapticFeedback.mediumImpact());
    Donnees? r;
    final ok = await _agir(context, () async {
      r = await ref.read(accesBureauProvider)!.agir(action, {...donnees, 'demande': _demande});
    });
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
    c.text = '${((int.tryParse(c.text) ?? 0) + d).clamp(min, max)}';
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
          inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(6)],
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
    final q = int.tryParse(_q.text) ?? 0;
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
            decoration: InputDecoration(labelText: l.machine),
            items: [
              for (final m in _machines)
                DropdownMenuItem(
                  value: m['id'] as String,
                  child: Text('${m['nom']} · ${m['type']}', overflow: TextOverflow.ellipsis),
                ),
            ],
            onChanged: (v) => setState(() {
              _machine = v;
              _ouvrier = _seul();
            }),
          ),
          const SizedBox(height: 14),
          Text(l.ouvrier, style: const TextStyle(fontWeight: FontWeight.w700)),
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

class _FeuilleAchat extends ConsumerStatefulWidget {
  const _FeuilleAchat(this.p, this.d);
  final Donnees p, d;
  @override
  ConsumerState<_FeuilleAchat> createState() => _FeuilleAchatState();
}

class _FeuilleAchatState extends ConsumerState<_FeuilleAchat> with _Feuille {
  final _q = TextEditingController();
  String _fournisseur = '';
  String _unite = 'kg';
  @override
  void dispose() {
    _q.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final q = double.tryParse(_q.text.replaceAll(',', '.')) ?? 0;
    final connus = [for (final f in widget.d['fournisseurs'] as List? ?? const []) '$f'];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _TitreFeuille(l.telConfirmerAchat, widget.p),
        TextField(
          key: const Key('tel-quantite-achat'),
          controller: _q,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: [FilteringTextInputFormatter.allow(RegExp('[0-9.,]')), LengthLimitingTextInputFormatter(10)],
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
          decoration: InputDecoration(labelText: l.quantiteAchetee),
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 12),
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
          l.telConfirmerAchat,
          Icons.check,
          q <= 0
              ? null
              : () => envoyer('acheter', {
                  'piece': widget.p['id'],
                  'quantite': q,
                  'unite': _unite,
                  'fournisseur': _fournisseur.trim().isEmpty ? null : _fournisseur.trim(),
                }, (_) => l.telAchatFait),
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
    final controlee = int.tryParse(_controlee.text) ?? 0, rejet = int.tryParse(_rejetee.text) ?? 0;
    void maj() => setState(() {});
    final valable =
        controlee > 0 &&
        controlee <= (widget.p['quantite'] as int) &&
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
        _Quantite(c: _controlee, libelle: l.quantiteControlee, min: 1, max: widget.p['quantite'] as int, onChange: maj),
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
              : () => envoyer('controler', {
                  'piece': widget.p['id'],
                  'controlee': controlee,
                  'rejetee': rejet,
                  'motif': rejet > 0 ? _motif : null,
                  'texte': rejet > 0 ? _texte.text.trim() : null,
                  'mode': widget.p['mode'],
                  'rebut': rejet > 0 && _sort != _Sort.retouche,
                  'refaire': rejet > 0 && _sort == _Sort.refaire,
                  'photo': rejet > 0 ? _photo : null,
                }, (_) => rejet == 0 ? l.controleConforme : (_sort == _Sort.retouche ? l.controleRejete : l.controleRebut(rejet))),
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
        if ((int.tryParse(e.value.text) ?? 0) > 0) e.key: int.parse(e.value.text),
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
