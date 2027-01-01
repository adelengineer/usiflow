import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../core/util/texte.dart';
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
  final _focusMdp = FocusNode();
  bool _enCours = false;
  bool _listeOuverte = false;
  bool _masquer = true;
  String? _erreur;

  @override
  void dispose() {
    _identifiant.dispose();
    _mdp.dispose();
    _focusMdp.dispose();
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

  /// Nom choisi dans la liste : il reste à taper son mot de passe. Un compte de démonstration
  /// s'ouvre directement, pour comparer ce que voit chaque rôle.
  void _choisir(Utilisateur u, {required bool demo}) {
    _identifiant.text = u.identifiant!;
    if (demo) {
      _mdp.text = DemoService.motDePasse;
      _connexion();
      return;
    }
    _mdp.clear();
    setState(() {
      _listeOuverte = false;
      _erreur = null;
    });
    _focusMdp.requestFocus();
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
    final comptes = ref.watch(comptesConnexionProvider).value ?? const <Utilisateur>[];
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
            if (comptes.isNotEmpty) ...[
              const SizedBox(height: 4),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton.icon(
                  key: const Key('login-liste'),
                  onPressed: _enCours ? null : () => setState(() => _listeOuverte = !_listeOuverte),
                  icon: Icon(_listeOuverte ? Icons.expand_less : Icons.expand_more),
                  label: Text(l.loginChoisirNom),
                ),
              ),
              if (_listeOuverte)
                _ListeComptes(comptes: comptes, demo: {for (final u in comptesDemo) u.id}, onChoisir: _enCours ? null : _choisir),
            ],
            const SizedBox(height: 14),
            TextField(
              key: const Key('login-mdp'),
              controller: _mdp,
              focusNode: _focusMdp,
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

/// Liste des comptes ajoutés par le responsable, fermée au départ. Recherche dès que la liste est longue.
class _ListeComptes extends StatefulWidget {
  const _ListeComptes({required this.comptes, required this.demo, required this.onChoisir});
  final List<Utilisateur> comptes;
  final Set<String> demo;
  final void Function(Utilisateur u, {required bool demo})? onChoisir;

  @override
  State<_ListeComptes> createState() => _ListeComptesState();
}

class _ListeComptesState extends State<_ListeComptes> {
  String _filtre = '';

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final f = normaliser(_filtre);
    final vus = [
      for (final u in widget.comptes)
        if (f.isEmpty || normaliser('${u.nom} ${u.fonction ?? ''} ${u.identifiant}').contains(f)) u,
    ];
    return Card(
      key: const Key('login-liste-comptes'),
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (widget.comptes.length > 7)
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 10, 10, 4),
              child: TextField(
                key: const Key('login-liste-recherche'),
                decoration: InputDecoration(hintText: l.loginChercherNom, prefixIcon: const Icon(Icons.search), isDense: true),
                onChanged: (v) => setState(() => _filtre = v),
              ),
            ),
          if (vus.isEmpty)
            Padding(padding: const EdgeInsets.all(16), child: Text(l.rechercheAucun))
          else
            ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 260),
              child: ListView(
                shrinkWrap: true,
                padding: EdgeInsets.zero,
                children: [
                  for (final u in vus)
                    Builder(
                      builder: (_) {
                        final demo = widget.demo.contains(u.id);
                        return ListTile(
                          key: Key(demo ? 'demo-compte-${u.identifiant}' : 'login-compte-${u.id}'),
                          dense: true,
                          leading: Icon(demo ? Icons.science_outlined : Icons.person_outline, color: AppColors.bleuAcier),
                          title: Text(u.nom, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                          subtitle: (u.fonction ?? '').isEmpty && !demo
                              ? null
                              : Text([if ((u.fonction ?? '').isNotEmpty) u.fonction!, if (demo) l.modeDemo].join(' · ')),
                          onTap: widget.onChoisir == null ? null : () => widget.onChoisir!(u, demo: demo),
                        );
                      },
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
