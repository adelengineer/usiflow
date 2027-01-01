import 'dart:async';

import 'package:drift/drift.dart' show OrderingTerm, innerJoin, BooleanExpressionOperators;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' show NumberFormat;
import 'package:material_ui/material_ui.dart';

import '../../core/config/app_config.dart';
import '../../core/diagnostic/journal_erreurs.dart';
import '../../core/theme/app_theme.dart';
import '../../data/db/database.dart';
import '../../data/repositories/atelier_repository.dart';
import '../../data/repositories/listes_repository.dart';
import '../../domain/acces.dart';
import '../../l10n/l10n.dart';
import '../../network/client_serveur.dart';
import '../../network/synchronisation.dart';
import '../../providers.dart';
import '../commun/bandeau_reseau.dart';
import '../commun/widgets.dart';
import '../production/commun_production.dart';
import '../production/messages_atelier.dart';
import '../production/plan_widgets.dart';
import '../setup/scanner_qr_page.dart';
import 'ecrans_bureau.dart';
import '../../core/util/delais.dart';

part 'accueil_telephone_suite.dart';

/// Page ouverte sur le téléphone. [accueil] et [tous] n'existent que pour qui a beaucoup d'écrans.
enum OngletTelephone { accueil, travail, ecran, tous }

typedef EcranChoisi = ({OngletTelephone onglet, EcranTelephone? ecran, OngletTelephone depuis, bool chercher, String mot});

class _EcranChoisi extends Notifier<EcranChoisi?> {
  @override
  EcranChoisi? build() {
    ref.watch(sessionProvider.select((s) => s?.id)); // une autre personne : son premier écran
    return null;
  }

  /// null = « Mon travail » (machines). [chercher] : ouvrir le clavier de recherche en arrivant ;
  /// [mot] : chercher tout de suite (numéro lu sur une fiche).
  void choisir(EcranTelephone? e, {bool chercher = false, String mot = ''}) => state = (
    onglet: e == null ? OngletTelephone.travail : OngletTelephone.ecran,
    ecran: e,
    depuis: state?.onglet == OngletTelephone.tous ? OngletTelephone.tous : OngletTelephone.accueil,
    chercher: chercher,
    mot: mot,
  );

  void aller(OngletTelephone o) => state = (onglet: o, ecran: null, depuis: OngletTelephone.accueil, chercher: false, mot: '');
}

final ecranTelephoneChoisiProvider = NotifierProvider<_EcranChoisi, EcranChoisi?>(_EcranChoisi.new);

/// Menu du téléphone, dans l'ordre (null = « Mon travail ») : chacun commence par SON métier.
/// « Mon travail » (pièce suivante, DÉBUT / FIN) : pour qui a une machine ou un travail en file ;
/// le rôle Ouvrier seul suffit quand la personne n'a aucun autre écran. En tête pour un ouvrier,
/// après le reste pour qui dirige l'atelier ou n'est pas ouvrier (remarque d'Adel, 01/01/2027).
List<EcranTelephone?> menuTelephone({
  required Map<EcranTelephone, Niveau> ecrans,
  required bool machine,
  required bool roleOuvrier,
  required bool aDuTravail,
}) {
  final travaille = machine || aDuTravail || (roleOuvrier && ecrans.isEmpty);
  if (!travaille) return [...ecrans.keys];
  final premier = ecrans.isEmpty || (roleOuvrier && ecrans[EcranTelephone.affectation] != Niveau.modifier);
  // Jamais caché sous « Plus » : en première ou en deuxième place.
  return premier ? [null, ...ecrans.keys] : [ecrans.keys.first, null, ...ecrans.keys.skip(1)];
}

/// Combien d'écrans tiennent dans le menu du bas sans couper un nom (petit téléphone, grand texte).
int placesMenu(BuildContext context) =>
    (MediaQuery.sizeOf(context).width / MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.3).scale(86)).floor().clamp(2, 5);

/// Application du téléphone. Peu d'écrans : tous dans le menu du bas, le premier ouvert tout de
/// suite. Beaucoup d'écrans : un accueil (« À faire maintenant ») et la page « Mes écrans ».
class AccueilTelephonePage extends ConsumerWidget {
  const AccueilTelephonePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(sessionProvider);
    if (session == null) return const SizedBox.shrink();
    final ecrans = ref.watch(ecransTelephoneProvider).value;
    final poste = ref.watch(posteOuvrierProvider).value;
    final pret = ecrans != null && poste != null;
    final aDuTravail = (ref.watch(mesTravauxProvider(session.id)).value ?? const []).isNotEmpty;
    final choix = menuTelephone(
      ecrans: ecrans ?? const {},
      machine: poste?.machine ?? false,
      roleOuvrier: poste?.role ?? false,
      aDuTravail: aDuTravail,
    );
    final travail = choix.contains(null);
    final beaucoup = choix.length + (travail ? 1 : 0) > placesMenu(context);
    final premier = (
      onglet: !beaucoup || choix.first == null
          ? (choix.firstOrNull == null ? OngletTelephone.travail : OngletTelephone.ecran)
          : OngletTelephone.accueil,
      ecran: beaucoup ? null : choix.firstOrNull,
      depuis: OngletTelephone.accueil,
      chercher: false,
      mot: '',
    );
    final voulu = ref.watch(ecranTelephoneChoisiProvider);
    final valable = switch (voulu?.onglet) {
      null => false,
      OngletTelephone.accueil || OngletTelephone.tous => beaucoup,
      OngletTelephone.travail => travail,
      OngletTelephone.ecran => choix.contains(voulu!.ecran),
    };
    final actuel = valable ? voulu! : premier;
    final navigation = ref.read(ecranTelephoneChoisiProvider.notifier);
    // Journée commencée avant de perdre « Mon travail » : il faut pouvoir la finir.
    final journeeOuverte = pret && !travail && ref.watch(maJourneeProvider(session.id)).value != null;
    final suivi = ecrans?.containsKey(EcranTelephone.suivi) ?? false;
    final auDepart = actuel.onglet == premier.onglet && actuel.ecran == premier.ecran;
    void revenir() {
      if (actuel.onglet == OngletTelephone.ecran && beaucoup) {
        navigation.aller(actuel.depuis);
      } else if (premier.onglet == OngletTelephone.accueil || premier.onglet == OngletTelephone.tous) {
        navigation.aller(premier.onglet);
      } else {
        navigation.choisir(premier.ecran);
      }
    }

    // Le bouton retour du téléphone revient à la page d'avant au lieu de fermer l'application.
    return PopScope(
      canPop: auDepart,
      onPopInvokedWithResult: (fait, _) {
        if (!fait) revenir();
      },
      child: Theme(
        data: _theme(context),
        child: Scaffold(
          bottomNavigationBar: !pret || choix.isEmpty || (choix.length == 1 && !travail)
              ? null
              : _MenuTelephone(choix: choix, beaucoup: beaucoup, suivi: suivi, actuel: actuel),
          body: Column(
            children: [
              _EnTete(onglet: actuel.onglet),
              const BandeauReseau(alertesSeules: true),
              Expanded(
                child: SafeArea(
                  top: false,
                  child: Column(
                    children: [
                      if (journeeOuverte) const _CarteJournee(),
                      if (!pret)
                        const Expanded(child: Center(child: CircularProgressIndicator()))
                      else if (choix.isEmpty)
                        const Expanded(child: _SansEcran())
                      else
                        ...switch (actuel.onglet) {
                          OngletTelephone.travail => const [_CarteJournee(), Expanded(child: _MonTravail())],
                          OngletTelephone.accueil => [
                            Expanded(
                              child: _Accueil(
                                ecrans: ecrans,
                                onOuvrir: navigation.choisir,
                                onChercher: () => navigation.choisir(EcranTelephone.suivi, chercher: true),
                              ),
                            ),
                          ],
                          OngletTelephone.tous => [
                            Expanded(
                              child: _TousLesEcrans(
                                ecrans: ecrans,
                                enBas: suivi && !travail ? EcranTelephone.suivi : null,
                                onOuvrir: navigation.choisir,
                              ),
                            ),
                          ],
                          OngletTelephone.ecran => [
                            Expanded(
                              child: EcranBureau(
                                key: ValueKey('bureau-${actuel.ecran!.name}-${actuel.mot}'),
                                ecran: actuel.ecran!,
                                niveau: ecrans[actuel.ecran]!,
                                chercher: actuel.chercher,
                                mot: actuel.mot,
                                onRetour: beaucoup ? revenir : null,
                              ),
                            ),
                          ],
                        },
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

  /// Cartes plus douces que sur le PC, menu du bas blanc.
  static ThemeData _theme(BuildContext context) {
    final t = Theme.of(context);
    return t.copyWith(
      cardTheme: t.cardTheme.copyWith(
        elevation: 1,
        shadowColor: Colors.black38,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: AppColors.separateur),
        ),
      ),
      navigationBarTheme: t.navigationBarTheme.copyWith(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 6,
        shadowColor: Colors.black26,
      ),
    );
  }
}

/// Compte sans machine ni écran : dire quoi faire, au lieu d'une page vide.
class _SansEcran extends StatelessWidget {
  const _SansEcran();
  @override
  Widget build(BuildContext context) => Center(
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        key: const Key('sans-ecran'),
        children: [
          const Icon(Icons.lock_outline, size: 56, color: AppColors.bordureChamp),
          const SizedBox(height: 12),
          Text(
            context.l10n.telSansEcran,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 6),
          Text(
            context.l10n.telSansEcranAide,
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.texteSecondaire),
          ),
        ],
      ),
    ),
  );
}

/// Menu du bas. Peu d'écrans : chacun a sa place. Beaucoup : Accueil, Mon travail (ou Suivi),
/// Scanner, Mes écrans.
class _MenuTelephone extends ConsumerWidget {
  const _MenuTelephone({required this.choix, required this.beaucoup, required this.suivi, required this.actuel});
  final List<EcranTelephone?> choix;
  final bool beaucoup, suivi;
  final EcranChoisi actuel;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final nav = ref.read(ecranTelephoneChoisiProvider.notifier);
    final travail = choix.contains(null);
    NavigationDestination ecran(EcranTelephone? e) => NavigationDestination(
      key: Key('menu-tel-${e?.name ?? 'travail'}'),
      icon: Icon(e == null ? Icons.precision_manufacturing_outlined : iconeEcran(e)),
      label: e == null ? l.telMonTravail : nomEcran(l, e),
    );
    bool ouvert(EcranTelephone? e) =>
        e == null ? actuel.onglet == OngletTelephone.travail : actuel.onglet == OngletTelephone.ecran && actuel.ecran == e;
    final scanner = (
      NavigationDestination(key: const Key('scanner-fiche'), icon: const Icon(Icons.qr_code_scanner), label: l.telScanner),
      false,
      () => unawaited(ouvrirFicheScannee(context, ref)),
    );
    final entrees = <(NavigationDestination, bool, VoidCallback)>[
      if (!beaucoup) ...[
        for (final e in choix) (ecran(e), ouvert(e), () => nav.choisir(e)),
        if (travail || suivi) scanner,
      ] else ...[
        (
          NavigationDestination(
            key: const Key('menu-tel-accueil'),
            icon: const Icon(Icons.home_outlined),
            selectedIcon: const Icon(Icons.home),
            label: l.telAccueil,
          ),
          actuel.onglet == OngletTelephone.accueil,
          () => nav.aller(OngletTelephone.accueil),
        ),
        if (travail)
          (ecran(null), ouvert(null), () => nav.choisir(null))
        else if (suivi)
          (ecran(EcranTelephone.suivi), ouvert(EcranTelephone.suivi), () => nav.choisir(EcranTelephone.suivi)),
        if (travail || suivi) scanner,
        (
          NavigationDestination(
            key: const Key('menu-tel-plus'),
            icon: const Icon(Icons.grid_view_outlined),
            selectedIcon: const Icon(Icons.grid_view_rounded),
            label: l.telMesEcrans,
          ),
          false,
          () => nav.aller(OngletTelephone.tous),
        ),
      ],
    ];
    final i = entrees.indexWhere((e) => e.$2);
    return NavigationBar(
      // Un écran ouvert depuis « Mes écrans » : c'est cette page qui reste allumée.
      selectedIndex: i < 0 ? entrees.length - 1 : i,
      onDestinationSelected: (n) => entrees[n].$3(),
      destinations: [for (final e in entrees) e.$1],
    );
  }
}

final maJourneeProvider = StreamProvider.family<Presence?, String>(
  (ref, ouvrierId) => ref.watch(journeeRepoProvider).surveillerJourneeOuverte(ouvrierId),
);

/// « Début de journée » / « Fin de journée » (présence visible par le responsable).
class _CarteJournee extends ConsumerStatefulWidget {
  const _CarteJournee();
  @override
  ConsumerState<_CarteJournee> createState() => _CarteJourneeState();
}

class _CarteJourneeState extends ConsumerState<_CarteJournee> {
  Timer? _tic;

  @override
  void initState() {
    super.initState();
    _tic = Timer.periodic(const Duration(seconds: 30), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _tic?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final id = ref.watch(sessionProvider)!.id;
    final journee = ref.watch(maJourneeProvider(id));
    if (journee is! AsyncData<Presence?>) return const SizedBox(height: 8);
    final p = journee.value;
    final repo = ref.read(journeeRepoProvider);
    final acteur = ref.read(acteurProvider);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 250),
        child: p == null
            ? SizedBox(
                key: const ValueKey('hors-journee'),
                width: double.infinity,
                height: 64,
                child: FilledButton.icon(
                  key: const Key('debut-journee'),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.vert,
                    textStyle: Theme.of(context).textTheme.labelLarge!.copyWith(fontSize: 20, fontWeight: FontWeight.w800),
                  ),
                  onPressed: () async {
                    HapticFeedback.mediumImpact();
                    await executer(context, () => repo.commencerJournee(id, acteur: acteur), succes: l.bonneJournee);
                  },
                  icon: const Icon(Icons.wb_sunny_outlined, size: 28),
                  label: Text(l.debutJournee),
                ),
              )
            : Container(
                key: const ValueKey('en-journee'),
                padding: const EdgeInsets.fromLTRB(14, 8, 8, 8),
                decoration: BoxDecoration(color: AppColors.succesFond, borderRadius: BorderRadius.circular(AppSizes.rayonCarte)),
                child: Row(
                  children: [
                    const Icon(Icons.badge_outlined, color: AppColors.vert),
                    const SizedBox(width: 10),
                    Expanded(
                      // Deux lignes nettes (plus de « · » orphelin en fin de ligne).
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l.presentDepuis(depuisQuand(p.debut)),
                            style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.vert),
                          ),
                          Text(
                            _duree(_depuis(ref.read(horlogeProvider).maintenant(), p.debut)),
                            style: const TextStyle(fontSize: 13, color: AppColors.vert),
                          ),
                        ],
                      ),
                    ),
                    OutlinedButton.icon(
                      key: const Key('fin-journee'),
                      style: OutlinedButton.styleFrom(minimumSize: const Size(0, 48)),
                      onPressed: () async {
                        final ok = await showDialog<bool>(
                          context: context,
                          builder: (c) => AlertDialog(
                            title: Text(l.finJourneeQuestion),
                            actions: [
                              TextButton(onPressed: () => Navigator.of(c).pop(false), child: Text(l.actionAnnuler)),
                              FilledButton(
                                key: const Key('fin-journee-ok'),
                                onPressed: () => Navigator.of(c).pop(true),
                                child: Text(l.finJournee),
                              ),
                            ],
                          ),
                        );
                        if (ok != true || !context.mounted) return;
                        HapticFeedback.mediumImpact();
                        await executer(context, () => repo.terminerJournee(id, acteur: acteur), succes: l.aDemain);
                      },
                      icon: const Icon(Icons.nightlight_outlined),
                      label: Text(l.finJournee),
                    ),
                  ],
                ),
              ),
      ),
    );
  }

  /// Même horloge que le pointage ; jamais négatif si l'heure du téléphone a été reculée.
  static Duration _depuis(DateTime maintenant, DateTime debut) {
    final d = maintenant.difference(debut);
    return d.isNegative ? Duration.zero : d;
  }

  // Isolé en LTR : sinon « 9 h 04 » devient « h 04 9 » en arabe.
  static String _duree(Duration d) => ltr('${d.inHours} h ${(d.inMinutes % 60).toString().padLeft(2, '0')}');
}

final mesTravauxProvider = StreamProvider.family<List<TravailEnFile>, String>(
  (ref, ouvrierId) => ref.watch(atelierRepoProvider).surveillerTravauxOuvrier(ouvrierId),
);

class _MonTravail extends ConsumerWidget {
  const _MonTravail();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final id = ref.watch(sessionProvider)!.id;
    final travaux = ref.watch(mesTravauxProvider(id)).value ?? const <TravailEnFile>[];
    final maintenant = ref.watch(horlogeProvider).maintenant();
    final enRetard = travaux.where((t) => delaiDepasse(t.delai, maintenant)).length;
    final bientot = travaux
        .where(
          (t) => !delaiDepasse(t.delai, maintenant) && t.delai.isBefore(maintenant.add(const Duration(days: AppConfig.alerteDelaiJours))),
        )
        .length;
    final messages = ref.watch(messagesOuvrierProvider(id)).value ?? const [];
    final dernier = ref.watch(dernierTermineProvider(id)).value;
    final releves = ref.watch(relevesPossiblesProvider(id)).value ?? const <TravailEnFile>[];
    final notifs = ref.read(notificationsRepoProvider);
    final acteur = ref.read(acteurProvider);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Messages du bureau (réponse, plan modifié, 1ère pièce validée…) : « J'ai vu ».
        for (final m in messages)
          CarteMessage(
            key: Key('message-tel-${m.n.id}'),
            m: m,
            grand: true,
            actions: [
              FilledButton(
                key: Key('jai-vu-${m.n.id}'),
                style: FilledButton.styleFrom(minimumSize: const Size(0, 48)),
                onPressed: () => executer(context, () => notifs.marquerLu(m.n.id, acteur: acteur)),
                child: Text(l.jaiVu),
              ),
            ],
          ),
        if (enRetard + bientot > 0)
          Container(
            key: const Key('alerte-retard-telephone'),
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: enRetard > 0 ? AppColors.erreurFond : AppColors.alerteFond,
              borderRadius: BorderRadius.circular(AppSizes.rayonCarte),
            ),
            child: Row(
              children: [
                Icon(Icons.warning_amber_rounded, color: enRetard > 0 ? AppColors.rouge : AppColors.orange, size: 28),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    [if (enRetard > 0) l.enRetardCompte(enRetard), if (bientot > 0) l.bientotCompte(bientot)].join(' · '),
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: enRetard > 0 ? AppColors.rouge : AppColors.alerteTexte,
                    ),
                  ),
                ),
              ],
            ),
          ),
        Text(
          l.pieceSuivante,
          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: AppColors.bleuNuit),
        ),
        const SizedBox(height: 8),
        if (travaux.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  const Icon(Icons.inbox_outlined, size: 56, color: AppColors.bordureChamp),
                  const SizedBox(height: 12),
                  Text(
                    l.aucunePiece,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    l.aucunePieceAide,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: AppColors.texteSecondaire),
                  ),
                ],
              ),
            ),
          )
        else
          _CarteTravail(t: travaux.first),
        // FIN appuyé par erreur : reprendre le dernier travail (tant que le contrôle n'a rien décidé).
        if (dernier != null) ...[
          const SizedBox(height: 12),
          OutlinedButton.icon(
            key: const Key('fin-par-erreur'),
            style: OutlinedButton.styleFrom(minimumSize: const Size(0, 52), alignment: AlignmentDirectional.centerStart),
            onPressed: () => executer(
              context,
              () => ref.read(atelierRepoProvider).annulerFin(dernier.affectation.id, acteur: acteur),
              succes: l.finAnnulee,
            ),
            icon: const Icon(Icons.undo),
            label: Text('${l.finParErreur} · ${dernier.numero} (${nomOperation(l, dernier.operation)})'),
          ),
        ],
        if (travaux.length > 1) ...[
          const SizedBox(height: 20),
          Text(
            l.ensuite(travaux.length - 1),
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: AppColors.bleuNuit),
          ),
          const SizedBox(height: 8),
          for (final t in travaux.skip(1))
            Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    const _Vignette(Icons.inventory_2_outlined, AppColors.etapeArchive),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(t.designation, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
                          Text(
                            [l.telNbPieces(t.affectation.quantite), nomOperation(l, t.operation), t.machineNom].join(' · '),
                            style: const TextStyle(fontSize: 14, color: AppColors.texteSecondaire),
                          ),
                          const SizedBox(height: 5),
                          Wrap(
                            spacing: 8,
                            runSpacing: 4,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              PastilleDelai(t.delai),
                              if (t.enPause) Etiquette(l.enPause, fond: AppColors.statutPauseFond, couleur: AppColors.statutPause),
                              Text(ltr(t.numero), style: const TextStyle(fontSize: 13, color: AppColors.texteSecondaire)),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
        // Relève d'équipe : travail en cours d'un collègue sur une de mes machines.
        if (releves.isNotEmpty) ...[
          const SizedBox(height: 20),
          Text(
            l.releveTitre,
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: AppColors.bleuNuit),
          ),
          const SizedBox(height: 8),
          for (final t in releves)
            Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                title: Text('${t.machineNom} · ${t.numero}', style: const TextStyle(fontWeight: FontWeight.w600)),
                subtitle: Text('${t.designation} · ${nomOperation(l, t.operation)} · ${t.ouvrierNom ?? '—'}'),
                trailing: FilledButton.tonal(
                  key: Key('releve-${t.affectation.id}'),
                  onPressed: () async {
                    final q = await _demanderQuantite(context, t.affectation.quantite, initial: 0, titre: l.releveCombien);
                    if (q == null || !context.mounted) return;
                    await executer(
                      context,
                      () => ref.read(atelierRepoProvider).prendreReleve(t.affectation.id, quantiteFaitePrecedent: q, acteur: acteur),
                      succes: l.relevePrise,
                    );
                  },
                  child: Text(l.prendreReleve),
                ),
              ),
            ),
        ],
      ],
    );
  }
}

/// « 5 min », « 1,5 min », « 90 s » pour un temps très court.
String _minutes(BuildContext context, double m) => m < 1
    ? '${(m * 60).round()} s'
    : context.l10n.telMinutesTexte(
        NumberFormat.decimalPatternDigits(locale: 'fr', decimalDigits: m == m.roundToDouble() ? 0 : 1).format(m),
      );

/// Case grise de la carte de travail : une valeur et ce que c'est.
class _Case extends StatelessWidget {
  const _Case(this.valeur, this.nom, {this.cle});
  final String valeur, nom;
  final Key? cle;

  @override
  Widget build(BuildContext context) => Container(
    key: cle,
    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
    decoration: BoxDecoration(color: AppColors.fond, borderRadius: BorderRadius.circular(12)),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          valeur,
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: valeur.length > 9 ? 15 : 18, fontWeight: FontWeight.w700),
        ),
        Text(
          nom,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 13, color: AppColors.texteSecondaire),
        ),
      ],
    ),
  );
}

class _CarteTravail extends ConsumerWidget {
  const _CarteTravail({required this.t});
  final TravailEnFile t;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final repo = ref.read(atelierRepoProvider);
    final acteur = ref.read(acteurProvider);
    Widget gros(String texte, IconData icone, Color couleur, Key key, VoidCallback onPressed) => SizedBox(
      height: AppSizes.hauteurBoutonAtelier,
      child: BoutonPresse(
        child: FilledButton.icon(
          key: key,
          style: FilledButton.styleFrom(
            backgroundColor: couleur,
            textStyle: Theme.of(context).textTheme.labelLarge!.copyWith(fontSize: 22, fontWeight: FontWeight.w800),
          ),
          onPressed: () {
            // Retour physique (gants, bruit de l'atelier) : vibration forte + son.
            HapticFeedback.heavyImpact();
            SystemSound.play(SystemSoundType.click);
            onPressed();
          },
          icon: Icon(icone, size: 32),
          label: Text(texte),
        ),
      ),
    );
    final (etat, couleurEtat) = t.enReglage
        ? (l.enReglage, AppColors.bleuAcier)
        : t.enCours
        ? (l.enCours, AppColors.vert)
        : t.enPause
        ? (l.enPause, AppColors.orange)
        : (l.pasCommence, AppColors.texteSecondaire);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(ltr(t.numero), style: const TextStyle(fontSize: 15, color: AppColors.texteSecondaire)),
                ),
                if (t.priorite != 'normale') ...[EtiquettePriorite(t.priorite), const SizedBox(width: 6)],
                PastilleDelai(t.delai),
              ],
            ),
            const SizedBox(height: 6),
            Text(t.designation, style: const TextStyle(fontSize: 25, fontWeight: FontWeight.w800)),
            const SizedBox(height: 6),
            Row(
              children: [
                const Icon(Icons.precision_manufacturing_outlined, size: 20, color: AppColors.texteSecondaire),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    '${nomOperation(l, t.operation)} · ${t.machineNom}',
                    style: const TextStyle(fontSize: 16, color: AppColors.texteSecondaire),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(child: _Case('${t.affectation.quantite}', l.telPiecesMot, cle: const Key('case-quantite'))),
                  if (t.minutesEstimees case final double min when min > 0) ...[
                    const SizedBox(width: 8),
                    Expanded(child: _Case(_minutes(context, min), l.telParPiece)),
                  ],
                  if ((t.brut ?? '').trim().isNotEmpty) ...[
                    const SizedBox(width: 8),
                    Expanded(flex: t.minutesEstimees == null ? 2 : 1, child: _Case(ltr(t.brut!.trim()), l.brut)),
                  ],
                ],
              ),
            ),
            if (t.affectation.retouche) ...[
              const SizedBox(height: 6),
              Etiquette(l.retouche, fond: AppColors.erreurFond, couleur: AppColors.rouge),
            ],
            // Travail en flux : combien de pièces la machine précédente a déjà passées.
            if (t.pretesPrecedente != null) ...[
              const SizedBox(height: 6),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: Etiquette(
                  l.enFluxPretes(t.pretesPrecedente!, t.quantiteCommande, t.operationPrecedente ?? ''),
                  key: const Key('flux-pretes'),
                  icone: Icons.double_arrow,
                  fond: AppColors.succesFond,
                  couleur: AppColors.vert,
                ),
              ),
            ],
            // Contrôle de la 1ère pièce.
            if (t.premiereEnAttente || t.affectation.premiereStatut == 'refusee' || (t.premiereAFaire && t.enCours)) ...[
              const SizedBox(height: 8),
              Container(
                key: const Key('bandeau-premiere'),
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: t.affectation.premiereStatut == 'refusee' && !t.premiereEnAttente ? AppColors.erreurFond : AppColors.infoFond,
                  borderRadius: BorderRadius.circular(AppSizes.rayonCarte),
                ),
                child: Row(
                  children: [
                    Icon(
                      t.premiereEnAttente ? Icons.hourglass_top : Icons.fact_check_outlined,
                      color: t.affectation.premiereStatut == 'refusee' && !t.premiereEnAttente ? AppColors.rouge : AppColors.bleuAcier,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        t.premiereEnAttente
                            ? l.premiereAttenteTexte
                            : t.affectation.premiereStatut == 'refusee'
                            ? l.premiereRefuseeTexte
                            : l.premiereAFaireTexte,
                        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(Icons.circle, size: 12, color: couleurEtat),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    etat,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontWeight: FontWeight.w700, color: couleurEtat),
                  ),
                ),
                TexteDelai(t.delai),
              ],
            ),
            const SizedBox(height: 12),
            // Les gros boutons d'abord : toujours à l'écran sans défiler, jamais sous un message.
            if (!t.enCours && !t.enPause) ...[
              gros(
                l.debutBouton,
                Icons.play_arrow_rounded,
                AppColors.vert,
                const Key('bouton-debut'),
                () => executer(context, () => repo.debut(t.affectation.id, acteur: acteur), succes: l.travailCommence),
              ),
              const SizedBox(height: 12),
              // Réglage (montage, outils, programme) : temps compté à part, avant la série.
              SizedBox(
                height: 56,
                child: OutlinedButton.icon(
                  key: const Key('bouton-reglage'),
                  style: OutlinedButton.styleFrom(
                    textStyle: Theme.of(context).textTheme.labelLarge!.copyWith(fontSize: 18, fontWeight: FontWeight.w800),
                  ),
                  onPressed: () {
                    HapticFeedback.mediumImpact();
                    executer(context, () => repo.reglage(t.affectation.id, acteur: acteur), succes: l.reglageAide);
                  },
                  icon: const Icon(Icons.build_outlined),
                  label: Text(l.reglageBouton),
                ),
              ),
              TextButton.icon(
                key: const Key('oublie-debut'),
                onPressed: () async {
                  final h = await _demanderHeure(context);
                  if (h == null || !context.mounted) return;
                  await executer(
                    context,
                    () => repo.debut(t.affectation.id, acteur: acteur, horodatage: h, declare: true),
                    succes: l.heureDeclaree,
                  );
                },
                icon: const Icon(Icons.history),
                label: Text(l.jaiOublieDebut),
              ),
            ],
            if (t.enReglage) ...[
              gros(
                l.debutSerieBouton,
                Icons.play_arrow_rounded,
                AppColors.vert,
                const Key('bouton-debut-serie'),
                () => executer(context, () => repo.debut(t.affectation.id, acteur: acteur), succes: l.travailCommence),
              ),
              const SizedBox(height: 12),
            ],
            if (t.premiereAFaire && t.enCours && !t.premiereEnAttente) ...[
              gros(
                l.premierePreteBouton,
                Icons.fact_check_outlined,
                AppColors.bleuAcier,
                const Key('bouton-premiere'),
                () => executer(context, () => repo.premierePrete(t.affectation.id, acteur: acteur), succes: l.premiereEnvoyee),
              ),
              const SizedBox(height: 12),
            ],
            if (t.enPause && !t.premiereEnAttente)
              gros(
                l.repriseBouton,
                Icons.play_arrow_rounded,
                AppColors.vert,
                const Key('bouton-reprise'),
                () => executer(context, () => repo.debut(t.affectation.id, acteur: acteur)),
              ),
            if (t.enCours)
              gros(l.pauseBouton, Icons.pause_rounded, AppColors.orange, const Key('bouton-pause'), () async {
                final motif = await _choisirMotifPause(context, ref);
                if (motif == null || !context.mounted) return;
                await executer(context, () => repo.pause(t.affectation.id, motifId: motif, acteur: acteur));
              }),
            // Opération suivante sur une autre machine : passer les pièces faites sans attendre la FIN.
            if ((t.enCours || t.enPause) && t.aSuivante) ...[
              const SizedBox(height: 12),
              SizedBox(
                height: 56,
                child: OutlinedButton.icon(
                  key: const Key('bouton-pretes'),
                  style: OutlinedButton.styleFrom(
                    textStyle: Theme.of(context).textTheme.labelLarge!.copyWith(fontSize: 17, fontWeight: FontWeight.w700),
                  ),
                  onPressed: () async {
                    final q = await _demanderQuantite(
                      context,
                      t.affectation.quantite,
                      initial: t.pretesSignalees ?? 0,
                      titre: l.combienPretes,
                    );
                    if (q == null || !context.mounted) return;
                    await executer(
                      context,
                      () => repo.signalerPretes(t.affectation.id, quantite: q, acteur: acteur),
                      succes: l.pretesEnvoyees,
                    );
                  },
                  icon: const Icon(Icons.double_arrow),
                  label: Text(t.pretesSignalees == null ? l.pretesSuivanteBouton : '${l.pretesSuivanteBouton} · ${t.pretesSignalees}'),
                ),
              ),
            ],
            if (t.enCours || t.enPause) ...[
              const SizedBox(height: 12),
              gros(l.finBouton, Icons.stop_rounded, AppColors.bleuNuit, const Key('bouton-fin'), () async {
                final r = await showDialog<_ResultatFin>(
                  context: context,
                  builder: (_) => _DialogQuantite(defaut: t.affectation.quantite, avecRebut: true),
                );
                if (r == null || !context.mounted) return;
                final ok = await executerFin(
                  context,
                  (forcer) =>
                      repo.fin(t.affectation.id, quantite: r.bonnes, rebut: r.rebut, motifRebut: r.motif, acteur: acteur, forcer: forcer),
                  succes: l.travailTermine,
                );
                if (ok) {
                  // Deuxième vibration : la pièce est bien partie au contrôle.
                  await Future<void>.delayed(const Duration(milliseconds: 180));
                  HapticFeedback.heavyImpact();
                }
              }),
            ],
            const SizedBox(height: 12),
            BoutonPlan(pieceId: t.pieceId, grand: true),
            // Plan faux, cote impossible, matière différente… : le bureau est prévenu.
            const SizedBox(height: 8),
            TextButton.icon(
              key: const Key('signaler-probleme'),
              style: TextButton.styleFrom(foregroundColor: AppColors.rouge, minimumSize: const Size(0, 48)),
              onPressed: () async {
                final texte = await demanderTexte(context, titre: l.signalerProbleme, aide: l.problemeAide);
                if (texte == null || texte.trim().isEmpty || !context.mounted) return;
                await executer(
                  context,
                  () => repo.signalerProbleme(t.affectation.id, texte: texte, acteur: acteur),
                  succes: l.problemeEnvoye,
                );
              },
              icon: const Icon(Icons.report_problem_outlined),
              label: Text(l.signalerProbleme),
            ),
          ],
        ),
      ),
    );
  }
}

Future<String?> _choisirMotifPause(BuildContext context, WidgetRef ref) => showModalBottomSheet<String>(
  context: context,
  showDragHandle: true,
  isScrollControlled: true,
  builder: (context) => Consumer(
    builder: (context, ref, _) {
      final l = context.l10n;
      final motifs = ref.watch(motifsActifsProvider(TypeMotif.pause)).value ?? const [];
      return SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l.pourquoiPause, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
              const SizedBox(height: 12),
              for (final m in motifs)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: SizedBox(
                    height: 56,
                    child: OutlinedButton(
                      key: Key('pause-${m.id}'),
                      onPressed: () => Navigator.of(context).pop(m.id),
                      child: Text(l.libelleMotif(m), style: const TextStyle(fontSize: 18)),
                    ),
                  ),
                ),
            ],
          ),
        ),
      );
    },
  ),
);

Future<int?> _demanderQuantite(BuildContext context, int defaut, {int? initial, String? titre}) async {
  final r = await showDialog<_ResultatFin>(
    context: context,
    builder: (_) => _DialogQuantite(defaut: defaut, initial: initial, titre: titre),
  );
  return r?.bonnes;
}

/// Heure réelle de début (« J'ai oublié DÉBUT ») : aujourd'hui, au plus tard maintenant.
Future<DateTime?> _demanderHeure(BuildContext context) async {
  final maintenant = DateTime.now();
  final t = await showTimePicker(
    context: context,
    initialTime: TimeOfDay.fromDateTime(maintenant.subtract(const Duration(minutes: 30))),
    helpText: context.l10n.jaiOublieDebut,
  );
  if (t == null) return null;
  return DateTime(maintenant.year, maintenant.month, maintenant.day, t.hour, t.minute).toUtc();
}

typedef _ResultatFin = ({int bonnes, int rebut, String? motif});

/// Quantité faite : gros boutons − / + (gants), champ numérique au centre.
class _DialogQuantite extends StatefulWidget {
  const _DialogQuantite({required this.defaut, this.initial, this.titre, this.avecRebut = false});

  /// Maximum (quantité affectée) ; valeur de départ = [initial] sinon ce maximum.
  final int defaut;
  final int? initial;
  final String? titre;

  /// FIN : en plus des pièces bonnes, les pièces ratées sur la machine (et pourquoi).
  final bool avecRebut;

  @override
  State<_DialogQuantite> createState() => _DialogQuantiteState();
}

class _DialogQuantiteState extends State<_DialogQuantite> {
  late final _c = TextEditingController(text: '${widget.initial ?? widget.defaut}');
  final _rebut = TextEditingController(text: '0');
  final _motif = TextEditingController();

  @override
  void dispose() {
    _c.dispose();
    _rebut.dispose();
    _motif.dispose();
    super.dispose();
  }

  int get _nbRebut => int.tryParse(_rebut.text) ?? 0;

  // Quantité affectée = maximum (une faute de frappe ne doit pas donner 22423 pièces).
  void _changer(int d) => setState(() => _c.text = '${((int.tryParse(_c.text) ?? 0) + d).clamp(0, widget.defaut)}');
  bool get _tropGrand => (int.tryParse(_c.text) ?? 0) + _nbRebut > widget.defaut;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final ligne = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton.filledTonal(tooltip: context.l10n.moinsUn, iconSize: 32, onPressed: () => _changer(-1), icon: const Icon(Icons.remove)),
        const SizedBox(width: 12),
        SizedBox(
          width: 100,
          child: TextField(
            key: const Key('fin-quantite'),
            controller: _c,
            textAlign: TextAlign.center,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800),
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(errorText: _tropGrand ? '≤ ${widget.defaut}' : null),
          ),
        ),
        const SizedBox(width: 12),
        IconButton.filledTonal(tooltip: context.l10n.plusUn, iconSize: 32, onPressed: () => _changer(1), icon: const Icon(Icons.add)),
      ],
    );
    return AlertDialog(
      title: Text(widget.titre ?? l.combienFaites),
      content: !widget.avecRebut
          ? ligne
          : SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(l.piecesBonnes, style: const TextStyle(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 6),
                  ligne,
                  const SizedBox(height: 16),
                  Text(
                    l.piecesRatees,
                    style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.rouge),
                  ),
                  const SizedBox(height: 6),
                  SizedBox(
                    width: 120,
                    child: TextField(
                      key: const Key('fin-rebut'),
                      controller: _rebut,
                      textAlign: TextAlign.center,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: AppColors.rouge),
                      onChanged: (_) => setState(() {}),
                    ),
                  ),
                  if (_nbRebut > 0) ...[
                    const SizedBox(height: 8),
                    SizedBox(
                      width: 300,
                      child: TextField(
                        key: const Key('fin-motif-rebut'),
                        controller: _motif,
                        decoration: InputDecoration(labelText: l.motifRebutLabel),
                      ),
                    ),
                  ],
                ],
              ),
            ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l.actionAnnuler)),
        FilledButton(
          key: const Key('fin-valider'),
          onPressed: _tropGrand
              ? null
              : () => Navigator.of(context).pop<_ResultatFin>((
                  bonnes: int.tryParse(_c.text) ?? 0,
                  rebut: widget.avecRebut ? _nbRebut : 0,
                  motif: _motif.text.trim().isEmpty ? null : _motif.text.trim(),
                )),
          child: Text(l.actionConfirmer),
        ),
      ],
    );
  }
}

/// Le bouton s'enfonce légèrement sous le doigt (retour visuel immédiat).
class BoutonPresse extends StatefulWidget {
  const BoutonPresse({super.key, required this.child});
  final Widget child;
  @override
  State<BoutonPresse> createState() => _BoutonPresseState();
}

class _BoutonPresseState extends State<BoutonPresse> {
  bool _appuye = false;
  @override
  Widget build(BuildContext context) => Listener(
    onPointerDown: (_) => setState(() => _appuye = true),
    onPointerUp: (_) => setState(() => _appuye = false),
    onPointerCancel: (_) => setState(() => _appuye = false),
    child: AnimatedScale(scale: _appuye ? 0.96 : 1, duration: const Duration(milliseconds: 90), child: widget.child),
  );
}

/// Contenu du QR de la fiche suiveuse : `USIFLOW:AFF:<id d'affectation>` → id, sinon null.
String? affectationDepuisQr(String texte) {
  final m = RegExp(r'^USIFLOW:AFF:([0-9A-Za-z-]+)$').firstMatch(texte.trim());
  return m?.group(1);
}

/// Scanne le QR de la fiche suiveuse et ouvre ce travail (DÉBUT / PAUSE / FIN),
/// même s'il n'est pas le premier de la liste.
Future<void> ouvrirFicheScannee(BuildContext context, WidgetRef ref, {String? texteLu}) async {
  final l = context.l10n;
  final texte = texteLu ?? await scannerQr(context);
  if (texte == null || !context.mounted) return;
  final id = affectationDepuisQr(texte);
  if (id == null) {
    afficherMessage(context, l.qrFicheNonReconnu, erreur: true);
    return;
  }
  final db = ref.read(databaseProvider);
  final moi = ref.read(sessionProvider)!.id;
  // La fiche d'un autre (ou déjà finie) : qui voit le Suivi y retrouve la pièce.
  final suivi = ref.read(ecransTelephoneProvider).value?.containsKey(EcranTelephone.suivi) ?? false;
  Future<bool> dansLeSuivi(Affectation a) async {
    if (!suivi) return false;
    final o = await (db.select(db.operations)..where((x) => x.id.equals(a.operationId))).getSingleOrNull();
    final p = o == null ? null : await (db.select(db.pieces)..where((x) => x.id.equals(o.pieceId))).getSingleOrNull();
    if (p?.numero == null || !context.mounted) return false;
    ref.read(ecranTelephoneChoisiProvider.notifier).choisir(EcranTelephone.suivi, mot: p!.numero!);
    return true;
  }

  final a = await (db.select(db.affectations)..where((x) => x.id.equals(id))).getSingleOrNull();
  if (!context.mounted) return;
  if (a == null || a.supprime) {
    afficherMessage(context, l.ficheInconnue, erreur: true);
    return;
  }
  if (a.statut == 'terminee' || a.statut == 'retiree') {
    if (await dansLeSuivi(a) || !context.mounted) return;
    afficherMessage(context, l.ficheTerminee, erreur: true);
    return;
  }
  if (a.ouvrierId != null && a.ouvrierId != moi) {
    if (await dansLeSuivi(a)) return;
    final u = await (db.select(db.utilisateurs)..where((x) => x.id.equals(a.ouvrierId!))).getSingleOrNull();
    if (context.mounted) afficherMessage(context, l.ficheAutreOuvrier(u?.nom ?? '—'), erreur: true);
    return;
  }
  await Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => _TravailScannePage(affectationId: id)));
}

class _TravailScannePage extends ConsumerWidget {
  const _TravailScannePage({required this.affectationId});
  final String affectationId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final travaux = ref.watch(mesTravauxProvider(ref.watch(sessionProvider)!.id)).value;
    final t = travaux?.where((x) => x.affectation.id == affectationId).firstOrNull;
    return Scaffold(
      appBar: AppBar(title: Text(t == null ? l.scannerFiche : '${t.numero} · ${t.designation}')),
      body: SafeArea(
        child: travaux == null
            ? const Center(child: CircularProgressIndicator())
            : t == null
            ? Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.check_circle, color: AppColors.vert, size: 64),
                      const SizedBox(height: 12),
                      Text(l.ficheTerminee, textAlign: TextAlign.center, style: const TextStyle(fontSize: 18)),
                    ],
                  ),
                ),
              )
            : ListView(
                padding: const EdgeInsets.all(16),
                children: [_CarteTravail(t: t)],
              ),
      ),
    );
  }
}
