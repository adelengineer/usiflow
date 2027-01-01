import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../data/repositories/encaissements_repository.dart';
import '../../data/repositories/listes_repository.dart';
import '../../data/repositories/livraisons_repository.dart';
import '../../core/util/delais.dart';
import '../../domain/etapes.dart';
import '../../domain/permissions.dart';
import '../../l10n/l10n.dart';
import '../../providers.dart';
import '../commun/cible.dart';
import '../commun/filtres.dart';
import '../commun/widgets.dart';
import '../impression/impression.dart';
import '../shell/sections.dart';
import 'aller_a.dart';
import 'commandes_page.dart';
import 'commun_production.dart';
import 'livraison_actions.dart';

export 'livraison_actions.dart' show libelleModePaiement, EncaisserDialog;
import 'whatsapp_dialog.dart';

final aLivrerProvider = StreamProvider<List<PieceALivrer>>((ref) => ref.watch(livraisonsRepoProvider).surveillerALivrer());

/// Recherche commune aux quatre onglets (gardée quand on change d'écran puis revient).
class FiltreLivraison extends Notifier<FiltreListe> {
  @override
  FiltreListe build() => FiltreListe.vide;
  void definir(FiltreListe v) => state = v;
}

final filtreLivraisonProvider = NotifierProvider<FiltreLivraison, FiltreListe>(FiltreLivraison.new);

const _pageBons = 100;

/// BL et cartes « À encaisser » affichés au plus ; la recherche porte sur tous.
class _LimiteBons extends Notifier<int> {
  @override
  int build() => _pageBons;
  void plus() => state += _pageBons;
}

final _limiteBonsProvider = NotifierProvider<_LimiteBons, int>(_LimiteBons.new);
final bonsProvider = StreamProvider<List<BonLivraison>>((ref) {
  final (texte, client, periode) = ref.watch(filtreLivraisonProvider.select((f) => (f.texte, f.clientId, f.periode)));
  return ref
      .watch(livraisonsRepoProvider)
      .surveillerBons(
        filtre: texte,
        clientId: client,
        periode: periode,
        limite: ref.watch(_limiteBonsProvider),
        parClient: ref.watch(voitClientsProvider),
      );
});
final _clientsBonsProvider = StreamProvider<Map<String, String>>((ref) => ref.watch(livraisonsRepoProvider).surveillerClientsBons());

/// Livraison & paiement : à livrer (par client, partiel possible), bons de livraison, à encaisser.
class LivraisonPage extends ConsumerStatefulWidget {
  const LivraisonPage({super.key});

  @override
  ConsumerState<LivraisonPage> createState() => _LivraisonPageState();
}

class _LivraisonPageState extends ConsumerState<LivraisonPage> {
  int _onglet = OngletLivraison.aLivrer;
  int? _jetonOnglet;
  int? _jetonCible;

  void _filtrer(FiltreListe f) => ref.read(filtreLivraisonProvider.notifier).definir(f);

  /// « Aller à la pièce » : ouvre le bon onglet ; si la recherche cache la pièce, l'efface,
  /// puis cherche son numéro quand son BL est plus ancien que ceux affichés.
  void _suivreCible(Cible? c, FiltreListe filtre) {
    if (c == null) return;
    if (c.jeton != _jetonOnglet) {
      _jetonOnglet = c.jeton;
      _onglet = c.onglet ?? OngletLivraison.aLivrer;
    }
    if (c.jeton == _jetonCible) return;
    final Iterable<String>? ids = switch (_onglet) {
      OngletLivraison.aLivrer => ref.watch(aLivrerProvider).value?.where((p) => _visible(p, filtre)).map((p) => p.piece.id),
      OngletLivraison.bons => _pret(ref.watch(bonsProvider))?.map((b) => b.livraison.id),
      OngletLivraison.aEncaisser => _pret(ref.watch(aEncaisserProvider))?.map((b) => b.livraison.id),
      _ => const [],
    };
    if (ids == null) return;
    if (ids.contains(c.id)) {
      _jetonCible = c.jeton;
      return;
    }
    final suivant = filtre.actif ? FiltreListe.vide : FiltreListe(texte: c.numero);
    if (!filtre.actif) {
      _jetonCible = c.jeton;
      if (_onglet == OngletLivraison.aLivrer || c.numero.isEmpty) return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _filtrer(suivant);
    });
  }

  static List<T>? _pret<T>(AsyncValue<List<T>> v) => v.isLoading ? null : v.value;

  bool _visible(PieceALivrer p, FiltreListe f) =>
      (f.clientId == null || p.clientId == f.clientId) &&
      (!f.enRetard || delaiDepasse(p.delai, ref.read(horlogeProvider).maintenant())) &&
      f.contient([p.piece.numero, p.commandeNumero, p.piece.designation, p.piece.reference, nomClient(context, p.societe)]);

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final voitLivraison = ref.watch(sessionProvider)?.permissions.voit(EtapeCode.livraison) ?? false;
    final voitPaiement = ref.watch(sessionProvider)?.permissions.voit(EtapeCode.paiement) ?? false;
    final f = ref.watch(filtreLivraisonProvider);
    _suivreCible(ciblePour(ref.watch(cibleProvider), Section.livraison), f);
    final onglets = <int, (String, Widget)>{
      if (voitLivraison) OngletLivraison.aLivrer: (l.ongletALivrer, _ALivrer(visible: (p) => _visible(p, f), onEffacer: _effacer)),
      if (voitLivraison) OngletLivraison.bons: (l.ongletBons, _Bons(onEffacer: _effacer)),
      if (voitPaiement) OngletLivraison.aEncaisser: (l.ongletAEncaisser, _AEncaisser(onEffacer: _effacer)),
      if (voitPaiement && aLeDroit(ref, Droit.voirPrix))
        OngletLivraison.aRelancer: (l.ongletClientsARelancer, ClientsARelancer(filtre: f, onEffacer: _effacer)),
    };
    if (onglets.isEmpty) return const SizedBox.shrink();
    final i = onglets.containsKey(_onglet) ? _onglet : onglets.keys.first;
    final clients = {
      ...?ref.watch(_clientsBonsProvider).value,
      for (final p in ref.watch(aLivrerProvider).value ?? const <PieceALivrer>[]) p.clientId: p.societe,
    };
    // « En retard » n'a de sens que pour les pièces à livrer.
    final avecRetard = i == OngletLivraison.aLivrer;
    final avecDate = i == OngletLivraison.bons || i == OngletLivraison.aEncaisser;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 16,
          runSpacing: 10,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            SegmentedButton<int>(
              segments: [for (final e in onglets.entries) ButtonSegment(value: e.key, label: Text(e.value.$1))],
              selected: {i},
              onSelectionChanged: (s) => setState(() => _onglet = s.first),
            ),
            BarreFiltres(
              cleChamp: const Key('livraison-recherche'),
              filtre: f.avec(enRetard: avecRetard ? null : false, periode: avecDate ? null : () => null),
              libelleDate: avecDate ? l.dateDuBl : null,
              maintenant: ref.watch(horlogeProvider).maintenant(),
              onChange: _filtrer,
              aide: l.rechercherLivraison,
              attente: const Duration(milliseconds: 250),
              clients: clients,
              avecRetard: avecRetard,
            ),
          ],
        ),
        const SizedBox(height: 12),
        Expanded(child: onglets[i]!.$2),
      ],
    );
  }

  void _effacer() => _filtrer(FiltreListe.vide);
}

class _ALivrer extends ConsumerWidget {
  const _ALivrer({required this.visible, required this.onEffacer});
  final bool Function(PieceALivrer p) visible;
  final VoidCallback onEffacer;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final liste = ref.watch(aLivrerProvider);
    final serveur = ref.watch(estServeurProvider);
    final filtreActif = ref.watch(filtreLivraisonProvider).actif;
    return liste.when(
      skipLoadingOnReload: true,
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Bandeau.erreur(l.erreurInattendue('$e')),
      data: (pieces) {
        if (pieces.isEmpty) return ListeVide(l.rienALivrer, icone: Icons.local_shipping_outlined);
        // Un client reste affiché avec TOUTES ses pièces dès que l'une correspond : le BL
        // livre toute la carte, aucune ligne ne doit partir sans être vue.
        final trouvees = {
          if (filtreActif)
            for (final p in pieces)
              if (visible(p)) p.piece.id,
        };
        final parClient = <String, List<PieceALivrer>>{};
        for (final p in pieces) {
          parClient.putIfAbsent(p.clientId, () => []).add(p);
        }
        if (filtreActif) parClient.removeWhere((_, ps) => !ps.any((p) => trouvees.contains(p.piece.id)));
        if (parClient.isEmpty) return AucunResultat(onEffacer: onEffacer);
        final clients = parClient.keys.toList();
        return ListeCiblable(
          section: Section.livraison,
          ids: clients,
          groupes: [for (final ps in parClient.values) ps.map((p) => p.piece.id).toList()],
          separateur: const SizedBox.shrink(),
          tete: serveur ? null : Padding(padding: const EdgeInsets.only(bottom: 12), child: Bandeau.alerte(l.blSurServeur)),
          itemBuilder: (_, i) => _BlClient(
            key: ValueKey('bl-${clients[i]}'),
            clientId: clients[i],
            pieces: parClient[clients[i]]!,
            trouvees: trouvees,
            serveur: serveur,
          ),
        );
      },
    );
  }
}

class _BlClient extends ConsumerStatefulWidget {
  const _BlClient({super.key, required this.clientId, required this.pieces, required this.trouvees, required this.serveur});
  final String clientId;
  final List<PieceALivrer> pieces;

  /// Pièces qui correspondent à la recherche : en tête de carte, sur fond ambre.
  final Set<String> trouvees;
  final bool serveur;

  @override
  ConsumerState<_BlClient> createState() => _BlClientState();
}

class _BlClientState extends ConsumerState<_BlClient> with AutomaticKeepAliveClientMixin {
  /// Quantité saisie + disponible au moment de la saisie.
  final _qte = <String, (TextEditingController, int)>{};
  final _recuPar = TextEditingController();
  bool _apresBl = false;

  /// Les quantités tapées restent quand la carte sort de l'écran.
  @override
  bool get wantKeepAlive => _recuPar.text.isNotEmpty || _qte.values.any((q) => q.$1.text != '${q.$2}');

  TextEditingController _c(PieceALivrer p) =>
      _qte.putIfAbsent(p.piece.id, () => (TextEditingController(text: '${p.disponible}'), p.disponible)).$1;

  /// Le disponible a changé (BL créé, contrôle) : la quantité proposée suit, sinon le
  /// prochain BL reprendrait l'ancienne. Une quantité tapée et toujours possible reste.
  @override
  void didUpdateWidget(_BlClient ancien) {
    super.didUpdateWidget(ancien);
    var change = false;
    for (final p in widget.pieces) {
      final q = _qte[p.piece.id];
      if (q == null || q.$2 == p.disponible) continue;
      change = true;
      final n = int.tryParse(q.$1.text);
      final garder = !_apresBl && n != null && n != q.$2 && n <= p.disponible;
      _qte[p.piece.id] = (TextEditingController(text: garder ? q.$1.text : '${p.disponible}'), p.disponible);
      WidgetsBinding.instance.addPostFrameCallback((_) => q.$1.dispose());
    }
    if (change) _apresBl = false;
    // Livrée entièrement : si elle revient (retour client), repartir du nouveau disponible.
    final ids = {for (final p in widget.pieces) p.piece.id};
    for (final id in _qte.keys.toList()) {
      if (ids.contains(id)) continue;
      final c = _qte.remove(id)!.$1;
      WidgetsBinding.instance.addPostFrameCallback((_) => c.dispose());
    }
  }

  void _toutes(bool tout) {
    for (final p in widget.pieces) {
      _c(p).text = tout ? '${p.disponible}' : '0';
    }
    updateKeepAlive();
  }

  @override
  void dispose() {
    for (final c in [..._qte.values.map((q) => q.$1), _recuPar]) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final l = context.l10n;
    final trouvees = widget.trouvees;
    final pieces = [
      ...widget.pieces.where((p) => trouvees.contains(p.piece.id)),
      ...widget.pieces.where((p) => !trouvees.contains(p.piece.id)),
    ];
    final peut = widget.serveur && peutConfirmer(ref, EtapeCode.livraison);
    final sansPrixOk = aLeDroit(ref, Droit.livrerSansPrix);
    return Card(
      key: Key('bl-client-${widget.clientId}'),
      margin: const EdgeInsets.only(bottom: 14),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    nomClient(context, widget.pieces.first.societe),
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.bleuNuit),
                  ),
                ),
                if (peut && pieces.length > 1) ...[
                  TextButton(key: Key('bl-tout-${widget.clientId}'), onPressed: () => _toutes(true), child: Text(l.toutLivrer)),
                  TextButton(key: Key('bl-rien-${widget.clientId}'), onPressed: () => _toutes(false), child: Text(l.rienLivrer)),
                ],
                // Pièces prêtes : un clic pour prévenir le client sur WhatsApp.
                if (ref.watch(voitClientsProvider))
                  BoutonWhatsApp(clientId: widget.clientId, societe: widget.pieces.first.societe, pieces: widget.pieces),
              ],
            ),
            const SizedBox(height: 8),
            for (final p in pieces)
              LigneCiblable(
                key: ValueKey('a-livrer-${p.piece.id}'),
                section: Section.livraison,
                ids: [p.piece.id],
                child: Container(
                  color: trouvees.contains(p.piece.id) ? AppColors.alerteFond : null,
                  padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 6),
                  child: Row(
                    children: [
                      Expanded(
                        child: InkWell(
                          key: Key('a-livrer-fiche-${p.piece.id}'),
                          onTap: () => ouvrirFicheParId(context, ref, p.piece.id),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            child: Text(
                              '${p.piece.numero ?? p.commandeNumero} · ${p.piece.designation}',
                              style: const TextStyle(fontWeight: FontWeight.w600),
                            ),
                          ),
                        ),
                      ),
                      TexteDelai(p.delai),
                      const SizedBox(width: 12),
                      if (p.piece.prixFinal == null && p.piece.quantiteSansFacture < p.disponible)
                        Padding(
                          padding: const EdgeInsetsDirectional.only(end: 8),
                          child: Tooltip(
                            message: sansPrixOk ? l.sansPrixAide : l.erreurLivraisonSansPrix,
                            child: Chip(
                              visualDensity: VisualDensity.compact,
                              label: Text(
                                l.sansPrix,
                                style: TextStyle(fontSize: 11, color: sansPrixOk ? AppColors.orange : AppColors.rouge),
                              ),
                            ),
                          ),
                        ),
                      if (p.piece.quantiteSansFacture > 0)
                        Padding(
                          padding: const EdgeInsetsDirectional.only(end: 8),
                          child: Chip(
                            visualDensity: VisualDensity.compact,
                            label: Text(
                              l.relivreesSansFacture(p.piece.quantiteSansFacture),
                              style: const TextStyle(fontSize: 11, color: AppColors.bleuAcier),
                            ),
                          ),
                        ),
                      Text(
                        l.disponibleSur(p.disponible, p.piece.quantite),
                        style: const TextStyle(fontSize: 12, color: AppColors.texteSecondaire),
                      ),
                      const SizedBox(width: 12),
                      SizedBox(
                        width: 90,
                        child: TextField(
                          key: Key('bl-qte-${p.piece.id}'),
                          controller: _c(p),
                          enabled: peut,
                          onChanged: (_) => updateKeepAlive(),
                          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                          decoration: InputDecoration(isDense: true, labelText: l.aLivrer),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _recuPar,
                    enabled: peut,
                    onChanged: (_) => updateKeepAlive(),
                    decoration: InputDecoration(labelText: l.recuPar, isDense: true),
                  ),
                ),
                const SizedBox(width: 12),
                FilledButton.icon(
                  key: Key('creer-bl-${widget.clientId}'),
                  onPressed: !peut
                      ? null
                      : () async {
                          final q = <String, int>{};
                          for (final p in widget.pieces) {
                            final v = int.tryParse(_c(p).text) ?? 0;
                            if (v > p.disponible) {
                              final piece = '${p.piece.numero ?? p.commandeNumero} ${p.piece.designation}';
                              afficherMessage(context, l.erreurQuantiteMax(piece, p.disponible), erreur: true);
                              return;
                            }
                            q[p.piece.id] = v;
                          }
                          String? numero;
                          await executer(context, () async {
                            numero = await ref
                                .read(livraisonsRepoProvider)
                                .creerBl(
                                  clientId: widget.clientId,
                                  quantites: q,
                                  recuPar: _recuPar.text,
                                  surServeur: widget.serveur,
                                  sansPrixAutorise: sansPrixOk,
                                  acteur: ref.read(acteurProvider),
                                );
                          });
                          if (numero != null && context.mounted) {
                            // Le réceptionnaire ne doit jamais passer au BL suivant.
                            _recuPar.clear();
                            _apresBl = true;
                            afficherMessage(context, l.blCree(numero!));
                          }
                        },
                  icon: const Icon(Icons.local_shipping),
                  label: Text(l.creerBl),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Bons extends ConsumerWidget {
  const _Bons({required this.onEffacer});
  final VoidCallback onEffacer;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final prix = aLeDroit(ref, Droit.voirPrix);
    final voitPaiement = ref.watch(sessionProvider)?.permissions.voit(EtapeCode.paiement) ?? false;
    final etat = ref.watch(bonsProvider);
    final bons = etat.value;
    if (bons == null) return const Center(child: CircularProgressIndicator());
    if (bons.isEmpty) {
      return ref.watch(filtreLivraisonProvider).actif
          ? AucunResultat(onEffacer: onEffacer)
          : ListeVide(l.aucunBl, icone: Icons.description_outlined);
    }
    return Card(
      child: ListeCiblable(
        section: Section.livraison,
        ids: [for (final b in bons) b.livraison.id],
        pied: bons.length < ref.watch(_limiteBonsProvider) ? null : _AfficherPlus(n: bons.length),
        itemBuilder: (context, i) {
          final b = bons[i];
          return ExpansionTile(
            key: Key('bl-${b.livraison.id}'),
            leading: IconButton(
              key: Key('imprimer-bl-${b.livraison.id}'),
              tooltip: l.imprimer,
              onPressed: () => imprimerBl(context, ref, b),
              icon: const Icon(Icons.print_outlined, color: AppColors.bleuAcier),
            ),
            title: Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: '${b.livraison.numeroBl} · ${nomClient(context, b.societe)}',
                    style: TextStyle(fontWeight: FontWeight.w700, decoration: b.annule ? TextDecoration.lineThrough : null),
                  ),
                  if (b.annule)
                    TextSpan(
                      text: '  ${l.blAnnule}',
                      style: const TextStyle(color: AppColors.rouge, fontWeight: FontWeight.w700),
                    ),
                  if (!b.annule && b.sansPrix)
                    TextSpan(
                      text: '  ${l.sansPrix}',
                      style: const TextStyle(color: AppColors.orange, fontSize: 12),
                    ),
                ],
              ),
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (prix || voitPaiement) EtiquettePaiementBl(b: b, lien: voitPaiement, montants: prix),
                const SizedBox(width: 6),
                if (!b.annule) BoutonFacture(livraisonId: b.livraison.id, compact: true),
                MenuBl(b: b),
              ],
            ),
            subtitle: Text(
              [
                dateCourte(context, b.livraison.date),
                l.nombrePieces(b.lignes.fold(0, (s, x) => s + x.quantite)),
                if (b.livraison.recuPar != null && b.livraison.recuPar!.isNotEmpty) '${l.recuPar} : ${b.livraison.recuPar}',
                if (prix && b.montant > 0) montantDa(context, b.montant),
                if (prix && (b.livraison.remise ?? 0) > 0) '${l.remise} ${montantDa(context, b.livraison.remise!)}',
                if (b.annule && b.livraison.motifAnnulation != null) b.livraison.motifAnnulation!,
              ].join(' · '),
            ),
            children: [
              for (final x in b.lignes)
                ListTile(
                  key: Key('bl-ligne-${b.livraison.id}-${x.pieceId}'),
                  dense: true,
                  onTap: () => ouvrirFicheParId(context, ref, x.pieceId),
                  title: Text('${x.numero} · ${x.designation}'),
                  trailing: Text(
                    prix && x.prixUnitaire != null
                        ? '× ${x.quantite} · ${montantDa(context, x.prixUnitaire! * x.quantite)}'
                        : '× ${x.quantite}${prix ? ' · ${l.sansPrix}' : ''}',
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _AfficherPlus extends ConsumerWidget {
  const _AfficherPlus({required this.n});
  final int n;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Padding(
    padding: const EdgeInsets.all(12),
    child: Center(
      child: OutlinedButton.icon(
        key: const Key('livraison-afficher-plus'),
        onPressed: ref.read(_limiteBonsProvider.notifier).plus,
        icon: const Icon(Icons.expand_more),
        label: Text(context.l10n.afficherPlus(n)),
      ),
    ),
  );
}

/// À côté de chaque BL : Non payé / Payé en partie / Payé / En perte. Un clic sur un BL pas
/// encore soldé ouvre sa carte dans « À encaisser ».
class EtiquettePaiementBl extends ConsumerWidget {
  const EtiquettePaiementBl({super.key, required this.b, this.lien = false, this.montants = true});
  final BonLivraison b;
  final bool lien, montants;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final (texte, fond, couleur) = switch (b.etatPaiement) {
      EtatPaiementBl.sansObjet => (null, AppColors.neutreFond, AppColors.neutreTexte),
      EtatPaiementBl.nonPaye => (l.etatNonPaye, AppColors.erreurFond, AppColors.rouge),
      EtatPaiementBl.partiel => (
        montants ? '${l.etatPartiel} · ${l.resteAPayer(montantDa(context, b.reste))}' : l.etatPartiel,
        AppColors.alerteFond,
        AppColors.alerteTexte,
      ),
      EtatPaiementBl.paye => (l.etatPaye, AppColors.succesFond, AppColors.vert),
      EtatPaiementBl.perte => (l.etatPerte, AppColors.neutreFond, AppColors.neutreTexte),
    };
    if (texte == null) return const SizedBox.shrink();
    final etiquette = Etiquette(
      b.chequeEnAttente ? '$texte · ${l.etatChequeAttente}' : texte,
      key: Key('paiement-bl-${b.livraison.id}'),
      fond: fond,
      couleur: couleur,
    );
    if (!lien || b.reste == 0) return etiquette;
    return Tooltip(
      message: l.allerEncaisser,
      child: InkWell(
        borderRadius: BorderRadius.circular(999),
        onTap: () => ref
            .read(cibleProvider.notifier)
            .viser(b.livraison.id, Section.livraison, numero: b.livraison.numeroBl, onglet: OngletLivraison.aEncaisser),
        child: Padding(padding: const EdgeInsets.symmetric(vertical: 6), child: etiquette),
      ),
    );
  }
}

final aEncaisserProvider = StreamProvider<List<BlAEncaisser>>((ref) {
  final (texte, client, periode) = ref.watch(filtreLivraisonProvider.select((f) => (f.texte, f.clientId, f.periode)));
  return ref
      .watch(encaissementsRepoProvider)
      .surveillerAEncaisser(filtre: texte, clientId: client, periode: periode, limite: ref.watch(_limiteBonsProvider));
});
final _soldeesEnAttenteProvider = FutureProvider.autoDispose<List<String>>((ref) {
  ref.watch(aEncaisserProvider);
  return ref.watch(encaissementsRepoProvider).piecesSoldeesEnAttente();
});

/// À encaisser : un BL par carte, montant / payé / reste, paiements reçus, facture.
class _AEncaisser extends ConsumerWidget {
  const _AEncaisser({required this.onEffacer});
  final VoidCallback onEffacer;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final ok = peutConfirmer(ref, EtapeCode.paiement);
    final liste = ref.watch(aEncaisserProvider);
    final soldees = ref.watch(_soldeesEnAttenteProvider).value ?? const <String>[];
    return liste.when(
      skipLoadingOnReload: true,
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Bandeau.erreur(l.erreurInattendue('$e')),
      data: (bls) {
        final reste = bls.fold<double>(0, (s, b) => s + b.reste);
        final filtre = ref.watch(filtreLivraisonProvider);
        final tete = Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (ok)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Wrap(
                  spacing: 10,
                  runSpacing: 8,
                  children: [
                    FilledButton.tonalIcon(
                      key: const Key('encaissement-global'),
                      onPressed: () => showDialog<void>(context: context, builder: (_) => const VersementDialog(acompte: false)),
                      icon: const Icon(Icons.account_balance_wallet_outlined),
                      label: Text(l.encaissementGlobal),
                    ),
                    OutlinedButton.icon(
                      key: const Key('acompte'),
                      onPressed: () => showDialog<void>(context: context, builder: (_) => const VersementDialog(acompte: true)),
                      icon: const Icon(Icons.savings_outlined),
                      label: Text(l.acompte),
                    ),
                  ],
                ),
              ),
            PanneauCheques(peut: ok),
            if (soldees.isNotEmpty && ok)
              Card(
                color: AppColors.succesFond,
                child: ListTile(
                  leading: const Icon(Icons.inventory_2_outlined, color: AppColors.vert),
                  title: Text(l.piecesSoldeesAArchiver(soldees.length)),
                  trailing: FilledButton.tonal(
                    key: const Key('archiver-soldees'),
                    onPressed: () => executer(context, () async {
                      for (final id in soldees) {
                        await ref.read(encaissementsRepoProvider).archiver(id, acteur: ref.read(acteurProvider));
                      }
                    }),
                    child: Text(l.archiver),
                  ),
                ),
              ),
            if (bls.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Text(
                  l.resteAEncaisserTotal(montantDa(context, reste), bls.length),
                  style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.bleuNuit),
                ),
              ),
          ],
        );
        if (bls.isEmpty) {
          return ListView(
            children: [
              tete,
              SizedBox(
                height: 300,
                child: filtre.texte.isNotEmpty || filtre.clientId != null || filtre.periode != null
                    ? AucunResultat(onEffacer: onEffacer)
                    : ListeVide(l.rienAEncaisser, icone: Icons.payments_outlined),
              ),
            ],
          );
        }
        return ListeCiblable(
          section: Section.livraison,
          ids: [for (final b in bls) b.livraison.id],
          tete: tete,
          separateur: const SizedBox.shrink(),
          pied: bls.length < ref.watch(_limiteBonsProvider) ? null : _AfficherPlus(n: bls.length),
          itemBuilder: (_, i) => _CarteBlAEncaisser(b: bls[i], peut: ok),
        );
      },
    );
  }
}

class _CarteBlAEncaisser extends ConsumerWidget {
  const _CarteBlAEncaisser({required this.b, required this.peut});
  final BlAEncaisser b;
  final bool peut;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final f = b.facture;
    final actions = [
      if (peut)
        Consumer(
          builder: (context, ref, _) {
            final cr = ref.watch(creditClientProvider(b.livraison.clientId)).value ?? 0;
            if (cr <= 0) return const SizedBox.shrink();
            return OutlinedButton.icon(
              key: Key('utiliser-credit-${b.livraison.id}'),
              onPressed: () => executer(
                context,
                () => ref.read(encaissementsRepoProvider).imputerCredit(b.livraison.id, acteur: ref.read(acteurProvider)),
              ),
              icon: const Icon(Icons.savings_outlined, color: AppColors.vert),
              label: Text(l.utiliserCredit(montantDa(context, cr))),
            );
          },
        ),
      BoutonFacture(livraisonId: b.livraison.id),
      if (peut) ...[
        FilledButton.icon(
          key: Key('encaisser-${b.livraison.id}'),
          onPressed: () => showDialog<void>(
            context: context,
            builder: (_) => EncaisserDialog(b: b),
          ),
          icon: const Icon(Icons.payments_outlined),
          label: Text(l.encaisser),
        ),
        // Action rare et lourde : dans le menu, loin d'« Encaisser ».
        PopupMenuButton<void>(
          key: Key('bl-actions-${b.livraison.id}'),
          tooltip: l.autresActions,
          itemBuilder: (_) => [
            PopupMenuItem(
              key: Key('perte-${b.livraison.id}'),
              onTap: () => showDialog<void>(
                context: context,
                builder: (_) => PerteDialog(b: b),
              ),
              child: Row(
                children: [
                  const Icon(Icons.money_off, size: 20, color: AppColors.rouge),
                  const SizedBox(width: 10),
                  Text(l.passerEnPerte, style: const TextStyle(color: AppColors.rouge)),
                ],
              ),
            ),
          ],
        ),
      ],
    ];
    final infos = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 10,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              '${b.livraison.numeroBl} · ${nomClient(context, b.societe)}',
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15, color: AppColors.bleuNuit),
            ),
            Text(dateCourte(context, b.livraison.date), style: const TextStyle(color: AppColors.texteSecondaire, fontSize: 12)),
          ],
        ),
        const SizedBox(height: 4),
        Wrap(
          spacing: 16,
          runSpacing: 2,
          children: [
            Text(
              '${l.reste} : ${montantDa(context, b.reste)}',
              style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.orange),
            ),
            Text('${f != null ? l.aPayerTtc : l.montant} : ${montantDa(context, b.aPayer)}'),
            if (b.paye > 0) Text('${l.dejaPaye} : ${montantDa(context, b.paye)}', style: const TextStyle(color: AppColors.vert)),
            if ((b.livraison.remise ?? 0) > 0) Text('${l.remise} : ${montantDa(context, b.livraison.remise!)}'),
            if (f != null) Text('${l.factureTitre} ${f.numero}', style: const TextStyle(color: AppColors.bleuAcier)),
          ],
        ),
      ],
    );
    return Card(
      key: Key('encaisser-carte-${b.livraison.id}'),
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            LayoutBuilder(
              builder: (context, c) {
                final boutons = Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  alignment: WrapAlignment.end,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: actions,
                );
                return c.maxWidth < 760
                    ? Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [infos, const SizedBox(height: 8), boutons])
                    : Row(
                        children: [
                          Expanded(child: infos),
                          const SizedBox(width: 12),
                          boutons,
                        ],
                      );
              },
            ),
            if (b.paye > 0) ...[
              const SizedBox(height: 6),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: b.aPayer <= 0 ? 0 : (b.paye / b.aPayer).clamp(0, 1),
                  minHeight: 5,
                  backgroundColor: AppColors.neutreFond,
                  color: AppColors.vert,
                ),
              ),
            ],
            for (final p in b.paiements)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Row(
                  children: [
                    const Icon(Icons.check_circle, size: 16, color: AppColors.vert),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        [
                          dateCourte(context, p.date),
                          libelleModePaiement(l, p.mode),
                          montantDa(context, p.montant),
                          if (p.chequeStatut == 'recu') l.chequeNonEncaisse,
                          if (p.note != null && p.mode != 'credit') p.note!,
                        ].join(' · '),
                        style: const TextStyle(fontSize: 12),
                      ),
                    ),
                    if (peut)
                      IconButton(
                        tooltip: l.annulerPaiement,
                        visualDensity: VisualDensity.compact,
                        icon: const Icon(Icons.undo, size: 18),
                        onPressed: () async {
                          final m = await choisirMotif(context, type: TypeMotif.retour, titre: l.annulerPaiement);
                          if (m == null || !context.mounted) return;
                          final motifs = await ref.read(listesRepoProvider).motifs(TypeMotif.retour);
                          final mo = motifs.where((x) => x.id == m.motifId).firstOrNull;
                          final texte = m.texte ?? (mo == null ? '' : l.libelleMotif(mo));
                          if (!context.mounted) return;
                          await executer(
                            context,
                            () => ref.read(encaissementsRepoProvider).annuler(p.id, motif: texte, acteur: ref.read(acteurProvider)),
                          );
                        },
                      ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Crée (une seule fois, sur le Serveur) puis imprime la facture d'un BL.
class BoutonFacture extends ConsumerWidget {
  const BoutonFacture({super.key, required this.livraisonId, this.compact = false});
  final String livraisonId;
  final bool compact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    if (!aLeDroit(ref, Droit.voirPrix)) return const SizedBox.shrink();
    Future<void> action() async {
      await executer(context, () async {
        final f = await ref
            .read(encaissementsRepoProvider)
            .facturer(livraisonId, surServeur: ref.read(estServeurProvider), acteur: ref.read(acteurProvider));
        final bons = await ref.read(livraisonsRepoProvider).surveillerBons(limite: 1, livraisonId: livraisonId).first;
        final b = bons.firstWhere((x) => x.livraison.id == livraisonId);
        if (context.mounted) await imprimerFacture(context, ref, f, b);
      });
    }

    return compact
        ? IconButton(
            key: Key('facture-$livraisonId'),
            tooltip: l.factureTitre,
            onPressed: action,
            icon: const Icon(Icons.receipt_long_outlined),
          )
        : OutlinedButton.icon(
            key: Key('facture-$livraisonId'),
            onPressed: action,
            icon: const Icon(Icons.receipt_long_outlined),
            label: Text(l.factureTitre),
          );
  }
}
