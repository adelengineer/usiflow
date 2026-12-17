import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../data/db/database.dart';
import '../../data/repositories/historique_repository.dart';
import '../../data/repositories/listes_repository.dart';
import '../../domain/etapes.dart';
import '../../l10n/l10n.dart';
import '../../providers.dart';
import '../commun/widgets.dart';

final etapesProvider = StreamProvider<List<Etape>>((ref) => ref.watch(listesRepoProvider).surveillerEtapes());

final motifsProvider = StreamProvider.family<List<Motif>, TypeMotif>((ref, type) => ref.watch(listesRepoProvider).surveillerMotifs(type));

String messageErreurListe(AppLocalizations l, ErreurListe e) => switch (e) {
  ErreurListe.libelleVide => l.champObligatoire,
  ErreurListe.etapeVerrouillee => l.erreurEtapeVerrouillee,
  ErreurListe.ordreInterdit => l.erreurOrdreEtapes,
  ErreurListe.doublon => l.erreurMotifDoublon,
};

Future<void> _tenter(BuildContext context, Future<void> Function() action) async {
  try {
    await action();
  } on ListeException catch (e) {
    if (context.mounted) afficherMessage(context, messageErreurListe(context.l10n, e.erreur), erreur: true);
  }
}

/// Paramètres → Étapes : nom, ordre, obligatoire / utilisée.
/// Commande, Fabrication et Contrôle sont verrouillées (le suivi repose sur elles).
class EtapesTab extends ConsumerWidget {
  const EtapesTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final modifiable = ref.watch(peutModifierReferentielProvider);
    final repo = ref.read(listesRepoProvider);
    final Acteur acteur = ref.watch(acteurProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BarreOnglet(actions: const [], aide: l.aideEtapes),
        Expanded(
          child: ref
              .watch(etapesProvider)
              .when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, _) => Bandeau.erreur(l.erreurInattendue('$e')),
                data: (etapes) => Align(
                  alignment: AlignmentDirectional.topStart,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 860),
                    child: Card(
                      child: ListView.separated(
                        shrinkWrap: true,
                        itemCount: etapes.length,
                        separatorBuilder: (_, _) => const Divider(),
                        itemBuilder: (context, i) {
                          final e = etapes[i];
                          final verrou = EtapeCode.depuisCode(e.code)?.verrouillee ?? false;
                          final nom = l.libelleEtape(e);
                          return ListTile(
                            key: Key('etape-${e.code}'),
                            leading: CircleAvatar(
                              backgroundColor: e.visible ? AppColors.infoFond : AppColors.neutreFond,
                              child: Text(
                                '${i + 1}',
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  color: e.visible ? AppColors.bleuNuit : AppColors.neutreTexte,
                                ),
                              ),
                            ),
                            title: Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    nom,
                                    style: TextStyle(
                                      fontWeight: FontWeight.w700,
                                      color: e.visible ? AppColors.texte : AppColors.neutreTexte,
                                      decoration: e.visible ? null : TextDecoration.lineThrough,
                                    ),
                                  ),
                                ),
                                if (verrou) ...[
                                  const SizedBox(width: 6),
                                  Tooltip(
                                    message: l.etapeVerrouillee,
                                    child: const Icon(Icons.lock_outline, size: 16, color: AppColors.texteSecondaire),
                                  ),
                                ],
                                if (e.nom != null) ...[
                                  const SizedBox(width: 8),
                                  Flexible(
                                    child: Text(
                                      '(${l.etape(EtapeCode.depuisCode(e.code) ?? EtapeCode.commande)})',
                                      style: const TextStyle(fontSize: 12, color: AppColors.texteSecondaire),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                            subtitle: Wrap(
                              spacing: 16,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                _Bascule(
                                  cle: 'etape-utilisee-${e.code}',
                                  libelle: l.etapeUtilisee,
                                  valeur: e.visible,
                                  actif: modifiable && !verrou,
                                  onChanged: (v) => _tenter(context, () => repo.definirVisible(e.id, v, acteur: acteur)),
                                ),
                                _Bascule(
                                  cle: 'etape-obligatoire-${e.code}',
                                  libelle: l.etapeObligatoire,
                                  valeur: e.obligatoire,
                                  actif: modifiable && !verrou && e.visible,
                                  onChanged: (v) => _tenter(context, () => repo.definirObligatoire(e.id, v, acteur: acteur)),
                                ),
                              ],
                            ),
                            trailing: !modifiable
                                ? null
                                : Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      IconButton(
                                        tooltip: l.actionRenommer,
                                        onPressed: () async {
                                          final n = await demanderTexte(
                                            context,
                                            titre: l.renommerEtape,
                                            initial: e.nom ?? nom,
                                            aide: l.renommerEtapeAide,
                                            libelle: l.nom,
                                          );
                                          if (n != null && context.mounted) {
                                            await _tenter(context, () => repo.renommerEtape(e.id, n, acteur: acteur));
                                          }
                                        },
                                        icon: const Icon(Icons.edit_outlined),
                                      ),
                                      IconButton(
                                        key: Key('etape-haut-${e.code}'),
                                        tooltip: l.monter,
                                        onPressed: i == 0
                                            ? null
                                            : () => _tenter(context, () => repo.deplacerEtape(e.id, -1, acteur: acteur)),
                                        icon: const Icon(Icons.arrow_upward),
                                      ),
                                      IconButton(
                                        key: Key('etape-bas-${e.code}'),
                                        tooltip: l.descendre,
                                        onPressed: i == etapes.length - 1
                                            ? null
                                            : () => _tenter(context, () => repo.deplacerEtape(e.id, 1, acteur: acteur)),
                                        icon: const Icon(Icons.arrow_downward),
                                      ),
                                    ],
                                  ),
                          );
                        },
                      ),
                    ),
                  ),
                ),
              ),
        ),
      ],
    );
  }
}

class _Bascule extends StatelessWidget {
  const _Bascule({required this.cle, required this.libelle, required this.valeur, required this.actif, required this.onChanged});
  final String cle;
  final String libelle;
  final bool valeur;
  final bool actif;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Transform.scale(
        scale: 0.8,
        child: Switch(key: Key(cle), value: valeur, onChanged: actif ? onChanged : null),
      ),
      Text(libelle, style: const TextStyle(fontSize: 13)),
    ],
  );
}

class _TypeMotifChoisi extends Notifier<TypeMotif> {
  @override
  TypeMotif build() => TypeMotif.pause;
  void choisir(TypeMotif t) => state = t;
}

final _typeMotifProvider = NotifierProvider<_TypeMotifChoisi, TypeMotif>(_TypeMotifChoisi.new);

/// Paramètres → Motifs : listes proposées à l'ouvrier (pause), au contrôle (rejet),
/// au retour arrière et à l'annulation. Un motif désactivé reste dans l'historique.
class MotifsTab extends ConsumerStatefulWidget {
  const MotifsTab({super.key});

  @override
  ConsumerState<MotifsTab> createState() => _MotifsTabState();
}

class _MotifsTabState extends ConsumerState<MotifsTab> {
  final _nouveau = TextEditingController();

  @override
  void dispose() {
    _nouveau.dispose();
    super.dispose();
  }

  Future<void> _ajouter(TypeMotif type) async {
    final texte = _nouveau.text;
    await _tenter(context, () async {
      await ref.read(listesRepoProvider).ajouterMotif(type, texte, acteur: ref.read(acteurProvider));
      _nouveau.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final type = ref.watch(_typeMotifProvider);
    final modifiable = ref.watch(peutModifierReferentielProvider);
    final repo = ref.read(listesRepoProvider);
    final acteur = ref.watch(acteurProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BarreOnglet(
          aide: l.aideMotifs,
          actions: [
            SegmentedButton<TypeMotif>(
              segments: [
                for (final t in TypeMotif.values)
                  ButtonSegment(
                    value: t,
                    label: Text(l.typeMotif(t), key: Key('type-motif-${t.name}')),
                  ),
              ],
              selected: {type},
              onSelectionChanged: (s) => ref.read(_typeMotifProvider.notifier).choisir(s.first),
            ),
          ],
        ),
        Expanded(
          child: Align(
            alignment: AlignmentDirectional.topStart,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (modifiable)
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            key: const Key('nouveau-motif'),
                            controller: _nouveau,
                            decoration: InputDecoration(hintText: l.nouveauMotif, isDense: true),
                            onSubmitted: (_) => _ajouter(type),
                          ),
                        ),
                        const SizedBox(width: 8),
                        FilledButton(key: const Key('ajouter-motif'), onPressed: () => _ajouter(type), child: Text(l.actionAjouter)),
                      ],
                    ),
                  const SizedBox(height: 10),
                  Flexible(
                    child: ref
                        .watch(motifsProvider(type))
                        .when(
                          loading: () => const Center(child: CircularProgressIndicator()),
                          error: (e, _) => Bandeau.erreur(l.erreurInattendue('$e')),
                          data: (motifs) => motifs.isEmpty
                              ? Bandeau(l.aucunMotif)
                              : Card(
                                  child: ListView.separated(
                                    shrinkWrap: true,
                                    itemCount: motifs.length,
                                    separatorBuilder: (_, _) => const Divider(),
                                    itemBuilder: (context, i) {
                                      final m = motifs[i];
                                      final libelle = l.libelleMotif(m);
                                      return ListTile(
                                        key: Key('motif-${m.id}'),
                                        dense: true,
                                        title: Text(
                                          libelle,
                                          style: TextStyle(
                                            fontWeight: FontWeight.w600,
                                            color: m.actif ? AppColors.texte : AppColors.neutreTexte,
                                            decoration: m.actif ? null : TextDecoration.lineThrough,
                                          ),
                                        ),
                                        subtitle: m.actif ? null : Text(l.motifDesactive, style: const TextStyle(fontSize: 12)),
                                        trailing: !modifiable
                                            ? null
                                            : Row(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  IconButton(
                                                    tooltip: l.actionRenommer,
                                                    onPressed: () async {
                                                      final n = await demanderTexte(
                                                        context,
                                                        titre: l.renommerMotif,
                                                        initial: libelle,
                                                        libelle: l.libelle,
                                                        aide: m.code == null ? null : l.renommerMotifAide,
                                                      );
                                                      if (n != null && context.mounted) {
                                                        await _tenter(context, () => repo.renommerMotif(m.id, n, acteur: acteur));
                                                      }
                                                    },
                                                    icon: const Icon(Icons.edit_outlined),
                                                  ),
                                                  IconButton(
                                                    tooltip: m.actif ? l.actionDesactiver : l.actionReactiver,
                                                    onPressed: () => repo.definirMotifActif(m.id, !m.actif, acteur: acteur),
                                                    icon: Icon(m.actif ? Icons.visibility_off_outlined : Icons.visibility_outlined),
                                                  ),
                                                  IconButton(
                                                    tooltip: l.monter,
                                                    onPressed: i == 0
                                                        ? null
                                                        : () => _tenter(context, () => repo.deplacerMotif(m.id, -1, acteur: acteur)),
                                                    icon: const Icon(Icons.arrow_upward),
                                                  ),
                                                  IconButton(
                                                    tooltip: l.descendre,
                                                    onPressed: i == motifs.length - 1
                                                        ? null
                                                        : () => _tenter(context, () => repo.deplacerMotif(m.id, 1, acteur: acteur)),
                                                    icon: const Icon(Icons.arrow_downward),
                                                  ),
                                                ],
                                              ),
                                      );
                                    },
                                  ),
                                ),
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
