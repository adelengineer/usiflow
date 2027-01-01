import 'package:drift/drift.dart' show BooleanExpressionOperators, OrderingTerm;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../data/db/database.dart';
import '../../data/repositories/encaissements_repository.dart';
import '../../data/repositories/livraisons_repository.dart';
import '../../domain/etapes.dart';
import '../../domain/permissions.dart';
import '../../l10n/l10n.dart';
import '../../providers.dart';
import '../commun/filtres.dart';
import '../commun/widgets.dart';
import '../impression/impression.dart';
import 'commandes_page.dart';
import 'commun_production.dart';
import '../commun/saisie_nombres.dart';

/// Libellé traduit d'un mode de paiement (y compris les modes internes v14).
String libelleModePaiement(AppLocalizations l, String mode) => switch (mode) {
  'especes' => l.modeEspeces,
  'ccp' => l.modeCcp,
  'cheque' => l.modeCheque,
  'virement' => l.modeVirement,
  'baridimob' => l.modeBaridiMob,
  'credit' => l.modeCredit,
  'avoir' => l.modeAvoir,
  'perte' => l.modePerte,
  _ => mode,
};

/// Montant dans un champ de saisie : « 25000 », ou « 25000,50 » s'il y a des centimes.
String montantSaisi(double v) {
  final s = v.toStringAsFixed(2);
  return s.endsWith('.00') ? s.substring(0, s.length - 3) : s.replaceAll('.', ',');
}

double? lireMontant(String s) {
  final v = lireNombre(s);
  return v == null || v.isNaN ? null : v;
}

/// Date choisie dans un sélecteur : aujourd'hui → maintenant, sinon midi (UTC).
DateTime jourChoisi(DateTime d) {
  final now = DateTime.now();
  return (DateUtils.isSameDay(d, now) ? now : DateTime(d.year, d.month, d.day, 12)).toUtc();
}

// ======================================================================= Menu d'un BL
/// ⋮ d'un BL : remise (R1), retour client (L2), annuler le BL (L1).
class MenuBl extends ConsumerWidget {
  const MenuBl({super.key, required this.b});
  final BonLivraison b;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    if (b.annule || !peutConfirmer(ref, EtapeCode.livraison)) return const SizedBox.shrink();
    final prix = aLeDroit(ref, Droit.voirPrix);
    return PopupMenuButton<String>(
      key: Key('menu-bl-${b.livraison.id}'),
      tooltip: l.plusDActions,
      icon: const Icon(Icons.more_vert),
      onSelected: (v) => showDialog<void>(
        context: context,
        builder: (_) => switch (v) {
          'remise' => RemiseDialog(b: b),
          'retour' => RetourClientDialog(b: b),
          _ => AnnulerBlDialog(b: b),
        },
      ),
      itemBuilder: (_) => [
        if (prix)
          PopupMenuItem(
            key: const Key('bl-remise'),
            value: 'remise',
            child: ListTile(leading: const Icon(Icons.percent), title: Text(l.remiseBl)),
          ),
        PopupMenuItem(
          key: const Key('bl-retour'),
          value: 'retour',
          child: ListTile(leading: const Icon(Icons.assignment_return_outlined), title: Text(l.retourClient)),
        ),
        PopupMenuItem(
          key: const Key('bl-annuler'),
          value: 'annuler',
          child: ListTile(
            leading: const Icon(Icons.block, color: AppColors.rouge),
            title: Text(l.annulerBl),
          ),
        ),
      ],
    );
  }
}

/// R1 — remise sur le BL, en DA ou en %, avec sa raison.
class RemiseDialog extends ConsumerStatefulWidget {
  const RemiseDialog({super.key, required this.b});
  final BonLivraison b;
  @override
  ConsumerState<RemiseDialog> createState() => _RemiseDialogState();
}

class _RemiseDialogState extends ConsumerState<RemiseDialog> {
  late final _valeur = TextEditingController(text: widget.b.livraison.remise == null ? '' : montantSaisi(widget.b.livraison.remise!));
  late final _motif = TextEditingController(text: widget.b.livraison.remiseMotif ?? '');
  bool _pct = false;

  @override
  void dispose() {
    _valeur.dispose();
    _motif.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final v = lireMontant(_valeur.text) ?? 0;
    final remise = _pct ? widget.b.brut * v / 100 : v;
    final trop = remise > widget.b.brut + 0.005;
    return AlertDialog(
      title: Text('${l.remiseBl} · ${widget.b.livraison.numeroBl}'),
      content: SizedBox(
        width: 440,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('${l.totalBrut} : ${montantDa(context, widget.b.brut)}', style: const TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 10),
            SegmentedButton<bool>(
              segments: const [
                ButtonSegment(value: false, label: Text('DA')),
                ButtonSegment(value: true, label: Text('%')),
              ],
              selected: {_pct},
              onSelectionChanged: (s) => setState(() => _pct = s.first),
            ),
            const SizedBox(height: 10),
            TextField(
              key: const Key('remise-valeur'),
              controller: _valeur,
              autofocus: true,
              inputFormatters: saisieNombre,
              decoration: InputDecoration(
                labelText: l.remise,
                suffixText: _pct ? '%' : 'DA',
                helperText: l.remiseAide,
                errorText: trop ? l.remiseTropGrande : null,
              ),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 10),
            TextField(
              key: const Key('remise-motif'),
              controller: _motif,
              decoration: InputDecoration(labelText: '${l.motifSaisie} *'),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 10),
            if (!trop)
              Text('${l.totalHt} : ${montantDa(context, widget.b.brut - remise)}', style: const TextStyle(fontWeight: FontWeight.w700)),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l.actionAnnuler)),
        FilledButton(
          key: const Key('remise-valider'),
          onPressed: trop || (v > 0 && _motif.text.trim().isEmpty)
              ? null
              : () async {
                  final ok = await executer(
                    context,
                    () => ref
                        .read(livraisonsRepoProvider)
                        .appliquerRemise(
                          widget.b.livraison.id,
                          montant: _pct ? null : v,
                          pct: _pct ? v : null,
                          motif: _motif.text,
                          acteur: ref.read(acteurProvider),
                        ),
                    succes: l.remiseEnregistree,
                  );
                  if (ok && context.mounted) Navigator.of(context).pop();
                },
          child: Text(l.actionConfirmer),
        ),
      ],
    );
  }
}

/// L1 — annuler un BL fait par erreur (le numéro reste, marqué annulé).
class AnnulerBlDialog extends ConsumerStatefulWidget {
  const AnnulerBlDialog({super.key, required this.b});
  final BonLivraison b;
  @override
  ConsumerState<AnnulerBlDialog> createState() => _AnnulerBlDialogState();
}

class _AnnulerBlDialogState extends ConsumerState<AnnulerBlDialog> {
  final _motif = TextEditingController();

  @override
  void dispose() {
    _motif.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return AlertDialog(
      icon: const Icon(Icons.block, color: AppColors.rouge),
      title: Text('${l.annulerBl} · ${widget.b.livraison.numeroBl}'),
      content: SizedBox(
        width: 440,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Bandeau.alerte(l.annulerBlAide),
            const SizedBox(height: 12),
            TextField(
              key: const Key('annuler-bl-motif'),
              controller: _motif,
              autofocus: true,
              decoration: InputDecoration(labelText: '${l.motifSaisie} *'),
              onChanged: (_) => setState(() {}),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l.actionAnnuler)),
        FilledButton(
          key: const Key('annuler-bl-valider'),
          style: FilledButton.styleFrom(backgroundColor: AppColors.rouge),
          onPressed: _motif.text.trim().isEmpty
              ? null
              : () async {
                  final ok = await executer(
                    context,
                    () => ref
                        .read(livraisonsRepoProvider)
                        .annulerBl(widget.b.livraison.id, motif: _motif.text, acteur: ref.read(acteurProvider)),
                    succes: l.blAnnuleOk(widget.b.livraison.numeroBl),
                  );
                  if (ok && context.mounted) Navigator.of(context).pop();
                },
          child: Text(l.annulerBl),
        ),
      ],
    );
  }
}

/// L2 / Z1 — pièces renvoyées par le client : quantité, motif, décision.
class RetourClientDialog extends ConsumerStatefulWidget {
  const RetourClientDialog({super.key, required this.b});
  final BonLivraison b;
  @override
  ConsumerState<RetourClientDialog> createState() => _RetourClientDialogState();
}

class _RetourClientDialogState extends ConsumerState<RetourClientDialog> {
  late String _piece = widget.b.lignes.first.pieceId;
  final _qte = TextEditingController(text: '1');
  final _motif = TextEditingController();
  final _avoir = TextEditingController();
  DecisionRetour _decision = DecisionRetour.retouche;

  /// Dernier avoir proposé : il suit la pièce et la quantité tant qu'il n'est pas retapé.
  String _propose = '';

  /// Ce que le client a vraiment payé pour ces pièces : remise du BL et TVA de la facture comprises.
  void _proposerAvoir() {
    if (_decision != DecisionRetour.avoir || _avoir.text != _propose) return;
    final prix = widget.b.lignes.where((x) => x.pieceId == _piece).map((x) => x.prixUnitaire).nonNulls.firstOrNull;
    final q = lireEntier(_qte.text) ?? 0, brut = widget.b.brut;
    if (prix == null || q <= 0 || brut <= 0) return;
    _propose = _avoir.text = montantSaisi(prix * q * (widget.b.aPayer ?? widget.b.montant) / brut);
  }

  @override
  void dispose() {
    _qte.dispose();
    _motif.dispose();
    _avoir.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final pieces = <String, ({String numero, String designation, int q, double? prix})>{};
    for (final x in widget.b.lignes) {
      final e = pieces[x.pieceId];
      pieces[x.pieceId] = (numero: x.numero, designation: x.designation, q: (e?.q ?? 0) + x.quantite, prix: e?.prix ?? x.prixUnitaire);
    }
    final choisie = pieces[_piece]!;
    final q = lireEntier(_qte.text) ?? 0;
    final valide =
        q > 0 &&
        q <= choisie.q &&
        _motif.text.trim().isNotEmpty &&
        (_decision != DecisionRetour.avoir || (lireMontant(_avoir.text) ?? 0) > 0);
    return AlertDialog(
      title: Text('${l.retourClient} · ${widget.b.livraison.numeroBl}'),
      scrollable: true,
      content: SizedBox(
        width: 520,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DropdownButtonFormField<String>(
              key: const Key('retour-piece'),
              initialValue: _piece,
              isExpanded: true,
              decoration: InputDecoration(labelText: l.piece),
              items: [
                for (final e in pieces.entries)
                  DropdownMenuItem(
                    value: e.key,
                    child: Text('${e.value.numero} · ${e.value.designation} (× ${e.value.q})', overflow: TextOverflow.ellipsis),
                  ),
              ],
              onChanged: (v) => setState(() {
                _piece = v ?? _piece;
                _proposerAvoir();
              }),
            ),
            const SizedBox(height: 10),
            TextField(
              key: const Key('retour-qte'),
              controller: _qte,
              inputFormatters: saisieEntier,
              decoration: InputDecoration(labelText: l.quantiteRevenue, helperText: l.surLivrees(choisie.q)),
              onChanged: (_) => setState(_proposerAvoir),
            ),
            const SizedBox(height: 10),
            TextField(
              key: const Key('retour-motif'),
              controller: _motif,
              decoration: InputDecoration(labelText: '${l.motifSaisie} *'),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 12),
            Text(l.decisionRetour, style: const TextStyle(fontSize: 12, color: AppColors.texteSecondaire)),
            RadioGroup<DecisionRetour>(
              groupValue: _decision,
              onChanged: (v) => setState(() {
                _decision = v ?? _decision;
                _proposerAvoir();
              }),
              child: Column(
                children: [
                  for (final d in DecisionRetour.values)
                    RadioListTile<DecisionRetour>(
                      key: Key('retour-${d.name}'),
                      dense: true,
                      value: d,
                      title: Text(switch (d) {
                        DecisionRetour.retouche => l.retourRetouche,
                        DecisionRetour.refabrication => l.retourRefabrication,
                        DecisionRetour.avoir => l.retourAvoir,
                      }),
                      subtitle: Text(switch (d) {
                        DecisionRetour.retouche => l.retourRetoucheAide,
                        DecisionRetour.refabrication => l.retourRefabricationAide,
                        DecisionRetour.avoir => l.retourAvoirAide,
                      }, style: const TextStyle(fontSize: 11)),
                    ),
                ],
              ),
            ),
            if (_decision == DecisionRetour.avoir)
              TextField(
                key: const Key('retour-avoir'),
                controller: _avoir,
                inputFormatters: saisieNombre,
                decoration: InputDecoration(labelText: l.montantAvoir, suffixText: 'DA'),
                onChanged: (_) => setState(() {}),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l.actionAnnuler)),
        FilledButton(
          key: const Key('retour-valider'),
          onPressed: !valide
              ? null
              : () async {
                  final ok = await executer(
                    context,
                    () => ref
                        .read(livraisonsRepoProvider)
                        .enregistrerRetour(
                          livraisonId: widget.b.livraison.id,
                          pieceId: _piece,
                          quantite: q,
                          motif: _motif.text,
                          decision: _decision,
                          montantAvoir: _decision == DecisionRetour.avoir ? lireMontant(_avoir.text) : null,
                          acteur: ref.read(acteurProvider),
                        ),
                    succes: l.retourEnregistre,
                  );
                  if (ok && context.mounted) Navigator.of(context).pop();
                },
          child: Text(l.actionConfirmer),
        ),
      ],
    );
  }
}

// ======================================================================= Encaissements
/// Montant, mode, date, échéance (chèque), note : commun aux paiements, acomptes, versements globaux.
class _ChampsPaiement extends StatelessWidget {
  const _ChampsPaiement({
    required this.montant,
    required this.note,
    required this.mode,
    required this.date,
    required this.echeance,
    required this.onMode,
    required this.onDate,
    required this.onEcheance,
    this.aide,
  });
  final TextEditingController montant;
  final TextEditingController note;
  final String mode;
  final DateTime date;
  final DateTime? echeance;
  final ValueChanged<String> onMode;
  final ValueChanged<DateTime> onDate;
  final ValueChanged<DateTime?> onEcheance;
  final String? aide;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          key: const Key('encaisser-montant'),
          controller: montant,
          autofocus: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: saisieNombre,
          decoration: InputDecoration(labelText: l.montant, helperText: aide),
        ),
        const SizedBox(height: 12),
        Text(l.modePaiement, style: const TextStyle(fontSize: 12, color: AppColors.texteSecondaire)),
        const SizedBox(height: 4),
        Wrap(
          spacing: 8,
          runSpacing: 6,
          children: [
            for (final m in modesPaiement)
              ChoiceChip(key: Key('mode-$m'), label: Text(libelleModePaiement(l, m)), selected: mode == m, onSelected: (_) => onMode(m)),
          ],
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 12,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            OutlinedButton.icon(
              onPressed: () async {
                final d = await showDatePicker(context: context, initialDate: date, firstDate: DateTime(2020), lastDate: DateTime.now());
                if (d != null) onDate(d);
              },
              icon: const Icon(Icons.event),
              label: Text(dateCourte(context, date)),
            ),
            if (mode == 'cheque')
              OutlinedButton.icon(
                key: const Key('cheque-echeance'),
                onPressed: () async {
                  final now = DateTime.now();
                  final d = await showDatePicker(
                    context: context,
                    initialDate: echeance ?? now,
                    firstDate: DateTime(now.year - 1),
                    lastDate: DateTime(now.year + 2),
                  );
                  onEcheance(d);
                },
                icon: const Icon(Icons.event_available),
                label: Text(echeance == null ? l.chequeEcheance : '${l.chequeEcheance} : ${dateCourte(context, echeance!)}'),
              ),
          ],
        ),
        const SizedBox(height: 8),
        TextField(
          controller: note,
          decoration: InputDecoration(labelText: l.notePaiement, isDense: true),
        ),
      ],
    );
  }
}

/// Saisie d'un paiement sur un BL : montant (le reste par défaut), mode, date, échéance du chèque, note.
class EncaisserDialog extends ConsumerStatefulWidget {
  const EncaisserDialog({super.key, required this.b});
  final BlAEncaisser b;

  @override
  ConsumerState<EncaisserDialog> createState() => _EncaisserDialogState();
}

class _EncaisserDialogState extends ConsumerState<EncaisserDialog> {
  late final _montant = TextEditingController(text: montantSaisi(widget.b.reste));
  final _note = TextEditingController();
  String _mode = modesPaiement.first;
  DateTime _date = DateTime.now();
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
    return AlertDialog(
      title: Text('${l.encaisser} · ${widget.b.livraison.numeroBl}'),
      content: SizedBox(
        width: 460,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              '${nomClient(context, widget.b.societe)} · ${l.reste} : ${montantDa(context, widget.b.reste)}',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 12),
            _ChampsPaiement(
              montant: _montant,
              note: _note,
              mode: _mode,
              date: _date,
              echeance: _echeance,
              aide: l.paiementPartielAide,
              onMode: (m) => setState(() => _mode = m),
              onDate: (d) => setState(() => _date = d),
              onEcheance: (d) => setState(() => _echeance = d),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l.actionAnnuler)),
        FilledButton(
          key: const Key('encaisser-valider'),
          onPressed: () async {
            final v = lireMontant(_montant.text);
            if (v == null) {
              afficherMessage(context, l.erreurMontant, erreur: true);
              return;
            }
            final ok = await executer(
              context,
              () => ref
                  .read(encaissementsRepoProvider)
                  .enregistrer(
                    livraisonId: widget.b.livraison.id,
                    montant: v,
                    mode: _mode,
                    date: jourChoisi(_date),
                    echeance: _echeance?.toUtc(),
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

final _clientsEncaissementProvider = StreamProvider<List<Client>>((ref) {
  final db = ref.watch(databaseProvider);
  return (db.select(db.clients)
        ..where((c) => c.supprime.equals(false))
        ..orderBy([(c) => OrderingTerm.asc(c.societe)]))
      .watch()
      .asyncMap((tous) async {
        // Client archivé : seulement s'il doit encore de l'argent.
        final repo = ref.read(encaissementsRepoProvider);
        return [
          for (final c in tous)
            if (c.actif || (await repo.aEncaisser(clientId: c.id, limite: 1)).isNotEmpty) c,
        ];
      });
});

final _commandesClientProvider = FutureProvider.family<List<Commande>, String>((ref, clientId) {
  final db = ref.watch(databaseProvider);
  return (db.select(db.commandes)
        ..where((c) => c.clientId.equals(clientId) & c.supprime.equals(false))
        ..orderBy([(c) => OrderingTerm.desc(c.dateCommande)])
        ..limit(50))
      .get();
});

final creditClientProvider = StreamProvider.family<double, String>(
  (ref, clientId) => ref.watch(encaissementsRepoProvider).surveillerCredit(clientId),
);

/// Y2 / Y3 — versement d'un client : [acompte] = avance sur une commande (devient du crédit),
/// sinon encaissement global réparti sur ses BL les plus anciens.
class VersementDialog extends ConsumerStatefulWidget {
  const VersementDialog({super.key, required this.acompte, this.clientId});
  final bool acompte;
  final String? clientId;
  @override
  ConsumerState<VersementDialog> createState() => _VersementDialogState();
}

class _VersementDialogState extends ConsumerState<VersementDialog> {
  late String? _client = widget.clientId;
  String? _commande;
  final _montant = TextEditingController();
  final _note = TextEditingController();
  String _mode = modesPaiement.first;
  DateTime _date = DateTime.now();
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
    final clients = ref.watch(_clientsEncaissementProvider).value ?? const <Client>[];
    final commandes = _client == null ? const <Commande>[] : ref.watch(_commandesClientProvider(_client!)).value ?? const <Commande>[];
    final du = _client == null
        ? null
        : (ref.watch(aEncaisserClientProvider(_client!)).value ?? const <BlAEncaisser>[]).fold<double>(0, (s, b) => s + b.reste);
    return AlertDialog(
      title: Text(widget.acompte ? l.acompte : l.encaissementGlobal),
      scrollable: true,
      content: SizedBox(
        width: 480,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              widget.acompte ? l.acompteAide : l.encaissementGlobalAide,
              style: const TextStyle(fontSize: 12, color: AppColors.texteSecondaire),
            ),
            const SizedBox(height: 10),
            DropdownButtonFormField<String>(
              key: const Key('versement-client'),
              initialValue: _client,
              isExpanded: true,
              decoration: InputDecoration(labelText: l.client),
              items: [
                for (final c in clients)
                  DropdownMenuItem(
                    value: c.id,
                    child: Text(nomClient(context, c.societe), overflow: TextOverflow.ellipsis),
                  ),
              ],
              onChanged: (v) => setState(() {
                _client = v;
                _commande = null;
              }),
            ),
            if (du != null && !widget.acompte)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text('${l.resteDu} : ${montantDa(context, du)}', style: const TextStyle(fontWeight: FontWeight.w600)),
              ),
            if (widget.acompte && commandes.isNotEmpty) ...[
              const SizedBox(height: 10),
              DropdownButtonFormField<String?>(
                key: const Key('versement-commande'),
                initialValue: _commande,
                isExpanded: true,
                decoration: InputDecoration(labelText: l.commandeFacultative),
                items: [
                  DropdownMenuItem<String?>(value: null, child: Text(l.aucune)),
                  for (final c in commandes) DropdownMenuItem<String?>(value: c.id, child: Text(c.numero ?? c.numeroProvisoire ?? '—')),
                ],
                onChanged: (v) => setState(() => _commande = v),
              ),
            ],
            const SizedBox(height: 12),
            _ChampsPaiement(
              montant: _montant,
              note: _note,
              mode: _mode,
              date: _date,
              echeance: _echeance,
              onMode: (m) => setState(() => _mode = m),
              onDate: (d) => setState(() => _date = d),
              onEcheance: (d) => setState(() => _echeance = d),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l.actionAnnuler)),
        FilledButton(
          key: const Key('versement-valider'),
          onPressed: _client == null
              ? null
              : () async {
                  final v = lireMontant(_montant.text);
                  if (v == null) {
                    afficherMessage(context, l.erreurMontant, erreur: true);
                    return;
                  }
                  final repo = ref.read(encaissementsRepoProvider);
                  final acteur = ref.read(acteurProvider);
                  String? message;
                  final ok = await executer(context, () async {
                    if (widget.acompte) {
                      await repo.enregistrerAcompte(
                        clientId: _client!,
                        commandeId: _commande,
                        montant: v,
                        mode: _mode,
                        date: jourChoisi(_date),
                        echeance: _echeance?.toUtc(),
                        note: _note.text,
                        acteur: acteur,
                      );
                      // Des BL attendent déjà ce client : l'acompte les règle tout de suite.
                      for (final b in await repo.aEncaisser(clientId: _client)) {
                        if (await repo.imputerCredit(b.livraison.id, acteur: acteur) <= 0) break;
                      }
                      if (context.mounted) message = l.acompteEnregistre(montantDa(context, v));
                    } else {
                      final r = await repo.enregistrerGlobal(
                        clientId: _client!,
                        montant: v,
                        mode: _mode,
                        date: jourChoisi(_date),
                        echeance: _echeance?.toUtc(),
                        note: _note.text,
                        acteur: acteur,
                      );
                      if (context.mounted) message = l.versementReparti(r.nbBl, montantDa(context, r.surCredit));
                    }
                  });
                  if (ok && context.mounted) {
                    if (message != null) afficherMessage(context, message!);
                    Navigator.of(context).pop();
                  }
                },
          child: Text(l.actionConfirmer),
        ),
      ],
    );
  }
}

final aEncaisserClientProvider = StreamProvider.family<List<BlAEncaisser>, String>(
  (ref, clientId) => ref.watch(encaissementsRepoProvider).surveillerAEncaisser(limite: 10000, clientId: clientId),
);

/// Y5 — créance irrécouvrable : le reste est passé en perte (motif obligatoire).
class PerteDialog extends ConsumerStatefulWidget {
  const PerteDialog({super.key, required this.b});
  final BlAEncaisser b;
  @override
  ConsumerState<PerteDialog> createState() => _PerteDialogState();
}

class _PerteDialogState extends ConsumerState<PerteDialog> {
  final _motif = TextEditingController();

  @override
  void dispose() {
    _motif.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return AlertDialog(
      icon: const Icon(Icons.money_off, color: AppColors.rouge),
      title: Text('${l.passerEnPerte} · ${widget.b.livraison.numeroBl}'),
      content: SizedBox(
        width: 440,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Bandeau.alerte(l.passerEnPerteAide(montantDa(context, widget.b.reste))),
            const SizedBox(height: 12),
            TextField(
              key: const Key('perte-motif'),
              controller: _motif,
              autofocus: true,
              decoration: InputDecoration(labelText: '${l.motifSaisie} *'),
              onChanged: (_) => setState(() {}),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l.actionAnnuler)),
        FilledButton(
          key: const Key('perte-valider'),
          style: FilledButton.styleFrom(backgroundColor: AppColors.rouge),
          onPressed: _motif.text.trim().isEmpty
              ? null
              : () async {
                  final ok = await executer(
                    context,
                    () => ref
                        .read(encaissementsRepoProvider)
                        .passerEnPerte(widget.b.livraison.id, motif: _motif.text, acteur: ref.read(acteurProvider)),
                  );
                  if (ok && context.mounted) Navigator.of(context).pop();
                },
          child: Text(l.passerEnPerte),
        ),
      ],
    );
  }
}

// ======================================================================= Chèques (Y4)
final chequesProvider = StreamProvider<List<ChequeEnAttente>>((ref) => ref.watch(encaissementsRepoProvider).surveillerCheques());

/// Chèques reçus pas encore passés à la banque : Encaissé / Rejeté.
class PanneauCheques extends ConsumerWidget {
  const PanneauCheques({super.key, required this.peut});
  final bool peut;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final cheques = ref.watch(chequesProvider).value ?? const <ChequeEnAttente>[];
    if (cheques.isEmpty) return const SizedBox.shrink();
    final auj = DateUtils.dateOnly(DateTime.now());
    return Card(
      key: const Key('panneau-cheques'),
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l.chequesEnAttente(cheques.length),
              style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.bleuNuit),
            ),
            for (final c in cheques)
              Builder(
                builder: (context) {
                  final p = c.paiement;
                  final echu = p.echeance != null && !DateUtils.dateOnly(p.echeance!.toLocal()).isAfter(auj);
                  return ListTile(
                    key: Key('cheque-${p.id}'),
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(Icons.money, color: echu ? AppColors.orange : AppColors.bleuAcier),
                    title: Text(
                      '${nomClient(context, c.societe)} · ${montantDa(context, c.montant)}${c.numeroBl == null ? ' · ${l.acompte}' : ' · ${c.numeroBl}'}',
                    ),
                    subtitle: Text(
                      [
                        '${l.recuLe} ${dateCourte(context, p.date)}',
                        if (p.echeance != null) '${l.chequeEcheance} ${dateCourte(context, p.echeance!)}',
                        if (p.note != null) p.note!,
                      ].join(' · '),
                    ),
                    trailing: !peut
                        ? null
                        : Wrap(
                            spacing: 6,
                            children: [
                              OutlinedButton(
                                key: Key('cheque-encaisse-${p.id}'),
                                onPressed: () => executer(
                                  context,
                                  () => ref.read(encaissementsRepoProvider).encaisserCheque(p.id, acteur: ref.read(acteurProvider)),
                                ),
                                child: Text(l.chequeEncaisse),
                              ),
                              OutlinedButton(
                                key: Key('cheque-rejete-${p.id}'),
                                style: OutlinedButton.styleFrom(foregroundColor: AppColors.rouge),
                                onPressed: () async {
                                  final motif = await demanderTexte(context, titre: l.chequeRejete, libelle: l.motifSaisie);
                                  if (motif == null || !context.mounted) return;
                                  await executer(
                                    context,
                                    () => ref
                                        .read(encaissementsRepoProvider)
                                        .rejeterCheque(p.id, motif: motif, acteur: ref.read(acteurProvider)),
                                  );
                                },
                                child: Text(l.chequeRejete),
                              ),
                            ],
                          ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}

/// Petite fenêtre « un texte obligatoire » (motif…). Null si annulé.
Future<String?> demanderTexte(BuildContext context, {required String titre, required String libelle}) => showDialog<String>(
  context: context,
  builder: (_) => _TexteDialog(titre: titre, libelle: libelle),
);

class _TexteDialog extends StatefulWidget {
  const _TexteDialog({required this.titre, required this.libelle});
  final String titre;
  final String libelle;
  @override
  State<_TexteDialog> createState() => _TexteDialogState();
}

class _TexteDialogState extends State<_TexteDialog> {
  final _c = TextEditingController();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(widget.titre),
    content: SizedBox(
      width: 400,
      child: TextField(
        key: const Key('texte-saisie'),
        controller: _c,
        autofocus: true,
        decoration: InputDecoration(labelText: widget.libelle),
        onChanged: (_) => setState(() {}),
      ),
    ),
    actions: [
      TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(context.l10n.actionAnnuler)),
      FilledButton(
        key: const Key('texte-valider'),
        onPressed: _c.text.trim().isEmpty ? null : () => Navigator.of(context).pop(_c.text.trim()),
        child: Text(context.l10n.actionConfirmer),
      ),
    ],
  );
}

// ======================================================================= Clients à relancer (Y6)
final clientsARelancerProvider = FutureProvider.autoDispose<List<ClientARelancer>>((ref) {
  ref.watch(aEncaisserToutProvider);
  return ref.watch(encaissementsRepoProvider).clientsARelancer();
});

final aEncaisserToutProvider = StreamProvider<List<BlAEncaisser>>(
  (ref) => ref.watch(encaissementsRepoProvider).surveillerAEncaisser(limite: 100000),
);

/// Clients qui doivent de l'argent, par ancienneté (0–30, 31–60, 61–90, > 90 jours),
/// crédit éventuel, relevé de compte PDF.
class ClientsARelancer extends ConsumerWidget {
  const ClientsARelancer({super.key, required this.filtre, required this.onEffacer});
  final FiltreListe filtre;
  final VoidCallback onEffacer;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final liste = ref.watch(clientsARelancerProvider);
    return liste.when(
      skipLoadingOnReload: true,
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Bandeau.erreur(l.erreurInattendue('$e')),
      data: (tous) {
        final actif = filtre.texte.isNotEmpty || filtre.clientId != null;
        final cs = [
          for (final c in tous)
            if ((filtre.clientId == null || c.clientId == filtre.clientId) && filtre.contient([nomClient(context, c.societe)])) c,
        ];
        final tot = [for (var i = 0; i < 4; i++) cs.fold<double>(0, (s, c) => s + c.tranches[i])];
        final entetes = [l.tranche0a30, l.tranche31a60, l.tranche61a90, l.trancheplus90];
        return ListView(
          children: [
            Wrap(
              spacing: 10,
              runSpacing: 8,
              children: [
                OutlinedButton.icon(
                  key: const Key('releve-client'),
                  onPressed: () => showDialog<void>(context: context, builder: (_) => const ReleveDialog()),
                  icon: const Icon(Icons.description_outlined),
                  label: Text(l.releveCompte),
                ),
              ],
            ),
            const SizedBox(height: 10),
            if (cs.isEmpty && actif)
              SizedBox(height: 260, child: AucunResultat(onEffacer: onEffacer))
            else if (cs.isEmpty)
              SizedBox(height: 260, child: ListeVide(l.aucunClientARelancer, icone: Icons.verified_outlined))
            else
              Card(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: DataTable(
                    key: const Key('table-relances'),
                    columns: [
                      DataColumn(label: Text(l.client)),
                      for (final e in entetes) DataColumn(label: Text(e), numeric: true),
                      DataColumn(label: Text(l.total), numeric: true),
                      DataColumn(label: Text(l.credit), numeric: true),
                      const DataColumn(label: SizedBox.shrink()),
                    ],
                    rows: [
                      for (final c in cs)
                        DataRow(
                          cells: [
                            DataCell(
                              Text(
                                '${nomClient(context, c.societe)} · ${l.compteBl(c.nbBl)}',
                                style: const TextStyle(fontWeight: FontWeight.w600),
                              ),
                            ),
                            for (final (i, t) in c.tranches.indexed)
                              DataCell(
                                Text(
                                  t == 0 ? '—' : montantDa(context, t),
                                  style: TextStyle(
                                    color: i >= 2 && t > 0 ? AppColors.rouge : null,
                                    fontWeight: i >= 2 && t > 0 ? FontWeight.w700 : null,
                                  ),
                                ),
                              ),
                            DataCell(Text(montantDa(context, c.total), style: const TextStyle(fontWeight: FontWeight.w700))),
                            DataCell(
                              Consumer(
                                builder: (context, ref, _) {
                                  final cr = ref.watch(creditClientProvider(c.clientId)).value ?? 0;
                                  return Text(cr == 0 ? '—' : montantDa(context, cr), style: const TextStyle(color: AppColors.vert));
                                },
                              ),
                            ),
                            DataCell(
                              IconButton(
                                key: Key('releve-${c.clientId}'),
                                tooltip: l.releveCompte,
                                icon: const Icon(Icons.description_outlined, size: 18),
                                onPressed: () => showDialog<void>(
                                  context: context,
                                  builder: (_) => ReleveDialog(clientId: c.clientId),
                                ),
                              ),
                            ),
                          ],
                        ),
                      DataRow(
                        cells: [
                          DataCell(Text(l.total, style: const TextStyle(fontWeight: FontWeight.w700))),
                          for (final t in tot) DataCell(Text(montantDa(context, t), style: const TextStyle(fontWeight: FontWeight.w700))),
                          DataCell(
                            Text(montantDa(context, tot.fold(0, (a, b) => a + b)), style: const TextStyle(fontWeight: FontWeight.w700)),
                          ),
                          const DataCell(SizedBox.shrink()),
                          const DataCell(SizedBox.shrink()),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

/// Relevé de compte PDF d'un client sur une période (par défaut : depuis le 1er janvier).
class ReleveDialog extends ConsumerStatefulWidget {
  const ReleveDialog({super.key, this.clientId});
  final String? clientId;
  @override
  ConsumerState<ReleveDialog> createState() => _ReleveDialogState();
}

class _ReleveDialogState extends ConsumerState<ReleveDialog> {
  late String? _client = widget.clientId;
  late DateTimeRange _periode = DateTimeRange(start: DateTime(DateTime.now().year), end: DateUtils.dateOnly(DateTime.now()));

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final clients = ref.watch(_clientsEncaissementProvider).value ?? const <Client>[];
    return AlertDialog(
      title: Text(l.releveCompte),
      content: SizedBox(
        width: 420,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DropdownButtonFormField<String>(
              key: const Key('releve-client-choix'),
              initialValue: _client,
              isExpanded: true,
              decoration: InputDecoration(labelText: l.client),
              items: [
                for (final c in clients)
                  DropdownMenuItem(
                    value: c.id,
                    child: Text(nomClient(context, c.societe), overflow: TextOverflow.ellipsis),
                  ),
              ],
              onChanged: (v) => setState(() => _client = v),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () async {
                final p = await showDateRangePicker(
                  context: context,
                  firstDate: DateTime(2020),
                  lastDate: DateTime(DateTime.now().year + 1),
                  initialDateRange: _periode,
                );
                if (p != null) setState(() => _periode = p);
              },
              icon: const Icon(Icons.date_range),
              label: Text('${dateCourte(context, _periode.start)} ${fleche(context)} ${dateCourte(context, _periode.end)}'),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l.actionAnnuler)),
        FilledButton.icon(
          key: const Key('releve-imprimer'),
          onPressed: _client == null
              ? null
              : () async {
                  await imprimerReleve(
                    context,
                    ref,
                    _client!,
                    du: _periode.start,
                    au: _periode.end,
                    libelleMode: (m) => libelleModePaiement(context.l10n, m),
                  );
                },
          icon: const Icon(Icons.print_outlined),
          label: Text(l.imprimer),
        ),
      ],
    );
  }
}
