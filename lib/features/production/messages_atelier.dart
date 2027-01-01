import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../data/db/database.dart';
import '../../data/repositories/atelier_repository.dart';
import '../../data/repositories/notifications_repository.dart';
import '../../l10n/l10n.dart';
import '../../network/reconciliation.dart';
import '../../providers.dart';
import '../commun/widgets.dart';
import 'aller_a.dart';
import 'commun_production.dart';

/// Messages de l'atelier (téléphone ↔ bureau) : libellés, icônes et cartes communs.

final messagesOuvrierProvider = StreamProvider.family<List<NotificationDetail>, String>(
  (ref, id) => ref.watch(notificationsRepoProvider).surveillerOuvrier(id),
);
final messagesBureauProvider = StreamProvider<List<NotificationDetail>>((ref) => ref.watch(notificationsRepoProvider).surveillerBureau());
final dernierTermineProvider = StreamProvider.family<TravailEnFile?, String>(
  (ref, id) => ref.watch(atelierRepoProvider).surveillerDernierTermine(id),
);
final relevesPossiblesProvider = StreamProvider.family<List<TravailEnFile>, String>(
  (ref, id) => ref.watch(atelierRepoProvider).surveillerRelevesPossibles(id),
);
final premieresEnAttenteProvider = StreamProvider<List<TravailEnFile>>(
  (ref) => ref.watch(atelierRepoProvider).surveillerPremieresEnAttente(),
);
final controlesIntermediairesProvider = StreamProvider((ref) => ref.watch(fluxRepoProvider).surveillerControlesIntermediaires());
final pointagesAVerifierProvider = StreamProvider((ref) => ref.watch(atelierRepoProvider).surveillerAVerifier());

String libelleNotification(AppLocalizations l, String type) => switch (type) {
  TypeNotification.probleme => l.notifProbleme,
  TypeNotification.reponse => l.notifReponse,
  TypeNotification.planModifie => l.notifPlanModifie,
  TypeNotification.retrait => l.notifRetrait,
  TypeNotification.transfert => l.notifTransfert,
  TypeNotification.interruption => l.notifInterruption,
  TypeNotification.premiere => l.notifPremiere,
  TypeNotification.premiereValidee => l.notifPremiereValidee,
  TypeNotification.premiereRefusee => l.notifPremiereRefusee,
  TypeNotification.rebutMachine => l.notifRebutMachine,
  TypeNotification.commandeModifiee => l.notifCommandeModifiee,
  TypeNotification.bureauPause => l.notifBureauPause,
  TypeNotification.bureauFin => l.notifBureauFin,
  TypeNotification.conflitSynchro => l.notifConflitSynchro,
  _ => type,
};

/// Texte affiché d'un message : les conflits du Serveur sont des codes, traduits ici.
String? texteNotification(AppLocalizations l, NotificationAtelier n) {
  final t = n.texte;
  if (t != null && n.type == TypeNotification.rebutMachine) {
    // « 2 · motif » : dire de quoi il y en a 2.
    final m = RegExp(r'^(\d+)').firstMatch(t);
    return m == null ? t : t.replaceFirst(m[1]!, l.ratees(int.parse(m[1]!)));
  }
  if (t == null || n.type != TypeNotification.conflitSynchro) return t;
  final i = t.indexOf(':');
  final code = i < 0 ? t : t.substring(0, i);
  final args = i < 0 ? const <String>[] : t.substring(i + 1).split('|');
  return switch (code) {
    CodeConflit.travailSurRetiree => l.conflitTravailSurRetiree,
    CodeConflit.finAnnuleeRefusee => l.conflitFinAnnuleeRefusee,
    CodeConflit.finDoublon => l.conflitFinDoublon,
    CodeConflit.tropPercu when args.length == 2 => l.conflitTropPercu(args[1], args[0]),
    'depasse_precedente' when args.length == 3 => l.conflitDepassePrecedente(args[0], args[1], args[2]),
    'surplus' when args.length == 3 => l.conflitSurplus(args[0], args[1], args[2]),
    CodeConflit.droitsRefuses when args.length == 2 => l.conflitDroitsRefuses(args[1], switch (args[0]) {
      'paiement' => l.droitPaiement,
      'facture' => l.droitFacture,
      _ => l.droitPrix,
    }),
    _ => t,
  };
}

(IconData, Color, Color) styleNotification(String type) => switch (type) {
  TypeNotification.probleme => (Icons.report_problem_outlined, AppColors.rouge, AppColors.erreurFond),
  TypeNotification.premiereRefusee => (Icons.cancel_outlined, AppColors.rouge, AppColors.erreurFond),
  TypeNotification.conflitSynchro => (Icons.sync_problem, AppColors.rouge, AppColors.erreurFond),
  TypeNotification.rebutMachine => (Icons.delete_sweep_outlined, AppColors.orange, AppColors.alerteFond),
  TypeNotification.premiereValidee => (Icons.verified_outlined, AppColors.vert, AppColors.succesFond),
  TypeNotification.reponse => (Icons.mark_chat_read_outlined, AppColors.vert, AppColors.succesFond),
  TypeNotification.planModifie => (Icons.architecture, AppColors.bleuAcier, AppColors.infoFond),
  TypeNotification.premiere => (Icons.fact_check_outlined, AppColors.bleuAcier, AppColors.infoFond),
  _ => (Icons.notifications_active_outlined, AppColors.orange, AppColors.alerteFond),
};

/// Carte d'un message. [actions] : boutons à droite (J'ai vu, Répondre…).
class CarteMessage extends StatelessWidget {
  const CarteMessage({super.key, required this.m, this.actions = const [], this.grand = false});
  final NotificationDetail m;
  final List<Widget> actions;
  final bool grand;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final (icone, couleur, fond) = styleNotification(m.n.type);
    final h = DateFormat('dd/MM HH:mm', Localizations.localeOf(context).languageCode);
    final piece = m.numero == null ? null : '${m.numero} · ${m.designation ?? ''}';
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: fond, borderRadius: BorderRadius.circular(AppSizes.rayonCarte)),
      // Peu de place (volet étroit, téléphone) : les boutons passent sous le texte.
      child: LayoutBuilder(
        builder: (context, box) {
          final dessous = box.maxWidth < 560;
          final ligne = Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icone, color: couleur, size: grand ? 30 : 24),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      libelleNotification(l, m.n.type),
                      style: TextStyle(fontWeight: FontWeight.w800, color: couleur, fontSize: grand ? 17 : 14),
                    ),
                    if (piece != null)
                      Text(
                        piece,
                        style: TextStyle(fontWeight: FontWeight.w600, fontSize: grand ? 16 : 13),
                      ),
                    if ((m.n.texte ?? '').isNotEmpty) Text(texteNotification(l, m.n)!, style: TextStyle(fontSize: grand ? 16 : 13)),
                    if ((m.n.reponse ?? '').isNotEmpty)
                      Text('${l.reponseLabel} : ${m.n.reponse}', style: const TextStyle(fontStyle: FontStyle.italic)),
                    Text(
                      [if (m.auteur != null) m.auteur!, ltr(h.format(m.n.date.toLocal()))].join(' · '),
                      style: const TextStyle(fontSize: 12, color: AppColors.texteSecondaire),
                    ),
                  ],
                ),
              ),
              if (actions.isNotEmpty && !dessous) ...[const SizedBox(width: 8), Wrap(spacing: 6, runSpacing: 6, children: actions)],
            ],
          );
          if (!dessous || actions.isEmpty) return ligne;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ligne,
              const SizedBox(height: 6),
              Wrap(alignment: WrapAlignment.end, spacing: 6, runSpacing: 6, children: actions),
            ],
          );
        },
      ),
    );
  }
}

/// Bureau : liste des messages de l'atelier (problèmes ouverts, 1ères pièces, rebuts machine…).
class MessagesAtelierBureau extends ConsumerWidget {
  const MessagesAtelierBureau({super.key, this.compact = false});
  final bool compact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final messages = ref.watch(messagesBureauProvider).value ?? const <NotificationDetail>[];
    final repo = ref.read(notificationsRepoProvider);
    final acteur = ref.read(acteurProvider);
    if (messages.isEmpty) {
      return compact ? const SizedBox.shrink() : ListeVide(l.aucunMessage, icone: Icons.forum_outlined);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final m in messages)
          CarteMessage(
            key: Key('message-${m.n.id}'),
            m: m,
            actions: [
              if (m.n.pieceId != null) ...[BoutonAllerA(pieceId: m.n.pieceId!), BoutonFiche(pieceId: m.n.pieceId!)],
              if (m.n.type == TypeNotification.probleme)
                FilledButton.tonalIcon(
                  key: Key('repondre-${m.n.id}'),
                  onPressed: () async {
                    final r = await demanderTexte(context, titre: l.repondre, libelle: l.reponseLabel);
                    if (r == null || !context.mounted) return;
                    await executer(
                      context,
                      () => repo.repondre(m.n.id, reponse: r, acteur: acteur),
                      succes: l.reponseEnvoyee,
                    );
                  },
                  icon: const Icon(Icons.reply),
                  label: Text(l.repondre),
                ),
              TextButton(
                key: Key('vu-${m.n.id}'),
                onPressed: () => m.n.type == TypeNotification.probleme
                    ? executer(context, () => repo.repondre(m.n.id, reponse: '', acteur: acteur))
                    : executer(context, () => repo.marquerLu(m.n.id, acteur: acteur)),
                child: Text(l.marquerVu),
              ),
            ],
          ),
      ],
    );
  }
}
