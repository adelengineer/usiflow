import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../data/db/database.dart';
import '../../data/repositories/atelier_repository.dart';
import '../../data/repositories/machines_repository.dart';
import '../../l10n/l10n.dart';
import '../commun/widgets.dart';
import '../../providers.dart';

/// Battement d'une seconde pour les chronos affichés en direct.
final secondeProvider = StreamProvider<DateTime>(
  (ref) => Stream.periodic(const Duration(seconds: 1), (_) => ref.read(horlogeProvider).maintenant()),
);

final motifsParIdProvider = StreamProvider<Map<String, Motif>>(
  (ref) => ref.watch(databaseProvider).select(ref.watch(databaseProvider).motifs).watch().map((ms) => {for (final m in ms) m.id: m}),
);

enum EtatMachine { enMarche, enPause, libre, enPanne }

/// État en direct d'une machine d'après sa file : en marche (DÉBUT/REPRISE),
/// en pause (motif), libre, ou en panne.
({EtatMachine etat, TravailEnFile? travail}) etatMachine(FileMachine f) {
  if (f.machine.statut == MachinesRepository.statutEnPanne) return (etat: EtatMachine.enPanne, travail: null);
  final enCours = f.travaux.where((t) => t.enCours).firstOrNull;
  if (enCours != null) return (etat: EtatMachine.enMarche, travail: enCours);
  final pause = f.travaux.where((t) => t.enPause).firstOrNull;
  if (pause != null) return (etat: EtatMachine.enPause, travail: pause);
  return (etat: EtatMachine.libre, travail: null);
}

Color couleurEtatMachine(EtatMachine e) => switch (e) {
  EtatMachine.enMarche => AppColors.statutEnCours,
  EtatMachine.enPause => AppColors.statutPause,
  EtatMachine.libre => AppColors.statutPasCommence,
  EtatMachine.enPanne => AppColors.statutRetard,
};

Color fondEtatMachine(EtatMachine e) => switch (e) {
  EtatMachine.enMarche => AppColors.statutEnCoursFond,
  EtatMachine.enPause => AppColors.statutPauseFond,
  EtatMachine.libre => AppColors.statutPasCommenceFond,
  EtatMachine.enPanne => AppColors.statutRetardFond,
};

/// « 1:05:42 » ou « 05:42 ».
String chrono(Duration d) {
  if (d.isNegative) d = Duration.zero;
  final h = d.inHours;
  final m = (d.inMinutes % 60).toString().padLeft(2, '0');
  final s = (d.inSeconds % 60).toString().padLeft(2, '0');
  return h > 0 ? '$h:$m:$s' : '$m:$s';
}

/// Chrono qui avance chaque seconde depuis [depuis].
class Chrono extends ConsumerWidget {
  const Chrono(this.depuis, {super.key, this.style});
  final DateTime depuis;
  final TextStyle? style;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final maintenant = ref.watch(secondeProvider).value ?? ref.read(horlogeProvider).maintenant();
    return Text(
      chrono(maintenant.difference(depuis)),
      style: (style ?? const TextStyle()).copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
    );
  }
}

/// Clignotement doux (machine arrêtée) ; immobile quand [actif] est faux.
class Clignotant extends StatefulWidget {
  const Clignotant({super.key, required this.actif, required this.child});
  final bool actif;
  final Widget child;
  @override
  State<Clignotant> createState() => _ClignotantState();
}

class _ClignotantState extends State<Clignotant> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 800));

  @override
  void initState() {
    super.initState();
    if (widget.actif) _c.repeat(reverse: true);
  }

  @override
  void didUpdateWidget(Clignotant old) {
    super.didUpdateWidget(old);
    if (widget.actif && !_c.isAnimating) _c.repeat(reverse: true);
    if (!widget.actif && _c.isAnimating) {
      _c.stop();
      _c.value = 0;
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FadeTransition(
    opacity: Tween(begin: 1.0, end: 0.35).animate(CurvedAnimation(parent: _c, curve: Curves.easeInOut)),
    child: widget.child,
  );
}

/// Ligne d'état en direct : pastille colorée + « En marche · Karim · 12:04 ».
class EtatMachineEnDirect extends ConsumerWidget {
  const EtatMachineEnDirect({super.key, required this.f, this.colonne = false});
  final FileMachine f;

  /// Affichage dans une colonne étroite.
  final bool colonne;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final e = etatMachine(f);
    final couleur = couleurEtatMachine(e.etat);
    final motifs = ref.watch(motifsParIdProvider).value ?? const {};
    final t = e.travail;
    final styleEtat = TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: couleur);
    final libelle = switch (e.etat) {
      EtatMachine.enMarche => l.enMarche,
      EtatMachine.enPause =>
        t?.motifPauseId != null && motifs[t!.motifPauseId] != null
            ? '${l.enPause} · ${l.libelleMotif(motifs[t.motifPauseId]!)}'
            : l.enPause,
      EtatMachine.libre => l.machineLibre,
      EtatMachine.enPanne => l.machineEnPanne,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Clignotant(
              actif: e.etat == EtatMachine.enPause || e.etat == EtatMachine.enPanne,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                width: 10,
                height: 10,
                decoration: BoxDecoration(color: couleur, shape: BoxShape.circle),
              ),
            ),
            const SizedBox(width: 6),
            Flexible(
              // Colonne étroite : à la ligne plutôt qu'en tout petit, le chrono en dessous s'il ne tient pas.
              child: colonne
                  ? Wrap(
                      spacing: 6,
                      children: [
                        Text(libelle, key: Key('etat-machine-${f.machine.id}'), style: styleEtat),
                        if (t?.dernierHorodatage != null) Chrono(t!.dernierHorodatage!, style: styleEtat),
                      ],
                    )
                  : TexteAjuste(libelle, key: Key('etat-machine-${f.machine.id}'), style: styleEtat),
            ),
            if (!colonne && t?.dernierHorodatage != null) ...[const SizedBox(width: 6), Chrono(t!.dernierHorodatage!, style: styleEtat)],
          ],
        ),
        // Ligne toujours présente (vide si machine libre) : cartes de même hauteur.
        // Colonne étroite (Affectation) : la pièce seule, l'ouvrier est déjà sous le nom de la machine.
        for (final texte
            in t == null
                ? [' ']
                : colonne
                ? [t.numero]
                : ['${t.ouvrierNom ?? '—'} · ${t.numero}'])
          TexteAjuste(texte, style: const TextStyle(fontSize: 11, color: AppColors.texteSecondaire)),
      ],
    );
  }
}

/// Carte machine du tableau de bord : bordure et fond à la couleur de l'état.
class CarteMachineEnDirect extends StatelessWidget {
  const CarteMachineEnDirect({super.key, required this.f, this.onTap});
  final FileMachine f;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final e = etatMachine(f).etat;
    final carte = AnimatedContainer(
      key: Key('carte-machine-${f.machine.id}'),
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeOut,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: fondEtatMachine(e),
        borderRadius: BorderRadius.circular(AppSizes.rayonCarte),
        border: Border(left: BorderSide(color: couleurEtatMachine(e), width: 5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              // Place pour deux lignes sur chaque carte : même hauteur partout, et un nom long
              // garde la même taille de texte que les autres.
              Expanded(
                child: Tooltip(
                  message: f.machine.nom,
                  waitDuration: const Duration(milliseconds: 500),
                  child: SizedBox(
                    height: MediaQuery.textScalerOf(context).scale(36),
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: Text(
                        f.machine.nom,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.w700, height: 1.25, color: AppColors.bleuNuit),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 6),
              // Nombre de travaux en file, avec une info-bulle qui dit ce que c'est.
              Tooltip(
                message: '${context.l10n.enFile} : ${f.travaux.length}',
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                  decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.7), borderRadius: BorderRadius.circular(999)),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.format_list_numbered, size: 13, color: AppColors.texteSecondaire),
                      const SizedBox(width: 3),
                      Text(
                        '${f.travaux.length}',
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.texteSecondaire),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          EtatMachineEnDirect(f: f),
        ],
      ),
    );
    if (onTap == null) return carte;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(onTap: onTap, child: carte),
    );
  }
}
