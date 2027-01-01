import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/repositories/atelier_repository.dart';
import '../../data/repositories/machines_repository.dart';
import '../../l10n/l10n.dart';
import '../../providers.dart';
import '../commun/widgets.dart';
import '../settings/machines_tab.dart' show machinesActivesProvider;
import 'commun_production.dart';

/// Actions du répartiteur sur un travail ou une file : interrompre pour une urgence,
/// transférer à un autre ouvrier / une autre machine, déplacer toute une file.

/// Interrompre : la quantité faite est gardée, le reste revient dans la file.
Future<void> interrompreTravail(BuildContext context, WidgetRef ref, TravailEnFile t) async {
  final l = context.l10n;
  final q = await _demanderEntier(
    context,
    titre: '${l.interrompreUrgence} · ${t.numero}',
    libelle: l.dejaFaites,
    max: t.affectation.quantite,
    aide: (n) => l.interrompreAide(t.affectation.quantite - n),
    cle: 'interrompre-quantite',
  );
  if (q == null || !context.mounted) return;
  await executer(
    context,
    () => ref.read(atelierRepoProvider).interrompre(t.affectation.id, quantiteFaite: q, acteur: ref.read(acteurProvider)),
    succes: l.travailInterrompu,
  );
}

Future<void> transfererTravail(BuildContext context, TravailEnFile t) => showDialog<void>(
  context: context,
  builder: (_) => _TransfertDialog(t: t),
);

Future<void> deplacerFileMachine(BuildContext context, FileMachine f) => showDialog<void>(
  context: context,
  builder: (_) => _DeplacerFileDialog(f: f),
);

Future<int?> _demanderEntier(
  BuildContext context, {
  required String titre,
  required String libelle,
  required int max,
  required String Function(int) aide,
  required String cle,
}) {
  final c = TextEditingController(text: '0');
  return showDialog<int>(
    context: context,
    builder: (context) => StatefulBuilder(
      builder: (context, setState) {
        final l = context.l10n;
        final n = int.tryParse(c.text) ?? 0;
        final ok = n >= 0 && n <= max;
        return AlertDialog(
          title: Text(titre),
          content: SizedBox(
            width: 420,
            child: TextField(
              key: Key(cle),
              controller: c,
              autofocus: true,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                labelText: libelle,
                helperText: ok ? aide(n) : null,
                helperMaxLines: 3,
                errorText: ok ? null : '≤ $max',
              ),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l.actionAnnuler)),
            FilledButton(
              key: Key('$cle-valider'),
              onPressed: ok ? () => Navigator.of(context).pop(n) : null,
              child: Text(l.actionConfirmer),
            ),
          ],
        );
      },
    ),
  );
}

class _TransfertDialog extends ConsumerStatefulWidget {
  const _TransfertDialog({required this.t});
  final TravailEnFile t;
  @override
  ConsumerState<_TransfertDialog> createState() => _TransfertDialogState();
}

class _TransfertDialogState extends ConsumerState<_TransfertDialog> {
  late String _machine = widget.t.affectation.machineId;
  String? _ouvrier;
  final _faite = TextEditingController(text: '0');

  @override
  void dispose() {
    _faite.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final t = widget.t;
    final commence = t.dernierPointage != null;
    final machines = (ref.watch(machinesActivesProvider).value ?? const <MachineDetail>[]).where((m) => !m.enPanne).toList();
    final m = machines.where((x) => x.machine.id == _machine).firstOrNull;
    final ouvriers = m?.ouvriers ?? const [];
    final faite = int.tryParse(_faite.text) ?? 0;
    final valide =
        _ouvrier != null &&
        ouvriers.any((o) => o.id == _ouvrier) &&
        !(_machine == t.affectation.machineId && _ouvrier == t.affectation.ouvrierId) &&
        faite <= t.affectation.quantite;
    return AlertDialog(
      title: Text('${l.transfererTitre} · ${t.numero}'),
      content: SizedBox(
        width: 460,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('${t.designation} · ${t.operation} · ${t.machineNom} · ${t.ouvrierNom ?? '—'}'),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              key: const Key('transfert-machine'),
              initialValue: _machine,
              decoration: InputDecoration(labelText: l.versMachine),
              itemHeight: null,
              selectedItemBuilder: (_) => [for (final x in machines) Text(x.machine.nom, overflow: TextOverflow.ellipsis)],
              isExpanded: true,
              items: [
                for (final x in machines)
                  DropdownMenuItem(
                    value: x.machine.id,
                    child: MachineEtOuvriers(machine: x.machine.nom, ouvriers: [for (final o in x.ouvriers) o.nom]),
                  ),
              ],
              onChanged: (v) => setState(() {
                _machine = v ?? _machine;
                _ouvrier = null;
              }),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              key: const Key('transfert-ouvrier'),
              initialValue: _ouvrier,
              decoration: InputDecoration(labelText: l.versOuvrier),
              items: [for (final o in ouvriers) DropdownMenuItem(value: o.id, child: Text(o.nom))],
              onChanged: (v) => setState(() => _ouvrier = v),
            ),
            if (commence) ...[
              const SizedBox(height: 12),
              TextField(
                key: const Key('transfert-faite'),
                controller: _faite,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  labelText: l.dejaFaites,
                  helperText: l.transfererAide,
                  helperMaxLines: 3,
                  errorText: faite > t.affectation.quantite ? '≤ ${t.affectation.quantite}' : null,
                ),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l.actionAnnuler)),
        FilledButton(
          key: const Key('transfert-valider'),
          onPressed: !valide
              ? null
              : () async {
                  final ok = await executer(
                    context,
                    () => ref
                        .read(atelierRepoProvider)
                        .transferer(
                          t.affectation.id,
                          ouvrierId: _ouvrier!,
                          machineId: _machine,
                          quantiteFaite: commence ? faite : 0,
                          acteur: ref.read(acteurProvider),
                        ),
                    succes: l.transfertFait,
                  );
                  if (ok && context.mounted) Navigator.of(context).pop();
                },
          child: Text(l.transferer.replaceAll('…', '')),
        ),
      ],
    );
  }
}

class _DeplacerFileDialog extends ConsumerStatefulWidget {
  const _DeplacerFileDialog({required this.f});
  final FileMachine f;
  @override
  ConsumerState<_DeplacerFileDialog> createState() => _DeplacerFileDialogState();
}

class _DeplacerFileDialogState extends ConsumerState<_DeplacerFileDialog> {
  String? _machine;

  /// null : chaque travail garde son ouvrier.
  String? _ouvrier;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final machines =
        (ref.watch(machinesActivesProvider).value ?? const <MachineDetail>[])
            .where((x) => !x.enPanne && x.machine.id != widget.f.machine.id)
            .toList()
          ..sort((a, b) {
            final ta = a.machine.type == widget.f.machine.type ? 0 : 1;
            final tb = b.machine.type == widget.f.machine.type ? 0 : 1;
            return ta != tb ? ta - tb : a.machine.nom.compareTo(b.machine.nom);
          });
    final m = machines.where((x) => x.machine.id == _machine).firstOrNull;
    return AlertDialog(
      title: Text('${l.deplacerFileTitre} · ${widget.f.machine.nom}'),
      content: SizedBox(
        width: 460,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l.deplacerFileAide),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              key: const Key('deplacer-machine'),
              initialValue: _machine,
              decoration: InputDecoration(labelText: l.versMachine),
              itemHeight: null,
              selectedItemBuilder: (_) => [
                for (final x in machines) Text('${x.machine.nom} · ${x.machine.type}', overflow: TextOverflow.ellipsis),
              ],
              isExpanded: true,
              items: [
                for (final x in machines)
                  DropdownMenuItem(
                    value: x.machine.id,
                    child: MachineEtOuvriers(
                      machine: '${x.machine.nom} · ${x.machine.type}',
                      ouvriers: [for (final o in x.ouvriers) o.nom],
                    ),
                  ),
              ],
              onChanged: (v) => setState(() {
                _machine = v;
                _ouvrier = null;
              }),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String?>(
              key: const Key('deplacer-ouvrier'),
              initialValue: _ouvrier,
              decoration: InputDecoration(labelText: l.versOuvrier),
              items: [
                DropdownMenuItem<String?>(value: null, child: Text(l.memesOuvriers)),
                for (final o in m?.ouvriers ?? const []) DropdownMenuItem<String?>(value: o.id, child: Text(o.nom)),
              ],
              onChanged: (v) => setState(() => _ouvrier = v),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l.actionAnnuler)),
        FilledButton(
          key: const Key('deplacer-valider'),
          onPressed: _machine == null
              ? null
              : () async {
                  var n = 0;
                  final ok = await executer(context, () async {
                    n = await ref
                        .read(atelierRepoProvider)
                        .deplacerFile(widget.f.machine.id, machineCible: _machine!, ouvrierId: _ouvrier, acteur: ref.read(acteurProvider));
                  });
                  if (!context.mounted) return;
                  if (ok) {
                    Navigator.of(context).pop();
                    afficherMessage(context, l.fileDeplacee(n));
                  }
                },
          child: Text(l.deplacerFile.replaceAll('…', '')),
        ),
      ],
    );
  }
}
