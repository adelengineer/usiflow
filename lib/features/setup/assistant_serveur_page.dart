import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/config/app_config.dart';
import '../../core/security/hachage.dart';
import '../../data/repositories/historique_repository.dart';
import '../../data/repositories/utilisateurs_repository.dart';
import '../../domain/services/auth_service.dart';
import '../../l10n/l10n.dart';
import '../../providers.dart';
import '../commun/erreurs.dart';
import '../commun/widgets.dart';
import '../commun/saisie_nombres.dart';

/// Premier démarrage du Serveur : nom de l'atelier + compte du responsable.
class AssistantServeurPage extends ConsumerStatefulWidget {
  const AssistantServeurPage({super.key});

  @override
  ConsumerState<AssistantServeurPage> createState() => _AssistantServeurPageState();
}

class _AssistantServeurPageState extends ConsumerState<AssistantServeurPage> {
  final _form = GlobalKey<FormState>();
  final _atelier = TextEditingController();
  final _nom = TextEditingController();
  final _identifiant = TextEditingController();
  final _mdp = TextEditingController();
  final _mdp2 = TextEditingController();
  final _pin = TextEditingController();
  bool _enCours = false;
  String? _erreur;

  @override
  void dispose() {
    for (final c in [_atelier, _nom, _identifiant, _mdp, _mdp2, _pin]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _creer() async {
    if (!_form.currentState!.validate()) return;
    setState(() {
      _enCours = true;
      _erreur = null;
    });
    final l = context.l10n;
    try {
      final config = ref.read(configAppareilProvider);
      final acteur = Acteur(appareilId: config.appareilId);
      await ref.read(parametresRepoProvider).ecrire('nom_atelier', _atelier.text.trim(), appareilId: config.appareilId);
      final roleAdmin = await ref.read(rolesRepoProvider).roleSysteme();
      final id = await ref
          .read(utilisateursRepoProvider)
          .creer(
            SaisieUtilisateur(
              nom: _nom.text,
              identifiant: _identifiant.text,
              motDePasse: _mdp.text,
              pin: _pin.text.isEmpty ? null : _pin.text,
              langue: config.langue ?? 'fr',
              roleIds: {roleAdmin!.id},
            ),
            acteur: acteur,
          );
      final r = await ref.read(authServiceProvider).connexionMotDePasse(_identifiant.text, _mdp.text, appareilId: config.appareilId);
      if (r is ConnexionReussie) ref.read(sessionProvider.notifier).ouvrir(r.session);
      assert(id.isNotEmpty);
      ref.read(adminExisteProvider.notifier).confirmer();
    } on UtilisateurException catch (e) {
      setState(() => _erreur = messageErreurUtilisateur(l, e.erreur));
    } finally {
      if (mounted) setState(() => _enCours = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    String? requis(String? v) => (v == null || v.trim().isEmpty) ? l.champObligatoire : null;
    return PageCentree(
      actions: SelecteurLangue(
        actuelle: ref.watch(configAppareilProvider).langue ?? 'fr',
        onChoisir: (c) => ref.read(configAppareilProvider.notifier).definirLangue(c),
      ),
      child: Form(
        key: _form,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TitrePage(l.assistantTitre, sousTitre: l.assistantSousTitre),
            const SizedBox(height: 20),
            _Section(
              titre: l.assistantAtelier,
              children: [
                TextFormField(
                  key: const Key('assistant-atelier'),
                  controller: _atelier,
                  decoration: InputDecoration(labelText: '${l.nomAtelier} *'),
                  validator: requis,
                  textInputAction: TextInputAction.next,
                ),
              ],
            ),
            const SizedBox(height: 16),
            _Section(
              titre: l.assistantResponsable,
              children: [
                TextFormField(
                  key: const Key('assistant-nom'),
                  controller: _nom,
                  decoration: InputDecoration(labelText: '${l.nomComplet} *'),
                  validator: requis,
                ),
                TextFormField(
                  key: const Key('assistant-identifiant'),
                  controller: _identifiant,
                  decoration: InputDecoration(labelText: '${l.identifiant} *'),
                  validator: requis,
                ),
                TextFormField(
                  key: const Key('assistant-mdp'),
                  controller: _mdp,
                  obscureText: true,
                  decoration: InputDecoration(labelText: '${l.motDePasse} *'),
                  validator: (v) =>
                      ReglesSecrets.motDePasseValide(v ?? '') ? null : l.erreurMotDePasseCourt(AppConfig.longueurMinMotDePasse),
                ),
                TextFormField(
                  key: const Key('assistant-mdp2'),
                  controller: _mdp2,
                  obscureText: true,
                  decoration: InputDecoration(labelText: '${l.motDePasseConfirmation} *'),
                  validator: (v) => v == _mdp.text ? null : l.erreurMotsDePasseDifferents,
                ),
                TextFormField(
                  key: const Key('assistant-pin'),
                  controller: _pin,
                  obscureText: true,
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    const ChiffresLatins(),
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(AppConfig.longueurPin),
                  ],
                  decoration: InputDecoration(labelText: '${l.pin(AppConfig.longueurPin)} (${l.optionnel})'),
                  validator: (v) => (v == null || v.isEmpty || ReglesSecrets.pinValide(v)) ? null : l.erreurPin(AppConfig.longueurPin),
                ),
              ],
            ),
            if (_erreur != null) ...[const SizedBox(height: 12), Bandeau.erreur(_erreur!)],
            const SizedBox(height: 20),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: FilledButton.icon(
                key: const Key('assistant-creer'),
                onPressed: _enCours ? null : _creer,
                icon: _enCours
                    ? const SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                    : const Icon(Icons.check),
                label: Text(l.assistantCreer),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.titre, required this.children});
  final String titre;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(titre, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 12),
          for (final (i, c) in children.indexed) ...[if (i > 0) const SizedBox(height: 12), c],
        ],
      ),
    ),
  );
}
