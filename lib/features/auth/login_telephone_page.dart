import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/config/app_config.dart';
import '../../core/theme/app_theme.dart';
import '../../data/db/database.dart';
import '../../domain/services/auth_service.dart';
import '../../domain/services/demo_service.dart';
import '../../l10n/l10n.dart';
import '../../network/client_serveur.dart';
import '../../providers.dart';
import '../assistance/rapport_dialog.dart' show BoutonRapport;
import '../commun/bandeau_reseau.dart';
import '../commun/widgets.dart';

/// Utilisateurs proposés (ouvriers avec PIN, puis personnes du bureau), rafraîchis à chaque synchronisation.
final utilisateursPinProvider = FutureProvider<List<Utilisateur>>((ref) async {
  ref.watch(etatSynchroProvider);
  final repo = ref.watch(utilisateursRepoProvider);
  return [...await repo.avecPin(), ...await repo.bureauSansPinLocal()]..sort((a, b) => a.nom.toLowerCase().compareTo(b.nom.toLowerCase()));
});

/// Connexion téléphone : carte du nom, puis PIN sur un grand clavier (§ 5, mains sales / gants).
class LoginTelephonePage extends ConsumerStatefulWidget {
  const LoginTelephonePage({super.key});

  @override
  ConsumerState<LoginTelephonePage> createState() => _LoginTelephonePageState();
}

class _LoginTelephonePageState extends ConsumerState<LoginTelephonePage> {
  Utilisateur? _choisi;
  String _pin = '';
  String? _erreur;
  bool _enCours = false;

  /// Compte de démonstration : même PIN pour tous, ouvert d'un toucher.
  void _choisir(Utilisateur u) {
    final demo = u.appareilOrigine == DemoService.appareil;
    setState(() {
      _choisi = u;
      _pin = demo ? DemoService.pinOuvriers : '';
    });
    if (demo) _valider();
  }

  void _taper(String c) {
    if (_enCours || _pin.length >= AppConfig.longueurPin) return;
    HapticFeedback.lightImpact();
    setState(() {
      _pin += c;
      _erreur = null;
    });
    if (_pin.length == AppConfig.longueurPin) _valider();
  }

  Future<void> _valider() async {
    final u = _choisi;
    if (u == null || _pin.length != AppConfig.longueurPin) return;
    setState(() => _enCours = true);
    final l = context.l10n;
    final config = ref.read(configAppareilProvider);
    final pin = _pin;
    final secrets = ref.read(secretsBureauProvider);
    final ResultatConnexion r;
    if (u.pinHash != null) {
      r = await ref.read(authServiceProvider).connexionPin(u.id, pin, appareilId: config.appareilId);
      secrets.session = null;
    } else {
      // Compte du bureau : son PIN n'est pas sur ce téléphone, c'est le Serveur qui vérifie.
      final res = await _parServeur(u, pin);
      if (!mounted) return;
      if (res == null) {
        setState(() {
          _pin = '';
          _enCours = false;
        });
        return;
      }
      r = res;
    }
    if (!mounted) return;
    switch (r) {
      case ConnexionReussie(:final session):
        await ref.read(configAppareilProvider.notifier).memoriserUtilisateur(u.id);
        secrets.pin = pin;
        ref.read(sessionProvider.notifier).ouvrir(session);
        return;
      case ConnexionRefusee(:final essaisRestants):
        HapticFeedback.heavyImpact();
        _erreur = essaisRestants == null ? l.erreurIdentifiants : l.erreurPinIncorrect(essaisRestants);
      case CompteVerrouille(:final minutesRestantes):
        _erreur = l.erreurVerrouille(minutesRestantes);
      case CompteArchive():
        _erreur = l.erreurCompteArchive;
    }
    setState(() {
      _pin = '';
      _enCours = false;
    });
  }

  /// PIN vérifié par le Serveur ; null : [_erreur] dit pourquoi ce n'est pas possible.
  Future<ResultatConnexion?> _parServeur(Utilisateur u, String pin) async {
    final l = context.l10n;
    final c = ref.read(configAppareilProvider);
    if (c.hoteServeur == null || c.jeton == null) {
      _erreur = l.telConnexionPc;
      return null;
    }
    try {
      final r = await ref.read(ouvrirBureauProvider)(u.id, pin);
      switch (r['etat']) {
        case 'ok':
          ref.read(secretsBureauProvider).session = r['jeton'] as String?;
          return ConnexionReussie(Session(utilisateur: u, permissions: await ref.read(rolesRepoProvider).permissionsDe(u.id)));
        case 'refuse':
          return ConnexionRefusee(essaisRestants: r['restants'] as int?);
        case 'verrouille':
          final now = DateTime.now();
          return CompteVerrouille(now.add(Duration(minutes: r['minutes'] as int)), now);
        case 'archive':
          return const CompteArchive();
        default:
          _erreur = l.telPinAbsent;
      }
    } on ReseauException catch (e) {
      _erreur = e.erreur == ErreurReseau.injoignable ? l.telConnexionPc : l.telMiseAJourPc;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final config = ref.watch(configAppareilProvider);
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const BandeauReseau(),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: Row(
                children: [
                  if (_choisi != null)
                    TextButton.icon(
                      onPressed: () => setState(() {
                        _choisi = null;
                        _pin = '';
                        _erreur = null;
                      }),
                      icon: const BackButtonIcon(),
                      label: Text(l.actionRetour),
                    )
                  else
                    const TuileLogo(taille: 34),
                  const Spacer(),
                  SelecteurLangue(
                    actuelle: config.langue ?? 'fr',
                    onChoisir: (c) => ref.read(configAppareilProvider.notifier).definirLangue(c),
                  ),
                ],
              ),
            ),
            Expanded(child: _choisi == null ? _listeUtilisateurs(context) : _clavierPin(context)),
          ],
        ),
      ),
    );
  }

  Widget _listeUtilisateurs(BuildContext context) {
    final l = context.l10n;
    final dernier = ref.watch(configAppareilProvider).dernierUtilisateurId;
    final users = ref.watch(utilisateursPinProvider);
    return users.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text(l.erreurInattendue('$e'))),
      data: (liste) {
        final tries = [...liste]..sort((a, b) => (b.id == dernier ? 1 : 0) - (a.id == dernier ? 1 : 0));
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              l.quiEtesVous,
              style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w700, color: AppColors.bleuNuit),
            ),
            const SizedBox(height: 16),
            if (tries.isEmpty) Bandeau(l.aucunUtilisateurPin),
            for (final u in tries) ...[
              _CarteNom(utilisateur: u, dernier: u.id == dernier, onTap: () => _choisir(u)),
              const SizedBox(height: 10),
            ],
            const Align(child: BoutonRapport()),
          ],
        );
      },
    );
  }

  Widget _clavierPin(BuildContext context) {
    final l = context.l10n;
    final u = _choisi!;
    Widget touche(String label, {VoidCallback? onTap, Color? fond, Color? texte, Key? key}) => Padding(
      padding: const EdgeInsets.all(6),
      child: SizedBox(
        height: AppSizes.touchePin,
        child: FilledButton(
          key: key,
          onPressed: _enCours ? null : onTap,
          style: FilledButton.styleFrom(
            backgroundColor: fond ?? Colors.white,
            foregroundColor: texte ?? AppColors.bleuNuit,
            side: const BorderSide(color: AppColors.bordure),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppSizes.rayonCarte)),
            textStyle: Theme.of(context).textTheme.labelLarge!.copyWith(fontSize: 28, fontWeight: FontWeight.w700),
          ),
          // Jamais coupé sur 2 lignes (« Effacer » sur petit écran) : réduit si besoin.
          child: FittedBox(fit: BoxFit.scaleDown, child: Text(label, maxLines: 1)),
        ),
      ),
    );
    return LayoutBuilder(
      builder: (context, c) {
        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 34,
                    backgroundColor: AppColors.bleuAcier,
                    child: Text(
                      initiales(u.nom),
                      style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w700),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    u.nom,
                    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: AppColors.bleuNuit),
                  ),
                  const SizedBox(height: 6),
                  Text(l.codePin, style: const TextStyle(color: AppColors.texteSecondaire)),
                  const SizedBox(height: 14),
                  // Points du PIN : toujours de gauche à droite, même en arabe.
                  Directionality(
                    textDirection: TextDirection.ltr,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        for (var i = 0; i < AppConfig.longueurPin; i++)
                          Container(
                            margin: const EdgeInsets.symmetric(horizontal: 8),
                            width: 20,
                            height: 20,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: i < _pin.length ? AppColors.bleuNuit : Colors.transparent,
                              border: Border.all(color: AppColors.bleuNuit, width: 2),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(height: 48, child: _erreur == null ? null : Bandeau.erreur(_erreur!)),
                  const SizedBox(height: 8),
                  Directionality(
                    textDirection: TextDirection.ltr,
                    child: Column(
                      children: [
                        for (final ligne in const [
                          ['1', '2', '3'],
                          ['4', '5', '6'],
                          ['7', '8', '9'],
                        ])
                          Row(
                            children: [
                              for (final ch in ligne)
                                Expanded(
                                  child: touche(ch, key: Key('pin-$ch'), onTap: () => _taper(ch)),
                                ),
                            ],
                          ),
                        Row(
                          children: [
                            Expanded(
                              child: touche(
                                l.effacer,
                                fond: AppColors.neutreFond,
                                onTap: () => setState(() => _pin = _pin.isEmpty ? '' : _pin.substring(0, _pin.length - 1)),
                              ),
                            ),
                            Expanded(
                              child: touche('0', key: const Key('pin-0'), onTap: () => _taper('0')),
                            ),
                            Expanded(
                              child: touche(l.ok, fond: AppColors.vert, texte: Colors.white, onTap: _valider),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _CarteNom extends StatelessWidget {
  const _CarteNom({required this.utilisateur, required this.dernier, required this.onTap});
  final Utilisateur utilisateur;
  final bool dernier;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.white,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppSizes.rayonCarte),
      side: BorderSide(color: dernier ? AppColors.bleuAcier : AppColors.bordure, width: dernier ? 2 : 1),
    ),
    child: InkWell(
      key: Key('carte-${utilisateur.id}'),
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppSizes.rayonCarte),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            CircleAvatar(
              radius: 26,
              backgroundColor: AppColors.infoFond,
              child: Text(
                initiales(utilisateur.nom),
                style: const TextStyle(color: AppColors.bleuNuit, fontWeight: FontWeight.w700, fontSize: 18),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    utilisateur.nom,
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.bleuNuit),
                  ),
                  if (utilisateur.fonction != null) Text(utilisateur.fonction!, style: const TextStyle(color: AppColors.texteSecondaire)),
                ],
              ),
            ),
            if (dernier) Etiquette(context.l10n.dernier),
          ],
        ),
      ),
    ),
  );
}
