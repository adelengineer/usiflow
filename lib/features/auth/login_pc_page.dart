import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../device/config_appareil.dart';
import '../../data/db/database.dart';
import '../../domain/services/auth_service.dart';
import '../../domain/services/demo_service.dart';
import '../../l10n/l10n.dart';
import '../../providers.dart';
import '../assistance/rapport_dialog.dart' show BoutonRapport;
import '../commun/widgets.dart';
import 'recuperation_dialog.dart';

final _nomAtelierProvider = StreamProvider<String?>((ref) => ref.watch(parametresRepoProvider).surveiller<String>('nom_atelier'));

/// Connexion sur PC : identifiant + mot de passe.
class LoginPcPage extends ConsumerStatefulWidget {
  const LoginPcPage({super.key});

  @override
  ConsumerState<LoginPcPage> createState() => _LoginPcPageState();
}

class _LoginPcPageState extends ConsumerState<LoginPcPage> {
  final _identifiant = TextEditingController();
  final _mdp = TextEditingController();
  bool _enCours = false;
  bool _masquer = true;
  String? _erreur;

  @override
  void dispose() {
    _identifiant.dispose();
    _mdp.dispose();
    super.dispose();
  }

  Future<void> _connexion() async {
    if (_identifiant.text.trim().isEmpty || _mdp.text.isEmpty) return;
    setState(() {
      _enCours = true;
      _erreur = null;
    });
    final l = context.l10n;
    final r = await ref
        .read(authServiceProvider)
        .connexionMotDePasse(_identifiant.text, _mdp.text, appareilId: ref.read(configAppareilProvider).appareilId);
    if (!mounted) return;
    switch (r) {
      case ConnexionReussie(:final session):
        ref.read(sessionProvider.notifier).ouvrir(session);
      case ConnexionRefusee():
        setState(() => _erreur = l.erreurIdentifiants);
      case CompteVerrouille(:final minutesRestantes):
        setState(() => _erreur = l.erreurVerrouille(minutesRestantes));
      case CompteArchive():
        setState(() => _erreur = l.erreurCompteArchive);
    }
    _mdp.clear();
    setState(() => _enCours = false);
  }

  /// Démo : ouvrir un compte de démonstration d'un clic, pour comparer ce que voit chaque rôle.
  Future<void> _ouvrirDemo(Utilisateur u) {
    _identifiant.text = u.identifiant!;
    _mdp.text = DemoService.motDePasse;
    return _connexion();
  }

  Future<void> _motDePasseOublie() async {
    final l = context.l10n;
    final service = ref.read(recuperationServiceProvider);
    if (service == null) {
      setState(() => _erreur = l.recuperationPosteClient);
      return;
    }
    final identifiant = await ouvrirRecuperation(context, service);
    if (identifiant == null || !mounted) return;
    _identifiant.text = identifiant;
    _mdp.clear();
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.recuperationReussie(identifiant))));
    setState(() => _erreur = null);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final config = ref.watch(configAppareilProvider);
    final atelier = ref.watch(_nomAtelierProvider).value;
    final comptesDemo = ref.watch(comptesDemoProvider).value ?? const <Utilisateur>[];
    final large = MediaQuery.sizeOf(context).width >= 900;

    final formulaire = ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 400),
      child: AutofillGroup(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (!large) ...[const Center(child: EnteteMarque()), const SizedBox(height: 24)],
            Text(
              l.connexionTitre,
              style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w700, color: AppColors.bleuNuit),
            ),
            if (atelier != null && atelier.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(atelier, style: const TextStyle(color: AppColors.texteSecondaire)),
              ),
            const SizedBox(height: 24),
            TextField(
              key: const Key('login-identifiant'),
              controller: _identifiant,
              autofocus: true,
              autofillHints: const [AutofillHints.username],
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(labelText: l.identifiant, prefixIcon: const Icon(Icons.person_outline)),
            ),
            const SizedBox(height: 14),
            TextField(
              key: const Key('login-mdp'),
              controller: _mdp,
              obscureText: _masquer,
              autofillHints: const [AutofillHints.password],
              onSubmitted: (_) => _connexion(),
              decoration: InputDecoration(
                labelText: l.motDePasse,
                prefixIcon: const Icon(Icons.lock_outline),
                suffixIcon: IconButton(
                  tooltip: context.l10n.afficherMotDePasse,
                  onPressed: () => setState(() => _masquer = !_masquer),
                  icon: Icon(_masquer ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                ),
              ),
            ),
            if (_erreur != null) ...[const SizedBox(height: 14), Bandeau.erreur(_erreur!)],
            const SizedBox(height: 22),
            FilledButton(
              key: const Key('login-valider'),
              onPressed: _enCours ? null : _connexion,
              child: _enCours
                  ? const SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                  : Text(l.seConnecter),
            ),
            const SizedBox(height: 6),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: TextButton(
                key: const Key('login-oublie'),
                onPressed: _enCours ? null : _motDePasseOublie,
                child: Text(l.motDePasseOublie),
              ),
            ),
            if (comptesDemo.isNotEmpty) ...[
              const SizedBox(height: 4),
              Container(
                key: const Key('login-demo'),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: AppColors.infoFond, borderRadius: BorderRadius.circular(AppSizes.rayonCarte)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l.demoComptesTitre,
                      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.bleuNuit),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final u in comptesDemo)
                          ActionChip(
                            key: Key('demo-compte-${u.identifiant}'),
                            tooltip: '${u.nom} · ${u.identifiant}',
                            label: Text(u.fonction ?? u.nom),
                            onPressed: _enCours ? null : () => _ouvrirDemo(u),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 8),
            Center(
              child: SelecteurLangue(
                actuelle: config.langue ?? 'fr',
                onChoisir: (c) => ref.read(configAppareilProvider.notifier).definirLangue(c),
              ),
            ),
            const SizedBox(height: 8),
            const Center(child: BoutonRapport()),
          ],
        ),
      ),
    );

    return Scaffold(
      body: Row(
        children: [
          if (large)
            Container(
              width: 420,
              color: AppColors.bleuNuit,
              padding: const EdgeInsets.all(40),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const EnteteMarque(sombre: true),
                  const Spacer(),
                  Text(
                    atelier ?? '',
                    style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w700, height: 1.2),
                  ),
                  const SizedBox(height: 12),
                  Container(width: 48, height: 4, color: AppColors.ambre),
                  const SizedBox(height: 12),
                  Text(
                    config.mode == ModeAppareil.serveur ? l.modeServeur : l.modePosteClient,
                    style: const TextStyle(color: AppColors.navTexte),
                  ),
                  const Spacer(),
                  Text('v$versionApplication', style: const TextStyle(color: AppColors.navTexte, fontSize: 12)),
                ],
              ),
            ),
          Expanded(
            child: Center(
              child: SingleChildScrollView(padding: const EdgeInsets.all(32), child: formulaire),
            ),
          ),
        ],
      ),
    );
  }
}
