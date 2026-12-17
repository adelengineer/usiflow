import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' show NumberFormat;
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../data/db/database.dart';
import '../../data/repositories/listes_repository.dart';
import '../../data/repositories/suivi_repository.dart';
import '../../data/repositories/tarification_repository.dart';
import '../../domain/achat_propose.dart';
import '../../domain/natures_operation.dart';
import '../../domain/etapes.dart';
import '../../domain/permissions.dart';
import '../../l10n/l10n.dart';
import '../../providers.dart';
import '../commun/widgets.dart';
import '../settings/machines_tab.dart';
import 'commandes_page.dart';
import '../../data/repositories/stock_repository.dart';
import 'commun_production.dart';
import 'messages_atelier.dart';
import '../../data/repositories/atelier_repository.dart' show TravailEnFile;
import '../../data/repositories/flux_repository.dart' show ControleIntermediaireAFaire, OptionsOperation;
import 'stock_page.dart';
import 'journee_page.dart' show formatDuree;
import 'plan_widgets.dart';
import 'achats_suivi.dart';
import '../commun/disposition.dart';

/// Pièces actuellement à une étape (les plus urgentes d'abord).
final piecesEtapeProvider = StreamProvider.family<List<PieceSuivi>, String>(
  (ref, etape) => ref.watch(suiviRepoProvider).surveiller(etape: etape, inclureArchives: etape == EtapeCode.archive.name),
);

final matieresActivesProvider = StreamProvider<List<Matiere>>((ref) => ref.watch(matieresRepoProvider).surveiller());

/// Le retour arrière est permis à qui confirme l'étape, ou a le droit « Retour arrière ».
bool peutReculer(WidgetRef ref, String etape) {
  final p = ref.watch(sessionProvider)?.permissions;
  if (p == null) return false;
  final e = EtapeCode.depuisCode(etape);
  return p.a(Droit.retourArriere) || (e != null && p.confirme(e));
}

/// Squelette commun des écrans d'étape : liste filtrable + actions par pièce.
class PageEtape extends ConsumerStatefulWidget {
  const PageEtape({super.key, required this.etape, required this.vide, required this.actions, this.aide, this.infos});
  final EtapeCode etape;
  final String vide;
  final String? aide;
  final List<Widget> Function(BuildContext context, WidgetRef ref, PieceSuivi p) actions;
  final Widget? Function(BuildContext context, WidgetRef ref, PieceSuivi p)? infos;

  @override
  ConsumerState<PageEtape> createState() => _PageEtapeState();
}

class _PageEtapeState extends ConsumerState<PageEtape> {
  String _filtre = '';

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final liste = ref.watch(piecesEtapeProvider(widget.etape.name));
    final recul = widget.etape != EtapeCode.archive && peutReculer(ref, widget.etape.name);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BarreOnglet(
          aide: widget.aide,
          actions: [
            SizedBox(
              width: 300,
              child: TextField(
                decoration: InputDecoration(prefixIcon: const Icon(Icons.search), hintText: l.rechercherPiece, isDense: true),
                onChanged: (v) => setState(() => _filtre = v.trim().toLowerCase()),
              ),
            ),
          ],
        ),
        Expanded(
          child: liste.when(
            skipLoadingOnReload: true,
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Bandeau.erreur(l.erreurInattendue('$e')),
            data: (tout) {
              final pieces = _filtre.isEmpty
                  ? tout
                  : tout
                        .where(
                          (p) =>
                              '${p.numero} ${p.piece.designation} ${p.societe} ${p.piece.reference ?? ''}'.toLowerCase().contains(_filtre),
                        )
                        .toList();
              if (pieces.isEmpty) return ListeVide(widget.vide);
              return Card(
                child: ListView.separated(
                  itemCount: pieces.length,
                  separatorBuilder: (_, _) => const Divider(),
                  itemBuilder: (context, i) {
                    final p = pieces[i];
                    return LignePiece(
                      p: p,
                      sousTitre: widget.infos?.call(context, ref, p),
                      actions: [
                        ...widget.actions(context, ref, p),
                        if (recul) BoutonRetour(pieceId: p.piece.id),
                      ],
                    );
                  },
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

Widget _boutonAvancer(BuildContext context, WidgetRef ref, PieceSuivi p, {String? libelle}) {
  final l = context.l10n;
  return FilledButton.tonalIcon(
    key: Key('avancer-${p.piece.id}'),
    onPressed: () => executerAvance(
      context,
      ref,
      () => ref.read(fluxRepoProvider).avancer(p.piece.id, acteur: ref.read(acteurProvider)),
      pieceId: p.piece.id,
      numero: p.numero,
    ),
    icon: const Icon(Icons.arrow_forward),
    label: Text(libelle ?? l.etapeSuivante),
  );
}

// ======================================================================= Préparation
class PreparationPage extends ConsumerWidget {
  const PreparationPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final ok = peutConfirmer(ref, EtapeCode.ingenieur);
    return PageEtape(
      etape: EtapeCode.ingenieur,
      vide: l.aucunePieceEtape,
      aide: l.aidePreparation,
      infos: (_, _, p) => p.piece.brut == null ? null : Text('${l.brut} : ${ltr(p.piece.brut!)}', style: const TextStyle(fontSize: 12)),
      actions: (context, ref, p) => [
        BoutonPlan(pieceId: p.piece.id, ajout: true),
        const SizedBox(width: 8),
        if (ok)
          IconButton(
            key: Key('outillage-${p.piece.id}'),
            tooltip: l.besoinAAcheter,
            onPressed: () => showDialog<void>(
              context: context,
              builder: (_) => BesoinDialog(piece: p),
            ),
            icon: const Icon(Icons.add_shopping_cart),
          ),
        if (ok)
          OutlinedButton.icon(
            key: Key('preparer-${p.piece.id}'),
            onPressed: () => showDialog<void>(
              context: context,
              builder: (_) => GammeDialog(p: p),
            ),
            icon: const Icon(Icons.architecture, size: 18),
            label: Text(l.gamme),
          ),
        const SizedBox(width: 8),
        if (ok) _boutonAvancer(context, ref, p),
      ],
    );
  }
}

class _LigneOp {
  _LigneOp([
    String d = '',
    this.type,
    double? minutes,
    this.premiere = false,
    this.controleApres = false,
    this.nature = 'usinage',
    this.externe = false,
    String? fournisseur,
  ]) : description = TextEditingController(text: d),
       minutes = TextEditingController(text: minutes == null ? '' : _texteMinutes(minutes)),
       fournisseur = TextEditingController(text: fournisseur ?? '');
  final TextEditingController description;

  /// Temps estimé par pièce (minutes, décimales acceptées : 2,5).
  final TextEditingController minutes;
  String? type;

  /// Contrôle de la 1ère pièce avant la série / contrôle après l'opération.
  bool premiere;
  bool controleApres;

  /// Type d'opération et où elle est faite (atelier / sous-traitant).
  String nature;
  bool externe;
  final TextEditingController fournisseur;

  double? get minutesValeur => double.tryParse(minutes.text.trim().replaceAll(',', '.'));
  void dispose() {
    description.dispose();
    minutes.dispose();
    fournisseur.dispose();
  }

  static String _texteMinutes(double m) => m == m.roundToDouble() ? '${m.round()}' : '$m';
}

/// Gamme : opérations dans l'ordre + type de machine conseillé, brut et matière.
class GammeDialog extends ConsumerStatefulWidget {
  const GammeDialog({super.key, required this.p});
  final PieceSuivi p;

  @override
  ConsumerState<GammeDialog> createState() => _GammeDialogState();
}

class _GammeDialogState extends ConsumerState<GammeDialog> {
  late final _brut = TextEditingController(text: widget.p.piece.brut ?? '');
  late String? _matiere = widget.p.piece.matiereId;
  final _ops = <_LigneOp>[];
  final _verrouillees = <Operation>[];
  bool _charge = false;
  late final DateTime _ouverteA = ref.read(horlogeProvider).maintenant();

  @override
  void initState() {
    super.initState();
    ref.read(fluxRepoProvider).operations(widget.p.piece.id).then((ops) {
      if (!mounted) return;
      setState(() {
        _verrouillees.addAll(ops.where((o) => o.statut != 'a_faire'));
        _ops.addAll([
          for (final o in ops.where((o) => o.statut == 'a_faire'))
            _LigneOp(
              o.description,
              o.typeMachine,
              o.minutesEstimees,
              o.controlePremiere,
              o.controleApres,
              o.nature,
              o.externe,
              o.fournisseur,
            ),
        ]);
        if (_ops.isEmpty && _verrouillees.isEmpty) _ops.add(_LigneOp());
        _charge = true;
      });
    });
  }

  @override
  void dispose() {
    _brut.dispose();
    for (final o in _ops) {
      o.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final types = {for (final m in ref.watch(machinesActivesProvider).value ?? const []) m.machine.type}.toList()..sort();
    final matieres = ref.watch(matieresActivesProvider).value ?? const <Matiere>[];
    final natures = ref.watch(naturesOperationProvider).value ?? NaturesOperation.depuisJson(null);
    return AlertDialog(
      title: Text('${l.gamme} · ${widget.p.numero} ${widget.p.piece.designation}'),
      content: SizedBox(
        width: 720,
        child: !_charge
            ? const SizedBox(height: 120, child: Center(child: CircularProgressIndicator()))
            : SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Haut aligné : le texte d'aide sous « Brut » ne décale plus « Matière ».
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: TextField(
                            key: const Key('gamme-brut'),
                            controller: _brut,
                            decoration: InputDecoration(labelText: l.brut, helperText: l.brutAide),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: DropdownButtonFormField<String?>(
                            initialValue: matieres.any((m) => m.id == _matiere) ? _matiere : null,
                            decoration: InputDecoration(labelText: l.matiere),
                            items: [
                              DropdownMenuItem(value: null, child: Text(l.aucune)),
                              for (final m in matieres) DropdownMenuItem(value: m.id, child: Text(m.nom)),
                            ],
                            onChanged: (v) => setState(() => _matiere = v),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      l.operations,
                      style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.bleuNuit),
                    ),
                    Text(
                      '${l.operationsAide} ${l.minParPieceAide}',
                      style: const TextStyle(fontSize: 12, color: AppColors.texteSecondaire),
                    ),
                    const SizedBox(height: 8),
                    for (final o in _verrouillees)
                      ListTile(
                        dense: true,
                        leading: const Icon(Icons.lock_outline, size: 18),
                        title: Text(o.description),
                        subtitle: Text(o.statut == 'terminee' ? l.operationTerminee : l.operationEnCours),
                      ),
                    for (var i = 0; i < _ops.length; i++)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              children: [
                                SizedBox(
                                  width: 28,
                                  child: Text('${_verrouillees.length + i + 1}.', style: const TextStyle(fontWeight: FontWeight.w700)),
                                ),
                                Expanded(
                                  flex: 3,
                                  child: TextField(
                                    key: Key('gamme-op-$i'),
                                    controller: _ops[i].description,
                                    decoration: InputDecoration(hintText: l.operationExemple, isDense: true),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  flex: 2,
                                  child: DropdownButtonFormField<String?>(
                                    initialValue: types.contains(_ops[i].type) ? _ops[i].type : null,
                                    isDense: true,
                                    isExpanded: true,
                                    decoration: InputDecoration(hintText: l.typeMachine, isDense: true),
                                    items: [
                                      DropdownMenuItem(value: null, child: Text(l.indifferent)),
                                      for (final t in types) DropdownMenuItem(value: t, child: Text(t)),
                                    ],
                                    onChanged: (v) => setState(() => _ops[i].type = v),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                SizedBox(
                                  width: 128,
                                  child: TextField(
                                    key: Key('gamme-min-$i'),
                                    controller: _ops[i].minutes,
                                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                    inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))],
                                    decoration: InputDecoration(labelText: l.minParPiece, isDense: true),
                                  ),
                                ),
                                IconButton(
                                  key: Key('gamme-premiere-$i'),
                                  tooltip: '${l.optPremiere} : ${l.optPremiereAide}',
                                  isSelected: _ops[i].premiere,
                                  color: AppColors.texteSecondaire,
                                  selectedIcon: const Icon(Icons.looks_one, color: AppColors.bleuAcier),
                                  onPressed: () => setState(() => _ops[i].premiere = !_ops[i].premiere),
                                  icon: const Icon(Icons.looks_one_outlined),
                                ),
                                IconButton(
                                  key: Key('gamme-controle-apres-$i'),
                                  tooltip: '${l.optControleApres} : ${l.optControleApresAide}',
                                  isSelected: _ops[i].controleApres,
                                  color: AppColors.texteSecondaire,
                                  selectedIcon: const Icon(Icons.rule, color: AppColors.bleuAcier),
                                  onPressed: () => setState(() => _ops[i].controleApres = !_ops[i].controleApres),
                                  icon: const Icon(Icons.rule_outlined),
                                ),
                                IconButton(
                                  tooltip: l.actionSupprimer,
                                  onPressed: () => setState(() => _ops.removeAt(i).dispose()),
                                  icon: const Icon(Icons.close, size: 18),
                                ),
                              ],
                            ),
                            // Type d'opération + où elle est faite (atelier ou sous-traitant).
                            Padding(
                              padding: const EdgeInsetsDirectional.only(start: 28, top: 6),
                              child: Row(
                                children: [
                                  SizedBox(
                                    width: 220,
                                    child: DropdownButtonFormField<String>(
                                      key: Key('gamme-nature-$i'),
                                      initialValue: natures.any((n) => n.code == _ops[i].nature)
                                          ? _ops[i].nature
                                          : NaturesOperation.usinage,
                                      isDense: true,
                                      isExpanded: true,
                                      decoration: InputDecoration(labelText: l.natureLabel, isDense: true),
                                      items: [
                                        for (final n in natures.where((n) => n.actif || n.code == _ops[i].nature))
                                          DropdownMenuItem(
                                            value: n.code,
                                            child: Text(libelleNature(l, n.code, natures), overflow: TextOverflow.ellipsis),
                                          ),
                                      ],
                                      onChanged: (v) => setState(() {
                                        final ancienne = natures.where((n) => n.code == _ops[i].nature).firstOrNull;
                                        final n = natures.firstWhere((x) => x.code == v);
                                        final o = _ops[i];
                                        // Description vide ou égale à l'ancien type : on met le nouveau.
                                        if (o.description.text.trim().isEmpty ||
                                            (ancienne != null && o.description.text.trim() == libelleNature(l, ancienne.code, natures))) {
                                          o.description.text = n.code == NaturesOperation.usinage ? '' : libelleNature(l, n.code, natures);
                                        }
                                        o.nature = n.code;
                                        o.externe = n.externe;
                                        if (n.externe && o.fournisseur.text.trim().isEmpty) o.fournisseur.text = n.fournisseur ?? '';
                                      }),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  SegmentedButton<bool>(
                                    key: Key('gamme-externe-$i'),
                                    showSelectedIcon: false,
                                    style: const ButtonStyle(visualDensity: VisualDensity.compact),
                                    segments: [
                                      ButtonSegment(
                                        value: false,
                                        icon: const Icon(Icons.home_work_outlined, size: 18),
                                        label: Text(l.dansAtelier),
                                      ),
                                      ButtonSegment(
                                        value: true,
                                        icon: const Icon(Icons.local_shipping_outlined, size: 18),
                                        label: Text(l.chezSousTraitant),
                                      ),
                                    ],
                                    selected: {_ops[i].externe},
                                    onSelectionChanged: (v) => setState(() => _ops[i].externe = v.first),
                                  ),
                                  if (_ops[i].externe) ...[
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: TextField(
                                        key: Key('gamme-fournisseur-$i'),
                                        controller: _ops[i].fournisseur,
                                        decoration: InputDecoration(labelText: l.sousTraitantLabel, isDense: true),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: TextButton.icon(
                        key: const Key('gamme-ajouter'),
                        onPressed: () => setState(() => _ops.add(_LigneOp())),
                        icon: const Icon(Icons.add),
                        label: Text(l.ajouterOperation),
                      ),
                    ),
                  ],
                ),
              ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l.actionAnnuler)),
        FilledButton(
          key: const Key('gamme-enregistrer'),
          onPressed: !_charge
              ? null
              : () async {
                  if (!await verifierModifConcurrente(context, ref, pieceIds: [widget.p.piece.id], ouverteA: _ouverteA)) return;
                  if (!context.mounted) return;
                  final ok = await executer(
                    context,
                    () => ref
                        .read(fluxRepoProvider)
                        .definirPreparation(
                          widget.p.piece.id,
                          operations: [for (final o in _ops) (description: o.description.text, typeMachine: o.type)],
                          minutesEstimees: [for (final o in _ops) o.minutesValeur],
                          options: [
                            for (final o in _ops)
                              OptionsOperation(
                                controlePremiere: o.premiere,
                                controleApres: o.controleApres,
                                nature: o.nature,
                                externe: o.externe,
                                fournisseur: o.fournisseur.text,
                              ),
                          ],
                          brut: _brut.text,
                          matiereId: _matiere,
                          acteur: ref.read(acteurProvider),
                        ),
                    succes: l.gammeEnregistree,
                  );
                  if (ok && context.mounted) Navigator.of(context).pop();
                },
          child: Text(l.actionEnregistrer),
        ),
      ],
    );
  }
}

// ======================================================================= Achats
class AchatsPage extends ConsumerWidget {
  const AchatsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final ok = peutConfirmer(ref, EtapeCode.achats);
    return PanneauxRedimensionnables(
      cle: 'achats.pieces',
      defaut: 640,
      max: 1100,
      premier: PageEtape(
        etape: EtapeCode.achats,
        vide: l.aucunAchat,
        aide: l.aideAchats,
        infos: (_, _, p) => _InfosMatiere(p: p),
        actions: (context, ref, p) => [
          if (ok)
            MenuAnchor(
              menuChildren: [
                MenuItemButton(
                  key: Key('commander-${p.piece.id}'),
                  leadingIcon: const Icon(Icons.shopping_cart_outlined),
                  onPressed: () => showDialog<void>(
                    context: context,
                    builder: (_) => CommanderDialog(piece: p),
                  ),
                  child: Text(l.commanderAuFournisseur),
                ),
                MenuItemButton(
                  key: Key('lancer-partiel-${p.piece.id}'),
                  leadingIcon: const Icon(Icons.call_split),
                  onPressed: p.piece.quantite < 2
                      ? null
                      : () => showDialog<void>(
                          context: context,
                          builder: (_) => LancerPartielDialog(piece: p),
                        ),
                  child: Text(l.lancerPartielTitre),
                ),
                MenuItemButton(
                  key: Key('besoin-${p.piece.id}'),
                  leadingIcon: const Icon(Icons.build_outlined),
                  onPressed: () => showDialog<void>(
                    context: context,
                    builder: (_) => BesoinDialog(piece: p),
                  ),
                  child: Text(l.besoinAAcheter),
                ),
              ],
              builder: (context, menu, _) => IconButton(
                key: Key('menu-achat-${p.piece.id}'),
                tooltip: l.plusDActions,
                onPressed: () => menu.isOpen ? menu.close() : menu.open(),
                icon: const Icon(Icons.more_vert),
              ),
            ),
          if (ok)
            FilledButton.tonalIcon(
              key: Key('acheter-${p.piece.id}'),
              onPressed: () => showDialog<void>(
                context: context,
                builder: (_) => AchatDialog(p: p),
              ),
              icon: const Icon(Icons.shopping_cart_checkout),
              label: Text(l.matierePrete),
            ),
        ],
      ),
      second: const PanneauAchatsEnCours(),
    );
  }
}

/// Matière choisie en Préparation (nom, forme) et brut, affichés aux Achats.
final _matieresParIdProvider = StreamProvider<Map<String, Matiere>>(
  (ref) => ref.watch(matieresRepoProvider).surveiller(inclureInactives: true).map((ms) => {for (final m in ms) m.id: m}),
);

class _InfosMatiere extends ConsumerWidget {
  const _InfosMatiere({required this.p});
  final PieceSuivi p;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final m = p.piece.matiereId == null ? null : ref.watch(_matieresParIdProvider).value?[p.piece.matiereId];
    final morceaux = [
      if (m != null) '${l.matiere} : ${ltr('${m.nom}${m.forme == null || m.forme!.isEmpty ? '' : ' (${m.forme})'}')}',
      if (p.piece.brut != null) '${l.brut} : ${ltr(p.piece.brut!)}',
    ];
    if (morceaux.isEmpty) return const SizedBox.shrink();
    return Text(
      morceaux.join('  ·  '),
      key: Key('achat-matiere-${p.piece.id}'),
      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
    );
  }
}

/// 0,6 → « 0,6 » ; 18 → « 18 » (virgule décimale, 3 décimales au plus).
String formaterQuantiteAchat(double v) {
  final t = v.toStringAsFixed(3).replaceFirst(RegExp(r'\.?0+$'), '');
  return t.replaceAll('.', ',');
}

/// Provenance de la matière aux Achats.
enum ProvenanceMatiere { achat, stock, lesDeux }

class AchatDialog extends ConsumerStatefulWidget {
  const AchatDialog({super.key, required this.p});
  final PieceSuivi p;

  @override
  ConsumerState<AchatDialog> createState() => _AchatDialogState();
}

class _AchatDialogState extends ConsumerState<AchatDialog> {
  final _form = GlobalKey<FormState>();
  final _qte = TextEditingController();
  final _qteStock = TextEditingController();
  final _fournisseur = TextEditingController();
  final _prix = TextEditingController();
  final _prixStock = TextEditingController();
  final _focusFournisseur = FocusNode();
  late String _unite = AchatPropose.longueurDuBrut(widget.p.piece.brut) != null ? 'm' : 'kg';
  var _provenance = ProvenanceMatiere.achat;

  /// Article du magasin d'où sort la matière (null = non suivi au magasin).
  String? _article;
  bool _articleChoisi = false;
  List<String> _fournisseurs = const [];

  bool get _avecAchat => _provenance != ProvenanceMatiere.stock;
  bool get _avecStock => _provenance != ProvenanceMatiere.achat;

  @override
  void initState() {
    super.initState();
    ref.read(fluxRepoProvider).fournisseursConnus().then((f) {
      if (mounted) setState(() => _fournisseurs = f);
    });
  }

  @override
  void dispose() {
    for (final c in [_qte, _qteStock, _fournisseur, _prix, _prixStock]) {
      c.dispose();
    }
    _focusFournisseur.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final nombres = [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))];
    double? lire(String s) => double.tryParse(s.replaceAll(',', '.'));
    String? quantiteObligatoire(String? v) => (lire(v ?? '') ?? 0) > 0 ? null : l.erreurQuantite;
    String? nombreOptionnel(String? v) => (v ?? '').trim().isEmpty || lire(v!) != null ? null : l.erreurNombre;
    final pr = AchatPropose.calculer(quantitePieces: widget.p.piece.quantite, unite: _unite, brut: widget.p.piece.brut);
    // Proposition : la quantité totale nécessaire ; « stock + achat » → ce qui reste à acheter.
    Widget proposition() {
      if (pr == null) return const SizedBox(height: 12);
      final q = formaterQuantiteAchat(pr.quantite);
      final calcul = pr.longueurMm == null
          ? '${widget.p.piece.quantite} = $q'
          : '${widget.p.piece.quantite} × ${formaterQuantiteAchat(pr.longueurMm!)} mm = $q m';
      final stock = lire(_qteStock.text) ?? 0;
      final resteAAcheter = pr.quantite - stock;
      final mixte = _provenance == ProvenanceMatiere.lesDeux && stock > 0 && resteAAcheter > 0;
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            const Icon(Icons.lightbulb_outline, size: 18, color: AppColors.ambre),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                mixte
                    ? '${l.quantiteProposee(calcul)}\n${l.resteAAcheter('$q − ${formaterQuantiteAchat(stock)} = ${formaterQuantiteAchat(resteAAcheter)}')}'
                    : l.quantiteProposee(calcul),
                key: const Key('achat-propose'),
                style: const TextStyle(fontSize: 13),
              ),
            ),
            TextButton(
              key: const Key('achat-utiliser'),
              onPressed: () => setState(() {
                switch (_provenance) {
                  case ProvenanceMatiere.achat:
                    _qte.text = q;
                  case ProvenanceMatiere.stock:
                    _qteStock.text = q;
                  case ProvenanceMatiere.lesDeux:
                    if (mixte) {
                      _qte.text = formaterQuantiteAchat(resteAAcheter);
                    } else {
                      _qteStock.text = q;
                    }
                }
              }),
              child: Text(l.utiliser),
            ),
          ],
        ),
      );
    }

    // Articles du magasin : ceux de la matière de la pièce d'abord ; le premier qui en a est proposé.
    final articles = [...ref.watch(articlesStockProvider(false)).value ?? const <ArticleStockDetail>[]]
      ..sort((a, b) {
        int rang(ArticleStockDetail x) => (x.article.matiereId == widget.p.piece.matiereId ? 0 : 2) + (x.disponible > 0 ? 0 : 1);
        return rang(a) - rang(b);
      });
    if (!_articleChoisi && articles.isNotEmpty) {
      final propose = articles.first;
      if (propose.disponible > 0 && (widget.p.piece.matiereId == null || propose.article.matiereId == widget.p.piece.matiereId)) {
        _article = propose.article.id;
      }
      _articleChoisi = true;
    }
    final article = articles.where((a) => a.article.id == _article).firstOrNull;
    final choixArticle = Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: DropdownButtonFormField<String?>(
        key: const Key('achat-article-stock'),
        initialValue: _article,
        isExpanded: true,
        decoration: InputDecoration(labelText: l.articleStock, prefixIcon: const Icon(Icons.warehouse_outlined, size: 20)),
        items: [
          DropdownMenuItem<String?>(value: null, child: Text(l.articleNonSuivi)),
          for (final a in articles)
            DropdownMenuItem<String?>(
              value: a.article.id,
              enabled: a.disponible > 0,
              child: Text(
                '${a.libelle} · ${l.disponibleStock(quantiteStock(l, a.disponible, a.article.unite))}',
                overflow: TextOverflow.ellipsis,
              ),
            ),
        ],
        onChanged: (v) => setState(() {
          _article = v;
          _articleChoisi = true;
        }),
      ),
    );
    final champStock = Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Expanded(
            child: TextFormField(
              key: const Key('achat-quantite-stock'),
              controller: _qteStock,
              inputFormatters: nombres,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                labelText: '${l.quantiteStock} *',
                prefixIcon: const Icon(Icons.inventory_2_outlined, size: 20),
                suffixText: article == null ? null : libelleUnite(l, article.article.unite),
              ),
              validator: (v) {
                final e = quantiteObligatoire(v);
                if (e != null || article == null) return e;
                return lire(v!)! > article.disponible + 1e-9 ? l.erreurStockInsuffisant : null;
              },
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: TextFormField(
              key: const Key('achat-prix-stock'),
              controller: _prixStock,
              inputFormatters: nombres,
              decoration: InputDecoration(labelText: l.valeurStock, suffixText: 'DA', helperText: l.valeurStockAide, helperMaxLines: 2),
              validator: nombreOptionnel,
            ),
          ),
        ],
      ),
    );
    final champAchat = TextFormField(
      key: const Key('achat-quantite'),
      controller: _qte,
      autofocus: true,
      inputFormatters: nombres,
      decoration: InputDecoration(labelText: '${l.quantiteAchetee} *', prefixIcon: const Icon(Icons.shopping_cart_outlined, size: 20)),
      validator: quantiteObligatoire,
    );
    return AlertDialog(
      title: Text('${l.matierePrete} · ${widget.p.numero}'),
      content: SizedBox(
        width: 500,
        child: Form(
          key: _form,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _InfosMatiere(p: widget.p),
                const SizedBox(height: 14),
                Text(l.provenanceMatiere, style: const TextStyle(fontSize: 12, color: AppColors.texteSecondaire)),
                const SizedBox(height: 6),
                SegmentedButton<ProvenanceMatiere>(
                  key: const Key('achat-provenance'),
                  segments: [
                    ButtonSegment(
                      value: ProvenanceMatiere.achat,
                      icon: const Icon(Icons.shopping_cart_outlined, size: 18),
                      label: Text(l.provenanceAchat),
                    ),
                    ButtonSegment(
                      value: ProvenanceMatiere.stock,
                      icon: const Icon(Icons.inventory_2_outlined, size: 18),
                      label: Text(l.provenanceStock),
                    ),
                    ButtonSegment(
                      value: ProvenanceMatiere.lesDeux,
                      icon: const Icon(Icons.call_merge, size: 18),
                      label: Text(l.provenanceLesDeux),
                    ),
                  ],
                  selected: {_provenance},
                  onSelectionChanged: (s) => setState(() => _provenance = s.first),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Text(l.unite, style: const TextStyle(fontSize: 12, color: AppColors.texteSecondaire)),
                    const SizedBox(width: 12),
                    SegmentedButton<String>(
                      segments: [
                        ButtonSegment(value: 'kg', label: Text(l.uniteKg)),
                        ButtonSegment(value: 'm', label: Text(l.uniteM)),
                        ButtonSegment(value: 'piece', label: Text(l.unitePiece)),
                      ],
                      selected: {_unite},
                      onSelectionChanged: (s) => setState(() => _unite = s.first),
                    ),
                  ],
                ),
                proposition(),
                if (_avecStock) ...[choixArticle, champStock],
                if (_avecAchat) ...[
                  champAchat,
                  const SizedBox(height: 12),
                  RawAutocomplete<String>(
                    textEditingController: _fournisseur,
                    focusNode: _focusFournisseur,
                    optionsBuilder: (v) {
                      final t = v.text.trim().toLowerCase();
                      return _fournisseurs.where((f) => t.isEmpty || f.toLowerCase().contains(t)).take(12);
                    },
                    fieldViewBuilder: (context, c, f, _) => TextFormField(
                      key: const Key('achat-fournisseur'),
                      controller: c,
                      focusNode: f,
                      decoration: InputDecoration(
                        labelText: l.fournisseur,
                        helperText: _fournisseurs.isEmpty ? null : l.fournisseursConnus,
                        suffixIcon: _fournisseurs.isEmpty ? null : const Icon(Icons.arrow_drop_down),
                      ),
                    ),
                    optionsViewBuilder: (context, choisir, options) => Align(
                      alignment: AlignmentDirectional.topStart,
                      child: Material(
                        elevation: 6,
                        borderRadius: BorderRadius.circular(8),
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 476, maxHeight: 260),
                          child: ListView(
                            shrinkWrap: true,
                            padding: EdgeInsets.zero,
                            children: [for (final o in options) ListTile(dense: true, title: Text(o), onTap: () => choisir(o))],
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _prix,
                    inputFormatters: nombres,
                    decoration: InputDecoration(labelText: l.prixAchatTotal, suffixText: 'DA', helperText: l.prixAchatAide),
                    validator: nombreOptionnel,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l.actionAnnuler)),
        FilledButton(
          key: const Key('achat-valider'),
          onPressed: () async {
            if (!_form.currentState!.validate()) return;
            final ok = await executerAvance(
              context,
              ref,
              () => ref
                  .read(fluxRepoProvider)
                  .confirmerAchat(
                    widget.p.piece.id,
                    quantite: _avecAchat ? lire(_qte.text)! : 0,
                    quantiteStock: _avecStock ? lire(_qteStock.text)! : 0,
                    unite: _unite,
                    fournisseur: _avecAchat ? _fournisseur.text : null,
                    prix: _avecAchat ? lire(_prix.text) : null,
                    prixStock: _avecStock ? lire(_prixStock.text) : null,
                    articleStockId: _avecStock ? _article : null,
                    acteur: ref.read(acteurProvider),
                  ),
              pieceId: widget.p.piece.id,
              numero: widget.p.numero,
            );
            if (ok && context.mounted) Navigator.of(context).pop();
          },
          child: Text(l.actionConfirmer),
        ),
      ],
    );
  }
}

// ======================================================================= Contrôle
class ControlePage extends ConsumerWidget {
  const ControlePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final ok = peutConfirmer(ref, EtapeCode.controle);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (ok) const _ControlesAtelier(),
        Expanded(
          child: PageEtape(
            etape: EtapeCode.controle,
            vide: l.aucunControle,
            aide: l.aideControle,
            infos: (_, _, p) =>
                Text(l.faiteAcceptee(p.piece.quantiteFaite, p.piece.quantiteAcceptee), style: const TextStyle(fontSize: 12)),
            actions: (context, ref, p) => [
              if (ok)
                FilledButton.tonalIcon(
                  key: Key('controler-${p.piece.id}'),
                  onPressed: () => showDialog<void>(
                    context: context,
                    builder: (_) => ControleDialog(p: p),
                  ),
                  icon: const Icon(Icons.fact_check_outlined),
                  label: Text(l.controler),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// En haut de Contrôle : 1ères pièces à valider et contrôles après une opération
/// (la machine ou l'opération suivante attend la décision).
class _ControlesAtelier extends ConsumerWidget {
  const _ControlesAtelier();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final premieres = ref.watch(premieresEnAttenteProvider).value ?? const <TravailEnFile>[];
    final inter = ref.watch(controlesIntermediairesProvider).value ?? const <ControleIntermediaireAFaire>[];
    if (premieres.isEmpty && inter.isEmpty) return const SizedBox.shrink();
    final repo = ref.read(atelierRepoProvider);
    final acteur = ref.read(acteurProvider);
    return Card(
      key: const Key('controles-atelier'),
      color: AppColors.infoFond,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (premieres.isNotEmpty) ...[
              Text(
                '${l.premieresAValider} (${premieres.length})',
                style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.bleuNuit),
              ),
              for (final t in premieres)
                ListTile(
                  dense: true,
                  leading: const Icon(Icons.fact_check_outlined, color: AppColors.bleuAcier),
                  title: Text('${t.numero} · ${t.designation}', style: const TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: Text('${t.operation} · ${t.machineNom} · ${t.ouvrierNom ?? '—'}'),
                  trailing: Wrap(
                    spacing: 8,
                    children: [
                      OutlinedButton.icon(
                        key: Key('premiere-refuser-${t.affectation.id}'),
                        style: OutlinedButton.styleFrom(foregroundColor: AppColors.rouge),
                        onPressed: () async {
                          final m = await choisirMotif(context, type: TypeMotif.rejet, titre: l.motifRejet);
                          if (m == null || !context.mounted) return;
                          await executer(
                            context,
                            () => repo.validerPremiere(
                              t.affectation.id,
                              conforme: false,
                              motifId: m.motifId,
                              motifTexte: m.texte,
                              acteur: acteur,
                            ),
                            succes: l.premiereRefuseeMsg,
                          );
                        },
                        icon: const Icon(Icons.close),
                        label: Text(l.refuser),
                      ),
                      FilledButton.icon(
                        key: Key('premiere-valider-${t.affectation.id}'),
                        style: FilledButton.styleFrom(backgroundColor: AppColors.vert),
                        onPressed: () => executer(
                          context,
                          () => repo.validerPremiere(t.affectation.id, conforme: true, acteur: acteur),
                          succes: l.premiereValideeMsg,
                        ),
                        icon: const Icon(Icons.check),
                        label: Text(l.valider),
                      ),
                    ],
                  ),
                ),
            ],
            if (inter.isNotEmpty) ...[
              if (premieres.isNotEmpty) const Divider(),
              Text(
                '${l.controlesIntermediaires} (${inter.length})',
                style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.bleuNuit),
              ),
              for (final c in inter)
                ListTile(
                  dense: true,
                  leading: const Icon(Icons.rule, color: AppColors.bleuAcier),
                  title: Text('${c.numero} · ${c.designation}', style: const TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: Text(l.controleApresOp('${c.rang}. ${c.operation.description}')),
                  trailing: FilledButton.tonalIcon(
                    key: Key('controle-inter-${c.operation.id}'),
                    onPressed: () => showDialog<void>(
                      context: context,
                      builder: (_) => ControleDialog.intermediaire(c: c),
                    ),
                    icon: const Icon(Icons.fact_check_outlined),
                    label: Text(l.controler),
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Décision sur les pièces rejetées.
enum _Decision { retouche, rebut, refaire, derogation }

class ControleDialog extends ConsumerStatefulWidget {
  const ControleDialog({super.key, required PieceSuivi this.p}) : c = null;
  const ControleDialog.intermediaire({super.key, required ControleIntermediaireAFaire this.c}) : p = null;
  final PieceSuivi? p;

  /// Contrôle après une opération (avant la suivante).
  final ControleIntermediaireAFaire? c;

  @override
  ConsumerState<ControleDialog> createState() => _ControleDialogState();
}

class _ControleDialogState extends ConsumerState<ControleDialog> {
  late final _controlee = TextEditingController(text: '${_restant()}');
  final _rejetee = TextEditingController(text: '0');
  final _texte = TextEditingController();
  final _accord = TextEditingController();
  late String _mode = widget.p?.piece.modeControle == 'echantillon' ? 'echantillon' : '100';
  String? _motif;
  _Decision _decision = _Decision.retouche;

  int _restant() {
    if (widget.c != null) return widget.c!.quantite;
    final p = widget.p!.piece;
    final r = p.quantite - p.quantiteAcceptee;
    return r > 0 ? r : p.quantite;
  }

  @override
  void dispose() {
    for (final c in [_controlee, _rejetee, _texte, _accord]) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final rejet = int.tryParse(_rejetee.text) ?? 0;
    final motifs = ref.watch(motifsActifsProvider(TypeMotif.rejet)).value ?? const <Motif>[];
    final chiffres = [FilteringTextInputFormatter.digitsOnly];
    final p = widget.p;
    final c = widget.c;
    final controlee = int.tryParse(_controlee.text) ?? 0;
    final decisions = [_Decision.retouche, if (c == null) _Decision.rebut, _Decision.refaire, _Decision.derogation];
    return AlertDialog(
      title: Text(
        p != null
            ? '${l.controler} · ${p.numero} ${p.piece.designation}'
            : '${l.controleApresOp(c!.operation.description)} · ${c.numero} ${c.designation}',
      ),
      content: SizedBox(
        width: 560,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (p != null) ...[
                Text(
                  l.faiteAcceptee(p.piece.quantiteFaite, p.piece.quantiteAcceptee),
                  style: const TextStyle(color: AppColors.texteSecondaire),
                ),
                const SizedBox(height: 12),
                SegmentedButton<String>(
                  segments: [
                    ButtonSegment(value: '100', label: Text(l.controle100)),
                    ButtonSegment(value: 'echantillon', label: Text(l.controleEchantillon)),
                  ],
                  selected: {_mode},
                  onSelectionChanged: (s) => setState(() => _mode = s.first),
                ),
                // Échantillon avec un défaut : le reste du lot passe en contrôle 100 %.
                if (_mode == 'echantillon' && rejet > 0)
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: TextButton.icon(
                      key: const Key('passer-100'),
                      onPressed: () async {
                        final ok = await executer(
                          context,
                          () => ref.read(fluxRepoProvider).passerEn100(p.piece.id, acteur: ref.read(acteurProvider)),
                        );
                        if (ok) setState(() => _mode = '100');
                      },
                      icon: const Icon(Icons.zoom_in),
                      label: Text(l.passerEn100),
                    ),
                  ),
                const SizedBox(height: 12),
              ],
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      key: const Key('controle-quantite'),
                      controller: _controlee,
                      inputFormatters: chiffres,
                      decoration: InputDecoration(labelText: l.quantiteControlee),
                      onChanged: (_) => setState(() {}),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      key: const Key('controle-rejet'),
                      controller: _rejetee,
                      inputFormatters: chiffres,
                      decoration: InputDecoration(labelText: l.quantiteRejetee),
                      onChanged: (_) => setState(() {}),
                    ),
                  ),
                ],
              ),
              if (rejet > 0) ...[
                const SizedBox(height: 14),
                Text(
                  l.motifRejet,
                  style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.rouge),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final m in motifs)
                      ChoiceChip(
                        key: Key('rejet-${m.id}'),
                        label: Text(l.libelleMotif(m)),
                        selected: _motif == m.id,
                        onSelected: (v) => setState(() => _motif = v ? m.id : null),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _texte,
                  decoration: InputDecoration(labelText: l.precision, isDense: true),
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: 10),
                Wrap(
                  key: const Key('controle-decision'),
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final d in decisions)
                      ChoiceChip(
                        key: Key('decision-${d.name}'),
                        avatar: Icon(switch (d) {
                          _Decision.retouche => Icons.build_outlined,
                          _Decision.rebut => Icons.delete_outline,
                          _Decision.refaire => Icons.replay,
                          _Decision.derogation => Icons.handshake_outlined,
                        }, size: 18),
                        label: Text(switch (d) {
                          _Decision.retouche => l.decisionRetouche,
                          _Decision.rebut => l.decisionRebut,
                          _Decision.refaire => l.decisionRefaire,
                          _Decision.derogation => l.decisionDerogation,
                        }),
                        selected: _decision == d,
                        onSelected: (_) => setState(() => _decision = d),
                      ),
                  ],
                ),
                if (_decision == _Decision.derogation) ...[
                  const SizedBox(height: 8),
                  TextField(
                    key: const Key('derogation-accord'),
                    controller: _accord,
                    decoration: InputDecoration(labelText: l.derogationAccord, isDense: true),
                    onChanged: (_) => setState(() {}),
                  ),
                ],
                const SizedBox(height: 8),
                Bandeau.alerte(switch (_decision) {
                  _Decision.rebut => l.rejetRebutAide(rejet, controlee - rejet),
                  _Decision.refaire => l.rejetRefaireAide(rejet),
                  _Decision.derogation => l.derogationAide(rejet),
                  _Decision.retouche =>
                    c != null ? l.controleIntermediaireRetoucheAide(rejet) : l.rejetRetoucheAide(rejet, controlee - rejet),
                }),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l.actionAnnuler)),
        FilledButton(
          key: const Key('controle-valider'),
          style: rejet > 0 && _decision != _Decision.derogation ? FilledButton.styleFrom(backgroundColor: AppColors.rouge) : null,
          onPressed: () async {
            final perdu = rejet > 0 && (_decision == _Decision.rebut || _decision == _Decision.refaire);
            final accord = rejet > 0 && _decision == _Decision.derogation ? _accord.text : null;
            final flux = ref.read(fluxRepoProvider);
            final acteur = ref.read(acteurProvider);
            final ok = await executer(
              context,
              () => c != null
                  ? flux.enregistrerControleIntermediaire(
                      c.operation.id,
                      quantiteControlee: controlee,
                      quantiteRejetee: rejet,
                      motifId: rejet > 0 ? _motif : null,
                      motifTexte: rejet > 0 ? _texte.text : null,
                      rebut: perdu,
                      derogationAccord: accord,
                      acteur: acteur,
                    )
                  : flux.enregistrerControle(
                      p!.piece.id,
                      quantiteControlee: controlee,
                      quantiteRejetee: rejet,
                      motifId: rejet > 0 ? _motif : null,
                      motifTexte: rejet > 0 ? _texte.text : null,
                      mode: _mode,
                      rebut: perdu,
                      refaire: rejet > 0 && _decision == _Decision.refaire,
                      derogationAccord: accord,
                      acteur: acteur,
                    ),
              succes: c != null
                  ? l.controleFait
                  : rejet == 0 || _decision == _Decision.derogation
                  ? l.controleConforme
                  : (perdu ? l.controleRebut(rejet) : l.controleRejete),
            );
            if (ok && context.mounted) Navigator.of(context).pop();
          },
          child: Text(rejet > 0 && _decision != _Decision.derogation ? l.rejeter : l.valider),
        ),
      ],
    );
  }
}

// ======================================================================= Tarification
final tempsPieceProvider = FutureProvider.family<double, String>((ref, id) => ref.watch(fluxRepoProvider).tempsReelMinutes(id));

class TarificationPage extends ConsumerWidget {
  const TarificationPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final ok = peutConfirmer(ref, EtapeCode.tarification) && aLeDroit(ref, Droit.voirPrix);
    return PageEtape(
      etape: EtapeCode.tarification,
      vide: l.aucunePieceEtape,
      aide: l.aideTarification,
      infos: (context, ref, p) {
        final t = ref.watch(tempsPieceProvider(p.piece.id)).value;
        if (t == null) return null;
        // « 11 h 19 · 7,4 min/pièce » plutôt que « 679 min ».
        final parPiece = p.piece.quantite > 0
            ? ' · ${NumberFormat('#0.0', Localizations.localeOf(context).languageCode).format(t / p.piece.quantite)} ${l.minParPiece}'
            : '';
        return Text('${l.tempsReel} : ${formatDuree(Duration(minutes: t.round()))}$parPiece', style: const TextStyle(fontSize: 12));
      },
      actions: (context, ref, p) => [
        if (ok)
          FilledButton.tonalIcon(
            key: Key('prix-${p.piece.id}'),
            onPressed: () => showDialog<void>(
              context: context,
              builder: (_) => PrixDialog(p: p),
            ),
            icon: const Icon(Icons.sell_outlined),
            label: Text(l.fixerPrix),
          ),
      ],
    );
  }
}

/// Clé : pièce, retouche facturée (R2), frais divers (R4) encodés « libellé\tmontant » par ligne.
final _propositionProvider = FutureProvider.family<PropositionPrix?, (String, bool, String)>(
  (ref, k) => ref
      .watch(tarificationRepoProvider)
      .proposer(
        k.$1,
        facturerRetouche: k.$2,
        fraisDivers: [
          for (final x in k.$3.split('\n'))
            if (x.contains('\t')) (libelle: x.split('\t').first, montant: double.tryParse(x.split('\t').last) ?? 0),
        ],
      ),
);

/// Prix par pièce : proposé par la méthode de l'atelier (détail affiché), décidé par une personne.
class PrixDialog extends ConsumerStatefulWidget {
  const PrixDialog({super.key, required this.p});
  final PieceSuivi p;

  @override
  ConsumerState<PrixDialog> createState() => _PrixDialogState();
}

class _PrixDialogState extends ConsumerState<PrixDialog> {
  final _prix = TextEditingController();
  bool _prerempli = false;
  bool _retouche = false;
  String? _dernierPropose;
  final _frais = <(TextEditingController, TextEditingController)>[];

  @override
  void dispose() {
    _prix.dispose();
    for (final (a, b) in _frais) {
      a.dispose();
      b.dispose();
    }
    super.dispose();
  }

  String get _cleFrais => [
    for (final (a, b) in _frais)
      if ((double.tryParse(b.text.trim().replaceAll(',', '.')) ?? 0) > 0)
        '${a.text.trim().isEmpty ? '—' : a.text.trim().replaceAll('\t', ' ').replaceAll('\n', ' ')}\t${double.parse(b.text.trim().replaceAll(',', '.'))}',
  ].join('\n');

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final prop = ref.watch(_propositionProvider((widget.p.piece.id, _retouche, _cleFrais)));
    final temps = ref.watch(tempsPieceProvider(widget.p.piece.id)).value;
    final pr = prop.value ?? prop.unwrapPrevious().value;
    final convenu = widget.p.piece.prixConvenu;
    if (!_prerempli && prop.hasValue) {
      _prerempli = true;
      // D4 / R3 : le prix convenu (devis accepté, prix fixe) passe avant le calcul.
      if (convenu != null) {
        _prix.text = convenu.toStringAsFixed(2);
      } else if (pr != null && pr.cout + pr.totalFraisDivers > 0) {
        _prix.text = _dernierPropose = pr.unitaire.toStringAsFixed(2);
      }
    } else if (prop.hasValue && convenu == null && pr != null && _dernierPropose != null && _prix.text == _dernierPropose) {
      // Retouche facturée / frais divers changés : le prix proposé suit (s'il n'a pas été retapé).
      final n = pr.unitaire.toStringAsFixed(2);
      if (n != _dernierPropose) _prix.text = _dernierPropose = n;
    }
    Widget ligne(String a, String b, {bool gras = false}) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Expanded(
            child: Text(a, style: TextStyle(fontWeight: gras ? FontWeight.w700 : null)),
          ),
          Text(b, style: TextStyle(fontWeight: gras ? FontWeight.w700 : FontWeight.w600)),
        ],
      ),
    );
    return AlertDialog(
      title: Text('${l.prixUnitaire} · ${widget.p.numero} ${widget.p.piece.designation}'),
      content: SizedBox(
        width: 500,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (temps != null) ligne(l.tempsReel, l.minutes(temps.toStringAsFixed(0))),
            if (prop.isLoading) const LinearProgressIndicator(),
            if (pr == null && prop.hasValue)
              Text(l.aucuneMethodeTarif, style: const TextStyle(fontSize: 12, color: AppColors.texteSecondaire)),
            if (pr != null) ...[
              const Divider(),
              ligne(l.elementTemps, montantDa(context, pr.coutTemps)),
              for (final t in pr.temps)
                Padding(
                  padding: const EdgeInsetsDirectional.only(start: 12),
                  child: Text(
                    '${t.machine} : ${l.minutes(t.minutes.toStringAsFixed(0))} × ${t.tauxHoraire == null ? l.tauxNonSaisi : l.tauxParHeure(t.tauxHoraire!.toStringAsFixed(0))}',
                    style: const TextStyle(fontSize: 12, color: AppColors.texteSecondaire),
                  ),
                ),
              if (pr.minutesRetouche > 0)
                SwitchListTile(
                  key: const Key('facturer-retouche'),
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  value: _retouche,
                  onChanged: (v) => setState(() => _retouche = v),
                  title: Text(l.facturerRetouche(pr.minutesRetouche.toStringAsFixed(0))),
                  subtitle: Text(l.facturerRetoucheAide, style: const TextStyle(fontSize: 11)),
                ),
              ligne(l.elementMatiere, montantDa(context, pr.coutMatiere)),
              ligne(l.elementExterieur, montantDa(context, pr.fraisExterieurs)),
              ligne(l.margeLibelle(pr.margePct.toStringAsFixed(1)), montantDa(context, pr.total - pr.cout - pr.totalFraisDivers)),
              for (final (i, (a, b)) in _frais.indexed)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          key: Key('frais-libelle-$i'),
                          controller: a,
                          decoration: InputDecoration(isDense: true, labelText: l.fraisDiversLibelle),
                          onChanged: (_) => setState(() {}),
                        ),
                      ),
                      const SizedBox(width: 8),
                      SizedBox(
                        width: 120,
                        child: TextField(
                          key: Key('frais-montant-$i'),
                          controller: b,
                          inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))],
                          decoration: const InputDecoration(isDense: true, suffixText: 'DA'),
                          onChanged: (_) => setState(() {}),
                        ),
                      ),
                      IconButton(
                        tooltip: l.actionSupprimer,
                        icon: const Icon(Icons.close, size: 18),
                        onPressed: () => setState(() {
                          final x = _frais.removeAt(i);
                          x.$1.dispose();
                          x.$2.dispose();
                        }),
                      ),
                    ],
                  ),
                ),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton.icon(
                  key: const Key('ajouter-frais'),
                  onPressed: () => setState(() => _frais.add((TextEditingController(), TextEditingController()))),
                  icon: const Icon(Icons.add, size: 18),
                  label: Text(l.ajouterFraisDivers),
                ),
              ),
              ligne(l.totalPieces(pr.quantite), montantDa(context, pr.total), gras: true),
              ligne(l.prixPropose, montantDa(context, pr.unitaire), gras: true),
              for (final m in pr.manques)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Bandeau.alerte(switch (m) {
                    ManqueTarif.tauxMachine => l.manqueTaux,
                    ManqueTarif.tempsNonSaisi => l.manqueTemps,
                    ManqueTarif.prixMatiere => l.manquePrixMatiere,
                  }),
                ),
            ],
            if (convenu != null) ...[
              const Divider(),
              ligne(l.prixConvenu, montantDa(context, convenu), gras: true),
              if (pr != null && pr.cout > 0 && pr.quantite > 0)
                Builder(
                  builder: (context) {
                    final coutUnitaire = pr.cout / pr.quantite;
                    final ecart = convenu - coutUnitaire;
                    return Padding(
                      key: const Key('ecart-prix-convenu'),
                      padding: const EdgeInsets.only(top: 6),
                      child: ecart >= 0
                          ? Bandeau.succes(l.prixConvenuGain(montantDa(context, coutUnitaire), montantDa(context, ecart)))
                          : Bandeau.erreur(l.prixConvenuPerte(montantDa(context, coutUnitaire), montantDa(context, -ecart))),
                    );
                  },
                ),
            ],
            const SizedBox(height: 14),
            TextField(
              key: const Key('prix-saisie'),
              controller: _prix,
              autofocus: true,
              inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))],
              decoration: InputDecoration(labelText: l.prixUnitaireDa, helperText: l.prixUnitaireAide, suffixText: 'DA'),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l.actionAnnuler)),
        FilledButton(
          key: const Key('prix-valider'),
          onPressed: () async {
            final prix = double.tryParse(_prix.text.trim().replaceAll(',', '.'));
            if (prix == null) {
              afficherMessage(context, l.erreurNombre, erreur: true);
              return;
            }
            final m = pr == null ? null : await ref.read(tarificationRepoProvider).methodeActive();
            if (!context.mounted) return;
            final ok = await executerAvance(
              context,
              ref,
              () => ref
                  .read(fluxRepoProvider)
                  .fixerPrix(
                    widget.p.piece.id,
                    prixUnitaire: prix,
                    prixPropose: pr?.unitaire,
                    methodeId: m?.id,
                    methodeVersion: m?.version,
                    detail: pr?.toJson(),
                    acteur: ref.read(acteurProvider),
                  ),
              pieceId: widget.p.piece.id,
              numero: widget.p.numero,
            );
            if (ok && context.mounted) Navigator.of(context).pop();
          },
          child: Text(l.actionConfirmer),
        ),
      ],
    );
  }
}

// ======================================================================= Archive
class ArchivePage extends ConsumerWidget {
  const ArchivePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final prix = aLeDroit(ref, Droit.voirPrix);
    return PageEtape(
      etape: EtapeCode.archive,
      vide: l.aucuneArchive,
      infos: (context, _, p) => !prix || p.piece.prixFinal == null
          ? null
          : Text('${montantDa(context, p.piece.prixFinal!)} / ${l.unitePiece}', style: const TextStyle(fontSize: 12)),
      actions: (_, _, _) => const [],
    );
  }
}
