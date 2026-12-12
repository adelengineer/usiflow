import 'dart:async';

import 'package:drift/drift.dart' show TableUpdateQuery;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../data/repositories/journee_repository.dart';
import '../../l10n/l10n.dart';
import '../../providers.dart';

/// Données de l'écran « Journée » pour un jour local (date sans heure).
typedef DonneesJournee = ({List<PresenceJour> presences, ArretsDuJour arrets});

/// Se recharge à chaque pointage / présence, et chaque minute (arrêts en cours).
final donneesJourneeProvider = StreamProvider.family<DonneesJournee, DateTime>((ref, jour) async* {
  final repo = ref.watch(journeeRepoProvider);
  final db = ref.watch(databaseProvider);
  Future<DonneesJournee> charger() async => (presences: await repo.presencesDuJour(jour), arrets: await repo.arretsDuJour(jour));
  yield await charger();
  final changements = db.tableUpdates(TableUpdateQuery.onAllTables([db.pointages, db.presences]));
  final minute = Stream<void>.periodic(const Duration(minutes: 1));
  final fusion = StreamGroupeSimple<void>([changements.map((_) {}), minute]);
  ref.onDispose(fusion.fermer);
  await for (final _ in fusion.flux) {
    yield await charger();
  }
});

/// Fusion minimale de flux (évite une dépendance de plus).
class StreamGroupeSimple<T> {
  StreamGroupeSimple(List<Stream<T>> sources) {
    for (final s in sources) {
      _abos.add(s.listen(_ctrl.add));
    }
  }
  final _ctrl = StreamController<T>();
  final _abos = <StreamSubscription<T>>[];
  Stream<T> get flux => _ctrl.stream;
  void fermer() {
    for (final a in _abos) {
      a.cancel();
    }
    _ctrl.close();
  }
}

/// « 2 h 05 » ou « 12 min ».
String formatDuree(Duration d) {
  final m = d.inMinutes;
  if (m < 60) return '$m min';
  return '${m ~/ 60} h ${(m % 60).toString().padLeft(2, '0')}';
}

/// Écran PC « Journée » : présence des ouvriers + arrêts du jour et leurs motifs.
class JourneePage extends ConsumerStatefulWidget {
  const JourneePage({super.key});
  @override
  ConsumerState<JourneePage> createState() => _JourneePageState();
}

class _JourneePageState extends ConsumerState<JourneePage> {
  late DateTime _jour = _date(DateTime.now());

  static DateTime _date(DateTime d) => DateTime(d.year, d.month, d.day);

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final locale = Localizations.localeOf(context).languageCode;
    final donnees = ref.watch(donneesJourneeProvider(_jour));
    final aujourdhui = _jour == _date(DateTime.now());
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Row(children: [
        IconButton(
          key: const Key('jour-precedent'),
          tooltip: l.jourPrecedent,
          onPressed: () => setState(() => _jour = DateTime(_jour.year, _jour.month, _jour.day - 1)),
          icon: const Icon(Icons.chevron_left),
        ),
        OutlinedButton.icon(
          key: const Key('jour-choisir'),
          onPressed: () async {
            final d = await showDatePicker(context: context, initialDate: _jour, firstDate: DateTime(2020), lastDate: DateTime.now());
            if (d != null) setState(() => _jour = _date(d));
          },
          icon: const Icon(Icons.event),
          label: Text(DateFormat.yMMMMEEEEd(locale).format(_jour)),
        ),
        IconButton(
          key: const Key('jour-suivant'),
          tooltip: l.jourSuivant,
          onPressed: aujourdhui ? null : () => setState(() => _jour = DateTime(_jour.year, _jour.month, _jour.day + 1)),
          icon: const Icon(Icons.chevron_right),
        ),
        if (!aujourdhui)
          TextButton(onPressed: () => setState(() => _jour = _date(DateTime.now())), child: Text(l.aujourdhui)),
      ]),
      const SizedBox(height: 12),
      Expanded(
        child: switch (donnees) {
          AsyncData(:final value) => _Contenu(d: value),
          AsyncError(:final error) => Center(child: Text('$error')),
          _ => const Center(child: CircularProgressIndicator()),
        },
      ),
    ]);
  }
}

class _Contenu extends StatelessWidget {
  const _Contenu({required this.d});
  final DonneesJournee d;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, c) {
      final presence = _CartePresence(presences: d.presences);
      final arrets = _CarteArrets(a: d.arrets);
      if (c.maxWidth < 900) {
        return ListView(children: [presence, const SizedBox(height: 12), arrets, const SizedBox(height: 24)]);
      }
      return SingleChildScrollView(
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(flex: 2, child: presence),
          const SizedBox(width: 16),
          Expanded(flex: 3, child: arrets),
        ]),
      );
    });
  }
}

class _Titre extends StatelessWidget {
  const _Titre(this.icone, this.texte, {this.droite});
  final IconData icone;
  final String texte;
  final String? droite;
  @override
  Widget build(BuildContext context) => Row(children: [
        Icon(icone, color: AppColors.bleuAcier),
        const SizedBox(width: 8),
        Expanded(child: Text(texte, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.bleuNuit))),
        if (droite != null) Text(droite!, style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.bleuNuit)),
      ]);
}

class _CartePresence extends StatelessWidget {
  const _CartePresence({required this.presences});
  final List<PresenceJour> presences;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final h = DateFormat.Hm(Localizations.localeOf(context).languageCode);
    final presents = presences.where((p) => p.present).length;
    return Card(
      key: const Key('carte-presence'),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          _Titre(Icons.badge_outlined, l.presenceTitre, droite: l.presentsCompte(presents)),
          const SizedBox(height: 8),
          if (presences.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Text(l.aucunePresence, style: const TextStyle(color: AppColors.texteSecondaire)),
            )
          else
            for (final p in presences)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(Icons.circle, size: 12, color: p.present ? AppColors.vert : AppColors.bordureChamp),
                title: Text(p.nom, style: const TextStyle(fontWeight: FontWeight.w600)),
                subtitle: Text(p.present
                    ? l.presentDepuis(h.format(p.debut.toLocal()))
                    : '${h.format(p.debut.toLocal())} → ${h.format(p.fin!.toLocal())}'),
                trailing: Text(formatDuree(p.duree), style: const TextStyle(fontWeight: FontWeight.w700)),
              ),
        ]),
      ),
    );
  }
}

class _CarteArrets extends StatelessWidget {
  const _CarteArrets({required this.a});
  final ArretsDuJour a;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final h = DateFormat.Hm(Localizations.localeOf(context).languageCode);
    String motif(TotalArret t) => t.motif == null ? l.motifInconnu : l.libelleMotif(t.motif!);
    Widget barres(String titre, List<TotalArret> totaux, String Function(TotalArret) libelle, Color couleur) {
      final max = totaux.isEmpty ? 1 : totaux.first.duree.inSeconds.clamp(1, 1 << 30);
      return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        const SizedBox(height: 14),
        Text(titre, style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.texteSecondaire)),
        const SizedBox(height: 6),
        for (final t in totaux)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 3),
            child: Row(children: [
              SizedBox(width: 150, child: Text(libelle(t), overflow: TextOverflow.ellipsis)),
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: t.duree.inSeconds / max),
                    duration: const Duration(milliseconds: 500),
                    curve: Curves.easeOutCubic,
                    builder: (_, v, _) => LinearProgressIndicator(
                        value: v, minHeight: 14, color: couleur, backgroundColor: AppColors.neutreFond),
                  ),
                ),
              ),
              SizedBox(
                width: 110,
                child: Text('${formatDuree(t.duree)} · ${t.nombre}×',
                    textAlign: TextAlign.end, style: const TextStyle(fontWeight: FontWeight.w600)),
              ),
            ]),
          ),
      ]);
    }

    return Card(
      key: const Key('carte-arrets'),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          _Titre(Icons.pause_circle_outline, l.arretsDuJour, droite: a.arrets.isEmpty ? null : l.totalArrets(formatDuree(a.total))),
          if (a.arrets.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Text(l.aucunArret, style: const TextStyle(color: AppColors.texteSecondaire)),
            )
          else ...[
            barres(l.parMotif, a.parMotif, motif, AppColors.orange),
            barres(l.parOuvrier, a.parOuvrier, (t) => t.libelleBrut ?? '?', AppColors.bleuAcier),
            barres(l.parMachine, a.parMachine, (t) => t.libelleBrut ?? '?', AppColors.bleuNuit),
            const SizedBox(height: 14),
            Text(l.detailArrets, style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.texteSecondaire)),
            for (final x in a.arrets.reversed)
              ListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                leading: Icon(x.enCours ? Icons.pause_circle : Icons.pause_circle_outline,
                    color: x.enCours ? AppColors.orange : AppColors.texteSecondaire),
                title: Text('${x.motif == null ? l.motifInconnu : l.libelleMotif(x.motif!)} · ${formatDuree(x.duree)}',
                    style: const TextStyle(fontWeight: FontWeight.w600)),
                subtitle: Text('${x.ouvrierNom} · ${x.machineNom} · ${x.pieceNumero} ${x.designation}'),
                trailing: Text(
                    x.enCours ? '${h.format(x.debut.toLocal())} → ${l.enCours}' : '${h.format(x.debut.toLocal())} → ${h.format(x.fin.toLocal())}'),
              ),
          ],
        ]),
      ),
    );
  }
}
