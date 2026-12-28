import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../data/repositories/atelier_repository.dart';
import '../../data/repositories/suivi_repository.dart';
import '../../l10n/l10n.dart';
import '../../providers.dart';
import '../commun/widgets.dart';
import 'alertes_delai.dart';
import 'atelier_pages.dart';
import 'machine_en_direct.dart';

/// Écran atelier (TV) : plein écran, lisible de loin, se met à jour tout seul.
/// Machines en direct + pièces en retard / bientôt + heure. Échap pour quitter.
class EcranAtelierPage extends ConsumerWidget {
  const EcranAtelierPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final locale = Localizations.localeOf(context).languageCode;
    final maintenant = (ref.watch(secondeProvider).value ?? ref.read(horlogeProvider).maintenant()).toLocal();
    final files = ref.watch(filesMachinesProvider).value ?? const <FileMachine>[];
    final alertes = ref.watch(alertesDelaiProvider).value ?? const <PieceSuivi>[];
    final (retard, bientot) = separerAlertes(alertes, ref.read(horlogeProvider).maintenant());
    final enMarche = files.where((f) => etatMachine(f).etat == EtatMachine.enMarche).length;
    final arretees = files.where((f) => etatMachine(f).etat == EtatMachine.enPause || etatMachine(f).etat == EtatMachine.enPanne).length;
    void quitter() => context.canPop() ? context.pop() : context.go('/');
    return CallbackShortcuts(
      bindings: {const SingleActivator(LogicalKeyboardKey.escape): quitter},
      child: Focus(
        autofocus: true,
        child: Scaffold(
          backgroundColor: AppColors.bleuNuit,
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      const LogoUsiFlow(taille: 44),
                      const SizedBox(width: 14),
                      Text(
                        l.ecranAtelier,
                        style: const TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(width: 24),
                      _Compteur(l.enMarche, enMarche, AppColors.enLigne),
                      _Compteur(l.machinesArretees, arretees, AppColors.ambre),
                      _Compteur(l.tuileEnRetard, retard.length, const Color(0xFFFCA5A5)),
                      const Spacer(),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            DateFormat.Hms(locale).format(maintenant),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 40,
                              fontWeight: FontWeight.w700,
                              fontFeatures: [FontFeature.tabularFigures()],
                            ),
                          ),
                          Text(
                            DateFormat.yMMMMEEEEd(locale).format(maintenant),
                            style: const TextStyle(color: AppColors.navTexte, fontSize: 16),
                          ),
                        ],
                      ),
                      const SizedBox(width: 12),
                      IconButton(
                        key: const Key('quitter-ecran-atelier'),
                        tooltip: l.actionFermer,
                        onPressed: quitter,
                        icon: const Icon(Icons.close, color: AppColors.navTexte, size: 30),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Expanded(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                          flex: 3,
                          child: files.isEmpty
                              ? Center(
                                  child: Text(l.aucuneMachine, style: const TextStyle(color: AppColors.navTexte, fontSize: 22)),
                                )
                              : LayoutBuilder(
                                  builder: (context, c) {
                                    // Toutes les machines, par pages qui tournent toutes les 10 s.
                                    // Ordre : arrêtées (panne, pause) d'abord, puis en marche, puis libres.
                                    final colonnes = (c.maxWidth / 340).floor().clamp(1, 6);
                                    const hauteurTuile = 150.0, ecart = 14.0, hauteurPied = 30.0;
                                    final lignes = ((c.maxHeight - hauteurPied + ecart) / (hauteurTuile + ecart)).floor().clamp(1, 20);
                                    final parPage = colonnes * lignes;
                                    final triees = trierMachinesTv(files);
                                    final pages = (triees.length / parPage).ceil();
                                    final page = pages <= 1 ? 0 : (maintenant.millisecondsSinceEpoch ~/ 10000) % pages;
                                    final visibles = triees.skip(page * parPage).take(parPage).toList();
                                    final largeur = (c.maxWidth - ecart * (colonnes - 1)) / colonnes;
                                    return Column(
                                      crossAxisAlignment: CrossAxisAlignment.stretch,
                                      children: [
                                        Expanded(
                                          child: AnimatedSwitcher(
                                            duration: const Duration(milliseconds: 500),
                                            child: Wrap(
                                              key: ValueKey('page-tv-$page'),
                                              spacing: ecart,
                                              runSpacing: ecart,
                                              children: [
                                                for (final f in visibles)
                                                  SizedBox(
                                                    width: largeur,
                                                    height: hauteurTuile,
                                                    child: _TuileMachineTv(f: f),
                                                  ),
                                              ],
                                            ),
                                          ),
                                        ),
                                        SizedBox(
                                          height: hauteurPied,
                                          child: pages <= 1
                                              ? null
                                              : Row(
                                                  mainAxisAlignment: MainAxisAlignment.center,
                                                  children: [
                                                    for (var i = 0; i < pages; i++)
                                                      Container(
                                                        width: i == page ? 26 : 10,
                                                        height: 10,
                                                        margin: const EdgeInsets.symmetric(horizontal: 4),
                                                        decoration: BoxDecoration(
                                                          color: i == page ? AppColors.ambre : AppColors.navTexte.withValues(alpha: 0.4),
                                                          borderRadius: BorderRadius.circular(5),
                                                        ),
                                                      ),
                                                    const SizedBox(width: 10),
                                                    Text(
                                                      l.pageEcran(page + 1, pages),
                                                      key: const Key('tv-page'),
                                                      style: const TextStyle(
                                                        color: AppColors.navTexte,
                                                        fontSize: 16,
                                                        fontWeight: FontWeight.w700,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                        ),
                                      ],
                                    );
                                  },
                                ),
                        ),
                        const SizedBox(width: 20),
                        SizedBox(
                          width: 380,
                          child: _ListeRetards(retard: retard, bientot: bientot),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Ordre d'affichage sur l'écran TV : panne, pause, en marche, libre ; puis par nom.
List<FileMachine> trierMachinesTv(List<FileMachine> files) {
  int rang(EtatMachine e) => switch (e) {
    EtatMachine.enPanne => 0,
    EtatMachine.enPause => 1,
    EtatMachine.enMarche => 2,
    EtatMachine.libre => 3,
  };
  final l = [...files];
  l.sort((a, b) {
    final r = rang(etatMachine(a).etat).compareTo(rang(etatMachine(b).etat));
    return r != 0 ? r : a.machine.nom.compareTo(b.machine.nom);
  });
  return l;
}

class _Compteur extends StatelessWidget {
  const _Compteur(this.libelle, this.valeur, this.couleur);
  final String libelle;
  final int valeur;
  final Color couleur;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsetsDirectional.only(end: 18),
    child: Row(
      children: [
        TweenAnimationBuilder<double>(
          tween: Tween(end: valeur.toDouble()),
          duration: const Duration(milliseconds: 500),
          builder: (_, v, _) => Text(
            '${v.round()}',
            style: TextStyle(color: couleur, fontSize: 30, fontWeight: FontWeight.w800),
          ),
        ),
        const SizedBox(width: 6),
        Text(libelle, style: const TextStyle(color: AppColors.navTexte, fontSize: 16)),
      ],
    ),
  );
}

class _TuileMachineTv extends ConsumerWidget {
  const _TuileMachineTv({required this.f});
  final FileMachine f;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final e = etatMachine(f);
    final couleur = couleurEtatMachine(e.etat);
    final t = e.travail;
    final motifs = ref.watch(motifsParIdProvider).value ?? const {};
    final libelle = switch (e.etat) {
      EtatMachine.enMarche => l.enMarche,
      EtatMachine.enPause =>
        t?.motifPauseId != null && motifs[t!.motifPauseId] != null
            ? '${l.enPause} · ${l.libelleMotif(motifs[t.motifPauseId]!)}'
            : l.enPause,
      EtatMachine.libre => l.machineLibre,
      EtatMachine.enPanne => l.machineEnPanne,
    };
    return AnimatedContainer(
      duration: const Duration(milliseconds: 400),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: fondEtatMachine(e.etat),
        borderRadius: BorderRadius.circular(16),
        border: Border(left: BorderSide(color: couleur, width: 10)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            f.machine.nom,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: AppColors.bleuNuit),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Clignotant(
                actif: e.etat == EtatMachine.enPause || e.etat == EtatMachine.enPanne,
                child: Icon(Icons.circle, color: couleur, size: 18),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  libelle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: couleur),
                ),
              ),
              if (t?.dernierHorodatage != null)
                Chrono(
                  t!.dernierHorodatage!,
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: couleur),
                ),
            ],
          ),
          const Spacer(),
          if (t != null)
            Text(
              '${t.ouvrierNom ?? '—'} · ${t.numero} ${t.designation}',
              // Une ligne : la tuile a une hauteur fixe (2 lignes débordaient de 14 px sur un PC 1456×819).
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 15, color: AppColors.texte),
            ),
          Text(
            l.enFileCompte(f.travaux.where((x) => !x.enCours && !x.enPause).length),
            style: const TextStyle(fontSize: 13, color: AppColors.texteSecondaire),
          ),
        ],
      ),
    );
  }
}

class _ListeRetards extends StatelessWidget {
  const _ListeRetards({required this.retard, required this.bientot});
  final List<PieceSuivi> retard;
  final List<PieceSuivi> bientot;
  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    Widget ligne(PieceSuivi p, Color couleur) => Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(10),
        border: Border(left: BorderSide(color: couleur, width: 5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${p.numero} · ${p.piece.designation}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700),
          ),
          Text(
            '${p.societe} · ${DateFormat.MMMd(Localizations.localeOf(context).languageCode).format(p.delai.toLocal())}',
            style: TextStyle(color: couleur, fontSize: 14, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
    return ListView(
      children: [
        Text(
          l.alertesDelaiTitre,
          style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 12),
        if (retard.isEmpty && bientot.isEmpty) Text(l.aucuneAlerteDelai, style: const TextStyle(color: AppColors.enLigne, fontSize: 18)),
        for (final p in retard) ligne(p, const Color(0xFFFCA5A5)),
        for (final p in bientot) ligne(p, AppColors.ambre),
      ],
    );
  }
}
