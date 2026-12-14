import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../data/repositories/atelier_repository.dart';
import '../../data/repositories/machines_repository.dart';
import '../../domain/etapes.dart';
import '../../l10n/l10n.dart';
import '../../providers.dart';
import '../commun/disposition.dart';
import '../commun/widgets.dart';
import '../impression/impression.dart';
import '../settings/machines_tab.dart';
import 'commun_production.dart';
import 'machine_en_direct.dart';
import 'etapes_pages.dart';

final aAffecterProvider = StreamProvider<List<PieceAAffecter>>((ref) => ref.watch(atelierRepoProvider).surveillerAAffecter());
final filesMachinesProvider = StreamProvider<List<FileMachine>>((ref) => ref.watch(atelierRepoProvider).surveillerFiles());
final fichesEnAttenteProvider = StreamProvider<Set<String>>((ref) => ref.watch(atelierRepoProvider).surveillerFichesEnAttente());

// ======================================================================= Affectation
/// Affectation (maquette) : à gauche les pièces à affecter, à droite la file de chaque machine.
class AffectationPage extends ConsumerWidget {
  const AffectationPage({super.key, this.rejeteesSeulement = false});
  final bool rejeteesSeulement;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final aAffecter = ref.watch(aAffecterProvider);
    final files = ref.watch(filesMachinesProvider);
    final gauche = Card(
      child: aAffecter.when(
        skipLoadingOnReload: true,
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Bandeau.erreur(l.erreurInattendue('$e')),
        data: (tout) {
          final pieces = rejeteesSeulement ? tout.where((p) => p.rejetee).toList() : tout;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
                child: Text(
                  rejeteesSeulement ? l.piecesRejetees(pieces.length) : l.aAffecterTitre(pieces.length),
                  style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.bleuNuit),
                ),
              ),
              const Divider(),
              Expanded(
                child: pieces.isEmpty
                    ? ListeVide(rejeteesSeulement ? l.aucuneRejetee : l.rienAAffecter)
                    : ListView.separated(
                        itemCount: pieces.length,
                        separatorBuilder: (_, _) => const Divider(),
                        itemBuilder: (context, i) => _CarteAAffecter(p: pieces[i]),
                      ),
              ),
            ],
          );
        },
      ),
    );
    if (rejeteesSeulement) return gauche;
    return PanneauxRedimensionnables(
      cle: 'affectation.liste',
      premier: gauche,
      second: files.when(
            skipLoadingOnReload: true,
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Bandeau.erreur(l.erreurInattendue('$e')),
            data: (fs) => fs.isEmpty
                ? ListeVide(l.aucuneMachine, icone: Icons.precision_manufacturing_outlined)
                : DefilementHorizontal(children: [
                    for (final f in fs)
                      Row(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                        _ColonneMachine(f: f),
                        const PoigneeLargeur(cle: 'affectation.colonne', defaut: 300, min: 220, max: 520, epaisseur: 10, visible: false),
                      ]),
                  ]),
          ),
    );
  }
}

class _CarteAAffecter extends ConsumerWidget {
  const _CarteAAffecter({required this.p});
  final PieceAAffecter p;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final numero = p.piece.numero ?? '—';
    final tuile = ListTile(
      key: Key('a-affecter-${p.piece.id}'),
      title: Wrap(
        spacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(
            numero,
            style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.bleuNuit),
          ),
          Text(p.piece.designation, style: const TextStyle(fontWeight: FontWeight.w600)),
          Text(p.rejetee && p.rejetQuantite > 0 ? l.aRetoucherSur(p.rejetQuantite, p.piece.quantite) : '× ${p.piece.quantite}',
              style: TextStyle(color: p.rejetee ? AppColors.statutRejete : AppColors.texteSecondaire, fontWeight: p.rejetee ? FontWeight.w600 : null)),
        ],
      ),
      subtitle: Padding(
        padding: const EdgeInsets.only(top: 4),
        child: Wrap(
          spacing: 8,
          runSpacing: 4,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            if (p.rejetee) Etiquette(l.rejetee, fond: AppColors.statutRejeteFond, couleur: AppColors.statutRejete),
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
                  Text(p.typeMachine!, style: const TextStyle(fontSize: 12, color: AppColors.texteSecondaire)),
                ],
              ),
            TexteDelai(p.delai),
          ],
        ),
      ),
      trailing: FilledButton.tonal(
        key: Key('affecter-${p.piece.id}'),
        onPressed: () => showDialog<void>(
          context: context,
          builder: (_) => AffecterDialog(p: p),
        ),
        child: Text(l.affecter),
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
  final base = p.rejetMotifLibelle ?? (p.rejetMotifCode == null ? null : (LibellesMetier(l).motifCode(p.rejetMotifCode!) ?? p.rejetMotifCode));
  final t = p.rejetTexte?.trim();
  if (base == null) return t == null || t.isEmpty ? null : t;
  return t == null || t.isEmpty ? base : '$base — $t';
}

/// « Op. 1/2 · Tournage » quand la gamme a plusieurs opérations.
String libelleOperation(AppLocalizations l, PieceAAffecter p) {
  final nom = p.operation.isEmpty ? l.operationParDefaut : p.operation;
  return p.nbOperations > 1 ? l.operationNumero(p.operationsFaites + 1, p.nbOperations, nom) : nom;
}

/// Affecter : machine (en service), ouvrier habilité sur cette machine, quantité, « en premier ».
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
  late final _qte = TextEditingController(
    text:
        '${widget.p.rejetee ? (widget.p.piece.quantite - widget.p.piece.quantiteAcceptee).clamp(1, widget.p.piece.quantite) : widget.p.piece.quantite}',
  );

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

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final toutes = ref.watch(machinesActivesProvider).value ?? const <MachineDetail>[];
    final type = widget.p.typeMachine;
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
    Widget puces(List<MachineDetail> liste) => Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final m in liste)
              ChoiceChip(
                key: Key('choix-machine-${m.machine.id}'),
                avatar: Icon(
                  m.enPanne ? Icons.build_circle : Icons.precision_manufacturing_outlined,
                  size: 18,
                  color: m.enPanne ? AppColors.rouge : (m.machine.type == type ? AppColors.vert : null),
                ),
                label: Text(m.machine.nom),
                selected: _machine == m.machine.id,
                onSelected: m.enPanne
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
            if (widget.p.nbOperations - widget.p.operationsFaites > 1)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(l.operationsSuivantesAide, style: const TextStyle(fontSize: 12, color: AppColors.texteSecondaire)),
              ),
            const SizedBox(height: 12),
            Text(type == null ? l.machine : '${l.machine} · $type', style: const TextStyle(fontSize: 12, color: AppColors.texteSecondaire)),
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
            Text(l.ouvrier, style: const TextStyle(fontSize: 12, color: AppColors.texteSecondaire)),
            const SizedBox(height: 6),
            if (choisie == null)
              Text(l.choisirMachineDabord, style: const TextStyle(fontSize: 13, color: AppColors.texteSecondaire, fontStyle: FontStyle.italic)),
            if (choisie != null && ouvriers.isEmpty) Bandeau.alerte(l.aucunOuvrierMachine),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final u in ouvriers)
                  ChoiceChip(
                    key: Key('choix-ouvrier-${u.id}'),
                    label: Text(u.nom),
                    selected: _ouvrier == u.id,
                    onSelected: (v) => setState(() => _ouvrier = v ? u.id : null),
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
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    decoration: InputDecoration(labelText: l.quantite),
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
          ],
        ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l.actionAnnuler)),
        FilledButton(
          key: const Key('affecter-valider'),
          onPressed: _machine == null || _ouvrier == null
              ? null
              : () async {
                  String? affectationId;
                  final ok = await executer(
                    context,
                    () async => affectationId = await ref
                        .read(atelierRepoProvider)
                        .affecter(
                          pieceId: widget.p.piece.id,
                          machineId: _machine!,
                          ouvrierId: _ouvrier!,
                          quantite: int.tryParse(_qte.text),
                          enPremier: _enPremier,
                          acteur: ref.read(acteurProvider),
                        ),
                    succes: l.affectationFaite,
                  );
                  if (!ok || !context.mounted) return;
                  final papier = ouvriers.where((u) => u.id == _ouvrier).firstOrNull?.fichePapierDefaut ?? false;
                  Navigator.of(context).pop();
                  if (papier) {
                    // « Fiche papier par défaut » : l'impression s'ouvre tout de suite.
                    final files = await ref.read(atelierRepoProvider).surveillerFiles().first;
                    final t = [for (final f in files) ...f.travaux].where((x) => x.affectation.id == affectationId).toList();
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

class _ColonneMachine extends ConsumerWidget {
  const _ColonneMachine({required this.f});
  final FileMachine f;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final panne = f.machine.statut == MachinesRepository.statutEnPanne;
    final etat = etatMachine(f).etat;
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
                            const SizedBox(height: 4),
                            EtatMachineEnDirect(f: f),
                          ],
                        ),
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
                      : ReorderableListView.builder(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          buildDefaultDragHandles: false,
                          itemCount: f.travaux.length,
                          onReorderItem: (ancien, nouveau) {
                            if (nouveau == ancien) return;
                            executer(context, () => repo.deplacer(f.travaux[ancien].affectation.id, nouveau - ancien, acteur: acteur));
                          },
                          itemBuilder: (context, i) {
                            final t = f.travaux[i];
                            final (etat, couleur) = t.enCours
                                ? (l.enCours, AppColors.vert)
                                : t.enPause
                                ? (l.enPause, AppColors.orange)
                                : (l.enFile, AppColors.texteSecondaire);
                            return ReorderableDragStartListener(
                              key: Key('travail-${t.affectation.id}'),
                              index: i,
                              child: ListTile(
                                dense: true,
                                mouseCursor: SystemMouseCursors.grab,
                                leading: CircleAvatar(
                                  radius: 13,
                                  backgroundColor: couleur.withValues(alpha: 0.15),
                                  child: Text(
                                    '${i + 1}',
                                    style: TextStyle(fontSize: 12, color: couleur, fontWeight: FontWeight.w700),
                                  ),
                                ),
                                // Numéro puis désignation sur sa propre ligne (pas de « · » orphelin en début de ligne).
                                title: Text.rich(
                                  TextSpan(children: [
                                    TextSpan(text: t.numero, style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.bleuNuit, fontFamily: AppFonts.latin)),
                                    TextSpan(text: '\n${t.designation}'),
                                  ]),
                                  style: const TextStyle(fontWeight: FontWeight.w600),
                                ),
                                subtitle: Text(
                                  '${t.operation} · ${t.ouvrierNom ?? '—'} · × ${t.affectation.quantite}\n$etat'
                                  '${t.affectation.retouche ? ' · ${l.retouche}' : ''}',
                                  style: TextStyle(fontSize: 12, color: couleur == AppColors.texteSecondaire ? null : couleur),
                                ),
                                isThreeLine: true,
                                trailing: PopupMenuButton<String>(
                                  key: Key('menu-travail-${t.affectation.id}'),
                                  onSelected: (a) => executer(context, () async {
                                    switch (a) {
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
                                    }
                                  }),
                                  itemBuilder: (_) => [
                                    PopupMenuItem(value: 'imprimer', child: Text(l.imprimerFiche)),
                                    PopupMenuItem(value: 'premier', child: Text(l.enPremier)),
                                    PopupMenuItem(value: 'monter', child: Text(l.monter)),
                                    PopupMenuItem(value: 'descendre', child: Text(l.descendre)),
                                    if (!t.enCours) PopupMenuItem(value: 'retirer', child: Text(l.retirerDeLaFile)),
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

// ======================================================================= Notifications
/// Notifications du répartiteur : pièces rejetées au contrôle, à réaffecter.
class NotificationsPage extends StatelessWidget {
  const NotificationsPage({super.key});

  @override
  Widget build(BuildContext context) => const AffectationPage(rejeteesSeulement: true);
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
  String _filtre = '';

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final files = ref.watch(filesMachinesProvider).value ?? const <FileMachine>[];
    // Recherche : n°, pièce, opération, machine ou ouvrier (des centaines de travaux en file).
    final travaux = [
      for (final f in files)
        for (final t in f.travaux)
          if (_filtre.isEmpty ||
              '${t.numero} ${t.designation} ${t.operation} ${t.machineNom} ${t.ouvrierNom ?? ''}'.toLowerCase().contains(_filtre))
            t,
    ];
    final fabrication = ref.watch(piecesEtapeProvider(EtapeCode.fabrication.name)).value ?? const [];
    final imprimees = ref.watch(fichesEnAttenteProvider).value ?? const <String>{};
    return ListView(
      children: [
        Text(l.aideSaisie, style: const TextStyle(fontSize: 12, color: AppColors.texteSecondaire)),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: Text(
                l.fichesASaisir(travaux.length),
                style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.bleuNuit),
              ),
            ),
            SizedBox(
              width: 300,
              child: TextField(
                key: const Key('saisie-recherche'),
                decoration: InputDecoration(prefixIcon: const Icon(Icons.search), hintText: l.rechercherFiche, isDense: true),
                onChanged: (v) => setState(() => _filtre = v.trim().toLowerCase()),
              ),
            ),
            const SizedBox(width: 12),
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
        Card(
          child: travaux.isEmpty
              ? Padding(padding: const EdgeInsets.all(24), child: ListeVide(l.aucuneFiche))
              : Column(
                  children: [
                    for (final t in travaux)
                      ListTile(
                        key: Key('saisie-${t.affectation.id}'),
                        title: Text('${t.numero} · ${t.designation} · ${t.operation}', style: const TextStyle(fontWeight: FontWeight.w600)),
                        subtitle: Wrap(
                          spacing: 8,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text('${t.machineNom} · ${t.ouvrierNom ?? '—'} · × ${t.affectation.quantite}'),
                            if (imprimees.contains(t.affectation.id))
                              Etiquette(l.ficheImprimee, fond: AppColors.alerteFond, couleur: AppColors.alerteTexte),
                          ],
                        ),
                        trailing: FilledButton.tonalIcon(
                          key: Key('saisir-${t.affectation.id}'),
                          onPressed: t.enCours || t.enPause
                              ? null
                              : () => showDialog<void>(
                                  context: context,
                                  builder: (_) => SaisieFicheDialog(t: t),
                                ),
                          icon: const Icon(Icons.edit_note),
                          label: Text(t.enCours || t.enPause ? l.pointeSurTelephone : l.saisirFiche),
                        ),
                      ),
                  ],
                ),
        ),
        const SizedBox(height: 20),
        Text(
          l.passerSansTemps,
          style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.bleuNuit),
        ),
        const SizedBox(height: 4),
        Text(l.passerSansTempsAide, style: const TextStyle(fontSize: 12, color: AppColors.texteSecondaire)),
        const SizedBox(height: 6),
        Card(
          child: fabrication.isEmpty
              ? Padding(padding: const EdgeInsets.all(24), child: ListeVide(l.aucunePieceEtape))
              : Column(
                  children: [
                    for (final p in fabrication)
                      LignePiece(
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
                                () => ref.read(fluxRepoProvider).avancer(p.piece.id, sansTemps: true, acteur: ref.read(acteurProvider)),
                                pieceId: p.piece.id,
                                numero: p.numero,
                              );
                            },
                            icon: const Icon(Icons.fast_forward),
                            label: Text(l.passerSansTemps),
                          ),
                        ],
                      ),
                  ],
                ),
        ),
        const SizedBox(height: 24),
      ],
    );
  }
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

  @override
  void dispose() {
    _qte.dispose();
    super.dispose();
  }

  DateTime _a(TimeOfDay t) => DateTime(_jour.year, _jour.month, _jour.day, t.hour, t.minute).toUtc();

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final locale = Localizations.localeOf(context).languageCode;
    Widget heure(String libelle, TimeOfDay? v, ValueChanged<TimeOfDay> ok, Key key) => OutlinedButton.icon(
      key: key,
      onPressed: () async {
        final t = await showTimePicker(
            context: context, initialTime: v ?? TimeOfDay.fromDateTime(_jour), initialEntryMode: TimePickerEntryMode.input);
        if (t != null) setState(() => ok(t));
      },
      icon: const Icon(Icons.schedule),
      label: Text(v == null ? libelle : '$libelle : ${v.format(context)}'),
    );
    return AlertDialog(
      title: Text('${l.saisirFiche} · ${widget.t.numero}'),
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
                Expanded(child: heure(l.fin, _fin, (t) => _fin = t, const Key('fiche-fin'))),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              key: const Key('fiche-quantite'),
              controller: _qte,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                labelText: l.quantiteFaite,
                helperText: '≤ ${widget.t.affectation.quantite}',
                errorText: (int.tryParse(_qte.text) ?? 0) > widget.t.affectation.quantite ? l.erreurQuantiteFaite(widget.t.affectation.quantite) : null,
              ),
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
                  final ok = await executer(
                    context,
                    () => ref
                        .read(atelierRepoProvider)
                        .saisirFiche(
                          widget.t.affectation.id,
                          debut: _a(_debut!),
                          fin: _a(_fin!),
                          quantite: int.tryParse(_qte.text) ?? 0,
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
