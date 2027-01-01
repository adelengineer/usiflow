import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../data/repositories/atelier_repository.dart';
import '../../domain/horaires.dart';
import '../../l10n/l10n.dart';
import '../../providers.dart';
import '../commun/widgets.dart';
import 'aller_a.dart';
import 'commun_production.dart';
import 'messages_atelier.dart';
import '../commun/saisie_nombres.dart';

/// Horaires de travail de l'atelier (Paramètres) : sert à repérer les temps à vérifier.
final horairesProvider = StreamProvider<HorairesTravail>(
  (ref) => ref.watch(parametresRepoProvider).surveiller<Object?>(HorairesTravail.cle).map(HorairesTravail.depuisJson),
);

final _travauxOuvertsProvider = StreamProvider<List<TravailEnFile>>(
  (ref) => ref
      .watch(atelierRepoProvider)
      .surveillerFiles()
      .map(
        (fs) => [
          for (final f in fs)
            for (final t in f.travaux)
              if (t.dernierPointage != null && t.dernierHorodatage != null) t,
        ],
      ),
);

String libellePointage(AppLocalizations l, String type) => switch (type) {
  'reglage' => l.pointageReglage,
  'reprise' => l.pointageReprise,
  'pause' => l.pointagePause,
  'fin' => l.pointageFin,
  _ => l.pointageDebut,
};

/// Écran Journée : pointages hors horaires / déclarés + travaux restés ouverts.
class CartePointagesAVerifier extends ConsumerStatefulWidget {
  const CartePointagesAVerifier({super.key});
  @override
  ConsumerState<CartePointagesAVerifier> createState() => _CartePointagesAVerifierState();
}

class _CartePointagesAVerifierState extends ConsumerState<CartePointagesAVerifier> {
  static const _parPage = 20;

  /// Des centaines de pointages jamais vérifiés : on en montre 20 à la fois.
  int _limite = _parPage;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final liste = ref.watch(pointagesAVerifierProvider).value ?? const <PointageAVerifier>[];
    final horaires = ref.watch(horairesProvider).value ?? HorairesTravail.defaut;
    final maintenant = DateTime.now();
    final ouverts = (ref.watch(_travauxOuvertsProvider).value ?? const <TravailEnFile>[])
        .where((t) => horaires.ouvertTropLongtemps(t.dernierHorodatage!.toLocal(), maintenant))
        .toList();
    if (liste.isEmpty && ouverts.isEmpty) return const SizedBox.shrink();
    final repo = ref.read(atelierRepoProvider);
    final acteur = ref.read(acteurProvider);
    final f = DateFormat('EEE dd/MM HH:mm', Localizations.localeOf(context).languageCode);
    return Card(
      key: const Key('carte-a-verifier'),
      color: AppColors.alerteFond,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (ouverts.isNotEmpty) ...[
              Row(
                children: [
                  const Icon(Icons.timer_off_outlined, color: AppColors.rouge),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      l.travauxOuverts,
                      style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.rouge),
                    ),
                  ),
                ],
              ),
              for (final t in ouverts)
                ListTile(
                  dense: true,
                  onTap: () => ouvrirFicheParId(context, ref, t.pieceId),
                  title: Text('${t.numero} · ${t.designation} · ${t.operation}', style: const TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: Text(
                    '${t.machineNom} · ${t.ouvrierNom ?? '—'} · ${libellePointage(l, t.dernierPointage!)} '
                    '${l.depuisLe(ltr(f.format(t.dernierHorodatage!.toLocal())))}',
                  ),
                  trailing: FilledButton.tonalIcon(
                    key: Key('fermer-oublie-${t.affectation.id}'),
                    onPressed: () async {
                      final h = await _choisirHeure(context, t.dernierHorodatage!.toLocal(), heureDefaut: horaires.finMinutes);
                      if (h == null || !context.mounted) return;
                      final q = await demanderTexte(context, titre: l.combienFaites, initial: '${t.affectation.quantite}');
                      final n = lireEntier(q);
                      if (n == null || !context.mounted) return;
                      await executer(
                        context,
                        () => repo.fermerOublie(t.affectation.id, horodatage: h.toUtc(), quantite: n, acteur: acteur),
                        succes: l.travailTermine,
                      );
                    },
                    icon: const Icon(Icons.stop_circle_outlined),
                    label: Text(l.fermerALHeure),
                  ),
                ),
            ],
            if (liste.isNotEmpty) ...[
              if (ouverts.isNotEmpty) const Divider(),
              Row(
                children: [
                  const Icon(Icons.schedule, color: AppColors.orange),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '${l.pointagesAVerifier} (${liste.length})',
                      style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.alerteTexte),
                    ),
                  ),
                ],
              ),
              Text(l.pointagesAVerifierAide, style: const TextStyle(fontSize: 12, color: AppColors.texteSecondaire)),
              for (final p in liste.take(_limite))
                ListTile(
                  key: Key('a-verifier-${p.pointage.id}'),
                  dense: true,
                  onTap: () => ouvrirFicheParId(context, ref, p.pieceId),
                  title: Text('${p.numero} · ${p.designation} · ${p.operation}', style: const TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: Text(
                    [
                      '${p.machine} · ${p.ouvrier}',
                      [
                        if (p.precedent != null) ltr(f.format(p.precedent!.toLocal())),
                        l.typePointage(libellePointage(l, p.pointage.type), ltr(f.format(p.pointage.horodatage.toLocal()))),
                      ].join(' ${fleche(context)} '),
                      if (p.pointage.note == 'fiche_perdue') l.noteFichePerdue,
                      if (p.pointage.note == 'heure_declaree') l.noteHeureDeclaree,
                      if ((p.pointage.ecartFlux ?? 0) > 0)
                        '${l.quantite} ${p.pointage.quantiteFaite} : ${l.excedentFlux(p.pointage.ecartFlux!)}',
                    ].join(' · '),
                  ),
                  trailing: Wrap(
                    spacing: 8,
                    children: [
                      BoutonAllerA(pieceId: p.pieceId),
                      // J6 — Op.N a déclaré plus que Op.N-1 n'a donné : corriger la quantité.
                      if ((p.pointage.ecartFlux ?? 0) > 0)
                        OutlinedButton(
                          key: Key('corriger-quantite-${p.pointage.id}'),
                          onPressed: () async {
                            final q = await demanderTexte(
                              context,
                              titre: l.corrigerQuantite,
                              initial: '${(p.pointage.quantiteFaite ?? 0) - p.pointage.ecartFlux!}',
                            );
                            final n = lireEntier(q);
                            if (n == null || !context.mounted) return;
                            await executer(
                              context,
                              () => repo.corrigerQuantiteFin(p.pointage.id, quantite: n, acteur: acteur),
                              succes: l.pointageCorrige,
                            );
                          },
                          child: Text(l.corrigerQuantite),
                        ),
                      OutlinedButton(
                        key: Key('corriger-${p.pointage.id}'),
                        onPressed: () async {
                          final h = await _choisirHeure(context, p.pointage.horodatage.toLocal());
                          if (h == null || !context.mounted) return;
                          await executer(
                            context,
                            () => repo.corrigerPointage(p.pointage.id, horodatage: h.toUtc(), acteur: acteur),
                            succes: l.pointageCorrige,
                          );
                        },
                        child: Text(l.corrigerHeure),
                      ),
                      FilledButton.tonal(
                        key: Key('juste-${p.pointage.id}'),
                        onPressed: () => executer(context, () => repo.validerPointage(p.pointage.id, acteur: acteur)),
                        child: Text(l.cEstJuste),
                      ),
                    ],
                  ),
                ),
              if (liste.length > _limite)
                Center(
                  child: OutlinedButton.icon(
                    key: const Key('a-verifier-plus'),
                    onPressed: () => setState(() => _limite += _parPage),
                    icon: const Icon(Icons.expand_more),
                    label: Text(l.afficherPlus(_limite)),
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Date puis heure (heure locale). [heureDefaut] en minutes depuis minuit.
Future<DateTime?> _choisirHeure(BuildContext context, DateTime base, {int? heureDefaut}) async {
  final d = await showDatePicker(
    context: context,
    initialDate: base,
    firstDate: base.subtract(const Duration(days: 30)),
    lastDate: DateTime.now(),
  );
  if (d == null || !context.mounted) return null;
  final t = await showTimePicker(
    context: context,
    initialTime: heureDefaut == null ? TimeOfDay.fromDateTime(base) : TimeOfDay(hour: heureDefaut ~/ 60, minute: heureDefaut % 60),
  );
  if (t == null) return null;
  return DateTime(d.year, d.month, d.day, t.hour, t.minute);
}

/// Paramètres → Horaires de travail.
class CarteHoraires extends ConsumerStatefulWidget {
  const CarteHoraires({super.key});
  @override
  ConsumerState<CarteHoraires> createState() => _CarteHorairesState();
}

class _CarteHorairesState extends ConsumerState<CarteHoraires> {
  final _debut = TextEditingController();
  final _fin = TextEditingController();
  final _pauseDebut = TextEditingController();
  final _pauseFin = TextEditingController();
  final _tolerance = TextEditingController();
  Set<int> _repos = {};
  bool _charge = false;

  @override
  void dispose() {
    for (final c in [_debut, _fin, _pauseDebut, _pauseFin, _tolerance]) {
      c.dispose();
    }
    super.dispose();
  }

  void _charger(HorairesTravail h) {
    _debut.text = HorairesTravail.formater(h.debutMinutes);
    _fin.text = HorairesTravail.formater(h.finMinutes);
    _pauseDebut.text = h.pauseDebutMinutes == null ? '' : HorairesTravail.formater(h.pauseDebutMinutes!);
    _pauseFin.text = h.pauseFinMinutes == null ? '' : HorairesTravail.formater(h.pauseFinMinutes!);
    _tolerance.text = '${h.toleranceMinutes}';
    _repos = {...h.joursRepos};
    _charge = true;
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final h = ref.watch(horairesProvider).value;
    if (h != null && !_charge) _charger(h);
    final locale = Localizations.localeOf(context).languageCode;
    // 2026-12-14 est un lundi : noms des jours dans la langue de l'utilisateur.
    String nomJour(int j) => DateFormat.E(locale).format(DateTime(2026, 12, 13 + j));
    Widget heure(TextEditingController c, String libelle, Key key, {bool facultatif = false}) => SizedBox(
      width: 160,
      child: TextField(
        key: key,
        controller: c,
        inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9:hH]'))],
        decoration: InputDecoration(labelText: libelle, hintText: '08:00', isDense: true, helperText: facultatif ? l.prixAchatAide : null),
      ),
    );
    return Card(
      key: const Key('carte-horaires'),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l.horairesTitre,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.bleuNuit),
            ),
            const SizedBox(height: 4),
            Text(l.horairesAide, style: const TextStyle(color: AppColors.texteSecondaire)),
            const SizedBox(height: 12),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                heure(_debut, l.heureDebut, const Key('horaires-debut')),
                heure(_fin, l.heureFin, const Key('horaires-fin')),
                heure(_pauseDebut, l.pausePremiere, const Key('horaires-pause-debut'), facultatif: true),
                heure(_pauseFin, l.pauseDerniere, const Key('horaires-pause-fin'), facultatif: true),
                SizedBox(
                  width: 160,
                  child: TextField(
                    key: const Key('horaires-tolerance'),
                    controller: _tolerance,
                    inputFormatters: saisieEntier,
                    decoration: InputDecoration(labelText: l.toleranceMinutes, isDense: true),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(l.joursRepos, style: const TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (var j = 1; j <= 7; j++)
                  FilterChip(
                    key: Key('repos-$j'),
                    label: Text(nomJour(j)),
                    selected: _repos.contains(j),
                    onSelected: (v) => setState(() => v ? _repos.add(j) : _repos.remove(j)),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            FilledButton.icon(
              key: const Key('horaires-enregistrer'),
              onPressed: () async {
                final d = HorairesTravail.lireHeure(_debut.text);
                final f = HorairesTravail.lireHeure(_fin.text);
                final pd = _pauseDebut.text.trim().isEmpty ? null : HorairesTravail.lireHeure(_pauseDebut.text);
                final pf = _pauseFin.text.trim().isEmpty ? null : HorairesTravail.lireHeure(_pauseFin.text);
                final pauseInvalide =
                    (_pauseDebut.text.trim().isNotEmpty && pd == null) || (_pauseFin.text.trim().isNotEmpty && pf == null);
                if (d == null || f == null || pauseInvalide) {
                  afficherMessage(context, l.heureInvalide, erreur: true);
                  return;
                }
                final nouveau = HorairesTravail(
                  debutMinutes: d,
                  finMinutes: f,
                  pauseDebutMinutes: pd,
                  pauseFinMinutes: pf,
                  joursRepos: {..._repos},
                  toleranceMinutes: lireEntier(_tolerance.text) ?? 30,
                );
                await executer(
                  context,
                  () => ref
                      .read(parametresRepoProvider)
                      .ecrire(HorairesTravail.cle, nouveau.toJson(), appareilId: ref.read(acteurProvider).appareilId),
                  succes: l.horairesEnregistres,
                );
              },
              icon: const Icon(Icons.save_outlined),
              label: Text(l.actionEnregistrer),
            ),
          ],
        ),
      ),
    );
  }
}
