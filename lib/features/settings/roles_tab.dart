import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../data/repositories/roles_repository.dart';
import '../../domain/etapes.dart';
import '../../domain/permissions.dart';
import '../../l10n/l10n.dart';
import '../../providers.dart';
import '../commun/widgets.dart';
import 'utilisateur_dialog.dart';

final rolesUsageProvider = StreamProvider<List<RoleAvecUsage>>((ref) => ref.watch(rolesRepoProvider).surveillerRoles());

class _RoleChoisiNotifier extends Notifier<String?> {
  @override
  String? build() => null;
  void choisir(String? id) => state = id;
}

final _roleChoisiProvider = NotifierProvider<_RoleChoisiNotifier, String?>(_RoleChoisiNotifier.new);

/// Paramètres → Rôles : modèles de base + rôles à nom libre, droits par cases à cocher.
class RolesTab extends ConsumerWidget {
  const RolesTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final roles = ref.watch(rolesUsageProvider).value ?? const [];
    final choisiId = ref.watch(_roleChoisiProvider) ?? (roles.isEmpty ? null : roles.first.role.id);
    final choisi = roles.where((r) => r.role.id == choisiId).firstOrNull;
    final modifiable = ref.watch(peutModifierParametresProvider);

    final liste = Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Text(l.rolesAide, style: const TextStyle(fontSize: 12, color: AppColors.texteSecondaire)),
          ),
          const Divider(),
          Expanded(
            child: ListView(
              children: [
                for (final r in roles)
                  ListTile(
                    key: Key('role-${r.role.modele ?? r.role.id}'),
                    selected: r.role.id == choisiId,
                    selectedTileColor: AppColors.infoFond,
                    onTap: () => ref.read(_roleChoisiProvider.notifier).choisir(r.role.id),
                    leading: Icon(r.role.systeme ? Icons.shield_outlined : Icons.badge_outlined, color: AppColors.bleuAcier),
                    title: Text(
                      l.libelleRole(nom: r.role.nom, modele: r.role.modele),
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text(l.roleUtilisePar(r.utilisateursActifs)),
                    trailing: r.role.modele == null
                        ? Etiquette(l.rolePersonnalise, fond: AppColors.alerteFond, couleur: AppColors.alerteTexte)
                        : null,
                  ),
              ],
            ),
          ),
          if (modifiable) ...[const Divider(), _NouveauRole()],
        ],
      ),
    );

    return LayoutBuilder(
      builder: (context, c) {
        final editeur = choisi == null
            ? const SizedBox.shrink()
            : _EditeurRole(key: ValueKey(choisi.role.id), role: choisi, modifiable: modifiable);
        if (c.maxWidth < 820) {
          return ListView(
            children: [
              SizedBox(height: 360, child: liste),
              const SizedBox(height: 12),
              editeur,
            ],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(width: 320, child: liste),
            const SizedBox(width: 16),
            Expanded(child: SingleChildScrollView(child: editeur)),
          ],
        );
      },
    );
  }
}

class _NouveauRole extends ConsumerStatefulWidget {
  @override
  ConsumerState<_NouveauRole> createState() => _NouveauRoleState();
}

class _NouveauRoleState extends ConsumerState<_NouveauRole> {
  final _nom = TextEditingController();

  @override
  void dispose() {
    _nom.dispose();
    super.dispose();
  }

  Future<void> _creer() async {
    if (_nom.text.trim().isEmpty) return;
    final id = await ref.read(rolesRepoProvider).creer(nom: _nom.text, permissions: Permissions.vide, acteur: ref.read(acteurProvider));
    _nom.clear();
    ref.read(_roleChoisiProvider.notifier).choisir(id);
    ref.invalidate(rolesActifsProvider);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              key: const Key('nouveau-role-nom'),
              controller: _nom,
              onSubmitted: (_) => _creer(),
              decoration: InputDecoration(hintText: l.nouveauRole, isDense: true),
            ),
          ),
          const SizedBox(width: 8),
          FilledButton(key: const Key('nouveau-role-creer'), onPressed: _creer, child: Text(l.creerRole)),
        ],
      ),
    );
  }
}

class _EditeurRole extends ConsumerStatefulWidget {
  const _EditeurRole({super.key, required this.role, required this.modifiable});
  final RoleAvecUsage role;
  final bool modifiable;

  @override
  ConsumerState<_EditeurRole> createState() => _EditeurRoleState();
}

class _EditeurRoleState extends ConsumerState<_EditeurRole> {
  late final _nom = TextEditingController(text: widget.role.role.nom ?? '');
  late Permissions _p = widget.role.role.systeme ? Permissions.tout : widget.role.permissions;

  bool get _verrouille => widget.role.role.systeme || !widget.modifiable;

  @override
  void dispose() {
    _nom.dispose();
    super.dispose();
  }

  Future<void> _enregistrer() async {
    final l = context.l10n;
    await ref
        .read(rolesRepoProvider)
        .modifier(roleId: widget.role.role.id, nom: _nom.text, permissions: _p, acteur: ref.read(acteurProvider));
    ref.invalidate(rolesActifsProvider);
    await ref.read(sessionProvider.notifier).rafraichir();
    if (mounted) afficherMessage(context, l.roleEnregistre);
  }

  Future<void> _supprimer() async {
    final l = context.l10n;
    final repo = ref.read(rolesRepoProvider);
    final acteur = ref.read(acteurProvider);
    final id = widget.role.role.id;
    final nom = l.libelleRole(nom: widget.role.role.nom, modele: widget.role.role.modele);
    if (!await confirmerDanger(context, titre: l.retirerTitre(nom), texte: l.retirerSupprime, bouton: l.actionSupprimer)) return;
    final r = await repo.supprimer(roleId: id, acteur: acteur);
    if (!mounted) return;
    final container = ProviderScope.containerOf(context);
    void annuler() => repo.reactiver(id, acteur: acteur).then((_) => container.invalidate(rolesActifsProvider));
    switch (r) {
      case ResultatSuppressionRole.supprime:
        afficherMessage(context, l.roleSupprime, onAnnuler: annuler);
        ref.read(_roleChoisiProvider.notifier).choisir(null);
      case ResultatSuppressionRole.archive:
        afficherMessage(context, l.roleArchive, onAnnuler: annuler);
        ref.read(_roleChoisiProvider.notifier).choisir(null);
      case ResultatSuppressionRole.encoreUtilise || ResultatSuppressionRole.systeme:
        afficherMessage(context, l.roleUtiliseImpossible, erreur: true);
    }
    ref.invalidate(rolesActifsProvider);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final r = widget.role.role;
    Widget caseCochee(bool v, ValueChanged<bool> f, {Key? key}) =>
        Checkbox(key: key, value: v, onChanged: _verrouille ? null : (x) => setState(() => f(x ?? false)));

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              key: const Key('role-nom'),
              controller: _nom,
              enabled: widget.modifiable,
              decoration: InputDecoration(
                labelText: l.nomRole,
                hintText: l.libelleRole(nom: null, modele: r.modele),
              ),
            ),
            const SizedBox(height: 12),
            if (r.systeme) ...[Bandeau(l.roleSysteme, icone: Icons.shield_outlined), const SizedBox(height: 12)],
            // Matrice étapes × (voir, confirmer)
            Table(
              columnWidths: const {0: FlexColumnWidth(), 1: FixedColumnWidth(120), 2: FixedColumnWidth(140)},
              defaultVerticalAlignment: TableCellVerticalAlignment.middle,
              children: [
                TableRow(
                  decoration: const BoxDecoration(
                    border: Border(bottom: BorderSide(color: AppColors.bordure)),
                  ),
                  children: [const SizedBox(), _Entete(l.etapesVisibles), _Entete(l.etapesConfirmables)],
                ),
                for (final e in EtapeCode.values)
                  TableRow(
                    children: [
                      Padding(padding: const EdgeInsets.symmetric(vertical: 4), child: Text(l.etape(e))),
                      Center(
                        child: caseCochee(_p.voit(e), (v) {
                          final s = {..._p.etapesVisibles};
                          v ? s.add(e) : s.remove(e);
                          _p = _p.copyWith(etapesVisibles: s);
                        }, key: Key('voir-${e.name}')),
                      ),
                      Center(
                        child: caseCochee(_p.confirme(e), (v) {
                          final s = {..._p.etapesConfirmables};
                          v ? s.add(e) : s.remove(e);
                          _p = _p.copyWith(etapesConfirmables: s);
                        }, key: Key('confirmer-${e.name}')),
                      ),
                    ],
                  ),
              ],
            ),
            const SizedBox(height: 16),
            Text(l.droitsGlobaux, style: const TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                for (final d in Droit.values.where((d) => d != Droit.admin || r.systeme))
                  FilterChip(
                    key: Key('droit-${d.name}'),
                    label: Text(l.droit(d)),
                    selected: _p.a(d),
                    onSelected: _verrouille
                        ? null
                        : (v) => setState(() {
                            final s = {..._p.droits};
                            v ? s.add(d) : s.remove(d);
                            _p = _p.copyWith(droits: s);
                          }),
                  ),
              ],
            ),
            if (widget.modifiable) ...[
              const SizedBox(height: 18),
              Row(
                children: [
                  if (!r.systeme)
                    TextButton.icon(
                      onPressed: _supprimer,
                      style: TextButton.styleFrom(foregroundColor: AppColors.rouge),
                      icon: const Icon(Icons.delete_outline),
                      label: Text(l.actionSupprimer),
                    ),
                  const Spacer(),
                  FilledButton(key: const Key('role-enregistrer'), onPressed: _enregistrer, child: Text(l.actionEnregistrer)),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Entete extends StatelessWidget {
  const _Entete(this.texte);
  final String texte;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Text(
      texte,
      textAlign: TextAlign.center,
      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.texteSecondaire),
    ),
  );
}
