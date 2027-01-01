import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:material_ui/material_ui.dart';

import '../../core/config/app_config.dart';
import '../../core/diagnostic/journal_erreurs.dart';
import '../../core/sauvegarde/sauvegarde_service.dart';
import '../../core/theme/app_theme.dart';
import '../../core/util/numerotation.dart';
import '../../data/db/database.dart';
import '../../data/repositories/devis_repository.dart';
import '../../data/repositories/encaissements_repository.dart';
import '../../data/repositories/matieres_repository.dart';
import '../../data/repositories/tarification_repository.dart';
import '../../domain/services/demo_service.dart';
import '../../l10n/l10n.dart';
import '../../providers.dart';
import '../commun/filtres.dart';
import '../commun/widgets.dart';
import '../production/etapes_pages.dart' show formaterQuantiteAchat;
import '../production/alertes_delai.dart';
import '../production/commun_production.dart' show ltr, montantDa;
import '../production/whatsapp_dialog.dart';

// ======================================================================= Entreprise
/// Coordonnées de l'atelier (en-tête des BL et factures). Tout est facultatif.
class EntrepriseTab extends ConsumerStatefulWidget {
  const EntrepriseTab({super.key});

  /// Clés `parametre` utilisées (valeur JSON texte).
  static const cles = [
    'nom_atelier',
    'adresse_atelier',
    'telephone_atelier',
    'email_atelier',
    'nif',
    'nis',
    'rc',
    'article_imposition',
    'rib',
  ];

  @override
  ConsumerState<EntrepriseTab> createState() => _EntrepriseTabState();
}

class _EntrepriseTabState extends ConsumerState<EntrepriseTab> {
  final _c = {for (final k in EntrepriseTab.cles) k: TextEditingController()};
  final _joursAlerte = TextEditingController();
  final _joursRelance = TextEditingController();
  final _modeleWhatsApp = TextEditingController();
  final _tva = TextEditingController();
  final _timbre = {
    EncaissementsRepository.cleTimbrePct: TextEditingController(),
    EncaissementsRepository.cleTimbreMin: TextEditingController(),
    EncaissementsRepository.cleTimbreMax: TextEditingController(),
  };
  bool _charge = false;

  @override
  void initState() {
    super.initState();
    _charger();
  }

  Future<void> _charger() async {
    final repo = ref.read(parametresRepoProvider);
    for (final k in EntrepriseTab.cles) {
      final v = await repo.lire<Object>(k);
      _c[k]!.text = v is String ? v : '';
    }
    final j = await repo.lire<Object>(cleAlerteDelaiJours);
    _joursAlerte.text = '${j is num ? j.toInt() : AppConfig.alerteDelaiJours}';
    final jr = await repo.lire<Object>(DevisRepository.cleJoursRelance);
    _joursRelance.text = '${jr is num ? jr.toInt() : DevisRepository.joursRelanceDefaut}';
    final w = await repo.lire<Object>(cleModeleWhatsApp);
    _modeleWhatsApp.text = w is String ? w : '';
    final t = await repo.lire<Object>(EncaissementsRepository.cleTva);
    _tva.text = t is num ? (t == t.roundToDouble() ? '${t.toInt()}' : '$t') : (t is String ? t : '');
    for (final e in _timbre.entries) {
      final v = await repo.lire<Object>(e.key);
      e.value.text = v is num ? (v == v.roundToDouble() ? '${v.toInt()}' : '$v') : (v is String ? v : '');
    }
    if (mounted) setState(() => _charge = true);
  }

  @override
  void dispose() {
    for (final c in _c.values) {
      c.dispose();
    }
    _joursAlerte.dispose();
    _joursRelance.dispose();
    _modeleWhatsApp.dispose();
    _tva.dispose();
    for (final c in _timbre.values) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final modifiable = ref.watch(peutModifierParametresProvider);
    if (!_charge) return const Center(child: CircularProgressIndicator());
    final libelles = {
      'nom_atelier': l.nomAtelier,
      'adresse_atelier': l.adresse,
      'telephone_atelier': l.telephone,
      'email_atelier': l.email,
      'nif': 'NIF',
      'nis': 'NIS',
      'rc': 'RC',
      'article_imposition': l.articleImposition,
      'rib': 'RIB',
    };
    Widget champ(String k) => TextField(
      key: Key('entreprise-$k'),
      controller: _c[k],
      enabled: modifiable,
      decoration: InputDecoration(labelText: libelles[k]),
    );
    return SingleChildScrollView(
      child: Align(
        alignment: AlignmentDirectional.topStart,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (modifiable) ...[const _CarteDemo(), const SizedBox(height: 18)],
              Text(l.aideEntreprise, style: const TextStyle(fontSize: 12, color: AppColors.texteSecondaire)),
              const SizedBox(height: 14),
              champ('nom_atelier'),
              const SizedBox(height: 12),
              champ('adresse_atelier'),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(child: champ('telephone_atelier')),
                  const SizedBox(width: 12),
                  Expanded(child: champ('email_atelier')),
                ],
              ),
              const SizedBox(height: 18),
              Text(
                l.infosFiscales,
                style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.bleuNuit),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(child: champ('nif')),
                  const SizedBox(width: 12),
                  Expanded(child: champ('nis')),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(child: champ('rc')),
                  const SizedBox(width: 12),
                  Expanded(child: champ('article_imposition')),
                ],
              ),
              const SizedBox(height: 12),
              champ('rib'),
              const SizedBox(height: 18),
              Text(
                l.factureParametres,
                style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.bleuNuit),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: 320,
                child: TextField(
                  key: const Key('entreprise-tva'),
                  controller: _tva,
                  enabled: modifiable,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))],
                  decoration: InputDecoration(labelText: l.tvaPct, suffixText: '%', helperText: l.tvaPctAide, helperMaxLines: 2),
                ),
              ),
              const SizedBox(height: 12),
              Text(l.timbreTitre, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
              const SizedBox(height: 6),
              Wrap(
                spacing: 12,
                runSpacing: 8,
                children: [
                  for (final (cle, libelle, suffixe) in [
                    (EncaissementsRepository.cleTimbrePct, l.timbrePct, '%'),
                    (EncaissementsRepository.cleTimbreMin, l.timbreMin, 'DA'),
                    (EncaissementsRepository.cleTimbreMax, l.timbreMax, 'DA'),
                  ])
                    SizedBox(
                      width: 200,
                      child: TextField(
                        key: Key('entreprise-$cle'),
                        controller: _timbre[cle],
                        enabled: modifiable,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))],
                        decoration: InputDecoration(labelText: libelle, suffixText: suffixe, isDense: true),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 4),
              Text(l.timbreAide, style: const TextStyle(fontSize: 12, color: AppColors.texteSecondaire)),
              const SizedBox(height: 12),
              Text(l.impressionVoirOnglet, style: const TextStyle(fontSize: 12, color: AppColors.texteSecondaire)),
              const SizedBox(height: 18),
              Text(
                l.prevenirClient,
                style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.bleuNuit),
              ),
              const SizedBox(height: 8),
              TextField(
                key: const Key('entreprise-modele-whatsapp'),
                controller: _modeleWhatsApp,
                enabled: modifiable,
                minLines: 4,
                maxLines: 8,
                decoration: InputDecoration(
                  labelText: l.modeleWhatsApp,
                  hintText: l.modeleWhatsAppDefaut,
                  helperText: l.modeleWhatsAppAide,
                  helperMaxLines: 2,
                  alignLabelWithHint: true,
                ),
              ),
              const SizedBox(height: 18),
              Text(
                l.alertesDelaiTitre,
                style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.bleuNuit),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: 320,
                child: TextField(
                  key: const Key('entreprise-jours-alerte'),
                  controller: _joursAlerte,
                  enabled: modifiable,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: InputDecoration(labelText: l.joursAlerteDelai, helperText: l.joursAlerteDelaiAide),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: 320,
                child: TextField(
                  key: const Key('entreprise-jours-relance'),
                  controller: _joursRelance,
                  enabled: modifiable,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: InputDecoration(labelText: l.joursRelanceDevis),
                ),
              ),
              const SizedBox(height: 18),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: FilledButton.icon(
                  key: const Key('entreprise-enregistrer'),
                  onPressed: !modifiable
                      ? null
                      : () async {
                          final repo = ref.read(parametresRepoProvider);
                          final app = ref.read(configAppareilProvider).appareilId;
                          for (final k in EntrepriseTab.cles) {
                            await repo.ecrire(k, _c[k]!.text.trim(), appareilId: app);
                          }
                          await repo.ecrire(cleModeleWhatsApp, _modeleWhatsApp.text.trim(), appareilId: app);
                          final tva = double.tryParse(_tva.text.replaceAll(',', '.'));
                          await repo.ecrire(EncaissementsRepository.cleTva, tva == null || tva <= 0 ? '' : tva, appareilId: app);
                          for (final e in _timbre.entries) {
                            final v = double.tryParse(e.value.text.replaceAll(',', '.'));
                            await repo.ecrire(e.key, v == null || v <= 0 ? '' : v, appareilId: app);
                          }
                          await repo.ecrire(
                            DevisRepository.cleJoursRelance,
                            (int.tryParse(_joursRelance.text) ?? DevisRepository.joursRelanceDefaut).clamp(1, 90),
                            appareilId: app,
                          );
                          await repo.ecrire(
                            cleAlerteDelaiJours,
                            (int.tryParse(_joursAlerte.text) ?? AppConfig.alerteDelaiJours).clamp(0, 60),
                            appareilId: app,
                          );
                          if (context.mounted) afficherMessage(context, l.enregistre);
                        },
                  icon: const Icon(Icons.save_outlined),
                  label: Text(l.actionEnregistrer),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Mode Démo : atelier fictif pour découvrir UsiFlow (numéros DEMO-…, retiré d'un clic).
final _demoChargeeProvider = StreamProvider<bool>(
  (ref) => ref.watch(parametresRepoProvider).surveiller<Object>(DemoService.cle).map((v) => v is Map && v.isNotEmpty),
);

/// Commandes de démonstration chargées (petite démo < [DemoService.seuilGrande] ≤ grande démo).
final _demoCommandesProvider = FutureProvider<int>((ref) {
  ref.watch(_demoChargeeProvider);
  return ref.watch(demoServiceProvider).nombreCommandes();
});

final _demoIncompleteProvider = FutureProvider<bool>((ref) {
  ref.watch(_demoChargeeProvider);
  return ref.watch(demoServiceProvider).estIncomplete();
});

class _CarteDemo extends ConsumerStatefulWidget {
  const _CarteDemo();
  @override
  ConsumerState<_CarteDemo> createState() => _CarteDemoState();
}

class _CarteDemoState extends ConsumerState<_CarteDemo> {
  late bool _occupe = ref.read(demoServiceProvider).occupe;
  late (int, int)? _progression = ref.read(demoServiceProvider).avancement;
  String? _erreur;
  Timer? _suivi;

  @override
  void initState() {
    super.initState();
    // Écran rouvert pendant un chargement : il continue, on le suit.
    if (_occupe) {
      _suivi = Timer.periodic(const Duration(milliseconds: 500), (t) {
        final demo = ref.read(demoServiceProvider);
        if (!demo.occupe) {
          t.cancel();
          _rafraichir();
        }
        setState(() {
          _occupe = demo.occupe;
          _progression = demo.avancement;
        });
      });
    }
  }

  @override
  void dispose() {
    _suivi?.cancel();
    super.dispose();
  }

  void _rafraichir() {
    ref.invalidate(_demoChargeeProvider);
    ref.invalidate(_demoCommandesProvider);
    ref.invalidate(_demoIncompleteProvider);
  }

  /// Une action de la carte : l'erreur reste affichée sur la carte, jamais un échec muet.
  Future<void> _agir(Future<void> Function() action, String succes) async {
    final l = context.l10n;
    setState(() {
      _occupe = true;
      _erreur = null;
    });
    try {
      await action();
      if (mounted) afficherMessage(context, succes);
    } catch (e, pile) {
      journalErreurs.noter('démo', e, pile);
      if (mounted) setState(() => _erreur = l.demoEchec('$e'));
    } finally {
      if (mounted) {
        _rafraichir();
        setState(() {
          _occupe = false;
          _progression = null;
        });
      }
    }
  }

  Future<void> _recharger() =>
      _agir(() => ref.read(demoServiceProvider).recharger(suffixe: context.l10n.demoSuffixe), context.l10n.demoChargee);

  Future<void> _chargerGrande() {
    setState(() => _progression = (0, 1));
    return _agir(
      () => ref
          .read(demoServiceProvider)
          .chargerGrande(
            progression: (f, t) {
              if (mounted) setState(() => _progression = (f, t));
            },
          ),
      context.l10n.demoGrandePrete,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final chargee = ref.watch(_demoChargeeProvider).value ?? false;
    // Tant qu'on ne sait pas, rien n'est proposé.
    final reel = ref.watch(travailReelProvider).value ?? true;
    if (reel && !chargee && !_occupe && _erreur == null) {
      final n = ref.watch(commandesReellesProvider).value ?? 0;
      if (n == 0) return const SizedBox.shrink();
      // On dit pourquoi le bouton n'est pas là, au lieu de le faire disparaître.
      return Padding(
        key: const Key('demo-masquee'),
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            const Icon(Icons.science_outlined, color: AppColors.texteSecondaire, size: 20),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                '${l.modeDemo} · ${l.demoMasqueeTravail(n)}',
                style: const TextStyle(fontSize: 12, color: AppColors.texteSecondaire),
              ),
            ),
          ],
        ),
      );
    }
    final nbDemo = ref.watch(_demoCommandesProvider).value ?? 0;
    final grande = chargee && nbDemo >= DemoService.seuilGrande;
    final demo = ref.read(demoServiceProvider);
    // Les comptes réellement présents : jamais un identifiant qui n'existe pas.
    final comptes = ref.watch(comptesDemoProvider).value;
    final incomplete = chargee && !_occupe && (ref.watch(_demoIncompleteProvider).value ?? false);
    final ancienne = incomplete || (chargee && !_occupe && comptes != null && DemoService.estAncienne(comptes));
    final noms = [for (final c in comptes ?? const <Utilisateur>[]) c.identifiant!].join(', ');
    return Card(
      key: const Key('carte-demo'),
      color: chargee ? AppColors.alerteFond : AppColors.infoFond,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(Icons.science_outlined, color: chargee ? AppColors.orange : AppColors.bleuAcier, size: 30),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l.modeDemo,
                        style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.bleuNuit),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        incomplete
                            ? l.demoIncomplete
                            : ancienne
                            ? l.demoAncienne
                            : grande
                            ? l.demoGrandeChargee(noms)
                            : (chargee ? l.demoChargeeAide(noms, DemoService.pinOuvriers) : l.demoAide),
                        style: const TextStyle(fontSize: 12, color: AppColors.texteSecondaire),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                if (_occupe)
                  const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2.5))
                else if (!chargee && !reel)
                  OutlinedButton.icon(
                    key: const Key('demo-charger'),
                    onPressed: () => _agir(() => demo.charger(suffixe: l.demoSuffixe), l.demoChargee),
                    icon: const Icon(Icons.play_circle_outline),
                    label: Text(l.demoCharger),
                  )
                else if (chargee)
                  OutlinedButton.icon(
                    key: const Key('demo-retirer'),
                    style: OutlinedButton.styleFrom(foregroundColor: AppColors.rouge),
                    onPressed: () async {
                      final ok = await showDialog<bool>(
                        context: context,
                        builder: (c) => AlertDialog(
                          title: Text(l.demoRetirer),
                          content: Text(l.demoRetirerQuestion),
                          actions: [
                            TextButton(onPressed: () => Navigator.of(c).pop(false), child: Text(l.actionAnnuler)),
                            FilledButton(
                              key: const Key('demo-retirer-ok'),
                              onPressed: () => Navigator.of(c).pop(true),
                              child: Text(l.demoRetirer),
                            ),
                          ],
                        ),
                      );
                      if (ok != true) return;
                      await _agir(demo.retirer, l.demoRetiree);
                    },
                    icon: const Icon(Icons.delete_sweep_outlined),
                    label: Text(l.demoRetirer),
                  ),
              ],
            ),
            if (_erreur != null) ...[const SizedBox(height: 10), Bandeau.erreur(_erreur!, key: const Key('demo-erreur'))],
            if (reel && chargee && !_occupe) ...[const SizedBox(height: 10), Bandeau.alerte(l.demoAvecTravail)],
            if (ancienne && !reel) ...[
              const SizedBox(height: 10),
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: FilledButton.icon(
                  key: const Key('demo-recharger'),
                  onPressed: grande ? _chargerGrande : _recharger,
                  icon: const Icon(Icons.refresh),
                  label: Text(l.demoRecharger),
                ),
              ),
            ],
            if (!grande && !_occupe && !reel) ...[
              const Divider(height: 24),
              Row(
                children: [
                  const Icon(Icons.factory_outlined, color: AppColors.bleuAcier, size: 30),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l.demoGrande,
                          style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.bleuNuit),
                        ),
                        const SizedBox(height: 2),
                        Text(l.demoGrandeAide, style: const TextStyle(fontSize: 12, color: AppColors.texteSecondaire)),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  FilledButton.icon(
                    key: const Key('demo-grande-charger'),
                    onPressed: _chargerGrande,
                    icon: const Icon(Icons.play_circle_outline),
                    label: Text(chargee ? l.demoGrandeRemplacer : l.demoGrandeCharger),
                  ),
                ],
              ),
            ],
            if (_progression != null) ...[
              const SizedBox(height: 12),
              LinearProgressIndicator(value: _progression!.$2 == 0 ? null : _progression!.$1 / _progression!.$2),
              const SizedBox(height: 4),
              Text(l.demoGrandeProgression(_progression!.$1, _progression!.$2), style: const TextStyle(fontSize: 12)),
            ],
          ],
        ),
      ),
    );
  }
}

// ======================================================================= Numérotation
/// Préfixes et reprise d'une numérotation existante (on ne peut que monter).
class NumerotationTab extends ConsumerStatefulWidget {
  const NumerotationTab({super.key});

  @override
  ConsumerState<NumerotationTab> createState() => _NumerotationTabState();
}

class _NumerotationTabState extends ConsumerState<NumerotationTab> {
  static const _series = [
    ('CMD', 'prefixe_commande', AppConfig.prefixeCommande),
    ('BL', 'prefixe_bl', AppConfig.prefixeBonLivraison),
    ('FAC', 'prefixe_facture', AppConfig.prefixeFacture),
    ('DEV', 'prefixe_devis', AppConfig.prefixeDevis),
  ];
  final _prefixes = {for (final s in _series) s.$1: TextEditingController()};
  final _derniers = <String, int>{};
  bool _charge = false;

  @override
  void initState() {
    super.initState();
    _charger();
  }

  int get _annee => ref.read(horlogeProvider).maintenant().toLocal().year;

  Future<void> _charger() async {
    final repo = ref.read(parametresRepoProvider);
    final seq = ref.read(sequencesRepoProvider);
    for (final (serie, cle, defaut) in _series) {
      final v = await repo.lire<Object>(cle);
      _prefixes[serie]!.text = v is String && v.isNotEmpty ? v : defaut;
      _derniers[serie] = await seq.dernier(serie, annee: _annee);
    }
    if (mounted) setState(() => _charge = true);
  }

  @override
  void dispose() {
    for (final c in _prefixes.values) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final serveur = ref.watch(estServeurProvider);
    if (!_charge) return const Center(child: CircularProgressIndicator());
    final libelles = {'CMD': l.serieCommandes, 'BL': l.serieBl, 'FAC': l.serieFactures, 'DEV': l.serieDevis};
    return SingleChildScrollView(
      child: Align(
        alignment: AlignmentDirectional.topStart,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l.aideNumerotation, style: const TextStyle(fontSize: 12, color: AppColors.texteSecondaire)),
              const SizedBox(height: 14),
              for (final (serie, cle, _) in _series)
                Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Expanded(
                          flex: 2,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                libelles[serie]!,
                                style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.bleuNuit),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                l.prochainNumero(
                                  Numerotation.serie(
                                    _prefixes[serie]!.text.trim().isEmpty ? serie : _prefixes[serie]!.text.trim(),
                                    _annee,
                                    (_derniers[serie] ?? 0) + 1,
                                  ),
                                ),
                                style: const TextStyle(fontSize: 12, color: AppColors.texteSecondaire),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(
                          width: 120,
                          child: TextField(
                            key: Key('prefixe-$serie'),
                            controller: _prefixes[serie],
                            enabled: serveur,
                            inputFormatters: [
                              FilteringTextInputFormatter.allow(RegExp(r'[A-Za-z0-9]')),
                              LengthLimitingTextInputFormatter(6),
                            ],
                            decoration: InputDecoration(labelText: l.prefixe, isDense: true),
                            onChanged: (_) => setState(() {}),
                          ),
                        ),
                        const SizedBox(width: 8),
                        IconButton(
                          tooltip: l.actionEnregistrer,
                          onPressed: !serveur
                              ? null
                              : () async {
                                  await ref
                                      .read(parametresRepoProvider)
                                      .ecrire(
                                        cle,
                                        _prefixes[serie]!.text.trim().toUpperCase(),
                                        appareilId: ref.read(configAppareilProvider).appareilId,
                                      );
                                  if (context.mounted) afficherMessage(context, l.enregistre);
                                },
                          icon: const Icon(Icons.save_outlined),
                        ),
                        const SizedBox(width: 8),
                        OutlinedButton(
                          key: Key('reprendre-$serie'),
                          onPressed: !serveur
                              ? null
                              : () async {
                                  final v = await demanderTexte(
                                    context,
                                    titre: libelles[serie]!,
                                    libelle: l.dernierNumeroUtilise,
                                    aide: l.dernierNumeroAide,
                                  );
                                  final n = int.tryParse(v ?? '');
                                  if (n == null || !context.mounted) return;
                                  final ok = await ref.read(sequencesRepoProvider).definirDernier(serie, annee: _annee, valeur: n);
                                  if (!context.mounted) return;
                                  if (!ok) {
                                    afficherMessage(context, l.erreurNumeroDescendant, erreur: true);
                                    return;
                                  }
                                  setState(() => _derniers[serie] = n);
                                  afficherMessage(context, l.enregistre);
                                },
                          child: Text(l.reprendreNumerotation),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

// ======================================================================= Matières
final _matieresToutesProvider = StreamProvider<List<Matiere>>((ref) => ref.watch(matieresRepoProvider).surveiller(inclureInactives: true));

class MatieresTab extends ConsumerStatefulWidget {
  const MatieresTab({super.key});

  @override
  ConsumerState<MatieresTab> createState() => _MatieresTabState();
}

class _MatieresTabState extends ConsumerState<MatieresTab> {
  String _recherche = '';

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final modifiable = ref.watch(peutModifierReferentielProvider);
    final toutes = ref.watch(_matieresToutesProvider).value ?? const <Matiere>[];
    final matieres = [
      for (final m in toutes)
        if (correspond(_recherche, [m.nom, m.forme])) m,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BarreOnglet(
          aide: l.aideMatieres,
          actions: [
            ChampRechercheListe(
              cleChamp: const Key('recherche-matiere'),
              aide: l.rechercherMatiere,
              valeur: _recherche,
              onChange: (v) => setState(() => _recherche = v),
            ),
            FilledButton.icon(
              key: const Key('nouvelle-matiere'),
              onPressed: modifiable ? () => showDialog<void>(context: context, builder: (_) => const MatiereDialog()) : null,
              icon: const Icon(Icons.add),
              label: Text(l.nouvelleMatiere),
            ),
          ],
        ),
        Expanded(
          child: matieres.isEmpty && toutes.isNotEmpty
              ? AucunResultat(onEffacer: () => setState(() => _recherche = ''))
              : matieres.isEmpty
              ? Center(
                  child: Text(l.aucuneMatiere, style: const TextStyle(color: AppColors.texteSecondaire)),
                )
              : Card(
                  child: ListView.separated(
                    itemCount: matieres.length,
                    separatorBuilder: (_, _) => const Divider(),
                    itemBuilder: (context, i) {
                      final m = matieres[i];
                      return ListTile(
                        key: Key('matiere-${m.id}'),
                        enabled: m.actif,
                        leading: const Icon(Icons.category_outlined, color: AppColors.bleuAcier),
                        title: Text(m.nom, style: const TextStyle(fontWeight: FontWeight.w600)),
                        subtitle: Text(
                          [
                            if (m.forme != null) m.forme!,
                            m.prixUnitaire == null ? l.prixNonSaisi : ltr('${montantDa(context, m.prixUnitaire!)}/${m.unite}'),
                            if (!m.actif) l.motifDesactive,
                          ].join(' · '),
                        ),
                        trailing: !modifiable
                            ? null
                            : Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    tooltip: l.actionModifier,
                                    onPressed: () => showDialog<void>(
                                      context: context,
                                      builder: (_) => MatiereDialog(matiere: m),
                                    ),
                                    icon: const Icon(Icons.edit_outlined),
                                  ),
                                  IconButton(
                                    tooltip: m.actif ? l.actionDesactiver : l.actionReactiver,
                                    onPressed: () =>
                                        ref.read(matieresRepoProvider).definirActive(m.id, !m.actif, acteur: ref.read(acteurProvider)),
                                    icon: Icon(m.actif ? Icons.visibility_off_outlined : Icons.visibility_outlined),
                                  ),
                                ],
                              ),
                      );
                    },
                  ),
                ),
        ),
      ],
    );
  }
}

class MatiereDialog extends ConsumerStatefulWidget {
  const MatiereDialog({super.key, this.matiere});
  final Matiere? matiere;

  @override
  ConsumerState<MatiereDialog> createState() => _MatiereDialogState();
}

class _MatiereDialogState extends ConsumerState<MatiereDialog> {
  late final _nom = TextEditingController(text: widget.matiere?.nom ?? '');
  late final _forme = TextEditingController(text: widget.matiere?.forme ?? '');
  late final _prix = TextEditingController(text: switch (widget.matiere?.prixUnitaire) { final p? => formaterQuantiteAchat(p), _ => '' });
  late String _unite = widget.matiere?.unite ?? 'kg';
  String? _erreur;

  @override
  void dispose() {
    for (final c in [_nom, _forme, _prix]) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return AlertDialog(
      title: Text(widget.matiere == null ? l.nouvelleMatiere : l.modifierMatiere),
      content: SizedBox(
        width: 460,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              key: const Key('matiere-nom'),
              controller: _nom,
              autofocus: true,
              decoration: InputDecoration(labelText: '${l.nomMatiere} *', helperText: l.nomMatiereAide),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _forme,
              decoration: InputDecoration(labelText: l.forme, helperText: l.formeAide),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    key: const Key('matiere-prix'),
                    controller: _prix,
                    inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))],
                    decoration: InputDecoration(labelText: l.prixUnitaire, helperText: l.tauxHoraireAide),
                  ),
                ),
                const SizedBox(width: 12),
                SegmentedButton<String>(
                  segments: [
                    ButtonSegment(value: 'kg', label: Text(l.uniteKg)),
                    ButtonSegment(value: 'm', label: Text(l.uniteM)),
                  ],
                  selected: {_unite},
                  onSelectionChanged: (s) => setState(() => _unite = s.first),
                ),
              ],
            ),
            if (_erreur != null) ...[const SizedBox(height: 10), Bandeau.erreur(_erreur!)],
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l.actionAnnuler)),
        FilledButton(
          key: const Key('matiere-enregistrer'),
          onPressed: () async {
            final t = _prix.text.trim().replaceAll(',', '.');
            final prix = t.isEmpty ? null : double.tryParse(t);
            if (t.isNotEmpty && prix == null) {
              setState(() => _erreur = l.erreurNombre);
              return;
            }
            try {
              await ref
                  .read(matieresRepoProvider)
                  .enregistrer(
                    id: widget.matiere?.id,
                    nom: _nom.text,
                    forme: _forme.text,
                    prixUnitaire: prix,
                    unite: _unite,
                    acteur: ref.read(acteurProvider),
                  );
              if (context.mounted) Navigator.of(context).pop();
            } on MatiereException catch (e) {
              setState(
                () => _erreur = switch (e.erreur) {
                  ErreurMatiere.nomVide => l.champObligatoire,
                  ErreurMatiere.nomPris => l.erreurMatiereNomPris,
                  ErreurMatiere.prixInvalide => l.erreurValeurNegative,
                },
              );
            }
          },
          child: Text(l.actionEnregistrer),
        ),
      ],
    );
  }
}

// ======================================================================= Tarification
/// Méthode de calcul du prix proposé. Chaque enregistrement = nouvelle version.
class TarificationTab extends ConsumerStatefulWidget {
  const TarificationTab({super.key});

  @override
  ConsumerState<TarificationTab> createState() => _TarificationTabState();
}

class _TarificationTabState extends ConsumerState<TarificationTab> {
  bool _charge = false;
  bool _active = false;
  bool _temps = true;
  bool _matiere = true;
  bool _ext = true;
  final _marge = TextEditingController();

  @override
  void initState() {
    super.initState();
    ref.read(tarificationRepoProvider).methodeActive().then((m) {
      if (!mounted) return;
      setState(() {
        _charge = true;
        if (m != null) {
          _active = true;
          _temps = m.methode.temps;
          _matiere = m.methode.matiere;
          _ext = m.methode.fraisExterieurs;
          _marge.text = m.methode.margePct == null ? '' : m.methode.margePct!.toString();
        }
      });
    });
  }

  @override
  void dispose() {
    _marge.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final modifiable = ref.watch(peutModifierParametresProvider);
    if (!_charge) return const Center(child: CircularProgressIndicator());
    return SingleChildScrollView(
      child: Align(
        alignment: AlignmentDirectional.topStart,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l.aideMethodeTarif, style: const TextStyle(fontSize: 12, color: AppColors.texteSecondaire)),
              const SizedBox(height: 12),
              SwitchListTile(
                key: const Key('tarif-active'),
                value: _active,
                onChanged: modifiable ? (v) => setState(() => _active = v) : null,
                title: Text(l.proposerPrix),
                subtitle: Text(l.proposerPrixAide),
              ),
              if (_active) ...[
                CheckboxListTile(
                  value: _temps,
                  onChanged: modifiable ? (v) => setState(() => _temps = v ?? true) : null,
                  title: Text(l.elementTemps),
                  subtitle: Text(l.elementTempsAide),
                ),
                CheckboxListTile(
                  value: _matiere,
                  onChanged: modifiable ? (v) => setState(() => _matiere = v ?? true) : null,
                  title: Text(l.elementMatiere),
                  subtitle: Text(l.elementMatiereAide),
                ),
                CheckboxListTile(
                  value: _ext,
                  onChanged: modifiable ? (v) => setState(() => _ext = v ?? true) : null,
                  title: Text(l.elementExterieur),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: TextField(
                    key: const Key('tarif-marge'),
                    controller: _marge,
                    enabled: modifiable,
                    inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))],
                    decoration: InputDecoration(labelText: l.margeParDefaut, suffixText: '%', helperText: l.margeParDefautAide),
                  ),
                ),
                const SizedBox(height: 14),
                Bandeau(l.formuleTarif),
              ],
              const SizedBox(height: 16),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: FilledButton.icon(
                  key: const Key('tarif-enregistrer'),
                  onPressed: !modifiable
                      ? null
                      : () async {
                          final marge = double.tryParse(_marge.text.trim().replaceAll(',', '.'));
                          final repo = ref.read(tarificationRepoProvider);
                          final acteur = ref.read(acteurProvider);
                          if (_active) {
                            await repo.enregistrerMethode(
                              MethodeTarif(temps: _temps, matiere: _matiere, fraisExterieurs: _ext, margePct: marge),
                              acteur: acteur,
                            );
                          } else {
                            await repo.desactiver(acteur: acteur);
                          }
                          if (context.mounted) afficherMessage(context, l.enregistre);
                        },
                  icon: const Icon(Icons.save_outlined),
                  label: Text(l.actionEnregistrer),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ======================================================================= Sauvegarde
/// Sauvegarde automatique quotidienne du Serveur, sauvegarde manuelle, restauration.
class SauvegardeTab extends ConsumerStatefulWidget {
  const SauvegardeTab({super.key});

  @override
  ConsumerState<SauvegardeTab> createState() => _SauvegardeTabState();
}

class _SauvegardeTabState extends ConsumerState<SauvegardeTab> {
  final _dossier = TextEditingController();
  final _conserver = TextEditingController();
  bool _enCours = false;

  @override
  void initState() {
    super.initState();
    ref.read(sauvegardeServiceProvider.future).then((s) {
      if (s == null || !mounted) return;
      setState(() {
        _dossier.text = s.dossier.path;
        _conserver.text = '${s.conserver}';
      });
    });
  }

  @override
  void dispose() {
    _dossier.dispose();
    _conserver.dispose();
    super.dispose();
  }

  Future<void> _enregistrerReglages() async {
    final l = context.l10n;
    final repo = ref.read(parametresRepoProvider);
    final app = ref.read(configAppareilProvider).appareilId;
    final n = int.tryParse(_conserver.text.trim());
    if (n == null || n < 1) {
      afficherMessage(context, l.erreurNombre, erreur: true);
      return;
    }
    await repo.ecrire('dossier_sauvegarde', _dossier.text.trim(), appareilId: app);
    await repo.ecrire('sauvegardes_conservees', n, appareilId: app);
    ref.invalidate(sauvegardeServiceProvider);
    if (mounted) afficherMessage(context, l.enregistre);
  }

  Future<void> _maintenant() async {
    final l = context.l10n;
    final s = await ref.read(sauvegardeServiceProvider.future);
    if (s == null) return;
    setState(() => _enCours = true);
    try {
      final f = await s.sauvegarder();
      ref.invalidate(sauvegardesListeProvider);
      if (mounted) afficherMessage(context, l.sauvegardeFaite(f.nom));
    } on Object catch (e) {
      if (mounted) afficherMessage(context, l.erreurSauvegarde('$e'), erreur: true);
    } finally {
      if (mounted) setState(() => _enCours = false);
    }
  }

  Future<void> _copierSurCle() async {
    final l = context.l10n;
    final s = await ref.read(sauvegardeServiceProvider.future);
    if (s == null) return;
    final uri = await FilePicker.pickDirectory(dialogTitle: l.copieExterneTitre);
    if (uri == null || uri.scheme != 'file' || !mounted) return;
    setState(() => _enCours = true);
    try {
      final copie = await s.copierVers(Directory(uri.toFilePath()));
      await ref
          .read(parametresRepoProvider)
          .ecrire(
            SauvegardeService.cleDerniereCopieExterne(ref.read(configAppareilProvider).appareilId),
            ref.read(horlogeProvider).maintenant().toIso8601String(),
          );
      ref.invalidate(sauvegardesListeProvider);
      if (mounted) afficherMessage(context, l.copieExterneFaite(copie.path));
    } on Object catch (e) {
      if (mounted) afficherMessage(context, l.erreurSauvegarde('$e'), erreur: true);
    } finally {
      if (mounted) setState(() => _enCours = false);
    }
  }

  Future<void> _restaurer(FichierSauvegarde f) async {
    final l = context.l10n;
    var compris = false;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: Text(l.restaurerTitre(f.nom)),
          content: SizedBox(
            width: 480,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Bandeau.erreur(l.restaurerAvertissement),
                CheckboxListTile(
                  value: compris,
                  onChanged: (v) => setState(() => compris = v ?? false),
                  title: Text(l.jaiCompris),
                  controlAffinity: ListTileControlAffinity.leading,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.of(context).pop(false), child: Text(l.actionAnnuler)),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: AppColors.rouge),
              onPressed: compris ? () => Navigator.of(context).pop(true) : null,
              child: Text(l.restaurer),
            ),
          ],
        ),
      ),
    );
    if (ok != true || !mounted) return;
    final s = await ref.read(sauvegardeServiceProvider.future);
    final donnees = ref.read(dossierDonneesProvider);
    if (s == null || donnees == null) return;
    try {
      await s.preparerRestauration(f, base: File('${donnees.path}${Platform.pathSeparator}${AppConfig.nomBaseDeDonnees}.sqlite'));
    } on SauvegardeEndommagee {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(backgroundColor: AppColors.rouge, content: Text(l.sauvegardeEndommagee)));
      return;
    }
    if (!mounted) return;
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Text(l.restaurationPrete),
        content: Text(l.restaurationPreteAide),
        actions: [FilledButton(onPressed: () => exit(0), child: Text(l.fermerUsiflow))],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final service = ref.watch(sauvegardeServiceProvider);
    if (service.isLoading) return const Center(child: CircularProgressIndicator());
    if (service.value == null) {
      return Align(alignment: AlignmentDirectional.topStart, child: Bandeau(l.sauvegardeSurServeur));
    }
    final liste = ref.watch(sauvegardesListeProvider).value ?? const <FichierSauvegarde>[];
    final derniere = liste.isEmpty ? null : liste.first;
    final ancienne = derniere == null || DateTime.now().difference(derniere.date) > const Duration(hours: 48);
    final format = DateFormat.yMMMd(Localizations.localeOf(context).languageCode).add_Hm();
    final serveur = ref.watch(estServeurProvider);
    final jours = ref.watch(joursDepuisCopieExterneProvider).value;
    final rappel = jours == null || jours >= SauvegardeService.joursRappelCopieExterne;
    return ListView(
      children: [
        if (serveur) ...[
          const _CarteExportExcel(),
          const SizedBox(height: 16),
          Text(l.aideSauvegarde, style: const TextStyle(fontSize: 12, color: AppColors.texteSecondaire)),
        ] else
          Bandeau(l.sauvegardePosteAide),
        const SizedBox(height: 12),
        if (ancienne) Bandeau.alerte(l.sauvegardeAncienne) else Bandeau.succes(l.derniereSauvegarde(format.format(derniere.date))),
        const SizedBox(height: 14),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.usb, color: rappel ? AppColors.orange : AppColors.vert),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(l.copieExterneTitre, style: const TextStyle(fontWeight: FontWeight.w700)),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(l.copieExterneAide, style: const TextStyle(fontSize: 12, color: AppColors.texteSecondaire)),
                const SizedBox(height: 8),
                Text(
                  jours == null
                      ? l.aucuneCopieExterne
                      : l.derniereCopieExterne(format.format(ref.read(horlogeProvider).maintenant().subtract(Duration(days: jours)))),
                  key: const Key('derniere-copie-externe'),
                  style: TextStyle(color: rappel ? AppColors.orange : AppColors.vert, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  key: const Key('copier-sur-cle'),
                  onPressed: _enCours ? null : _copierSurCle,
                  icon: const Icon(Icons.save_alt),
                  label: Text(l.copierSurCle),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            if (serveur)
              Expanded(
                child: TextField(
                  key: const Key('sauvegarde-dossier'),
                  controller: _dossier,
                  decoration: InputDecoration(labelText: l.dossierSauvegarde, helperText: l.dossierSauvegardeAide),
                ),
              )
            else
              const Spacer(),
            const SizedBox(width: 12),
            SizedBox(
              width: 140,
              child: TextField(
                controller: _conserver,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: InputDecoration(labelText: l.sauvegardesConservees),
              ),
            ),
            const SizedBox(width: 12),
            OutlinedButton(onPressed: _enregistrerReglages, child: Text(l.actionEnregistrer)),
          ],
        ),
        const SizedBox(height: 14),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: FilledButton.icon(
            key: const Key('sauvegarder-maintenant'),
            onPressed: _enCours ? null : _maintenant,
            icon: _enCours
                ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                : const Icon(Icons.backup_outlined),
            label: Text(l.sauvegarderMaintenant),
          ),
        ),
        const SizedBox(height: 14),
        Card(
          child: liste.isEmpty
              ? Padding(padding: const EdgeInsets.all(20), child: Text(l.aucuneSauvegarde))
              : Column(
                  children: [
                    for (final f in liste)
                      ListTile(
                        leading: const Icon(Icons.inventory_outlined, color: AppColors.bleuAcier),
                        title: Text(format.format(f.date)),
                        subtitle: Text('${f.nom} · ${(f.taille / 1024 / 1024).toStringAsFixed(1)} Mo'),
                        trailing: !serveur
                            ? null
                            : TextButton.icon(
                                style: TextButton.styleFrom(foregroundColor: AppColors.rouge),
                                onPressed: () => _restaurer(f),
                                icon: const Icon(Icons.restore),
                                label: Text(l.restaurer),
                              ),
                      ),
                  ],
                ),
        ),
      ],
    );
  }
}

final _dernierExportProvider = StreamProvider<String?>(
  (ref) => ref.watch(parametresRepoProvider).surveiller<String>('dernier_export_excel'),
);

/// Export Excel par société (dossier choisi à l'installation, modifiable ici).
class _CarteExportExcel extends ConsumerStatefulWidget {
  const _CarteExportExcel();

  @override
  ConsumerState<_CarteExportExcel> createState() => _CarteExportExcelState();
}

class _CarteExportExcelState extends ConsumerState<_CarteExportExcel> {
  bool _enCours = false;

  Future<void> _changer() async {
    final l = context.l10n;
    final actuel = (await ref.read(dossierExportProvider.future))?.path;
    final uri = await FilePicker.pickDirectory(dialogTitle: l.dossierExport, initialDirectory: actuel);
    if (uri == null || uri.scheme != 'file' || !mounted) return;
    final choisi = uri.toFilePath();
    await ref.read(parametresRepoProvider).ecrire('dossier_export', choisi, appareilId: ref.read(configAppareilProvider).appareilId);
    ref.invalidate(dossierExportProvider);
    if (mounted) afficherMessage(context, l.enregistre);
  }

  Future<void> _exporter() async {
    final l = context.l10n;
    final service = await ref.read(exportExcelProvider.future);
    if (service == null) return;
    setState(() => _enCours = true);
    try {
      final r = await service.exporter();
      await ref.read(parametresRepoProvider).ecrire('dernier_export_excel', ref.read(horlogeProvider).maintenant().toIso8601String());
      ref.read(echecExportProvider.notifier).noter(null);
      if (!mounted) return;
      if (r.verrouilles.isEmpty) {
        afficherMessage(context, l.exportFait(r.classeurs, r.fichiersCopies));
      } else {
        afficherMessage(context, l.exportFichiersOuverts(r.verrouilles.length), erreur: true);
      }
    } on Object catch (e) {
      if (mounted) afficherMessage(context, l.erreurInattendue('$e'), erreur: true);
    } finally {
      if (mounted) setState(() => _enCours = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final dossier = ref.watch(dossierExportProvider).value;
    final dernier = DateTime.tryParse(ref.watch(_dernierExportProvider).value ?? '');
    final format = DateFormat.yMMMd(Localizations.localeOf(context).languageCode).add_Hm();
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const Icon(Icons.table_view_outlined, color: AppColors.vert),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(l.exportExcelTitre, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(l.exportExcelAide, style: const TextStyle(fontSize: 12, color: AppColors.texteSecondaire)),
            const SizedBox(height: 10),
            SelectableText(
              dossier?.path ?? '—',
              key: const Key('dossier-export'),
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            Text(
              dernier == null ? l.exportJamais : l.dernierExport(format.format(dernier.toLocal())),
              style: const TextStyle(fontSize: 12, color: AppColors.texteSecondaire),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 10,
              runSpacing: 8,
              children: [
                FilledButton.icon(
                  key: const Key('exporter-maintenant'),
                  onPressed: _enCours ? null : _exporter,
                  icon: _enCours
                      ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                      : const Icon(Icons.file_download_outlined),
                  label: Text(l.exporterMaintenant),
                ),
                OutlinedButton.icon(onPressed: _changer, icon: const Icon(Icons.folder_outlined), label: Text(l.changerDossier)),
                if (Platform.isWindows && dossier != null)
                  OutlinedButton.icon(
                    onPressed: () async {
                      await dossier.create(recursive: true);
                      await Process.run('explorer.exe', [dossier.path]);
                    },
                    icon: const Icon(Icons.folder_open_outlined),
                    label: Text(l.ouvrirDossier),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
