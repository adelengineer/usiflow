import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../data/repositories/atelier_repository.dart';
import '../../data/repositories/machines_repository.dart';
import '../../data/repositories/tableau_de_bord_repository.dart';
import '../../core/util/delais.dart';
import '../../domain/etapes.dart';
import '../../l10n/l10n.dart';
import '../../providers.dart';
import '../commun/cible.dart';
import '../commun/disposition.dart';
import '../commun/filtres.dart';
import '../commun/widgets.dart';
import '../impression/impression.dart';
import '../settings/machines_tab.dart';
import '../shell/sections.dart';
import 'aller_a.dart';
import 'atelier_actions.dart';
import 'commun_production.dart';
import 'machine_en_direct.dart';
import 'messages_atelier.dart';
import 'etapes_pages.dart';
import 'pointage_bureau.dart';
import '../commun/saisie_nombres.dart';

final aAffecterProvider = StreamProvider<List<PieceAAffecter>>((ref) => ref.watch(atelierRepoProvider).surveillerAAffecter());
final filesMachinesProvider = StreamProvider<List<FileMachine>>((ref) => ref.watch(atelierRepoProvider).surveillerFiles());
final fichesEnAttenteProvider = StreamProvider<Set<String>>((ref) => ref.watch(atelierRepoProvider).surveillerFichesEnAttente());

final _compteursBruts = StreamProvider<CompteursAFaire>((ref) => ref.watch(tableauDeBordRepoProvider).surveillerCompteurs());

/// Compteurs de « À faire » et des badges du menu. « À affecter » = exactement le nombre
/// de lignes de la liste d'Affectation (avant : 12 dans le menu, 97 dans la liste).
final compteursAFaireProvider = Provider<AsyncValue<CompteursAFaire>>((ref) {
  final c = ref.watch(_compteursBruts);
  final liste = ref.watch(aAffecterProvider).value;
  if (liste == null) return c;
  return c.whenData((x) => x.avecListe(aAffecter: liste.length, rejetees: liste.where((p) => p.rejetee).length));
});

// ======================================================================= Affectation
/// Affectation (maquette) : à gauche les pièces à affecter, à droite la file de chaque machine.
class AffectationPage extends ConsumerStatefulWidget {
  const AffectationPage({super.key, this.rejeteesSeulement = false});
  final bool rejeteesSeulement;

  @override
  ConsumerState<AffectationPage> createState() => _AffectationPageState();
}

class _AffectationPageState extends ConsumerState<AffectationPage> {
  /// Parties repliées de la liste.
  final _pliees = <String>{};
  FiltreListe? _filtreVu;
  int? _jetonCible;

  String get _cle => widget.rejeteesSeulement ? 'rejetees' : 'affectation';
  Section get _section => widget.rejeteesSeulement ? Section.notifications : Section.affectation;

  void _filtrer(FiltreListe f) => ref.read(filtresEtapesProvider.notifier).definir(_cle, f);

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final aAffecter = ref.watch(aAffecterProvider);
    final files = widget.rejeteesSeulement ? const <FileMachine>[] : ref.watch(filesMachinesProvider).value;
    final filtre = ref.watch(filtresEtapesProvider)[_cle] ?? FiltreListe.vide;
    final cible = ciblePour(ref.watch(cibleProvider), _section);
    if (cible != null && cible.jeton != _jetonCible) {
      // « Aller à la pièce » : aucun filtre ne doit la cacher.
      _jetonCible = cible.jeton;
      _pliees.clear();
      if (filtre.actif) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _filtrer(FiltreListe.vide);
        });
      }
    }
    final maintenant = ref.watch(horlogeProvider).maintenant();
    final machineChoisie = files?.where((f) => f.machine.id == filtre.machineId).firstOrNull?.machine;
    bool pieceVisible(PieceAAffecter p) =>
        (filtre.clientId == null || p.clientId == filtre.clientId) &&
        (!filtre.enRetard || delaiDepasse(p.delai, maintenant)) &&
        // Machine choisie : les pièces qui peuvent y aller (même type, ou type pas précisé).
        (machineChoisie == null || p.typeMachine == null || p.typeMachine == machineChoisie.type) &&
        filtre.contient([
          p.piece.numero,
          p.piece.designation,
          p.piece.reference,
          nomClient(context, p.societe),
          libelleOperation(l, p),
          p.typeMachine,
        ]);
    bool travailVisible(TravailEnFile t) =>
        (filtre.clientId == null || t.clientId == filtre.clientId) &&
        (!filtre.enRetard || delaiDepasse(t.delai, maintenant)) &&
        filtre.contient([
          t.numero,
          t.designation,
          t.reference,
          nomClient(context, t.societe),
          nomOperation(l, t.operation),
          t.machineNom,
          t.ouvrierNom,
        ]);

    final tout = aAffecter.value ?? const <PieceAAffecter>[];
    final barre = Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: BarreFiltres(
        cleChamp: const Key('affectation-recherche'),
        filtre: filtre,
        onChange: _filtrer,
        aide: l.rechercherTravail,
        clients: {
          for (final p in tout)
            if (!widget.rejeteesSeulement || p.rejetee) p.clientId: p.societe,
          for (final f in files ?? const <FileMachine>[])
            for (final t in f.travaux) t.clientId: t.societe,
        },
        machines: {for (final f in files ?? const <FileMachine>[]) f.machine.id: f.machine.nom},
      ),
    );
    final gauche = Card(
      child: aAffecter.when(
        skipLoadingOnReload: true,
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Bandeau.erreur(l.erreurInattendue('$e')),
        data: (tout) {
          final base = widget.rejeteesSeulement ? tout.where((p) => p.rejetee).toList() : tout;
          final visibles = filtre.actif ? base.where(pieceVisible).toList() : base;
          // Deux parties : ce qui n'a pas encore de machine, puis l'opération suivante de pièces
          // déjà commencées (avant, on les croyait oubliées dans « À affecter »).
          final debut = widget.rejeteesSeulement ? visibles : visibles.where((p) => !operationSuivante(p)).toList();
          final suite = widget.rejeteesSeulement ? const <PieceAAffecter>[] : visibles.where(operationSuivante).toList();
          final pieces = [...debut, ...suite];
          // La pièce cherchée vient d'être affectée : on rend la liste entière.
          if (pieces.isNotEmpty) {
            _filtreVu = filtre;
          } else if (filtre.actif && identical(filtre, _filtreVu)) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) _filtrer(FiltreListe.vide);
            });
          }
          // Une seule partie : pas de titre en plus. Un clic sur un titre replie sa partie.
          final lignes = <(PieceAAffecter?, String?, String?)>[
            for (final (cle, texte, liste) in [
              ('section-a-affecter', l.sectionAAffecter, debut),
              ('section-suivantes', l.sectionOperationsSuivantes, suite),
            ])
              if (liste.isNotEmpty) ...[
                if (suite.isNotEmpty) (null, cle, '$texte (${liste.length})'),
                if (suite.isEmpty || !_pliees.contains(cle))
                  for (final p in liste) (p, null, null),
              ],
          ];
          final titre = widget.rejeteesSeulement ? l.piecesRejetees(base.length) : l.aAffecterTitre(base.length);
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
                child: Text(
                  filtre.actif ? '$titre · ${l.trouvees(pieces.length)}' : titre,
                  style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.bleuNuit),
                ),
              ),
              const Divider(),
              Expanded(
                child: pieces.isEmpty
                    ? (filtre.actif && base.isNotEmpty
                          ? AucunResultat(onEffacer: () => _filtrer(FiltreListe.vide))
                          : ListeVide(widget.rejeteesSeulement ? l.aucuneRejetee : l.rienAAffecter))
                    : ListeCiblable(
                        section: _section,
                        ids: [for (final e in lignes) e.$1?.piece.id ?? e.$2!],
                        itemBuilder: (context, i) {
                          final e = lignes[i];
                          return switch (e) {
                            (final PieceAAffecter p, _, _) => _CarteAAffecter(p: p),
                            (_, final String cle, final String texte) => InkWell(
                              key: Key(cle),
                              onTap: () => setState(() => _pliees.contains(cle) ? _pliees.remove(cle) : _pliees.add(cle)),
                              child: Container(
                                color: AppColors.neutreFond,
                                padding: const EdgeInsetsDirectional.only(start: 16, end: 12, top: 8, bottom: 8),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        texte,
                                        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: AppColors.bleuNuit),
                                      ),
                                    ),
                                    Icon(
                                      _pliees.contains(cle) ? Icons.expand_more : Icons.expand_less,
                                      size: 20,
                                      color: AppColors.bleuAcier,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            _ => const SizedBox.shrink(),
                          };
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
    if (widget.rejeteesSeulement) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          barre,
          Expanded(child: gauche),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        barre,
        Expanded(
          child: PanneauxRedimensionnables(
            cle: 'affectation.liste',
            premier: gauche,
            second: ref
                .watch(filesMachinesProvider)
                .when(
                  skipLoadingOnReload: true,
                  loading: () => const Center(child: CircularProgressIndicator()),
                  error: (e, _) => Bandeau.erreur(l.erreurInattendue('$e')),
                  data: (toutes) {
                    if (toutes.isEmpty) return ListeVide(l.aucuneMachine, icone: Icons.precision_manufacturing_outlined);
                    // Recherche : les machines où la pièce se trouve d'abord ; les autres
                    // restent là (on peut toujours y glisser une pièce de la liste).
                    final visibles = {
                      for (final f in toutes)
                        f.machine.id: filtre.actif ? {for (final t in f.travaux.where(travailVisible)) t.affectation.id} : null,
                    };
                    final fs = machineChoisie != null
                        ? [toutes.firstWhere((f) => f.machine.id == machineChoisie.id)]
                        : !filtre.actif
                        ? toutes
                        : [
                            ...toutes.where((f) => visibles[f.machine.id]!.isNotEmpty),
                            ...toutes.where((f) => visibles[f.machine.id]!.isEmpty),
                          ];
                    return DefilementHorizontal(
                      jeton: cible?.jeton,
                      montrer: cible == null ? null : fs.indexWhere((f) => f.machine.id == cible.machineId || f.machine.id == cible.id),
                      children: [
                        for (final f in fs)
                          Row(
                            key: ValueKey('colonne-${f.machine.id}'),
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              LigneCiblable(
                                section: _section,
                                ids: [f.machine.id],
                                child: _ColonneMachine(f: f, visibles: visibles[f.machine.id]),
                              ),
                              const PoigneeLargeur(
                                cle: 'affectation.colonne',
                                defaut: 300,
                                min: 220,
                                max: 520,
                                epaisseur: 10,
                                visible: false,
                              ),
                            ],
                          ),
                      ],
                    );
                  },
                ),
          ),
        ),
      ],
    );
  }
}

/// L'opération suivante (Op. 2, 3…) d'une pièce déjà commencée.
bool operationSuivante(PieceAAffecter p) => p.rang > 1 && !p.rejetee;

/// Ce que fait vraiment le bouton : « Affecter », « Affecter Op. 2 », « Affecter le reste (15) ».
String libelleAffecter(AppLocalizations l, PieceAAffecter p) {
  final op = operationSuivante(p);
  if (p.partielle) return op ? l.affecterOpReste('${p.rang}', p.reste) : l.affecterReste(p.reste);
  return op ? l.affecterOp(p.rang) : l.affecter;
}

class _CarteAAffecter extends ConsumerWidget {
  const _CarteAAffecter({required this.p});
  final PieceAAffecter p;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final numero = p.piece.numero ?? '—';
    // Une pièce peut avoir deux lignes (Op.10 reste + Op.20 en flux) : clés distinctes.
    final suffixe = p.premiere ? p.piece.id : '${p.piece.id}-${p.operationId}';
    final tuile = ListTile(
      key: Key('a-affecter-$suffixe'),
      onTap: () => ouvrirFicheParId(context, ref, p.piece.id),
      title: Wrap(
        spacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          // Jamais coupé en deux lignes (« …03610-0 / 1 »).
          TexteAjuste(
            numero,
            style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.bleuNuit),
          ),
          Text(p.piece.designation, style: const TextStyle(fontWeight: FontWeight.w600)),
          Text(
            p.partielle
                ? l.resteAAffecter(p.reste, p.quantiteVisee)
                : (p.rejetee && p.rejetQuantite > 0 ? l.aRetoucherSur(p.rejetQuantite, p.piece.quantite) : '× ${p.piece.quantite}'),
            style: TextStyle(
              color: p.rejetee ? AppColors.statutRejete : AppColors.texteSecondaire,
              fontWeight: p.rejetee ? FontWeight.w600 : null,
            ),
          ),
        ],
      ),
      subtitle: Padding(
        padding: const EdgeInsets.only(top: 4),
        child: Wrap(
          spacing: 8,
          runSpacing: 4,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(nomClient(context, p.societe), style: const TextStyle(fontSize: 12)),
            if (p.rejetee) Etiquette(l.rejetee, fond: AppColors.statutRejeteFond, couleur: AppColors.statutRejete),
            if (p.enFlux)
              Etiquette(
                l.enFluxPretes(p.pretesPrecedente!, p.quantiteVisee, p.operationPrecedente ?? ''),
                icone: Icons.double_arrow,
                fond: AppColors.succesFond,
                couleur: AppColors.vert,
              ),
            if (p.partielle && p.affectationsActives > 0)
              Etiquette(l.dejaSurMachines(p.affectationsActives), icone: Icons.call_split, couleur: AppColors.bleuAcier),
            if (p.piece.quantiteLancee != null && !p.rejetee)
              Etiquette(
                l.lanceePartiellement(p.piece.quantiteLancee!, p.piece.quantite),
                icone: Icons.hourglass_bottom,
                couleur: AppColors.orange,
              ),
            if (p.rejetee && motifRejet(l, p) != null)
              Text(motifRejet(l, p)!, style: const TextStyle(fontSize: 12, color: AppColors.statutRejete)),
            if (p.piece.priorite != 'normale') EtiquettePriorite(p.piece.priorite),
            Text(libelleOperation(l, p), style: const TextStyle(fontSize: 12)),
            if (p.typeMachine != null)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.precision_manufacturing_outlined, size: 14, color: AppColors.texteSecondaire),
                  const SizedBox(width: 3),
                  Flexible(
                    child: Text(p.typeMachine!, style: const TextStyle(fontSize: 12, color: AppColors.texteSecondaire)),
                  ),
                ],
              ),
            TexteDelai(p.delai),
          ],
        ),
      ),
      trailing: FilledButton.tonal(
        key: Key('affecter-$suffixe'),
        onPressed: () => showDialog<void>(
          context: context,
          builder: (_) => AffecterDialog(p: p),
        ),
        child: Text(libelleAffecter(l, p)),
      ),
    );
    // Glisser la pièce sur la file d'une machine = affecter à cette machine.
    return Draggable<PieceAAffecter>(
      data: p,
      dragAnchorStrategy: pointerDragAnchorStrategy,
      feedback: Material(
        elevation: 8,
        borderRadius: BorderRadius.circular(AppSizes.rayonCarte),
        color: AppColors.bleuNuit,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Text(
            '$numero · ${p.piece.designation}',
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
          ),
        ),
      ),
      childWhenDragging: Opacity(opacity: 0.4, child: tuile),
      child: MouseRegion(cursor: SystemMouseCursors.grab, child: tuile),
    );
  }
}

/// Motif du dernier rejet (liste, sinon texte libre).
String? motifRejet(AppLocalizations l, PieceAAffecter p) {
  final base =
      p.rejetMotifLibelle ?? (p.rejetMotifCode == null ? null : (LibellesMetier(l).motifCode(p.rejetMotifCode!) ?? p.rejetMotifCode));
  final t = p.rejetTexte?.trim();
  if (base == null) return t == null || t.isEmpty ? null : t;
  return t == null || t.isEmpty ? base : '$base — $t';
}

/// « Op. 1/2 · Tournage » quand la gamme a plusieurs opérations.
String libelleOperation(AppLocalizations l, PieceAAffecter p) {
  final nom = nomOperation(l, p.operation);
  return p.nbOperations > 1 ? l.operationNumero(p.rang, p.nbOperations, nom) : nom;
}

/// Une machine déjà choisie dans un partage (avant validation).
class _LignePartage {
  _LignePartage(this.machine, this.ouvrier, this.quantite);
  final MachineDetail machine;
  final String ouvrier;
  int quantite;
}

/// Affecter : machine (en service), ouvrier habilité sur cette machine, quantité, « en premier ».
/// « + une autre machine » : la même opération partagée sur plusieurs machines en même temps.
class AffecterDialog extends ConsumerStatefulWidget {
  const AffecterDialog({super.key, required this.p, this.machineInitiale});
  final PieceAAffecter p;

  /// Machine déjà choisie (pièce glissée sur la file d'une machine).
  final String? machineInitiale;

  @override
  ConsumerState<AffecterDialog> createState() => _AffecterDialogState();
}

class _AffecterDialogState extends ConsumerState<AffecterDialog> {
  String? _machine;
  String? _ouvrier;
  bool _enPremier = false;
  final _lignes = <_LignePartage>[];

  /// Quantité sans machine à l'ouverture (toute la pièce, ou ce qui reste d'un partage).
  int get _reste => widget.p.reste > 0 ? widget.p.reste : widget.p.quantiteVisee.clamp(1, 1 << 31);
  int get _dejaPartage => _lignes.fold(0, (t, x) => t + x.quantite);
  late final _qte = TextEditingController(text: '$_reste');

  @override
  void initState() {
    super.initState();
    _enPremier = widget.p.piece.priorite == 'urgente' || widget.p.rejetee;
    _machine = widget.machineInitiale;
  }

  @override
  void dispose() {
    _qte.dispose();
    super.dispose();
  }

  /// Ajoute la machine en cours de choix au partage ; le champ quantité propose le reste.
  void _ajouterLigne(MachineDetail m) {
    final q = lireEntier(_qte.text) ?? 0;
    setState(() {
      _lignes.add(_LignePartage(m, _ouvrier!, q));
      _machine = null;
      _ouvrier = null;
      _qte.text = '${(_reste - _dejaPartage).clamp(0, _reste)}';
    });
  }

  /// Partage également le reste entre les machines choisies (+ celle en cours de choix).
  void _egaliser() {
    final enCours = _machine != null && _ouvrier != null;
    final parts = AtelierRepository.partagerEgal(_reste, _lignes.length + (enCours ? 1 : 0));
    setState(() {
      for (var i = 0; i < _lignes.length; i++) {
        _lignes[i].quantite = parts[i];
      }
      if (enCours) _qte.text = '${parts.last}';
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final toutes = ref.watch(machinesActivesProvider).value ?? const <MachineDetail>[];
    final type = widget.p.typeMachine;
    final dejaChoisies = {for (final x in _lignes) x.machine.machine.id};
    // Les machines du type demandé par la gamme d'abord.
    final machines = [...toutes]
      ..sort((a, b) {
        final ta = a.machine.type == type ? 0 : 1;
        final tb = b.machine.type == type ? 0 : 1;
        return ta != tb ? ta - tb : a.machine.nom.compareTo(b.machine.nom);
      });
    final choisie = machines.where((m) => m.machine.id == _machine).firstOrNull;
    final ouvriers = choisie?.ouvriers ?? const [];
    // Machines du type demandé d'abord ; les autres repliées (sauf si aucune du bon type
    // ou si la machine choisie en fait partie).
    final duType = type == null ? machines : machines.where((m) => m.machine.type == type).toList();
    final autres = type == null ? const <MachineDetail>[] : machines.where((m) => m.machine.type != type).toList();
    final autresOuvertes = duType.isEmpty || autres.any((m) => m.machine.id == _machine);
    final qteCourante = lireEntier(_qte.text) ?? 0;
    final courantComplet = _machine != null && _ouvrier != null && qteCourante > 0;
    final total = _dejaPartage + (courantComplet ? qteCourante : 0);
    final depasse = total > _reste;
    final lignesValides = _lignes.every((x) => x.quantite > 0);
    final peutValider = !depasse && lignesValides && (courantComplet || (_lignes.isNotEmpty && _machine == null));
    final peutAjouter = choisie != null && _ouvrier != null && qteCourante > 0 && _dejaPartage + qteCourante < _reste;
    Widget puces(List<MachineDetail> liste) => Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final m in liste)
          ChoiceChip(
            key: Key('choix-machine-${m.machine.id}'),
            showCheckmark: false, // la coche se dessinait par-dessus l'icône
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppSizes.rayonCarte)),
            // Même largeur pour toutes : deux colonnes alignées.
            label: SizedBox(
              width: 236,
              child: MachineEtOuvriers(
                machine: m.machine.nom,
                ouvriers: [for (final u in m.ouvriers) u.nom],
                icone: m.enPanne ? Icons.build_circle : Icons.precision_manufacturing_outlined,
                couleurIcone: m.enPanne ? AppColors.rouge : (m.machine.type == type ? AppColors.vert : AppColors.bleuNuit),
              ),
            ),
            selected: _machine == m.machine.id,
            onSelected: m.enPanne || dejaChoisies.contains(m.machine.id)
                ? null
                : (v) => setState(() {
                    _machine = v ? m.machine.id : null;
                    _ouvrier = m.ouvriers.length == 1 ? m.ouvriers.first.id : null;
                  }),
          ),
      ],
    );
    final hauteurMax = MediaQuery.sizeOf(context).height * 0.62;
    return CallbackShortcuts(
      bindings: {const SingleActivator(LogicalKeyboardKey.escape): () => Navigator.of(context).maybePop()},
      child: Focus(
        autofocus: true,
        child: AlertDialog(
          scrollable: false,
          title: Text('${l.affecter} · ${widget.p.piece.numero ?? ''} ${widget.p.piece.designation}'),
          content: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: 560, minWidth: 520, maxHeight: hauteurMax),
            child: SingleChildScrollView(
              key: const Key('affecter-defilement'),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(libelleOperation(l, widget.p), style: const TextStyle(fontWeight: FontWeight.w600)),
                  if (widget.p.enFlux)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Bandeau(
                        '${l.enFluxPretes(widget.p.pretesPrecedente!, widget.p.quantiteVisee, widget.p.operationPrecedente ?? '')}\n${l.enFluxAide}',
                        icone: Icons.double_arrow,
                      ),
                    ),
                  if (widget.p.nbOperations > widget.p.rang)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(l.operationsSuivantesAide, style: const TextStyle(fontSize: 12, color: AppColors.texteSecondaire)),
                    ),
                  if (widget.p.partielle)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Bandeau(
                        [
                          if (widget.p.affectationsActives > 0) l.dejaSurMachines(widget.p.affectationsActives),
                          l.resteAAffecter(widget.p.reste, widget.p.quantiteVisee),
                        ].join(' · '),
                      ),
                    ),
                  if (_lignes.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    for (final (i, x) in _lignes.indexed)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Row(
                          children: [
                            Expanded(
                              child: MachineEtOuvriers(
                                machine: x.machine.machine.nom,
                                ouvriers: [for (final u in x.machine.ouvriers.where((u) => u.id == x.ouvrier)) u.nom],
                              ),
                            ),
                            Text(
                              '× ${x.quantite}',
                              key: Key('ligne-partage-$i'),
                              style: const TextStyle(fontWeight: FontWeight.w700, fontFamily: AppFonts.latin),
                            ),
                            IconButton(
                              key: Key('ligne-partage-retirer-$i'),
                              tooltip: l.retirerLigne,
                              visualDensity: VisualDensity.compact,
                              icon: const Icon(Icons.close, size: 18),
                              onPressed: () => setState(() {
                                _lignes.removeAt(i);
                                if (_machine == null) _qte.text = '${(_reste - _dejaPartage).clamp(0, _reste)}';
                              }),
                            ),
                          ],
                        ),
                      ),
                    const Divider(),
                  ],
                  const SizedBox(height: 12),
                  Text(
                    type == null ? l.machine : '${l.machine} · $type',
                    style: const TextStyle(fontSize: 12, color: AppColors.texteSecondaire),
                  ),
                  const SizedBox(height: 6),
                  if (machines.isEmpty) Bandeau.alerte(l.aucuneMachine),
                  if (duType.isNotEmpty) puces(duType),
                  if (autres.isNotEmpty)
                    Theme(
                      data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
                      child: ExpansionTile(
                        key: Key('affecter-autres-machines-$autresOuvertes'),
                        initiallyExpanded: autresOuvertes,
                        tilePadding: EdgeInsets.zero,
                        childrenPadding: const EdgeInsets.only(bottom: 8),
                        title: Text(l.autresMachines(autres.length), style: const TextStyle(fontSize: 13)),
                        children: [Align(alignment: AlignmentDirectional.centerStart, child: puces(autres))],
                      ),
                    ),
                  const SizedBox(height: 14),
                  // Bouton encore éteint : dire ce qui manque.
                  if (choisie != null && _ouvrier == null && ouvriers.isNotEmpty)
                    Text(
                      l.telChoisirOuvrier,
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.orange),
                    )
                  else
                    Text(l.ouvrier, style: const TextStyle(fontSize: 12, color: AppColors.texteSecondaire)),
                  const SizedBox(height: 6),
                  if (choisie == null)
                    Text(
                      l.choisirMachineDabord,
                      style: const TextStyle(fontSize: 13, color: AppColors.texteSecondaire, fontStyle: FontStyle.italic),
                    ),
                  if (choisie != null && ouvriers.isEmpty) Bandeau.alerte(l.aucunOuvrierMachine),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final u in ouvriers)
                        ChoiceChip(
                          key: Key('choix-ouvrier-${u.id}'),
                          showCheckmark: false, // la coche se dessinait par-dessus l'icône
                          avatar: const Icon(Icons.person, size: 18, color: AppColors.ouvrier),
                          label: Text(u.nom),
                          selected: _ouvrier == u.id,
                          // Toucher l'ouvrier déjà choisi ne l'enlève pas : il en faut toujours un.
                          onSelected: (_) => setState(() => _ouvrier = u.id),
                        ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      SizedBox(
                        width: 140,
                        child: TextField(
                          key: const Key('affecter-quantite'),
                          controller: _qte,
                          inputFormatters: saisieEntier,
                          onChanged: (_) => setState(() {}),
                          decoration: InputDecoration(
                            labelText: l.quantite,
                            helperMaxLines: 2,
                            helperText: l.resteAAffecter(_reste - _dejaPartage, _reste),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: CheckboxListTile(
                          key: const Key('affecter-en-premier'),
                          value: _enPremier,
                          onChanged: (v) => setState(() => _enPremier = v ?? false),
                          title: Text(l.enPremier),
                          subtitle: Text(l.enPremierAide, style: const TextStyle(fontSize: 12)),
                          controlAffinity: ListTileControlAffinity.leading,
                          contentPadding: EdgeInsets.zero,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  // Partage : la même opération sur plusieurs machines en même temps.
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      OutlinedButton.icon(
                        key: const Key('affecter-ajouter-machine'),
                        onPressed: peutAjouter ? () => _ajouterLigne(choisie) : null,
                        icon: const Icon(Icons.add, size: 18),
                        label: Text(l.partagerAutreMachine),
                      ),
                      if (_lignes.isNotEmpty)
                        TextButton.icon(
                          key: const Key('affecter-egaliser'),
                          onPressed: _egaliser,
                          icon: const Icon(Icons.balance, size: 18),
                          label: Text(l.partagerEgal),
                        ),
                    ],
                  ),
                  if (_lignes.isEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(l.partagerAide, style: const TextStyle(fontSize: 12, color: AppColors.texteSecondaire)),
                    )
                  else ...[
                    const SizedBox(height: 8),
                    Text(
                      l.totalPartage(total, _reste),
                      key: const Key('affecter-total'),
                      style: TextStyle(fontWeight: FontWeight.w700, color: depasse ? AppColors.rouge : AppColors.bleuNuit),
                    ),
                    if (depasse)
                      Text(l.erreurQuantiteSansMachine, style: const TextStyle(fontSize: 12, color: AppColors.rouge))
                    else if (total < _reste)
                      Text(l.resteEnAttente(_reste - total), style: const TextStyle(fontSize: 12, color: AppColors.texteSecondaire)),
                  ],
                ],
              ),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l.actionAnnuler)),
            FilledButton(
              key: const Key('affecter-valider'),
              onPressed: !peutValider
                  ? null
                  : () async {
                      final lignes = [
                        for (final x in _lignes)
                          LigneAffectation(machineId: x.machine.machine.id, ouvrierId: x.ouvrier, quantite: x.quantite),
                        if (courantComplet) LigneAffectation(machineId: _machine!, ouvrierId: _ouvrier!, quantite: qteCourante),
                      ];
                      final repo = ref.read(atelierRepoProvider);
                      final acteur = ref.read(acteurProvider);
                      var ids = <String>[];
                      final ok = await executer(
                        context,
                        () async => ids = lignes.length == 1
                            ? [
                                await repo.affecter(
                                  pieceId: widget.p.piece.id,
                                  operationId: widget.p.operationId,
                                  machineId: lignes.first.machineId,
                                  ouvrierId: lignes.first.ouvrierId,
                                  quantite: lignes.first.quantite,
                                  enPremier: _enPremier,
                                  acteur: acteur,
                                ),
                              ]
                            : await repo.affecterPlusieurs(
                                pieceId: widget.p.piece.id,
                                operationId: widget.p.operationId,
                                lignes: lignes,
                                enPremier: _enPremier,
                                acteur: acteur,
                              ),
                        succes: l.affectationFaite,
                      );
                      if (!ok || !context.mounted) return;
                      // « Fiche papier par défaut » : l'impression s'ouvre tout de suite.
                      final papier = {
                        for (final m in machines)
                          for (final u in m.ouvriers)
                            if (u.fichePapierDefaut) u.id,
                      };
                      final avecPapier = [
                        for (final (i, x) in lignes.indexed)
                          if (papier.contains(x.ouvrierId)) ids[i],
                      ];
                      Navigator.of(context).pop();
                      if (avecPapier.isNotEmpty) {
                        final files = await repo.surveillerFiles().first;
                        final t = [for (final f in files) ...f.travaux].where((x) => avecPapier.contains(x.affectation.id)).toList();
                        if (context.mounted) await imprimerFiches(context, ref, t);
                      }
                    },
              child: Text(l.affecter),
            ),
          ],
        ),
      ),
    );
  }
}

class _ColonneMachine extends ConsumerStatefulWidget {
  const _ColonneMachine({required this.f, this.visibles});
  final FileMachine f;

  /// Travaux (affectations) retenus par la recherche ; null : tous.
  final Set<String>? visibles;

  @override
  ConsumerState<_ColonneMachine> createState() => _ColonneMachineState();
}

class _ColonneMachineState extends ConsumerState<_ColonneMachine> {
  final _guide = GuideListe();

  @override
  void dispose() {
    _guide.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final f = widget.f;
    // Position réelle dans la file gardée même quand la recherche cache des lignes.
    final lignes = [
      for (final (i, t) in f.travaux.indexed)
        if (widget.visibles?.contains(t.affectation.id) ?? true) (rang: i + 1, t: t),
    ];
    final cible = ciblePour(ref.watch(cibleProvider), Section.affectation);
    final vise = cible == null ? -1 : lignes.indexWhere((x) => x.t.pieceId == cible.id);
    _guide.guider(cible, vise, lignes.length);
    final panne = f.machine.statut == MachinesRepository.statutEnPanne;
    final (:etat, :travail) = etatMachine(f);
    final habilites =
        (ref.watch(machinesActivesProvider).value ?? const <MachineDetail>[])
            .where((m) => m.machine.id == f.machine.id)
            .firstOrNull
            ?.ouvriers ??
        const [];
    final repo = ref.read(atelierRepoProvider);
    final acteur = ref.read(acteurProvider);
    return DragTarget<PieceAAffecter>(
      onWillAcceptWithDetails: (_) => !panne,
      onAcceptWithDetails: (d) => showDialog<void>(
        context: context,
        builder: (_) => AffecterDialog(p: d.data, machineInitiale: f.machine.id),
      ),
      builder: (context, candidats, _) => AnimatedScale(
        scale: candidats.isNotEmpty ? 1.03 : 1,
        duration: const Duration(milliseconds: 150),
        child: SizedBox(
          width: largeurDisposition(ref, 'affectation.colonne', defaut: 300, min: 220, max: 520),
          child: Card(
            key: Key('file-${f.machine.id}'),
            shape: candidats.isNotEmpty
                ? RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppSizes.rayonCarte),
                    side: const BorderSide(color: AppColors.bleuAcier, width: 2),
                  )
                : null,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 400),
                  padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
                  decoration: BoxDecoration(
                    color: fondEtatMachine(etat),
                    border: Border(top: BorderSide(color: couleurEtatMachine(etat), width: 4)),
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(AppSizes.rayonCarte)),
                  ),
                  child: Row(
                    children: [
                      Icon(panne ? Icons.build_circle : Icons.precision_manufacturing, color: panne ? AppColors.rouge : AppColors.bleuNuit),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              f.machine.nom,
                              style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.bleuNuit),
                            ),
                            Text(f.machine.type, style: const TextStyle(fontSize: 12, color: AppColors.texteSecondaire)),
                            const SizedBox(height: 2),
                            NomsOuvriers(key: Key('ouvriers-${f.machine.id}'), [
                              for (final u in habilites) u.nom,
                            ], actif: travail?.ouvrierNom),
                            const SizedBox(height: 4),
                            EtatMachineEnDirect(f: f, colonne: true),
                          ],
                        ),
                      ),
                      if (f.travaux.any((t) => t.dernierPointage == null))
                        IconButton(
                          key: Key('deplacer-file-${f.machine.id}'),
                          tooltip: l.deplacerFile,
                          visualDensity: VisualDensity.compact,
                          onPressed: () => deplacerFileMachine(context, f),
                          icon: const Icon(Icons.drive_file_move_outline, size: 20),
                        ),
                      if (f.travaux.isNotEmpty)
                        IconButton(
                          tooltip: l.imprimerFiles,
                          visualDensity: VisualDensity.compact,
                          onPressed: () => imprimerFiches(context, ref, f.travaux),
                          icon: const Icon(Icons.print_outlined, size: 20),
                        ),
                      Pastille(f.travaux.length),
                    ],
                  ),
                ),
                Expanded(
                  child: f.travaux.isEmpty
                      ? ListeVide(l.fileVide, icone: Icons.hourglass_empty)
                      : lignes.isEmpty
                      ? ListeVide(l.aucunDansCetteFile, icone: Icons.search_off)
                      : ReorderableListView.builder(
                          scrollController: _guide.controleur,
                          padding: const EdgeInsets.only(top: 4, bottom: 76),
                          buildDefaultDragHandles: false,
                          itemCount: lignes.length,
                          onReorderItem: (ancien, nouveau) {
                            if (nouveau == ancien) return;
                            // Avec une recherche, on se place par rapport à la ligne visible visée.
                            final pas = lignes[nouveau].rang - lignes[ancien].rang;
                            executer(context, () => repo.deplacer(lignes[ancien].t.affectation.id, pas, acteur: acteur));
                          },
                          itemBuilder: (context, i) {
                            _guide.note(i);
                            final t = lignes[i].t;
                            final (etat, couleur) = t.enCours
                                ? (l.enCours, AppColors.vert)
                                : t.enPause
                                ? (l.enPause, AppColors.orange)
                                : (l.enFile, AppColors.texteSecondaire);
                            return ReorderableDragStartListener(
                              key: Key('travail-${t.affectation.id}'),
                              index: i,
                              child: LigneCiblable(
                                key: i == vise ? _guide.cle : null,
                                section: Section.affectation,
                                ids: [t.pieceId],
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.stretch,
                                  children: [
                                    ListTile(
                                      dense: true,
                                      onTap: () => ouvrirFicheParId(context, ref, t.pieceId),
                                      mouseCursor: SystemMouseCursors.grab,
                                      leading: CircleAvatar(
                                        radius: 13,
                                        backgroundColor: couleur.withValues(alpha: 0.15),
                                        child: Text(
                                          '${lignes[i].rang}',
                                          style: TextStyle(fontSize: 12, color: couleur, fontWeight: FontWeight.w700),
                                        ),
                                      ),
                                      // Numéro puis désignation sur sa propre ligne (pas de « · » orphelin en début de ligne).
                                      title: Text.rich(
                                        TextSpan(
                                          children: [
                                            TextSpan(
                                              text: t.numero,
                                              style: const TextStyle(
                                                fontWeight: FontWeight.w700,
                                                color: AppColors.bleuNuit,
                                                fontFamily: AppFonts.latin,
                                              ),
                                            ),
                                            TextSpan(text: '\n${t.designation}'),
                                          ],
                                        ),
                                        style: const TextStyle(fontWeight: FontWeight.w600),
                                      ),
                                      subtitle: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(nomClient(context, t.societe), style: const TextStyle(fontSize: 12)),
                                          if (t.ouvrierNom != null) NomsOuvriers([t.ouvrierNom!]),
                                          Text(
                                            '${nomOperation(l, t.operation)} · × ${t.affectation.quantite}'
                                            '${!t.affectation.retouche && t.affectation.quantite < t.quantiteCommande ? ' / ${t.quantiteCommande}' : ''}\n$etat'
                                            '${t.pretesPrecedente != null ? ' · ${l.enFluxPretes(t.pretesPrecedente!, t.quantiteCommande, t.operationPrecedente ?? '')}' : ''}'
                                            '${t.pretesSignalees != null ? ' · ${l.pretesSignalees(t.pretesSignalees!)}' : ''}'
                                            '${t.affectation.retouche ? ' · ${l.retouche}' : ''}',
                                            style: TextStyle(fontSize: 12, color: couleur == AppColors.texteSecondaire ? null : couleur),
                                          ),
                                          const SizedBox(height: 2),
                                          TexteDelai(t.delai),
                                        ],
                                      ),
                                      isThreeLine: true,
                                      trailing: PopupMenuButton<String>(
                                        key: Key('menu-travail-${t.affectation.id}'),
                                        onSelected: (a) => executer(context, () async {
                                          switch (a) {
                                            case 'fiche':
                                              if (context.mounted) await ouvrirFicheParId(context, ref, t.pieceId);
                                            case 'premiere':
                                              await repo.premierePrete(t.affectation.id, acteur: acteur);
                                            case 'premier':
                                              await repo.mettreEnPremier(t.affectation.id, acteur: acteur);
                                            case 'monter':
                                              await repo.deplacer(t.affectation.id, -1, acteur: acteur);
                                            case 'descendre':
                                              await repo.deplacer(t.affectation.id, 1, acteur: acteur);
                                            case 'retirer':
                                              await repo.retirer(t.affectation.id, acteur: acteur);
                                            case 'imprimer':
                                              if (context.mounted) await imprimerFiches(context, ref, [t]);
                                            case 'interrompre':
                                              if (context.mounted) await interrompreTravail(context, ref, t);
                                            case 'transferer':
                                              if (context.mounted) await transfererTravail(context, t);
                                            case 'pretes':
                                              final q = await demanderPretes(context, t);
                                              if (q != null) await repo.signalerPretes(t.affectation.id, quantite: q, acteur: acteur);
                                          }
                                        }),
                                        itemBuilder: (_) => [
                                          PopupMenuItem(value: 'fiche', child: Text(l.fichePieceTitre)),
                                          if (t.premiereAFaire && t.enCours)
                                            PopupMenuItem(value: 'premiere', child: Text(l.premierePreteBouton)),
                                          PopupMenuItem(value: 'imprimer', child: Text(l.imprimerFiche)),
                                          PopupMenuItem(value: 'premier', child: Text(l.enPremier)),
                                          PopupMenuItem(value: 'monter', child: Text(l.monter)),
                                          PopupMenuItem(value: 'descendre', child: Text(l.descendre)),
                                          PopupMenuItem(value: 'transferer', child: Text(l.transferer)),
                                          if (t.dernierPointage != null)
                                            PopupMenuItem(value: 'interrompre', child: Text(l.interrompreUrgence)),
                                          if (!t.enCours) PopupMenuItem(value: 'retirer', child: Text(l.retirerDeLaFile)),
                                          if (t.affectation.statut == 'en_cours' && t.aSuivante)
                                            PopupMenuItem(value: 'pretes', child: Text(l.pretesSuivanteBouton)),
                                        ],
                                      ),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.fromLTRB(14, 0, 14, 10),
                                      child: BoutonsPointage(t: t),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// PC : « X pièces faites, prêtes pour l'opération suivante » (pour un ouvrier sans téléphone).
Future<int?> demanderPretes(BuildContext context, TravailEnFile t) {
  final c = TextEditingController(text: '${t.pretesSignalees ?? 0}');
  return showDialog<int>(
    context: context,
    builder: (context) {
      final l = context.l10n;
      return AlertDialog(
        title: Text('${t.numero} · ${t.operation}'),
        content: SizedBox(
          width: 400,
          child: TextField(
            key: const Key('pretes-quantite'),
            controller: c,
            autofocus: true,
            inputFormatters: saisieEntier,
            decoration: InputDecoration(labelText: l.combienPretes, helperText: '≤ ${t.affectation.quantite}', helperMaxLines: 2),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l.actionAnnuler)),
          FilledButton(
            key: const Key('pretes-valider'),
            onPressed: () => Navigator.of(context).pop(lireEntier(c.text)),
            child: Text(l.actionConfirmer),
          ),
        ],
      );
    },
  );
}

// ======================================================================= Notifications
/// Notifications du répartiteur : pièces rejetées au contrôle, à réaffecter.
/// En plus : les messages de l'atelier (problèmes signalés, 1ères pièces, rebuts machine…).
class NotificationsPage extends ConsumerWidget {
  const NotificationsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final n = ref.watch(messagesBureauProvider).value?.length ?? 0;
    return PanneauxRedimensionnables(
      cle: 'notifications.messages',
      premier: Card(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      l.messagesAtelier,
                      style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.bleuNuit),
                    ),
                  ),
                  Pastille(n),
                ],
              ),
            ),
            const Divider(),
            const Expanded(
              child: SingleChildScrollView(padding: EdgeInsets.all(12), child: MessagesAtelierBureau()),
            ),
          ],
        ),
      ),
      second: const AffectationPage(rejeteesSeulement: true),
    );
  }
}

// ======================================================================= Saisie fiche papier
/// Saisie des fiches suiveuses papier (Début / Fin / Quantité écrits par l'ouvrier)
/// et « Passer sans temps » (PC seulement, pièce marquée « temps non saisi »).
class SaisiePage extends ConsumerStatefulWidget {
  const SaisiePage({super.key});

  @override
  ConsumerState<SaisiePage> createState() => _SaisiePageState();
}

class _SaisiePageState extends ConsumerState<SaisiePage> {
  FiltreListe _filtre = FiltreListe.vide;

  /// Dernier filtre qui montrait au moins une ligne.
  FiltreListe? _filtreVu;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final files = ref.watch(filesMachinesProvider).value ?? const <FileMachine>[];
    final maintenant = ref.watch(horlogeProvider).maintenant();
    // Recherche : n°, pièce, client, opération, machine ou ouvrier (des centaines de travaux en file).
    final tous = [for (final f in files) ...f.travaux];
    final travaux = [
      for (final t in tous)
        if ((_filtre.clientId == null || t.clientId == _filtre.clientId) &&
            (_filtre.machineId == null || t.affectation.machineId == _filtre.machineId) &&
            (!_filtre.enRetard || delaiDepasse(t.delai, maintenant)) &&
            _filtre.contient([
              t.numero,
              t.designation,
              t.reference,
              nomClient(context, t.societe),
              t.operation,
              t.machineNom,
              t.ouvrierNom,
            ]))
          t,
    ];
    final enFabrication = ref.watch(piecesEtapeProvider(EtapeCode.fabrication.name)).value ?? const [];
    final fabrication = [
      for (final p in enFabrication)
        if ((_filtre.clientId == null || p.clientId == _filtre.clientId) &&
            (!_filtre.enRetard || delaiDepasse(p.delai, maintenant)) &&
            _filtre.contient([p.numero, p.piece.designation, p.piece.reference, nomClient(context, p.societe)]))
          p,
    ];
    if (travaux.isNotEmpty || fabrication.isNotEmpty) {
      _filtreVu = _filtre;
    } else if (_filtre.actif && identical(_filtre, _filtreVu)) {
      // Le travail cherché vient de se terminer : la liste entière revient (comme aux autres étapes).
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) setState(() => _filtre = FiltreListe.vide);
      });
    }
    final imprimees = ref.watch(fichesEnAttenteProvider).value ?? const <String>{};
    // Des centaines de lignes après un an : seules celles à l'écran sont construites.
    return CustomScrollView(
      slivers: [
        SliverList.list(
          children: [
            Text(l.aideSaisie, style: const TextStyle(fontSize: 12, color: AppColors.texteSecondaire)),
            const SizedBox(height: 12),
            BarreFiltres(
              cleChamp: const Key('saisie-recherche'),
              filtre: _filtre,
              onChange: (f) => setState(() => _filtre = f),
              aide: l.rechercherTravail,
              clients: {for (final t in tous) t.clientId: t.societe},
              machines: {for (final f in files) f.machine.id: f.machine.nom},
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Text(
                    l.fichesASaisir(travaux.length),
                    style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.bleuNuit),
                  ),
                ),
                OutlinedButton.icon(
                  key: const Key('imprimer-toutes'),
                  onPressed: travaux.isEmpty
                      ? null
                      : () => imprimerFiches(context, ref, [
                          for (final t in travaux)
                            if (!t.enCours && !t.enPause) t,
                        ]),
                  icon: const Icon(Icons.print_outlined),
                  label: Text(l.imprimerToutes),
                ),
              ],
            ),
            const SizedBox(height: 6),
          ],
        ),
        if (travaux.isEmpty)
          SliverToBoxAdapter(
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: _filtre.actif && tous.isNotEmpty
                    ? AucunResultat(onEffacer: () => setState(() => _filtre = FiltreListe.vide))
                    : ListeVide(l.aucuneFiche),
              ),
            ),
          )
        else
          _CarteLignes(
            nombre: travaux.length,
            ligne: (context, i) {
              final t = travaux[i];
              return ListTile(
                key: Key('saisie-${t.affectation.id}'),
                onTap: () => ouvrirFicheParId(context, ref, t.pieceId),
                title: Text('${t.numero} · ${t.designation} · ${t.operation}', style: const TextStyle(fontWeight: FontWeight.w600)),
                subtitle: Wrap(
                  spacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text('${nomClient(context, t.societe)} · ${t.machineNom} · ${t.ouvrierNom ?? '—'} · × ${t.affectation.quantite}'),
                    TexteDelai(t.delai),
                    if (t.enCours) Etiquette(l.enCours, fond: AppColors.succesFond, couleur: AppColors.vert),
                    if (t.enPause) Etiquette(l.enPause, fond: AppColors.alerteFond, couleur: AppColors.orange),
                    if (imprimees.contains(t.affectation.id))
                      Etiquette(l.ficheImprimee, fond: AppColors.alerteFond, couleur: AppColors.alerteTexte),
                  ],
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    BoutonsPointage(t: t, compact: false),
                    BoutonAllerA(pieceId: t.pieceId),
                  ],
                ),
              );
            },
          ),
        SliverList.list(
          children: [
            const SizedBox(height: 20),
            Text(
              l.passerSansTemps,
              style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.bleuNuit),
            ),
            const SizedBox(height: 4),
            Text(l.passerSansTempsAide, style: const TextStyle(fontSize: 12, color: AppColors.texteSecondaire)),
            const SizedBox(height: 6),
          ],
        ),
        if (fabrication.isEmpty)
          SliverToBoxAdapter(
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: _filtre.actif && enFabrication.isNotEmpty
                    ? AucunResultat(onEffacer: () => setState(() => _filtre = FiltreListe.vide))
                    : ListeVide(l.aucunePieceEtape),
              ),
            ),
          )
        else
          _CarteLignes(
            nombre: fabrication.length,
            ligne: (context, i) {
              final p = fabrication[i];
              return LignePiece(
                p: p,
                actions: [
                  TextButton.icon(
                    key: Key('sans-temps-${p.piece.id}'),
                    style: TextButton.styleFrom(foregroundColor: AppColors.orange),
                    onPressed: () async {
                      final ok = await _confirmerSansTemps(context);
                      if (!ok || !context.mounted) return;
                      await executerAvance(
                        context,
                        ref,
                        () => ref
                            .read(fluxRepoProvider)
                            .avancer(p.piece.id, depuis: p.piece.etapeActuelle, sansTemps: true, acteur: ref.read(acteurProvider)),
                        pieceId: p.piece.id,
                        numero: p.numero,
                      );
                    },
                    icon: const Icon(Icons.fast_forward),
                    label: Text(l.passerSansTemps),
                  ),
                ],
              );
            },
          ),
        const SliverToBoxAdapter(child: SizedBox(height: 100)),
      ],
    );
  }
}

/// Carte dont les lignes ne sont construites qu'à l'écran.
class _CarteLignes extends StatelessWidget {
  const _CarteLignes({required this.nombre, required this.ligne});
  final int nombre;
  final Widget Function(BuildContext context, int i) ligne;

  @override
  Widget build(BuildContext context) => DecoratedSliver(
    decoration: BoxDecoration(
      color: Colors.white,
      border: Border.all(color: AppColors.bordure),
      borderRadius: BorderRadius.circular(AppSizes.rayonCarte),
    ),
    sliver: SliverList.builder(
      itemCount: nombre,
      itemBuilder: (context, i) => Material(type: MaterialType.transparency, child: ligne(context, i)),
    ),
  );
}

Future<bool> _confirmerSansTemps(BuildContext context) async {
  var compris = false;
  final r = await showDialog<bool>(
    context: context,
    builder: (context) => StatefulBuilder(
      builder: (context, setState) {
        final l = context.l10n;
        return AlertDialog(
          title: Text(l.passerSansTemps),
          content: SizedBox(
            width: 440,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Bandeau.erreur(l.sansTempsAvertissement),
                CheckboxListTile(
                  key: const Key('jai-compris'),
                  value: compris,
                  onChanged: (v) => setState(() => compris = v ?? false),
                  title: Text(l.jaiCompris),
                  controlAffinity: ListTileControlAffinity.leading,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.of(context).pop(false), child: Text(l.actionAnnuler)),
            FilledButton(
              key: const Key('sans-temps-confirmer'),
              style: FilledButton.styleFrom(backgroundColor: AppColors.rouge),
              onPressed: compris ? () => Navigator.of(context).pop(true) : null,
              child: Text(l.passerSansTemps),
            ),
          ],
        );
      },
    ),
  );
  return r ?? false;
}

class SaisieFicheDialog extends ConsumerStatefulWidget {
  const SaisieFicheDialog({super.key, required this.t});
  final TravailEnFile t;

  @override
  ConsumerState<SaisieFicheDialog> createState() => _SaisieFicheDialogState();
}

class _SaisieFicheDialogState extends ConsumerState<SaisieFicheDialog> {
  // Jour et heures en heure LOCALE de l'atelier (l'horloge interne est en UTC).
  late DateTime _jour = ref.read(horlogeProvider).maintenant().toLocal();
  TimeOfDay? _debut;
  TimeOfDay? _fin;
  late final _qte = TextEditingController(text: '${widget.t.affectation.quantite}');
  final _rebut = TextEditingController(text: '0');
  final _motifRebut = TextEditingController();
  bool _perdue = false;

  @override
  void dispose() {
    _qte.dispose();
    _rebut.dispose();
    _motifRebut.dispose();
    super.dispose();
  }

  DateTime _a(TimeOfDay t, {int jours = 0}) => DateTime(_jour.year, _jour.month, _jour.day + jours, t.hour, t.minute).toUtc();

  /// Équipe de nuit : une fin avant (ou à) l'heure de début est le lendemain.
  bool get _finLeLendemain => _debut != null && _fin != null && _fin!.hour * 60 + _fin!.minute < _debut!.hour * 60 + _debut!.minute;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final locale = Localizations.localeOf(context).languageCode;
    Widget heure(String libelle, TimeOfDay? v, ValueChanged<TimeOfDay> ok, Key key) => OutlinedButton.icon(
      key: key,
      onPressed: () async {
        final t = await showTimePicker(
          context: context,
          initialTime: v ?? TimeOfDay.fromDateTime(_jour),
          initialEntryMode: TimePickerEntryMode.input,
        );
        if (t != null) setState(() => ok(t));
      },
      icon: const Icon(Icons.schedule),
      label: Text(v == null ? libelle : '$libelle : ${v.format(context)}'),
    );
    return AlertDialog(
      title: Text('${l.saisirFiche} · ${widget.t.numero}'),
      scrollable: true,
      content: SizedBox(
        width: 460,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('${widget.t.designation} · ${widget.t.operation}\n${widget.t.machineNom} · ${widget.t.ouvrierNom ?? '—'}'),
            const SizedBox(height: 14),
            OutlinedButton.icon(
              onPressed: () async {
                final d = await showDatePicker(context: context, initialDate: _jour, firstDate: DateTime(2020), lastDate: DateTime(2100));
                if (d != null) setState(() => _jour = d);
              },
              icon: const Icon(Icons.event),
              label: Text(DateFormat.yMMMEd(locale).format(_jour)),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(child: heure(l.debut, _debut, (t) => _debut = t, const Key('fiche-debut'))),
                const SizedBox(width: 10),
                Expanded(
                  child: heure(_finLeLendemain ? '${l.fin} (${l.finLeLendemain})' : l.fin, _fin, (t) => _fin = t, const Key('fiche-fin')),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              key: const Key('fiche-quantite'),
              controller: _qte,
              inputFormatters: saisieEntier,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                labelText: l.quantiteFaite,
                helperText: '≤ ${widget.t.affectation.quantite}',
                errorText: (lireEntier(_qte.text) ?? 0) > widget.t.affectation.quantite
                    ? l.erreurQuantiteFaite(widget.t.affectation.quantite)
                    : null,
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                SizedBox(
                  width: 150,
                  child: TextField(
                    key: const Key('fiche-rebut'),
                    controller: _rebut,
                    inputFormatters: saisieEntier,
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(labelText: l.piecesRatees, isDense: true),
                  ),
                ),
                const SizedBox(width: 10),
                if ((lireEntier(_rebut.text) ?? 0) > 0)
                  Expanded(
                    child: TextField(
                      key: const Key('fiche-motif-rebut'),
                      controller: _motifRebut,
                      decoration: InputDecoration(labelText: l.motifRebutLabel, isDense: true),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 6),
            CheckboxListTile(
              key: const Key('fiche-perdue'),
              contentPadding: EdgeInsets.zero,
              value: _perdue,
              onChanged: (v) => setState(() => _perdue = v ?? false),
              title: Text(l.fichePerdue),
              subtitle: Text(l.fichePerdueAide),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l.actionAnnuler)),
        FilledButton(
          key: const Key('fiche-valider'),
          onPressed: _debut == null || _fin == null
              ? null
              : () async {
                  final ok = await executerFin(
                    context,
                    (forcer) => ref
                        .read(atelierRepoProvider)
                        .saisirFiche(
                          forcer: forcer,
                          widget.t.affectation.id,
                          debut: _a(_debut!),
                          fin: _a(_fin!, jours: _finLeLendemain ? 1 : 0),
                          quantite: lireEntier(_qte.text) ?? 0,
                          rebut: lireEntier(_rebut.text) ?? 0,
                          motifRebut: _motifRebut.text.trim().isEmpty ? null : _motifRebut.text.trim(),
                          fichePerdue: _perdue,
                          acteur: ref.read(acteurProvider),
                        ),
                    succes: l.ficheSaisie,
                  );
                  if (ok && context.mounted) Navigator.of(context).pop();
                },
          child: Text(l.actionEnregistrer),
        ),
      ],
    );
  }
}
