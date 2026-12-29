import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:material_ui/material_ui.dart';

import '../../core/diagnostic/controle_sante.dart';
import '../../core/theme/app_theme.dart';
import '../../l10n/l10n.dart';
import '../../providers.dart';
import '../production/commun_production.dart' show ltr;
import '../settings/rappel_copie.dart' show AlerteSauvegarde;
import 'assistance_providers.dart';
import 'rapport_dialog.dart';

/// 850 Mo, 12,4 Go (isolé : lisible aussi dans une phrase arabe).
String tailleLisible(int octets) {
  final mo = octets / 1024 / 1024;
  return ltr(mo < 1024 ? '${mo.round()} Mo' : '${(mo / 1024).toStringAsFixed(1).replaceAll('.', ',')} Go');
}

/// Message d'alerte du contrôle de santé (court, long), ou null si tout va bien.
(String, String)? messageSante(AppLocalizations l, ResultatSante? r, {required bool serveur}) {
  if (r == null) return null;
  if (r.baseIntacte == false) return (l.santeBaseKoCourt, serveur ? l.santeBaseKo : l.santeBaseKoClient);
  if (r.niveauEspace != NiveauSante.bon) return (l.santeEspaceCourt, l.santeEspaceFaible(tailleLisible(r.libreMinimum!)));
  return null;
}

/// La fenêtre « base endommagée » s'ouvre toute seule une fois par démarrage.
final _dejaMontreProvider = Provider<List<bool>>((ref) => [false]);

/// Barre du haut du PC : base endommagée ou disque presque plein. Rien si tout va bien.
/// Visible par tous les comptes ; un appui explique quoi faire.
class AlerteSante extends ConsumerStatefulWidget {
  const AlerteSante({super.key});

  @override
  ConsumerState<AlerteSante> createState() => _AlerteSanteState();
}

class _AlerteSanteState extends ConsumerState<AlerteSante> {
  void _expliquer((String, String) m, bool danger) => showDialog<void>(
    context: context,
    builder: (c) => AlertDialog(
      key: const Key('sante-dialogue'),
      icon: Icon(Icons.warning_amber_rounded, color: danger ? AppColors.rouge : AppColors.orange, size: 36),
      title: Text(m.$1),
      content: SizedBox(width: 440, child: Text(m.$2)),
      actions: [
        TextButton(
          onPressed: () {
            Navigator.of(c).pop();
            ouvrirRapport(context, ref);
          },
          child: Text(c.l10n.rapportBouton),
        ),
        FilledButton(onPressed: () => Navigator.of(c).pop(), child: Text(c.l10n.actionFermer)),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final r = ref.watch(santeProvider).value;
    final m = messageSante(context.l10n, r, serveur: ref.watch(estServeurProvider));
    if (r == null || m == null) return const SizedBox.shrink();
    final danger = r.niveau == NiveauSante.danger;
    final montre = ref.read(_dejaMontreProvider);
    if (r.baseIntacte == false && !montre.first) {
      montre[0] = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _expliquer(m, true);
      });
    }
    final couleur = danger ? AppColors.rouge : AppColors.orange;
    return Padding(
      padding: const EdgeInsetsDirectional.only(end: 10),
      child: Tooltip(
        message: m.$2,
        child: ActionChip(
          key: const Key('alerte-sante'),
          backgroundColor: danger ? AppColors.erreurFond : AppColors.alerteFond,
          side: BorderSide(color: couleur.withValues(alpha: 0.5)),
          avatar: Icon(r.baseIntacte == false ? Icons.report_gmailerrorred : Icons.storage, color: couleur, size: 18),
          label: Text(
            m.$1,
            style: TextStyle(color: danger ? AppColors.rouge : AppColors.alerteTexte, fontWeight: FontWeight.w600),
          ),
          onPressed: () => _expliquer(m, danger),
        ),
      ),
    );
  }
}

/// Paramètres → Santé et assistance.
class SanteTab extends ConsumerWidget {
  const SanteTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final sante = ref.watch(santeProvider);
    final r = sante.value;
    final format = DateFormat.yMMMd(Localizations.localeOf(context).languageCode).add_Hm();
    return ListView(
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(l.santeTitre, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                    ),
                    OutlinedButton.icon(
                      key: const Key('sante-refaire'),
                      onPressed: sante.isLoading
                          ? null
                          : () {
                              ref.invalidate(sauvegardesListeProvider);
                              ref.read(santeProvider.notifier).refaire();
                            },
                      icon: const Icon(Icons.refresh),
                      label: Text(sante.isLoading ? l.santeEnCours : l.santeRefaire),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(l.santeAide, style: const TextStyle(fontSize: 12, color: AppColors.texteSecondaire)),
                const SizedBox(height: 8),
                if (r == null)
                  Text(sante.isLoading ? l.santeEnCours : l.santeBaseInconnue)
                else ...[
                  _Ligne(
                    cle: 'base',
                    titre: l.santeBase,
                    niveau: r.baseIntacte == null ? NiveauSante.attention : r.niveauBase,
                    texte: switch (r.baseIntacte) {
                      true => '${l.santeBaseOk} · ${tailleLisible(r.tailleBase)}',
                      false => ref.watch(estServeurProvider) ? l.santeBaseKo : l.santeBaseKoClient,
                      null => l.santeBaseInconnue,
                    },
                  ),
                  _Ligne(
                    cle: 'espace',
                    titre: l.santeEspace,
                    niveau: r.niveauEspace,
                    texte: switch (r.libreMinimum) {
                      null => l.santeEspaceInconnu,
                      final o when r.niveauEspace == NiveauSante.bon => l.santeEspaceLibre(tailleLisible(o)),
                      final o => l.santeEspaceFaible(tailleLisible(o)),
                    },
                  ),
                ],
                if (ref.watch(sauvegardeServiceProvider).value != null) _ligneSauvegarde(l, ref, format),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l.rapportTitre, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                const SizedBox(height: 4),
                Text(l.rapportCarteAide, style: const TextStyle(fontSize: 12, color: AppColors.texteSecondaire)),
                const SizedBox(height: 12),
                FilledButton.icon(
                  key: const Key('rapport-erreur'),
                  onPressed: () => ouvrirRapport(context, ref),
                  icon: const Icon(Icons.support_agent),
                  label: Text(l.rapportBouton),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _ligneSauvegarde(AppLocalizations l, WidgetRef ref, DateFormat format) {
    final derniere = ref.watch(sauvegardesListeProvider).value?.firstOrNull;
    final echec = ref.watch(echecSauvegardeProvider) != null;
    final ancienne =
        derniere != null && ref.read(horlogeProvider).maintenant().toLocal().difference(derniere.date) > AlerteSauvegarde.delaiAlerte;
    return _Ligne(
      cle: 'sauvegarde',
      titre: l.santeSauvegarde,
      niveau: echec || ancienne ? NiveauSante.danger : (derniere == null ? NiveauSante.attention : NiveauSante.bon),
      texte: [
        if (derniere != null) format.format(derniere.date) else if (!echec) l.santeSauvegardeAucune,
        if (echec) l.sauvegardeEchouee else if (ancienne) l.sauvegardeAncienne,
      ].join('\n'),
    );
  }
}

class _Ligne extends StatelessWidget {
  const _Ligne({required this.cle, required this.titre, required this.texte, required this.niveau});
  final String cle;
  final String titre;
  final String texte;
  final NiveauSante niveau;

  @override
  Widget build(BuildContext context) => ListTile(
    key: Key('sante-$cle-${niveau.name}'),
    contentPadding: EdgeInsets.zero,
    leading: switch (niveau) {
      NiveauSante.bon => const Icon(Icons.check_circle, color: AppColors.vert),
      NiveauSante.attention => const Icon(Icons.warning_amber_rounded, color: AppColors.orange),
      NiveauSante.danger => const Icon(Icons.error, color: AppColors.rouge),
    },
    title: Text(titre, style: const TextStyle(fontWeight: FontWeight.w600)),
    subtitle: Text(texte),
  );
}
