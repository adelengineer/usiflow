import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../core/util/delais.dart';
import '../../data/repositories/atelier_repository.dart';
import '../../l10n/l10n.dart';
import '../../providers.dart';
import '../commun/cible.dart';
import '../commun/disposition.dart';
import '../commun/filtres.dart';
import '../commun/widgets.dart';
import '../shell/sections.dart';
import 'aller_a.dart';
import 'commun_production.dart';
import 'etapes_pages.dart' show filtresEtapesProvider, formaterQuantiteAchat;
import '../commun/saisie_nombres.dart';

final aEnvoyerProvider = StreamProvider<List<PieceAAffecter>>((ref) => ref.watch(atelierRepoProvider).surveillerAEnvoyer());
final envoisSousTraitanceProvider = StreamProvider<List<EnvoiSousTraitance>>((ref) => ref.watch(atelierRepoProvider).surveillerEnvois());
final _sousTraitantsProvider = FutureProvider<List<String>>((ref) {
  ref.watch(envoisSousTraitanceProvider);
  return ref.watch(atelierRepoProvider).sousTraitantsConnus();
});

/// Sous-traitance : opérations faites dehors (traitement thermique, zingage…).
/// À gauche ce qui peut partir, à droite les lots chez les sous-traitants.
class SousTraitancePage extends ConsumerWidget {
  const SousTraitancePage({super.key});
  static const _cle = 'sous-traitance';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final natures = ref.watch(naturesOperationProvider).value ?? const [];
    final maintenant = ref.watch(horlogeProvider).maintenant();
    final filtre = ref.watch(filtresEtapesProvider)[_cle] ?? FiltreListe.vide;
    void filtrer(FiltreListe f) => ref.read(filtresEtapesProvider.notifier).definir(_cle, f);
    final cible = ciblePour(ref.watch(cibleProvider), Section.sousTraitance);
    ref.listen(cibleProvider, (_, c) {
      if (ciblePour(c, Section.sousTraitance) != null) filtrer(FiltreListe.vide);
    });
    // « Aller à la pièce » : la recherche ne doit pas la cacher.
    final f = cible == null || filtre.actif == false ? filtre : FiltreListe.vide;
    final tousAEnvoyer = ref.watch(aEnvoyerProvider).value ?? const <PieceAAffecter>[];
    final tousEnvois = ref.watch(envoisSousTraitanceProvider).value ?? const <EnvoiSousTraitance>[];
    final aEnvoyer = [
      for (final p in tousAEnvoyer)
        if ((f.clientId == null || p.clientId == f.clientId) &&
            (!f.enRetard || delaiDepasse(p.delai, maintenant)) &&
            f.contient([
              p.piece.numero,
              p.piece.designation,
              p.piece.reference,
              nomClient(context, p.societe),
              p.operation,
              p.fournisseurPrevu,
            ]))
          p,
    ];
    final envois = [
      for (final e in tousEnvois)
        if ((f.clientId == null || e.clientId == f.clientId) &&
            (!f.enRetard || e.enRetard(maintenant)) &&
            f.contient([e.numero, e.designation, nomClient(context, e.societe), e.operation, e.envoi.fournisseur, e.envoi.numeroBon]))
          e,
    ];
    final locale = Localizations.localeOf(context).languageCode;
    final jour = DateFormat('dd/MM/yyyy', locale);
    Widget titre(String t) => Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
      child: Text(
        t,
        style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.bleuNuit),
      ),
    );
    final aucun = AucunResultat(onEffacer: () => filtrer(FiltreListe.vide));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BarreFiltres(
          cleChamp: const Key('sous-traitance-recherche'),
          filtre: f,
          onChange: filtrer,
          aide: l.rechercherSousTraitance,
          clients: {for (final p in tousAEnvoyer) p.clientId: p.societe, for (final e in tousEnvois) e.clientId: e.societe},
        ),
        const SizedBox(height: 10),
        Expanded(
          child: PanneauxRedimensionnables(
            cle: 'sous-traitance.liste',
            defaut: 460,
            premier: Card(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  titre(l.aEnvoyerTitre(aEnvoyer.length)),
                  const Divider(),
                  Expanded(
                    child: aEnvoyer.isEmpty && tousAEnvoyer.isNotEmpty
                        ? aucun
                        : aEnvoyer.isEmpty
                        ? ListeVide(l.rienAEnvoyer, icone: Icons.outbound_outlined)
                        : ListeCiblable(
                            section: Section.sousTraitance,
                            ids: [for (final p in aEnvoyer) p.piece.id],
                            itemBuilder: (context, i) {
                              final p = aEnvoyer[i];
                              return ListTile(
                                key: Key('a-envoyer-${p.operationId}'),
                                onTap: () => ouvrirFicheParId(context, ref, p.piece.id),
                                title: Text(
                                  '${p.piece.numero ?? '—'} · ${p.piece.designation}',
                                  style: const TextStyle(fontWeight: FontWeight.w600),
                                ),
                                subtitle: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      [
                                        '${p.rang}. ${p.operation} (${libelleNature(l, p.nature, natures)})',
                                        nomClient(context, p.societe),
                                        if ((p.fournisseurPrevu ?? '').isNotEmpty) p.fournisseurPrevu!,
                                        l.envoyablesTexte(p.envoyables),
                                      ].join(' · '),
                                    ),
                                    TexteDelai(p.delai),
                                  ],
                                ),
                                trailing: FilledButton.tonalIcon(
                                  key: Key('envoyer-${p.operationId}'),
                                  onPressed: () => showDialog<void>(
                                    context: context,
                                    builder: (_) => _EnvoiDialog(p: p),
                                  ),
                                  icon: const Icon(Icons.outbound_outlined),
                                  label: Text(l.envoyer),
                                ),
                              );
                            },
                          ),
                  ),
                ],
              ),
            ),
            second: Card(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  titre(l.chezSousTraitantsTitre(envois.length)),
                  const Divider(),
                  Expanded(
                    child: envois.isEmpty && tousEnvois.isNotEmpty
                        ? aucun
                        : envois.isEmpty
                        ? ListeVide(l.aucunEnvoi, icone: Icons.local_shipping_outlined)
                        : ListeCiblable(
                            section: Section.sousTraitance,
                            ids: [for (final e in envois) e.envoi.pieceId],
                            itemBuilder: (context, i) {
                              final e = envois[i];
                              final retard = e.enRetard(maintenant);
                              return ListTile(
                                key: Key('envoi-${e.envoi.id}'),
                                onTap: () => ouvrirFicheParId(context, ref, e.envoi.pieceId),
                                leading: Icon(
                                  retard ? Icons.warning_amber_rounded : Icons.local_shipping_outlined,
                                  color: retard ? AppColors.rouge : AppColors.bleuAcier,
                                ),
                                title: Text(
                                  '${e.envoi.fournisseur} · ${e.numero} · ${e.designation}',
                                  style: const TextStyle(fontWeight: FontWeight.w600),
                                ),
                                subtitle: Text(
                                  [
                                    nomClient(context, e.societe),
                                    '${e.operation} · × ${e.envoi.quantite}',
                                    l.partiLe(ltr(jour.format(e.envoi.dateSortie.toLocal()))),
                                    if (e.envoi.retourPrevu != null) l.retourLe(ltr(jour.format(e.envoi.retourPrevu!.toLocal()))),
                                    if (retard) l.retourEnRetard,
                                    if (e.envoi.numeroBon != null) e.envoi.numeroBon!,
                                  ].join(' · '),
                                  style: TextStyle(color: retard ? AppColors.rouge : null),
                                ),
                                trailing: Wrap(
                                  spacing: 8,
                                  children: [
                                    IconButton(
                                      key: Key('annuler-envoi-${e.envoi.id}'),
                                      tooltip: l.annulerEnvoi,
                                      onPressed: () async {
                                        final m = await demanderTexte(context, titre: l.annulerEnvoi, aide: l.motifObligatoireAide);
                                        if (m == null || !context.mounted) return;
                                        await executer(
                                          context,
                                          () => ref
                                              .read(atelierRepoProvider)
                                              .annulerEnvoi(e.envoi.id, motif: m, acteur: ref.read(acteurProvider)),
                                          succes: l.envoiAnnule,
                                        );
                                      },
                                      icon: const Icon(Icons.undo),
                                    ),
                                    FilledButton.icon(
                                      key: Key('recevoir-${e.envoi.id}'),
                                      onPressed: () => showDialog<void>(
                                        context: context,
                                        builder: (_) => _ReceptionDialog(e: e),
                                      ),
                                      icon: const Icon(Icons.move_to_inbox_outlined),
                                      label: Text(l.reception),
                                    ),
                                  ],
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
      ],
    );
  }
}

class _EnvoiDialog extends ConsumerStatefulWidget {
  const _EnvoiDialog({required this.p});
  final PieceAAffecter p;
  @override
  ConsumerState<_EnvoiDialog> createState() => _EnvoiDialogState();
}

class _EnvoiDialogState extends ConsumerState<_EnvoiDialog> {
  late final _fournisseur = TextEditingController(text: widget.p.fournisseurPrevu ?? '');
  late final _qte = TextEditingController(text: '${widget.p.envoyables}');
  final _bon = TextEditingController();
  final _cout = TextEditingController();
  DateTime? _retour;

  /// Le champ est recréé avec le nom repris : `Autocomplete` ne lit sa valeur qu'à la création.
  bool _prerempli = false;

  @override
  void initState() {
    super.initState();
    if (_fournisseur.text.isEmpty) unawaited(_dernier());
  }

  /// Le reste d'un lot part presque toujours chez le même : son nom est déjà mis.
  Future<void> _dernier() async {
    final op = widget.p.operationId;
    if (op == null) return;
    final f = await ref.read(atelierRepoProvider).dernierSousTraitant(op);
    if (mounted && f != null && _fournisseur.text.isEmpty) {
      setState(() {
        _fournisseur.text = f;
        _prerempli = true;
      });
    }
  }

  @override
  void dispose() {
    for (final c in [_fournisseur, _qte, _bon, _cout]) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final p = widget.p;
    final connus = ref.watch(_sousTraitantsProvider).value ?? const <String>[];
    final q = lireEntier(_qte.text) ?? 0;
    final locale = Localizations.localeOf(context).languageCode;
    return AlertDialog(
      title: Text('${l.envoyerTitre} · ${p.piece.numero ?? '—'}'),
      scrollable: true,
      content: SizedBox(
        width: 460,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('${p.piece.designation} · ${p.rang}. ${p.operation}'),
            const SizedBox(height: 12),
            Autocomplete<String>(
              key: ValueKey(_prerempli),
              initialValue: TextEditingValue(text: _fournisseur.text),
              optionsBuilder: (v) => connus.where((f) => f.toLowerCase().contains(v.text.toLowerCase())),
              onSelected: (f) => _fournisseur.text = f,
              fieldViewBuilder: (context, c, focus, _) => TextField(
                key: const Key('envoi-fournisseur'),
                controller: c,
                focusNode: focus,
                onChanged: (v) => _fournisseur.text = v,
                decoration: InputDecoration(labelText: l.sousTraitantLabel),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              key: const Key('envoi-quantite'),
              controller: _qte,
              inputFormatters: saisieEntier,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                labelText: l.quantite,
                helperText: l.envoyablesTexte(p.envoyables),
                errorText: q > p.envoyables ? '≤ ${p.envoyables}' : null,
              ),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              key: const Key('envoi-retour'),
              onPressed: () async {
                final now = DateTime.now();
                final d = await showDatePicker(
                  context: context,
                  initialDate: _retour ?? now.add(const Duration(days: 7)),
                  firstDate: DateTime(now.year, now.month, now.day),
                  lastDate: now.add(const Duration(days: 365)),
                );
                if (d != null) setState(() => _retour = d);
              },
              icon: const Icon(Icons.event),
              label: Text(_retour == null ? l.retourPrevu : '${l.retourPrevu} : ${DateFormat.yMMMEd(locale).format(_retour!)}'),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _bon,
                    decoration: InputDecoration(labelText: l.numeroBon),
                  ),
                ),
                const SizedBox(width: 12),
                SizedBox(
                  width: 150,
                  child: TextField(
                    controller: _cout,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    inputFormatters: saisieNombre,
                    decoration: InputDecoration(labelText: l.coutDa),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l.actionAnnuler)),
        FilledButton(
          key: const Key('envoi-valider'),
          onPressed: q <= 0 || q > p.envoyables
              ? null
              : () async {
                  final ok = await executer(
                    context,
                    () => ref
                        .read(atelierRepoProvider)
                        .envoyerSousTraitance(
                          pieceId: p.piece.id,
                          operationId: p.operationId!,
                          fournisseur: _fournisseur.text,
                          quantite: q,
                          // Fin de journée locale : « en retard » le lendemain seulement.
                          retourPrevu: _retour == null ? null : DateTime(_retour!.year, _retour!.month, _retour!.day, 12).toUtc(),
                          numeroBon: _bon.text,
                          cout: lireNombre(_cout.text),
                          acteur: ref.read(acteurProvider),
                        ),
                    succes: l.envoiFait,
                  );
                  if (ok && context.mounted) Navigator.of(context).pop();
                },
          child: Text(l.envoyer),
        ),
      ],
    );
  }
}

class _ReceptionDialog extends ConsumerStatefulWidget {
  const _ReceptionDialog({required this.e});
  final EnvoiSousTraitance e;
  @override
  ConsumerState<_ReceptionDialog> createState() => _ReceptionDialogState();
}

class _ReceptionDialogState extends ConsumerState<_ReceptionDialog> {
  late final _bonnes = TextEditingController(text: '${widget.e.envoi.quantite}');
  final _refusees = TextEditingController(text: '0');
  final _motif = TextEditingController();
  late final _cout = TextEditingController(text: widget.e.envoi.cout == null ? '' : formaterQuantiteAchat(widget.e.envoi.cout!));

  @override
  void dispose() {
    for (final c in [_bonnes, _refusees, _motif, _cout]) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final e = widget.e;
    final b = lireEntier(_bonnes.text) ?? 0;
    final r = lireEntier(_refusees.text) ?? 0;
    final total = e.envoi.quantite;
    final valide = b + r > 0 && b + r <= total && (r == 0 || _motif.text.trim().isNotEmpty);
    final chiffres = saisieEntier;
    return AlertDialog(
      title: Text('${l.receptionTitre} · ${e.envoi.fournisseur}'),
      scrollable: true,
      content: SizedBox(
        width: 460,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('${e.numero} · ${e.designation} · ${e.operation} · × $total'),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    key: const Key('reception-bonnes'),
                    controller: _bonnes,
                    inputFormatters: chiffres,
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(labelText: l.recuesBonnes),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    key: const Key('reception-refusees'),
                    controller: _refusees,
                    inputFormatters: chiffres,
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(labelText: l.refuseesARenvoyer),
                  ),
                ),
              ],
            ),
            if (b + r > total) Padding(padding: const EdgeInsets.only(top: 6), child: Bandeau.erreur(l.tropRecues(b + r, total))),
            if (b + r < total && b + r > 0)
              Padding(padding: const EdgeInsets.only(top: 6), child: Bandeau.alerte(l.resteChezSousTraitant(total - b - r))),
            if (r > 0) ...[
              const SizedBox(height: 12),
              TextField(
                key: const Key('reception-motif'),
                controller: _motif,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(labelText: '${l.defautConstate} *'),
              ),
            ],
            const SizedBox(height: 12),
            TextField(
              key: const Key('reception-cout'),
              controller: _cout,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: saisieNombre,
              decoration: InputDecoration(labelText: l.coutDa),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l.actionAnnuler)),
        FilledButton(
          key: const Key('reception-valider'),
          onPressed: !valide
              ? null
              : () async {
                  final ok = await executer(
                    context,
                    () => ref
                        .read(atelierRepoProvider)
                        .recevoirSousTraitance(
                          e.envoi.id,
                          bonnes: b,
                          refusees: r,
                          motifRefus: _motif.text,
                          cout: lireNombre(_cout.text),
                          acteur: ref.read(acteurProvider),
                        ),
                    succes: l.receptionFaite,
                  );
                  if (ok && context.mounted) Navigator.of(context).pop();
                },
          child: Text(l.reception),
        ),
      ],
    );
  }
}
