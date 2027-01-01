import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../data/db/database.dart';
import '../../data/repositories/clients_repository.dart';
import '../../data/repositories/commandes_repository.dart';
import '../../data/repositories/suivi_repository.dart' show PieceSuivi;
import '../../domain/etapes.dart';
import '../../domain/permissions.dart';
import '../../l10n/l10n.dart';
import '../../providers.dart';
import '../commun/cible.dart';
import '../commun/filtres.dart';
import '../commun/widgets.dart';
import '../settings/clients_tab.dart';
import '../shell/sections.dart';
import 'aller_a.dart';
import 'commandes_changements.dart';
import 'commun_production.dart';
import 'etapes_pages.dart' show filtresEtapesProvider;
import '../../core/util/delais.dart';

/// Commandes affichées ; la recherche porte sur toutes (n°, client, BC, pièces).
class _LimiteCommandes extends Notifier<int> {
  static const page = 200;
  @override
  int build() => page;
  void plus() => state += page;
}

final _limiteCommandesProvider = NotifierProvider<_LimiteCommandes, int>(_LimiteCommandes.new);

/// En cours (par défaut), terminées ou toutes.
class _StatutChoisi extends Notifier<StatutCommandes> {
  @override
  StatutCommandes build() => StatutCommandes.enCours;
  void choisir(StatutCommandes s) => state = s;
}

final statutCommandesProvider = NotifierProvider<_StatutChoisi, StatutCommandes>(_StatutChoisi.new);
const _cleFiltre = 'commandes';
final commandesListeProvider = StreamProvider<List<CommandeResume>>((ref) {
  final f = ref.watch(filtresEtapesProvider.select((m) => m[_cleFiltre])) ?? FiltreListe.vide;
  return ref
      .watch(commandesRepoProvider)
      .surveiller(
        filtre: f.texte,
        clientId: f.clientId,
        enRetard: f.enRetard,
        periode: f.periode,
        statut: ref.watch(statutCommandesProvider),
        parClient: ref.watch(voitClientsProvider),
        limite: ref.watch(_limiteCommandesProvider),
      );
});
final _clientsCommandesProvider = StreamProvider<Map<String, String>>(
  (ref) => ref.watch(suiviRepoProvider).surveillerClients(inclureArchives: true),
);

/// Commandes : la société d'abord, puis les pièces (maquette).
class CommandesPage extends ConsumerStatefulWidget {
  const CommandesPage({super.key});

  @override
  ConsumerState<CommandesPage> createState() => _CommandesPageState();
}

class _CommandesPageState extends ConsumerState<CommandesPage> {
  int? _jetonCible;

  void _filtrer(FiltreListe f) => ref.read(filtresEtapesProvider.notifier).definir(_cleFiltre, f);

  /// « Aller à la pièce » : enlève les filtres, puis cherche le numéro si la commande est ancienne.
  void _suivreCible(Cible? c, List<CommandeResume>? cmds, FiltreListe filtre) {
    if (c == null || cmds == null || c.jeton == _jetonCible) return;
    if (cmds.any((x) => x.commande.id == c.id)) {
      _jetonCible = c.jeton;
      return;
    }
    // Une commande terminée n'est pas dans « En cours » : on montre toutes les commandes.
    if (ref.read(statutCommandesProvider) != StatutCommandes.toutes) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) ref.read(statutCommandesProvider.notifier).choisir(StatutCommandes.toutes);
      });
      return;
    }
    final suivant = filtre.actif ? FiltreListe.vide : FiltreListe(texte: c.numero);
    if (!filtre.actif) _jetonCible = c.jeton;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _filtrer(suivant);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final filtre = ref.watch(filtresEtapesProvider)[_cleFiltre] ?? FiltreListe.vide;
    final session = ref.watch(sessionProvider)!;
    final peutValider = session.permissions.confirme(EtapeCode.commande);
    final liste = ref.watch(commandesListeProvider);
    final statut = ref.watch(statutCommandesProvider);
    _suivreCible(ciblePour(ref.watch(cibleProvider), Section.commandes), liste.isLoading ? null : liste.value, filtre);
    final plus = (liste.value?.length ?? 0) >= ref.watch(_limiteCommandesProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BarreOnglet(
          actions: [
            if (peutConfirmer(ref, EtapeCode.commande))
              FilledButton.icon(
                key: const Key('nouvelle-commande'),
                onPressed: ref.watch(lectureSeuleProvider) ? null : () => ouvrirNouvelleCommande(context),
                icon: const Icon(Icons.add),
                label: Text(l.nouvelleCommande),
              ),
            SegmentedButton<StatutCommandes>(
              key: const Key('commandes-statut'),
              showSelectedIcon: false,
              segments: [
                ButtonSegment(value: StatutCommandes.enCours, label: Text(l.commandesEnCours)),
                ButtonSegment(value: StatutCommandes.terminees, label: Text(l.commandesTerminees)),
                ButtonSegment(value: StatutCommandes.toutes, label: Text(l.commandesToutes)),
              ],
              selected: {statut},
              onSelectionChanged: (s) => ref.read(statutCommandesProvider.notifier).choisir(s.first),
            ),
            BarreFiltres(
              libelleDate: l.dateDeCommande,
              maintenant: ref.watch(horlogeProvider).maintenant(),
              cleChamp: const Key('commandes-recherche'),
              filtre: filtre,
              onChange: _filtrer,
              aide: l.rechercherCommande,
              attente: const Duration(milliseconds: 300),
              clients: ref.watch(_clientsCommandesProvider).value ?? const {},
            ),
          ],
        ),
        Expanded(
          child: liste.when(
            skipLoadingOnReload: true,
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Bandeau.erreur(l.erreurInattendue('$e')),
            data: (cmds) => cmds.isEmpty && filtre.actif
                ? AucunResultat(
                    onEffacer: () => _filtrer(FiltreListe.vide),
                    autre: statut == StatutCommandes.toutes
                        ? null
                        : FilledButton.tonalIcon(
                            key: const Key('commandes-chercher-partout'),
                            onPressed: () => ref.read(statutCommandesProvider.notifier).choisir(StatutCommandes.toutes),
                            icon: const Icon(Icons.search, size: 18),
                            label: Text(l.chercherPartout),
                          ),
                  )
                : cmds.isEmpty
                ? ListeVide(l.aucuneCommande, icone: Icons.receipt_long_outlined)
                : Card(
                    child: ListeCiblable(
                      section: Section.commandes,
                      ids: [for (final c in cmds) c.commande.id],
                      pied: !plus
                          ? null
                          : Padding(
                              padding: const EdgeInsets.all(12),
                              child: Center(
                                child: OutlinedButton.icon(
                                  key: const Key('commandes-afficher-plus'),
                                  onPressed: ref.read(_limiteCommandesProvider.notifier).plus,
                                  icon: const Icon(Icons.expand_more),
                                  label: Text(l.afficherPlus(cmds.length)),
                                ),
                              ),
                            ),
                      itemBuilder: (context, i) {
                        final c = cmds[i];
                        return ListTile(
                          key: Key('commande-${c.commande.id}'),
                          onTap: () => showDialog<void>(
                            context: context,
                            builder: (_) => ListePiecesDialog(
                              titre: '${c.numeroAffiche} · ${nomClient(context, c.societe)}',
                              requete: (commandeId: c.commande.id, tempsNonSaisi: false),
                            ),
                          ),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                          title: Wrap(
                            spacing: 10,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Text(
                                c.numeroAffiche,
                                style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.bleuNuit),
                              ),
                              Text(nomClient(context, c.societe), style: const TextStyle(fontWeight: FontWeight.w600)),
                              if (c.commande.numero == null)
                                Etiquette(l.numeroProvisoire, fond: AppColors.alerteFond, couleur: AppColors.alerteTexte),
                            ],
                          ),
                          subtitle: Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Wrap(
                              spacing: 12,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                Text(l.nombrePieces(c.nombrePieces), style: const TextStyle(fontSize: 12)),
                                Text(
                                  l.commandeeLe(dateCourte(context, c.commande.dateCommande)),
                                  style: const TextStyle(fontSize: 12, color: AppColors.texteSecondaire),
                                ),
                                TexteDelai(c.commande.delai, actif: c.piecesArchivees < c.nombrePieces),
                                if (c.commande.matiereClient)
                                  Etiquette(l.matiereClientCourt, fond: AppColors.neutreFond, couleur: AppColors.neutreTexte),
                                if (c.commande.bcClient != null)
                                  Etiquette(
                                    '${l.bcClientCourt} ${c.commande.bcClient}',
                                    icone: Icons.description_outlined,
                                    couleur: AppColors.bleuAcier,
                                  )
                                // Simple rappel, en gris : beaucoup de clients n'envoient jamais de BC.
                                else if (c.commande.statut != 'annulee' && c.piecesArchivees < c.nombrePieces)
                                  Text(l.bcClientManquant, style: const TextStyle(fontSize: 12, color: AppColors.texteSecondaire)),
                                if (c.commande.ouverte)
                                  Etiquette(l.commandeOuverte, icone: Icons.view_week_outlined, couleur: AppColors.bleuAcier),
                                if (c.commande.statut == 'annulee')
                                  Etiquette(
                                    '${l.commandeAnnuleeCourt}${c.commande.motifAnnulation == null ? '' : ' · ${c.commande.motifAnnulation}'}',
                                    fond: AppColors.erreurFond,
                                    couleur: AppColors.rouge,
                                  ),
                                if (c.piecesArchivees == c.nombrePieces && c.nombrePieces > 0)
                                  Etiquette(l.commandeTerminee, fond: AppColors.succesFond, couleur: AppColors.vert),
                              ],
                            ),
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (c.piecesALaCommande > 0 && peutValider && c.commande.statut != 'annulee')
                                FilledButton.tonal(
                                  key: Key('valider-commande-${c.commande.id}'),
                                  onPressed: () => executer(context, () async {
                                    final flux = ref.read(fluxRepoProvider);
                                    for (final p in await ref.read(commandesRepoProvider).pieces(c.commande.id)) {
                                      if (p.etapeActuelle == EtapeCode.commande.name) {
                                        await flux.avancer(p.id, acteur: ref.read(acteurProvider));
                                      }
                                    }
                                  }, succes: l.commandeValidee(c.numeroAffiche)),
                                  child: Text(l.validerCommande(c.piecesALaCommande)),
                                ),
                              if (peutValider) MenuCommande(c: c),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
          ),
        ),
      ],
    );
  }
}

typedef RequetePieces = ({String? commandeId, bool tempsNonSaisi});
final _piecesProvider = StreamProvider.autoDispose.family<List<PieceSuivi>, RequetePieces>(
  (ref, q) => ref
      .watch(suiviRepoProvider)
      .surveiller(commandeId: q.commandeId, tempsNonSaisi: q.tempsNonSaisi, inclureArchives: q.commandeId != null),
);

/// Petite liste de pièces (celles d'une commande, celles sans temps saisi) : l'étape où se
/// trouve chacune, sa fiche d'un clic, son délai et « Aller à la pièce ».
class ListePiecesDialog extends ConsumerWidget {
  const ListePiecesDialog({super.key, required this.titre, required this.requete, this.aide});
  final String titre;
  final String? aide;
  final RequetePieces requete;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final pieces = [...ref.watch(_piecesProvider(requete)).value ?? const <PieceSuivi>[]];
    if (requete.commandeId != null) pieces.sort((a, b) => a.piece.ligne.compareTo(b.piece.ligne));
    return AlertDialog(
      title: Text(titre),
      content: SizedBox(
        width: 780,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (aide != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(aide!, style: const TextStyle(fontSize: 12, color: AppColors.texteSecondaire)),
              ),
            Flexible(
              child: ListView.separated(
                shrinkWrap: true,
                itemCount: pieces.length,
                separatorBuilder: (_, _) => const Divider(),
                itemBuilder: (_, i) {
                  final p = pieces[i];
                  final annulee = p.piece.statut == 'annulee';
                  return LignePiece(
                    p: p,
                    sousTitre: annulee
                        ? Etiquette(l.commandeAnnuleeCourt, fond: AppColors.erreurFond, couleur: AppColors.rouge)
                        : EtiquetteEtape(p.piece.etapeActuelle),
                    actions: [
                      BoutonDelai(p: p),
                      if (!annulee && p.piece.etapeActuelle != EtapeCode.commande.name) BoutonAllerA(pieceId: p.piece.id),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
      actions: [TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l.actionFermer))],
    );
  }
}

Future<void> ouvrirNouvelleCommande(BuildContext context) async {
  final numero = await showDialog<String>(context: context, builder: (_) => const NouvelleCommandeDialog());
  if (numero != null && context.mounted) afficherMessage(context, context.l10n.commandeCreee);
}

final _clientsActifsProvider = StreamProvider<List<ClientDetail>>((ref) => ref.watch(clientsRepoProvider).surveiller());

class _Ligne {
  final designation = TextEditingController();
  final reference = TextEditingController();
  final quantite = TextEditingController(text: '1');
  final brut = TextEditingController();
  final etat = TextEditingController();
  String priorite = 'normale';
  String? articleId;
  bool reparation = false;

  /// C4 — délai propre à la ligne (null = celui de la commande).
  DateTime? delai;

  void dispose() {
    for (final c in [designation, reference, quantite, brut, etat]) {
      c.dispose();
    }
  }
}

/// Nouvelle commande : client (ou nouveau client), délai, lignes de pièces.
/// Les pièces déjà faites pour ce client sont proposées (gain de temps, § 3).
class NouvelleCommandeDialog extends ConsumerStatefulWidget {
  const NouvelleCommandeDialog({super.key});

  @override
  ConsumerState<NouvelleCommandeDialog> createState() => _NouvelleCommandeDialogState();
}

class _NouvelleCommandeDialogState extends ConsumerState<NouvelleCommandeDialog> {
  final _form = GlobalKey<FormState>();
  String? _clientId;
  String? _contactId;
  DateTime? _delai;
  bool _matiereClient = false;
  bool _ouverte = false;
  final _bc = TextEditingController();
  final _lignes = [_Ligne()];
  List<ArticlesClientData> _articles = const [];
  bool _enCours = false;
  String? _erreur;

  @override
  void dispose() {
    for (final l in _lignes) {
      l.dispose();
    }
    _bc.dispose();
    super.dispose();
  }

  /// C8 — Répéter une ligne en tranches (même article, un délai par tranche).
  Future<void> _tranches(int i) async {
    final r = await showDialog<({int n, int jours})>(context: context, builder: (_) => const _TranchesDialog());
    if (r == null || !mounted) return;
    final x = _lignes[i];
    final depart = x.delai ?? _delai ?? delaiDuJour(ref.read(horlogeProvider).maintenant().add(const Duration(days: 7)));
    setState(() {
      x.delai = depart;
      for (var k = 1; k < r.n; k++) {
        final t = _Ligne()
          ..designation.text = x.designation.text
          ..reference.text = x.reference.text
          ..quantite.text = x.quantite.text
          ..brut.text = x.brut.text
          ..priorite = x.priorite
          ..articleId = x.articleId
          ..delai = depart.add(Duration(days: r.jours * k));
        _lignes.insert(i + k, t);
      }
      _ouverte = true;
    });
  }

  Future<void> _choisirClient(String? id) async {
    setState(() {
      _clientId = id;
      _contactId = null;
    });
    if (id != null) {
      final a = await ref.read(commandesRepoProvider).articlesDuClient(id);
      if (mounted) setState(() => _articles = a);
    }
  }

  Future<void> _nouveauClient() async {
    final nom = await showDialog<String>(context: context, builder: (_) => const ClientDialog());
    if (nom == null) return;
    final clients = await ref.read(clientsRepoProvider).lister(filtre: nom);
    final c = clients.where((x) => x.client.societe == nom).firstOrNull;
    if (c != null) await _choisirClient(c.client.id);
  }

  Future<void> _enregistrer() async {
    final l = context.l10n;
    if (!_form.currentState!.validate()) return;
    if (_clientId == null) return setState(() => _erreur = l.erreurCommandeSansClient);
    if (_delai == null) return setState(() => _erreur = l.erreurDelaiManquant);
    setState(() {
      _enCours = true;
      _erreur = null;
    });
    final ok = await executer(context, () async {
      await ref
          .read(commandesRepoProvider)
          .creer(
            SaisieCommande(
              clientId: _clientId!,
              contactId: _contactId,
              delai: _delai!,
              matiereClient: _matiereClient,
              bcClient: _bc.text,
              ouverte: _ouverte,
              lignes: [
                for (final x in _lignes)
                  SaisieLigne(
                    designation: x.designation.text,
                    reference: x.reference.text,
                    quantite: int.tryParse(x.quantite.text) ?? 0,
                    priorite: x.priorite,
                    brut: x.brut.text,
                    articleClientId: x.articleId,
                    reparation: x.reparation,
                    etatReception: x.reparation ? x.etat.text : null,
                    delai: x.delai,
                  ),
              ],
            ),
            acteur: ref.read(acteurProvider),
            surServeur: ref.read(estServeurProvider),
          );
    });
    if (!mounted) return;
    setState(() => _enCours = false);
    if (ok) Navigator.of(context).pop('ok');
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final clients = ref.watch(_clientsActifsProvider).value ?? const [];
    final client = clients.where((c) => c.client.id == _clientId).firstOrNull;
    return AlertDialog(
      title: Text(l.nouvelleCommande),
      content: SizedBox(
        width: 1040,
        child: Form(
          key: _form,
          // Une erreur affichée s'efface dès que la valeur est corrigée.
          autovalidateMode: AutovalidateMode.onUserInteractionIfError,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l.etapeSociete,
                  style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.bleuNuit),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      // Liste avec recherche : on tape quelques lettres de la société.
                      child: DropdownMenu<String>(
                        key: const Key('cmd-client'),
                        initialSelection: _clientId,
                        expandedInsets: EdgeInsets.zero,
                        enableFilter: true,
                        requestFocusOnTap: true,
                        menuHeight: 320,
                        leadingIcon: const Icon(Icons.search, size: 20),
                        label: Text('${l.societe} *'),
                        dropdownMenuEntries: [for (final c in clients) DropdownMenuEntry(value: c.client.id, label: c.client.societe)],
                        onSelected: _choisirClient,
                      ),
                    ),
                    const SizedBox(width: 8),
                    TextButton.icon(
                      key: const Key('cmd-nouveau-client'),
                      onPressed: _nouveauClient,
                      icon: const Icon(Icons.add_business_outlined, size: 18),
                      label: Text(l.nouveauClient),
                    ),
                  ],
                ),
                if (client != null && client.contacts.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    initialValue: _contactId,
                    decoration: InputDecoration(labelText: l.contact),
                    items: [for (final k in client.contacts) DropdownMenuItem(value: k.id, child: Text(k.nom))],
                    onChanged: (v) => setState(() => _contactId = v),
                  ),
                ],
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        key: const Key('cmd-delai'),
                        onPressed: () async {
                          final now = ref.read(horlogeProvider).maintenant();
                          final d = await showDatePicker(
                            context: context,
                            initialDate: _delai ?? now.add(const Duration(days: 7)),
                            firstDate: DateTime(now.year, now.month, now.day),
                            lastDate: now.add(const Duration(days: 730)),
                          );
                          if (d != null) setState(() => _delai = delaiDuJour(d));
                        },
                        icon: const Icon(Icons.event),
                        label: Text(_delai == null ? '${l.delai} *' : '${l.delai} : ${dateCourte(context, _delai!)}'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: CheckboxListTile(
                        contentPadding: EdgeInsets.zero,
                        value: _matiereClient,
                        onChanged: (v) => setState(() => _matiereClient = v ?? false),
                        title: Text(l.matiereClient),
                        subtitle: Text(l.matiereClientAide, style: const TextStyle(fontSize: 11)),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        key: const Key('cmd-bc-client'),
                        controller: _bc,
                        decoration: InputDecoration(labelText: l.bcClientNumero, helperText: l.bcClientAide, isDense: true),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: CheckboxListTile(
                        key: const Key('cmd-ouverte'),
                        contentPadding: EdgeInsets.zero,
                        value: _ouverte,
                        onChanged: (v) => setState(() => _ouverte = v ?? false),
                        title: Text(l.commandeOuverte),
                        subtitle: Text(l.commandeOuverteAide, style: const TextStyle(fontSize: 11)),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  l.etapePieces,
                  style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.bleuNuit),
                ),
                for (final (i, x) in _lignes.indexed) _ligne(context, i, x),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Builder(
                    builder: (bouton) => TextButton.icon(
                      key: const Key('cmd-ajouter-ligne'),
                      onPressed: () {
                        setState(() => _lignes.add(_Ligne()));
                        // La nouvelle ligne et ce bouton restent à l'écran : on enchaîne sans défiler.
                        WidgetsBinding.instance.addPostFrameCallback((_) {
                          if (bouton.mounted) unawaited(Scrollable.ensureVisible(bouton, alignment: 1));
                        });
                      },
                      icon: const Icon(Icons.add),
                      label: Text(l.ajouterPiece),
                    ),
                  ),
                ),
                if (_erreur != null) Bandeau.erreur(_erreur!),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l.actionAnnuler)),
        FilledButton(key: const Key('cmd-enregistrer'), onPressed: _enCours ? null : _enregistrer, child: Text(l.creerCommande)),
      ],
    );
  }

  Widget _option({
    required String cle,
    required String aide,
    required IconData icone,
    required String texte,
    required VoidCallback onPressed,
    bool actif = false,
  }) => Tooltip(
    message: aide,
    child: TextButton.icon(
      key: Key(cle),
      style: TextButton.styleFrom(
        foregroundColor: actif ? AppColors.orange : AppColors.bleuAcier,
        backgroundColor: actif ? AppColors.alerteFond : null,
        minimumSize: const Size(0, 34),
        padding: const EdgeInsets.symmetric(horizontal: 10),
      ),
      onPressed: onPressed,
      icon: Icon(actif ? Icons.check : icone, size: 18),
      label: Text(texte),
    ),
  );

  Widget _ligne(BuildContext context, int i, _Ligne x) {
    final l = context.l10n;
    return Padding(
      key: ObjectKey(x),
      padding: const EdgeInsets.only(top: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 26,
                child: Padding(padding: const EdgeInsets.only(top: 14), child: Text('${i + 1}.')),
              ),
              Expanded(
                flex: 6,
                child: Autocomplete<ArticlesClientData>(
                  displayStringForOption: (a) => a.designation,
                  optionsBuilder: (v) => _articles.where((a) => a.designation.toLowerCase().contains(v.text.toLowerCase())),
                  onSelected: (a) => setState(() {
                    x.designation.text = a.designation;
                    x.reference.text = a.reference ?? '';
                    x.brut.text = a.brut ?? '';
                    x.articleId = a.id;
                  }),
                  fieldViewBuilder: (context, controller, focus, submit) {
                    if (controller.text != x.designation.text && x.designation.text.isNotEmpty && controller.text.isEmpty) {
                      controller.text = x.designation.text;
                    }
                    return TextFormField(
                      key: Key('cmd-designation-$i'),
                      controller: controller,
                      focusNode: focus,
                      decoration: InputDecoration(
                        labelText: '${l.designation} *',
                        isDense: true,
                        helperText: _articles.isEmpty ? null : l.suggestionsClient,
                      ),
                      onChanged: (v) {
                        x.designation.text = v;
                        x.articleId = null;
                      },
                      validator: (v) => (v == null || v.trim().isEmpty) ? l.champObligatoire : null,
                    );
                  },
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                flex: 5,
                child: TextFormField(
                  controller: x.reference,
                  decoration: InputDecoration(labelText: l.reference, isDense: true),
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(
                width: 104,
                child: TextFormField(
                  key: Key('cmd-quantite-$i'),
                  controller: x.quantite,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: InputDecoration(labelText: '${l.quantite} *', isDense: true),
                  validator: (v) => (int.tryParse(v ?? '') ?? 0) > 0 ? null : l.erreurQuantite,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                flex: 6,
                child: TextFormField(
                  controller: x.brut,
                  decoration: InputDecoration(labelText: l.brut, hintText: 'Rond Ø50 × 120', isDense: true),
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(
                width: 120,
                child: DropdownButtonFormField<String>(
                  initialValue: x.priorite,
                  isDense: true,
                  decoration: InputDecoration(labelText: l.prioriteLibelle, isDense: true),
                  items: [
                    for (final p in const ['urgente', 'normale', 'basse']) DropdownMenuItem(value: p, child: Text(l.priorite(p) ?? p)),
                  ],
                  onChanged: (v) => setState(() => x.priorite = v ?? 'normale'),
                ),
              ),
              IconButton(
                tooltip: l.actionSupprimer,
                onPressed: _lignes.length == 1
                    ? null
                    : () {
                        final r = _lignes.removeAt(i);
                        setState(() {});
                        WidgetsBinding.instance.addPostFrameCallback((_) => r.dispose());
                      },
                icon: const Icon(Icons.close),
              ),
            ],
          ),
          // Options de la ligne, écrites en toutes lettres.
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 26, top: 4),
            child: Wrap(
              spacing: 4,
              children: [
                _option(
                  cle: 'cmd-delai-ligne-$i',
                  aide: l.delaiLigneAide,
                  icone: x.delai == null ? Icons.event_outlined : Icons.event_available,
                  texte: x.delai == null ? l.delaiPropre : l.delaiPropreLe(dateCourte(context, x.delai!)),
                  actif: x.delai != null,
                  onPressed: () async {
                    if (x.delai != null) return setState(() => x.delai = null);
                    final now = ref.read(horlogeProvider).maintenant();
                    final d = await showDatePicker(
                      context: context,
                      initialDate: _delai ?? now.add(const Duration(days: 7)),
                      firstDate: DateTime(now.year, now.month, now.day),
                      lastDate: now.add(const Duration(days: 730)),
                    );
                    if (d != null) setState(() => x.delai = delaiDuJour(d));
                  },
                ),
                _option(
                  cle: 'cmd-tranches-$i',
                  aide: l.repeterEnTranches,
                  icone: Icons.view_week_outlined,
                  texte: l.enTranches,
                  onPressed: () => _tranches(i),
                ),
                _option(
                  cle: 'cmd-reparation-$i',
                  aide: l.reparationAide,
                  icone: x.reparation ? Icons.handyman : Icons.handyman_outlined,
                  texte: l.reparationCourt,
                  actif: x.reparation,
                  onPressed: () => setState(() => x.reparation = !x.reparation),
                ),
              ],
            ),
          ),
          if (x.reparation)
            Padding(
              padding: const EdgeInsetsDirectional.only(start: 26, top: 6),
              child: TextFormField(
                key: Key('cmd-etat-$i'),
                controller: x.etat,
                decoration: InputDecoration(
                  isDense: true,
                  prefixIcon: const Icon(Icons.handyman, color: AppColors.orange),
                  labelText: l.etatReception,
                  helperText: l.reparationAideDetail,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Droit de confirmer l'étape (raccourci pour les écrans).
bool peutConfirmer(WidgetRef ref, EtapeCode e) => ref.watch(sessionProvider)?.permissions.confirme(e) ?? false;

bool aLeDroit(WidgetRef ref, Droit d) => ref.watch(sessionProvider)?.permissions.a(d) ?? false;

/// Nombre de tranches et intervalle (jours) pour une commande ouverte.
class _TranchesDialog extends StatefulWidget {
  const _TranchesDialog();
  @override
  State<_TranchesDialog> createState() => _TranchesDialogState();
}

class _TranchesDialogState extends State<_TranchesDialog> {
  final _n = TextEditingController(text: '6');
  final _jours = TextEditingController(text: '30');

  @override
  void dispose() {
    _n.dispose();
    _jours.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final n = int.tryParse(_n.text) ?? 0;
    final j = int.tryParse(_jours.text) ?? 0;
    return AlertDialog(
      title: Text(l.repeterEnTranches),
      content: SizedBox(
        width: 360,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l.tranchesAide, style: const TextStyle(fontSize: 12, color: AppColors.texteSecondaire)),
            const SizedBox(height: 12),
            TextField(
              key: const Key('tranches-n'),
              controller: _n,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(labelText: l.nombreTranches),
            ),
            const SizedBox(height: 12),
            TextField(
              key: const Key('tranches-jours'),
              controller: _jours,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(labelText: l.joursEntreTranches),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l.actionAnnuler)),
        FilledButton(
          key: const Key('tranches-valider'),
          onPressed: n < 2 || n > 60 || j < 1 ? null : () => Navigator.of(context).pop((n: n, jours: j)),
          child: Text(l.actionConfirmer),
        ),
      ],
    );
  }
}
