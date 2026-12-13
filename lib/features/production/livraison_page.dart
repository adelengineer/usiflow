import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../data/repositories/encaissements_repository.dart';
import '../../data/repositories/listes_repository.dart';
import '../../data/repositories/livraisons_repository.dart';
import '../../domain/etapes.dart';
import '../../domain/permissions.dart';
import '../../l10n/l10n.dart';
import '../../providers.dart';
import '../commun/widgets.dart';
import '../impression/impression.dart';
import 'commandes_page.dart';
import 'commun_production.dart';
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
          for (final e in parClient.entries) _BlClient(key: ValueKey('bl-${e.key}'), clientId: e.key, pieces: e.value, serveur: serveur),
        ]);
      },
    );
  }
}

class _BlClient extends ConsumerStatefulWidget {
  const _BlClient({super.key, required this.clientId, required this.pieces, required this.serveur});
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
                      if (numero != null && context.mounted) {
                        // Le réceptionnaire ne doit jamais passer au BL suivant.
                        _recuPar.clear();
                        afficherMessage(context, l.blCree(numero!));
                      }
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
            trailing: BoutonFacture(livraisonId: b.livraison.id, compact: true),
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

final aEncaisserProvider = StreamProvider<List<BlAEncaisser>>((ref) => ref.watch(encaissementsRepoProvider).surveillerAEncaisser());
final _soldeesEnAttenteProvider = FutureProvider.autoDispose<List<String>>((ref) {
  ref.watch(aEncaisserProvider);
  return ref.watch(encaissementsRepoProvider).piecesSoldeesEnAttente();
});

String libelleModePaiement(AppLocalizations l, String mode) => switch (mode) {
      'especes' => l.modeEspeces,
      'ccp' => l.modeCcp,
      'cheque' => l.modeCheque,
      'virement' => l.modeVirement,
      'baridimob' => l.modeBaridiMob,
      _ => mode,
    };

/// À encaisser : un BL par carte, montant / payé / reste, paiements reçus, facture.
class _AEncaisser extends ConsumerWidget {
  const _AEncaisser();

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
        return ListView(children: [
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
          if (bls.isEmpty)
            SizedBox(height: 300, child: ListeVide(l.rienAEncaisser, icone: Icons.payments_outlined))
          else ...[
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Text(l.resteAEncaisserTotal(montantDa(context, reste), bls.length),
                  style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.bleuNuit)),
            ),
            for (final b in bls) _CarteBlAEncaisser(b: b, peut: ok),
          ],
        ]);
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
    return Card(
      key: Key('encaisser-carte-${b.livraison.id}'),
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(children: [
            Expanded(
              child: Text('${b.livraison.numeroBl} · ${b.societe}',
                  style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15, color: AppColors.bleuNuit)),
            ),
            Text(dateCourte(context, b.livraison.date), style: const TextStyle(color: AppColors.texteSecondaire, fontSize: 12)),
          ]),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: b.aPayer <= 0 ? 0 : (b.paye / b.aPayer).clamp(0, 1),
              minHeight: 8,
              backgroundColor: AppColors.neutreFond,
              color: AppColors.vert,
            ),
          ),
          const SizedBox(height: 6),
          Wrap(spacing: 16, runSpacing: 4, children: [
            Text('${f != null ? l.aPayerTtc : l.montant} : ${montantDa(context, b.aPayer)}'),
            Text('${l.dejaPaye} : ${montantDa(context, b.paye)}', style: const TextStyle(color: AppColors.vert)),
            Text('${l.reste} : ${montantDa(context, b.reste)}', style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.orange)),
            if (f != null) Text('${l.factureTitre} ${f.numero}', style: const TextStyle(color: AppColors.bleuAcier)),
          ]),
          for (final p in b.paiements)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Row(children: [
                const Icon(Icons.check_circle, size: 16, color: AppColors.vert),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    [dateCourte(context, p.date), libelleModePaiement(l, p.mode), montantDa(context, p.montant), if (p.note != null) p.note!].join(' · '),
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
              ]),
            ),
          const SizedBox(height: 10),
          Wrap(spacing: 10, runSpacing: 8, children: [
            if (peut)
              FilledButton.icon(
                key: Key('encaisser-${b.livraison.id}'),
                onPressed: () => showDialog<void>(context: context, builder: (_) => EncaisserDialog(b: b)),
                icon: const Icon(Icons.payments_outlined),
                label: Text(l.encaisser),
              ),
            BoutonFacture(livraisonId: b.livraison.id),
          ]),
        ]),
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
        final f = await ref.read(encaissementsRepoProvider)
            .facturer(livraisonId, surServeur: ref.read(estServeurProvider), acteur: ref.read(acteurProvider));
        final bons = await ref.read(livraisonsRepoProvider).surveillerBons(limite: 100000).first;
        final b = bons.firstWhere((x) => x.livraison.id == livraisonId);
        if (context.mounted) await imprimerFacture(context, ref, f, b);
      });
    }

    return compact
        ? IconButton(key: Key('facture-$livraisonId'), tooltip: l.factureTitre, onPressed: action, icon: const Icon(Icons.receipt_long_outlined))
        : OutlinedButton.icon(key: Key('facture-$livraisonId'), onPressed: action, icon: const Icon(Icons.receipt_long_outlined), label: Text(l.factureTitre));
  }
}

/// Saisie d'un paiement : montant (le reste par défaut), mode, date, note (n° de chèque…).
class EncaisserDialog extends ConsumerStatefulWidget {
  const EncaisserDialog({super.key, required this.b});
  final BlAEncaisser b;

  @override
  ConsumerState<EncaisserDialog> createState() => _EncaisserDialogState();
}

class _EncaisserDialogState extends ConsumerState<EncaisserDialog> {
  late final _montant = TextEditingController(text: widget.b.reste.toStringAsFixed(2));
  final _note = TextEditingController();
  String _mode = modesPaiement.first;
  DateTime _date = DateTime.now();

  @override
  void dispose() {
    _montant.dispose();
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return AlertDialog(
      title: Text('${l.encaisser} · ${widget.b.livraison.numeroBl}'),
      content: SizedBox(
        width: 440,
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text('${widget.b.societe} · ${l.reste} : ${montantDa(context, widget.b.reste)}', style: const TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 12),
          TextField(
            key: const Key('encaisser-montant'),
            controller: _montant,
            autofocus: true,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))],
            decoration: InputDecoration(labelText: l.montant, suffixText: 'DA', helperText: l.paiementPartielAide),
          ),
          const SizedBox(height: 12),
          Text(l.modePaiement, style: const TextStyle(fontSize: 12, color: AppColors.texteSecondaire)),
          const SizedBox(height: 4),
          Wrap(spacing: 8, runSpacing: 6, children: [
            for (final m in modesPaiement)
              ChoiceChip(key: Key('mode-$m'), label: Text(libelleModePaiement(l, m)), selected: _mode == m, onSelected: (_) => setState(() => _mode = m)),
          ]),
          const SizedBox(height: 12),
          Row(children: [
            OutlinedButton.icon(
              onPressed: () async {
                final d = await showDatePicker(context: context, initialDate: _date, firstDate: DateTime(2020), lastDate: DateTime.now());
                if (d != null) setState(() => _date = d);
              },
              icon: const Icon(Icons.event),
              label: Text(dateCourte(context, _date)),
            ),
            const SizedBox(width: 12),
            Expanded(child: TextField(controller: _note, decoration: InputDecoration(labelText: l.notePaiement, isDense: true))),
          ]),
        ]),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l.actionAnnuler)),
        FilledButton(
          key: const Key('encaisser-valider'),
          onPressed: () async {
            final v = double.tryParse(_montant.text.replaceAll(',', '.').replaceAll(' ', ''));
            if (v == null) {
              afficherMessage(context, l.erreurMontant, erreur: true);
              return;
            }
            final now = DateTime.now();
            final jour = DateUtils.isSameDay(_date, now) ? now : DateTime(_date.year, _date.month, _date.day, 12);
            final ok = await executer(
              context,
              () => ref.read(encaissementsRepoProvider).enregistrer(
                    livraisonId: widget.b.livraison.id,
                    montant: v,
                    mode: _mode,
                    date: jour.toUtc(),
                    note: _note.text,
                    acteur: ref.read(acteurProvider),
                  ),
              succes: l.paiementEnregistre(montantDa(context, v)),
            );
            if (ok && context.mounted) Navigator.of(context).pop();
          },
          child: Text(l.encaisser),
        ),
      ],
    );
  }
}
