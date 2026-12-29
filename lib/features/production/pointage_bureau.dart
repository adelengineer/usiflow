import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:material_ui/material_ui.dart';

import '../../core/config/app_config.dart';
import '../../core/theme/app_theme.dart';
import '../../data/repositories/atelier_repository.dart';
import '../../data/repositories/listes_repository.dart';
import '../../domain/etapes.dart';
import '../../l10n/l10n.dart';
import '../../providers.dart';
import '../commun/widgets.dart';
import 'atelier_pages.dart' show SaisieFicheDialog;
import 'commun_production.dart';

enum ActionPointage { demarrer, reprendre, pause, terminer }

/// Boutons pour pointer un travail depuis le PC : Démarrer, Pause, Reprendre, Terminer
/// (ouvrier sans téléphone, téléphone éteint ou en panne).
class BoutonsPointage extends StatelessWidget {
  const BoutonsPointage({super.key, required this.t, this.compact = true});
  final TravailEnFile t;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final id = t.affectation.id;
    if (t.premiereEnAttente) {
      return Text(
        l.premiereAuControle,
        style: const TextStyle(fontSize: 12, color: AppColors.bleuAcier, fontWeight: FontWeight.w600),
      );
    }
    Widget bouton(String cle, String texte, IconData icone, Color couleur, VoidCallback onPressed) => TextButton.icon(
      key: Key('$cle-$id'),
      style: TextButton.styleFrom(
        foregroundColor: couleur,
        backgroundColor: couleur.withValues(alpha: 0.10),
        visualDensity: compact ? VisualDensity.compact : null,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        minimumSize: Size(0, compact ? 32 : 40),
      ),
      onPressed: onPressed,
      icon: Icon(icone, size: compact ? 16 : 18),
      // Style sur le texte : la police de l'application (latin et arabe) est gardée.
      label: Text(
        texte,
        style: TextStyle(fontSize: compact ? 12 : 14, fontWeight: FontWeight.w600),
      ),
    );
    void ouvrir(ActionPointage a) => showDialog<void>(
      context: context,
      builder: (_) => PointageBureauDialog(t: t, action: a),
    );
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: [
        if (!t.enCours && !t.enPause) ...[
          bouton('pc-demarrer', l.pcDemarrer, Icons.play_arrow, AppColors.vert, () => ouvrir(ActionPointage.demarrer)),
          bouton(
            'saisir',
            l.pcDebutEtFin,
            Icons.edit_note,
            AppColors.bleuAcier,
            () => showDialog<void>(
              context: context,
              builder: (_) => SaisieFicheDialog(t: t),
            ),
          ),
        ],
        if (t.enPause) bouton('pc-reprendre', l.pcReprendre, Icons.play_arrow, AppColors.vert, () => ouvrir(ActionPointage.reprendre)),
        if (t.enCours) bouton('pc-pause', l.pcPause, Icons.pause, AppColors.orange, () => ouvrir(ActionPointage.pause)),
        if (t.enCours || t.enPause) bouton('pc-terminer', l.pcTerminer, Icons.stop, AppColors.rouge, () => ouvrir(ActionPointage.terminer)),
      ],
    );
  }
}

/// Heure (maintenant par défaut), motif de la pause, ou quantité faite à la fin.
class PointageBureauDialog extends ConsumerStatefulWidget {
  const PointageBureauDialog({super.key, required this.t, required this.action});
  final TravailEnFile t;
  final ActionPointage action;

  @override
  ConsumerState<PointageBureauDialog> createState() => _PointageBureauDialogState();
}

class _PointageBureauDialogState extends ConsumerState<PointageBureauDialog> {
  /// null : maintenant (au moment de valider).
  DateTime? _heure;
  String? _motif;
  late final _qte = TextEditingController(text: '${widget.t.affectation.quantite}');
  final _rebut = TextEditingController(text: '0');
  final _motifRebut = TextEditingController();
  bool _envoi = false;

  @override
  void dispose() {
    _qte.dispose();
    _rebut.dispose();
    _motifRebut.dispose();
    super.dispose();
  }

  DateTime get _maintenant => ref.read(horlogeProvider).maintenant();

  /// Le sélecteur donne des minutes : même minute que le dernier pointage = juste après lui.
  DateTime _ajuster(DateTime h) {
    final d = widget.t.dernierHorodatage;
    return d != null && h.isBefore(d) && d.difference(h) < const Duration(minutes: 1) ? d.add(const Duration(milliseconds: 1)) : h;
  }

  Future<void> _choisirJour() async {
    final actuel = (_heure ?? _maintenant).toLocal();
    final d = await showDatePicker(
      context: context,
      initialDate: actuel,
      firstDate: _maintenant.toLocal().subtract(const Duration(days: 90)),
      lastDate: _maintenant.toLocal(),
    );
    if (d != null) setState(() => _heure = _ajuster(DateTime(d.year, d.month, d.day, actuel.hour, actuel.minute).toUtc()));
  }

  Future<void> _choisirHeure() async {
    final actuel = (_heure ?? _maintenant).toLocal();
    final h = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(actuel),
      initialEntryMode: TimePickerEntryMode.input,
    );
    if (h != null) setState(() => _heure = _ajuster(DateTime(actuel.year, actuel.month, actuel.day, h.hour, h.minute).toUtc()));
  }

  Future<void> _valider() async {
    final l = context.l10n;
    final repo = ref.read(atelierRepoProvider);
    final acteur = ref.read(acteurProvider);
    final id = widget.t.affectation.id;
    final heure = _heure ?? _maintenant;
    setState(() => _envoi = true);
    final messager = ScaffoldMessenger.of(context);
    final bool ok;
    if (widget.action == ActionPointage.pause) {
      ok = await executer(
        context,
        () => repo.pauseBureau(id, heure: heure, motifId: _motif!, acteur: acteur),
        succes: l.pcFaitPause(widget.t.numero),
      );
    } else if (widget.action == ActionPointage.terminer) {
      ok = await executerFin(
        context,
        (forcer) => repo.terminerBureau(
          id,
          heure: heure,
          quantite: int.tryParse(_qte.text) ?? 0,
          rebut: int.tryParse(_rebut.text) ?? 0,
          motifRebut: _motifRebut.text,
          forcer: forcer,
          acteur: acteur,
        ),
      );
    } else {
      ok = await executer(
        context,
        () => repo.demarrerBureau(id, heure: heure, acteur: acteur),
        succes: l.pcFaitDemarrer(widget.t.numero),
      );
    }
    if (!mounted) return;
    setState(() => _envoi = false);
    if (!ok) return;
    if (widget.action == ActionPointage.terminer) {
      // Dire où est la pièce maintenant, et permettre de revenir sur une erreur.
      final p = await ref.read(fluxRepoProvider).piece(widget.t.pieceId);
      final code = EtapeCode.depuisCode(p.etapeActuelle);
      final texte = code == null || code == EtapeCode.fabrication
          ? l.pcFaitTerminer(widget.t.numero)
          : l.pieceAvanceeVers(widget.t.numero, l.etape(code));
      messager
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(texte),
            duration: AppConfig.dureeAnnuler,
            persist: false,
            showCloseIcon: true,
            action: SnackBarAction(
              label: l.actionAnnulerToast,
              onPressed: () => repo.annulerFin(id, acteur: acteur).catchError((Object _) {}),
            ),
          ),
        );
    }
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final t = widget.t;
    final locale = Localizations.localeOf(context).languageCode;
    final jourHeure = DateFormat('EEE dd/MM HH:mm', locale);
    final terminer = widget.action == ActionPointage.terminer;
    final pause = widget.action == ActionPointage.pause;
    final motifs = pause ? ref.watch(motifsActifsProvider(TypeMotif.pause)).value ?? const [] : const [];
    final q = int.tryParse(_qte.text);
    final reb = int.tryParse(_rebut.text) ?? 0;
    final max = t.affectation.quantite;
    final reste = max - (q ?? 0);
    final tropTot = _heure != null && t.dernierHorodatage != null && _heure!.isBefore(t.dernierHorodatage!);
    final futur = _heure != null && _heure!.isAfter(_maintenant);
    final valide = !tropTot && !futur && !_envoi && (!terminer || (q != null && q <= max)) && (!pause || _motif != null);
    final (titre, libelle, couleur) = switch (widget.action) {
      ActionPointage.demarrer => (l.pcDemarrerTitre, l.pcDemarrer, AppColors.vert),
      ActionPointage.reprendre => (l.pcReprendreTitre, l.pcReprendre, AppColors.vert),
      ActionPointage.pause => (l.pcPauseTitre, l.pcPause, AppColors.orange),
      ActionPointage.terminer => (l.pcTerminerTitre, l.pcTerminer, AppColors.rouge),
    };
    return AlertDialog(
      title: Text('$titre · ${t.numero}'),
      scrollable: true,
      content: SizedBox(
        width: 470,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('${t.designation} · ${nomOperation(l, t.operation)}', style: const TextStyle(fontWeight: FontWeight.w600)),
            Text('${t.machineNom} · ${t.ouvrierNom ?? '—'} · × $max', style: const TextStyle(color: AppColors.texteSecondaire)),
            if (t.dernierHorodatage != null)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  t.enPause
                      ? l.pcEnPauseDepuis(jourHeure.format(t.dernierHorodatage!.toLocal()))
                      : l.pcEnMarcheDepuis(jourHeure.format(t.dernierHorodatage!.toLocal())),
                  style: const TextStyle(fontSize: 12, color: AppColors.texteSecondaire),
                ),
              ),
            const SizedBox(height: 14),
            Text(l.pcQuand, style: const TextStyle(fontSize: 12, color: AppColors.texteSecondaire)),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ChoiceChip(
                  key: const Key('pc-maintenant'),
                  label: Text(l.pcMaintenant),
                  selected: _heure == null,
                  onSelected: (_) => setState(() => _heure = null),
                ),
                OutlinedButton.icon(
                  key: const Key('pc-jour'),
                  onPressed: _choisirJour,
                  icon: const Icon(Icons.event, size: 18),
                  label: Text(DateFormat('EEE dd/MM', locale).format((_heure ?? _maintenant).toLocal())),
                ),
                OutlinedButton.icon(
                  key: const Key('pc-heure'),
                  onPressed: _choisirHeure,
                  icon: const Icon(Icons.schedule, size: 18),
                  label: Text(_heure == null ? l.pcAutreHeure : DateFormat('HH:mm').format(_heure!.toLocal())),
                ),
              ],
            ),
            if (tropTot || futur)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  futur ? l.pcHeureFuture : l.pcHeureAvant(jourHeure.format(t.dernierHorodatage!.toLocal())),
                  key: const Key('pc-heure-erreur'),
                  style: const TextStyle(color: AppColors.rouge, fontSize: 12),
                ),
              ),
            if (pause) ...[
              const SizedBox(height: 14),
              Text(l.pourquoi, style: const TextStyle(fontSize: 12, color: AppColors.texteSecondaire)),
              const SizedBox(height: 6),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final m in motifs)
                    ChoiceChip(
                      key: Key('pc-motif-${m.id}'),
                      label: Text(l.libelleMotif(m)),
                      selected: _motif == m.id,
                      onSelected: (_) => setState(() => _motif = m.id),
                    ),
                ],
              ),
            ],
            if (terminer) ...[
              const SizedBox(height: 14),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: TextField(
                      key: const Key('pc-quantite'),
                      controller: _qte,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      onChanged: (_) => setState(() {}),
                      decoration: InputDecoration(
                        labelText: l.pcQuantiteBonne,
                        helperText: '≤ $max',
                        errorText: q == null || q > max ? l.erreurQuantiteFaite(max) : null,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      key: const Key('pc-rebut'),
                      controller: _rebut,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      onChanged: (_) => setState(() {}),
                      decoration: InputDecoration(labelText: l.piecesRatees),
                    ),
                  ),
                ],
              ),
              if (reb > 0) ...[
                const SizedBox(height: 10),
                TextField(
                  key: const Key('pc-motif-rebut'),
                  controller: _motifRebut,
                  decoration: InputDecoration(labelText: l.motifRebutLabel, isDense: true),
                ),
              ],
              const SizedBox(height: 10),
              if (q != null && reste > 0 && reste <= max) Bandeau.alerte(l.pcResteRevient(reste)) else Bandeau(l.pcTerminerAide),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l.actionAnnuler)),
        FilledButton(
          key: const Key('pc-valider'),
          style: FilledButton.styleFrom(backgroundColor: couleur),
          onPressed: valide ? _valider : null,
          child: Text(libelle),
        ),
      ],
    );
  }
}
