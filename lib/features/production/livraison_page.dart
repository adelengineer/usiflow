import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../data/repositories/livraisons_repository.dart';
import '../../domain/etapes.dart';
import '../../domain/permissions.dart';
import '../../l10n/l10n.dart';
import '../../providers.dart';
import '../commun/widgets.dart';
import '../impression/impression.dart';
import 'commandes_page.dart';
import 'commun_production.dart';
import 'etapes_pages.dart';
import 'whatsapp_dialog.dart';

final aLivrerProvider = StreamProvider<List<PieceALivrer>>((ref) => ref.watch(livraisonsRepoProvider).surveillerALivrer());
final bonsProvider = StreamProvider<List<BonLivraison>>((ref) => ref.watch(livraisonsRepoProvider).surveillerBons());

/// Livraison & paiement : à livrer (par client, partiel possible), bons de livraison, à encaisser.
class LivraisonPage extends ConsumerStatefulWidget {
  const LivraisonPage({super.key});

  @override
  ConsumerState<LivraisonPage> createState() => _LivraisonPageState();
}

class _LivraisonPageState extends ConsumerState<LivraisonPage> {
  int _onglet = 0;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final voitLivraison = ref.watch(sessionProvider)?.permissions.voit(EtapeCode.livraison) ?? false;
    final voitPaiement = ref.watch(sessionProvider)?.permissions.voit(EtapeCode.paiement) ?? false;
    final onglets = <(String, Widget)>[
      if (voitLivraison) (l.ongletALivrer, const _ALivrer()),
      if (voitLivraison) (l.ongletBons, const _Bons()),
      if (voitPaiement) (l.ongletAEncaisser, const _AEncaisser()),
    ];
    if (onglets.isEmpty) return const SizedBox.shrink();
    final i = _onglet.clamp(0, onglets.length - 1);
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Align(
        alignment: AlignmentDirectional.centerStart,
        child: SegmentedButton<int>(
          segments: [for (var k = 0; k < onglets.length; k++) ButtonSegment(value: k, label: Text(onglets[k].$1))],
          selected: {i},
          onSelectionChanged: (s) => setState(() => _onglet = s.first),
        ),
      ),
      const SizedBox(height: 12),
      Expanded(child: onglets[i].$2),
    ]);
  }
}

class _ALivrer extends ConsumerWidget {
  const _ALivrer();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final liste = ref.watch(aLivrerProvider);
    final serveur = ref.watch(estServeurProvider);
    return liste.when(
      skipLoadingOnReload: true,
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Bandeau.erreur(l.erreurInattendue('$e')),
      data: (pieces) {
        if (pieces.isEmpty) return ListeVide(l.rienALivrer, icone: Icons.local_shipping_outlined);
        final parClient = <String, List<PieceALivrer>>{};
        for (final p in pieces) {
          parClient.putIfAbsent(p.clientId, () => []).add(p);
        }
        return ListView(children: [
          if (!serveur) Padding(padding: const EdgeInsets.only(bottom: 12), child: Bandeau.alerte(l.blSurServeur)),
          for (final e in parClient.entries) _BlClient(clientId: e.key, pieces: e.value, serveur: serveur),
        ]);
      },
    );
  }
}

class _BlClient extends ConsumerStatefulWidget {
  const _BlClient({required this.clientId, required this.pieces, required this.serveur});
  final String clientId;
  final List<PieceALivrer> pieces;
  final bool serveur;

  @override
  ConsumerState<_BlClient> createState() => _BlClientState();
}

class _BlClientState extends ConsumerState<_BlClient> {
  final _qte = <String, TextEditingController>{};
  final _recuPar = TextEditingController();

  TextEditingController _c(PieceALivrer p) => _qte.putIfAbsent(p.piece.id, () => TextEditingController(text: '${p.disponible}'));

  @override
  void dispose() {
    for (final c in [..._qte.values, _recuPar]) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final peut = widget.serveur && peutConfirmer(ref, EtapeCode.livraison);
    return Card(
      key: Key('bl-client-${widget.clientId}'),
      margin: const EdgeInsets.only(bottom: 14),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(children: [
            Expanded(
              child: Text(widget.pieces.first.societe,
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.bleuNuit)),
            ),
            // Pièces prêtes : un clic pour prévenir le client sur WhatsApp.
            BoutonWhatsApp(clientId: widget.clientId, societe: widget.pieces.first.societe, pieces: widget.pieces),
          ]),
          const SizedBox(height: 8),
          for (final p in widget.pieces)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(children: [
                Expanded(
                  child: Text('${p.piece.numero ?? p.commandeNumero} · ${p.piece.designation}', style: const TextStyle(fontWeight: FontWeight.w600)),
                ),
                Text(l.disponibleSur(p.disponible, p.piece.quantite), style: const TextStyle(fontSize: 12, color: AppColors.texteSecondaire)),
                const SizedBox(width: 12),
                SizedBox(
                  width: 90,
                  child: TextField(
                    key: Key('bl-qte-${p.piece.id}'),
                    controller: _c(p),
                    enabled: peut,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    decoration: InputDecoration(isDense: true, labelText: l.aLivrer),
                  ),
                ),
              ]),
            ),
          const SizedBox(height: 10),
          Row(children: [
            Expanded(
              child: TextField(controller: _recuPar, enabled: peut, decoration: InputDecoration(labelText: l.recuPar, isDense: true)),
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
                          afficherMessage(context, l.erreurQuantite, erreur: true);
                          return;
                        }
                        q[p.piece.id] = v;
                      }
                      String? numero;
                      await executer(context, () async {
                        numero = await ref.read(livraisonsRepoProvider).creerBl(
                              clientId: widget.clientId,
                              quantites: q,
                              recuPar: _recuPar.text,
                              surServeur: widget.serveur,
                              acteur: ref.read(acteurProvider),
                            );
                      });
                      if (numero != null && context.mounted) afficherMessage(context, l.blCree(numero!));
                    },
              icon: const Icon(Icons.local_shipping),
              label: Text(l.creerBl),
            ),
          ]),
        ]),
      ),
    );
  }
}

class _Bons extends ConsumerWidget {
  const _Bons();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final prix = aLeDroit(ref, Droit.voirPrix);
    final bons = ref.watch(bonsProvider).value ?? const <BonLivraison>[];
    if (bons.isEmpty) return ListeVide(l.aucunBl, icone: Icons.description_outlined);
    return Card(
      child: ListView.separated(
        itemCount: bons.length,
        separatorBuilder: (_, _) => const Divider(),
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
            title: Text('${b.livraison.numeroBl} · ${b.societe}', style: const TextStyle(fontWeight: FontWeight.w700)),
            subtitle: Text([
              dateCourte(context, b.livraison.date),
              l.nombrePieces(b.lignes.fold(0, (s, x) => s + x.quantite)),
              if (b.livraison.recuPar != null && b.livraison.recuPar!.isNotEmpty) '${l.recuPar} : ${b.livraison.recuPar}',
              if (prix && b.montant > 0) montantDa(context, b.montant),
            ].join(' · ')),
            children: [
              for (final x in b.lignes)
                ListTile(
                  dense: true,
                  title: Text('${x.numero} · ${x.designation}'),
                  trailing: Text(prix && x.prixUnitaire != null ? '× ${x.quantite} · ${montantDa(context, x.prixUnitaire! * x.quantite)}' : '× ${x.quantite}'),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _AEncaisser extends ConsumerWidget {
  const _AEncaisser();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final ok = peutConfirmer(ref, EtapeCode.paiement);
    final prix = aLeDroit(ref, Droit.voirPrix);
    return PageEtape(
      etape: EtapeCode.paiement,
      vide: l.rienAEncaisser,
      infos: (context, _, p) => !prix || p.piece.prixFinal == null
          ? null
          : Text(montantDa(context, p.piece.prixFinal! * p.piece.quantiteLivree), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
      actions: (context, ref, p) => [
        if (ok)
          FilledButton.tonalIcon(
            key: Key('paye-${p.piece.id}'),
            onPressed: () => executer(context, () => ref.read(fluxRepoProvider).avancer(p.piece.id, acteur: ref.read(acteurProvider)),
                succes: l.marqueePayee(p.numero)),
            icon: const Icon(Icons.payments_outlined),
            label: Text(l.marquerPayee),
          ),
      ],
    );
  }
}
