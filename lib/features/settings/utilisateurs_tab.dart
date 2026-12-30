import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../data/repositories/machines_repository.dart';
import '../../data/repositories/utilisateurs_repository.dart';
import '../../l10n/l10n.dart';
import '../../providers.dart';
import '../commun/erreurs.dart';
import '../commun/filtres.dart';
import '../commun/widgets.dart';
import 'machines_tab.dart';
import 'acces_dialog.dart';
import 'utilisateur_dialog.dart';

class _ArchivesNotifier extends Notifier<bool> {
  @override
  bool build() => false;
  void basculer() => state = !state;
}

class _RechercheUtilisateurs extends Notifier<String> {
  @override
  String build() => '';
  void changer(String t) => state = t;
}

final _rechercheUtilisateursProvider = NotifierProvider.autoDispose<_RechercheUtilisateurs, String>(_RechercheUtilisateurs.new);

final _afficherArchivesProvider = NotifierProvider<_ArchivesNotifier, bool>(_ArchivesNotifier.new);

/// Noms des machines de chaque ouvrier (affichés dans la liste).
final _machinesParOuvrierProvider = Provider<Map<String, List<String>>>((ref) {
  final m = <String, List<String>>{};
  for (final d in ref.watch(machinesActivesProvider).value ?? const <MachineDetail>[]) {
    for (final u in d.ouvriers) {
      (m[u.id] ??= []).add(d.machine.nom);
    }
  }
  return m;
});

final utilisateursListeProvider = StreamProvider<List<UtilisateurDetail>>((ref) {
  return ref.watch(utilisateursRepoProvider).surveiller(inclureArchives: ref.watch(_afficherArchivesProvider));
});

/// Paramètres → Utilisateurs (nombre illimité, archivage au lieu de suppression si historique).
class UtilisateursTab extends ConsumerWidget {
  const UtilisateursTab({super.key});

  Future<void> _ouvrir(BuildContext context, WidgetRef ref, [UtilisateurDetail? existant]) async {
    final nom = await showDialog<String>(
      context: context,
      builder: (_) => UtilisateurDialog(existant: existant),
    );
    if (nom != null && context.mounted) {
      afficherMessage(context, context.l10n.utilisateurEnregistre(nom));
      await ref.read(sessionProvider.notifier).rafraichir();
    }
  }

  Future<void> _retirer(BuildContext context, WidgetRef ref, UtilisateurDetail d) async {
    final l = context.l10n;
    final repo = ref.read(utilisateursRepoProvider);
    final acteur = ref.read(acteurProvider);
    final u = d.utilisateur;
    try {
      final archive = await repo.historique.utilisateurATravaille(u.id);
      if (!context.mounted || !await confirmerRetrait(context, u.nom, archive: archive)) return;
      final r = await repo.retirer(u.id, acteur: acteur);
      if (!context.mounted) return;
      afficherMessage(
        context,
        r == ResultatRetrait.supprime ? l.utilisateurSupprime(d.utilisateur.nom) : l.utilisateurArchive(d.utilisateur.nom),
        onAnnuler: () => repo.annulerRetrait(u, acteur: acteur),
      );
    } on UtilisateurException catch (e) {
      if (context.mounted) afficherMessage(context, messageErreurUtilisateur(l, e.erreur), erreur: true);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final modifiable = ref.watch(peutModifierParametresProvider);
    final archives = ref.watch(_afficherArchivesProvider);
    final recherche = ref.watch(_rechercheUtilisateursProvider);
    final liste = ref.watch(utilisateursListeProvider);
    final moi = ref.watch(sessionProvider)?.id;
    final machinesPar = ref.watch(_machinesParOuvrierProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 12,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            ChampRechercheListe(
              cleChamp: const Key('recherche-utilisateur'),
              aide: l.rechercheParametres,
              valeur: recherche,
              onChange: ref.read(_rechercheUtilisateursProvider.notifier).changer,
            ),
            FilledButton.icon(
              key: const Key('ajouter-utilisateur'),
              onPressed: modifiable ? () => _ouvrir(context, ref) : null,
              icon: const Icon(Icons.person_add_alt_1_outlined),
              label: Text(l.nouvelUtilisateur),
            ),
            FilterChip(
              label: Text(l.afficherArchives),
              selected: archives,
              onSelected: (_) => ref.read(_afficherArchivesProvider.notifier).basculer(),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Text(l.regleSuppression, style: const TextStyle(fontSize: 12, color: AppColors.texteSecondaire)),
        const SizedBox(height: 10),
        Expanded(
          child: liste.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Bandeau.erreur(l.erreurInattendue('$e')),
            data: (tous) {
              final users = [
                for (final d in tous)
                  if (correspond(recherche, [
                    d.utilisateur.nom,
                    d.utilisateur.fonction,
                    d.utilisateur.identifiant,
                    for (final r in d.roles) l.libelleRole(nom: r.nom, modele: r.modele),
                    ...?machinesPar[d.utilisateur.id],
                  ]))
                    d,
              ];
              if (users.isEmpty && tous.isNotEmpty) {
                return AucunResultat(onEffacer: () => ref.read(_rechercheUtilisateursProvider.notifier).changer(''));
              }
              return users.isEmpty
                  ? Bandeau(l.aucunUtilisateur)
                  : Card(
                      child: ListView.separated(
                        itemCount: users.length,
                        separatorBuilder: (_, _) => const Divider(),
                        itemBuilder: (context, i) {
                          final d = users[i];
                          final u = d.utilisateur;
                          return ListTile(
                            key: Key('utilisateur-${u.id}'),
                            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                            leading: CircleAvatar(
                              backgroundColor: u.actif ? AppColors.infoFond : AppColors.neutreFond,
                              child: Text(
                                initiales(u.nom),
                                style: TextStyle(color: u.actif ? AppColors.bleuNuit : AppColors.neutreTexte, fontWeight: FontWeight.w700),
                              ),
                            ),
                            title: Row(
                              children: [
                                Flexible(
                                  child: Text(u.nom, style: const TextStyle(fontWeight: FontWeight.w700)),
                                ),
                                if (u.fonction != null) ...[
                                  const SizedBox(width: 8),
                                  Flexible(
                                    child: Text(
                                      '· ${u.fonction}',
                                      style: const TextStyle(color: AppColors.texteSecondaire),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                            subtitle: Padding(
                              padding: const EdgeInsets.only(top: 6),
                              child: Wrap(
                                spacing: 6,
                                runSpacing: 6,
                                children: [
                                  for (final r in d.roles) Etiquette(l.libelleRole(nom: r.nom, modele: r.modele)),
                                  for (final m in machinesPar[u.id] ?? const <String>[])
                                    Etiquette(
                                      m,
                                      icone: Icons.precision_manufacturing_outlined,
                                      fond: AppColors.succesFond,
                                      couleur: AppColors.vert,
                                    ),
                                  if (d.aMotDePasse)
                                    Etiquette(
                                      '${l.connexionPc} · ${u.identifiant ?? ''}',
                                      fond: AppColors.neutreFond,
                                      couleur: AppColors.neutreTexte,
                                    ),
                                  if (d.aPin) Etiquette(l.connexionPin, fond: AppColors.neutreFond, couleur: AppColors.neutreTexte),
                                  Etiquette(l.nomLangue(u.langue), fond: AppColors.neutreFond, couleur: AppColors.neutreTexte),
                                  if (u.acces != null) Etiquette(l.accesRegle, icone: Icons.admin_panel_settings_outlined),
                                  if (!u.actif) Etiquette(l.etatArchive, fond: AppColors.alerteFond, couleur: AppColors.alerteTexte),
                                ],
                              ),
                            ),
                            trailing: !modifiable
                                ? null
                                : Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      if (u.actif) ...[
                                        IconButton(
                                          key: Key('acces-${u.id}'),
                                          tooltip: l.accesBouton,
                                          onPressed: () => AccesDialog.ouvrir(context, ref, d),
                                          icon: const Icon(Icons.admin_panel_settings_outlined),
                                        ),
                                        IconButton(
                                          tooltip: l.actionModifier,
                                          onPressed: () => _ouvrir(context, ref, d),
                                          icon: const Icon(Icons.edit_outlined),
                                        ),
                                        if (u.id != moi)
                                          IconButton(
                                            key: Key('retirer-${u.id}'),
                                            tooltip: '${l.actionArchiver} / ${l.actionSupprimer}',
                                            onPressed: () => _retirer(context, ref, d),
                                            icon: const Icon(Icons.person_remove_outlined, color: AppColors.rouge),
                                          ),
                                      ] else
                                        TextButton(
                                          onPressed: () async {
                                            await ref.read(utilisateursRepoProvider).reactiver(u.id, acteur: ref.read(acteurProvider));
                                            if (context.mounted) afficherMessage(context, l.utilisateurReactive(u.nom));
                                          },
                                          child: Text(l.actionReactiver),
                                        ),
                                    ],
                                  ),
                          );
                        },
                      ),
                    );
            },
          ),
        ),
      ],
    );
  }
}
