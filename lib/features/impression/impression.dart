import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../../data/repositories/atelier_repository.dart';
import '../../data/repositories/devis_repository.dart';
import '../../data/repositories/listes_repository.dart';
import '../../data/repositories/livraisons_repository.dart';
import '../../domain/permissions.dart';
import '../../l10n/l10n.dart';
import '../../providers.dart';
import '../commun/widgets.dart';
import 'documents_pdf.dart';

PolicesPdf? _polices;

Future<PolicesPdf> chargerPolicesPdf() async {
  Future<pw.Font> f(String nom) async => pw.Font.ttf(await rootBundle.load('assets/fonts/$nom.ttf'));
  return _polices ??= PolicesPdf(
    normal: await f('IBMPlexSans-Regular'),
    gras: await f('IBMPlexSans-Bold'),
    arabe: await f('IBMPlexSansArabic-Regular'),
    arabeGras: await f('IBMPlexSansArabic-Bold'),
  );
}

Future<DocumentsPdf> _documents(BuildContext context, WidgetRef ref) async {
  final l = context.l10n;
  return DocumentsPdf(l: l, polices: await chargerPolicesPdf(), atelier: await InfosAtelier.charger(ref.read(parametresRepoProvider)));
}

/// Imprime (aperçu + choix de l'imprimante) les fiches suiveuses et les note « non rendues ».
Future<void> imprimerFiches(BuildContext context, WidgetRef ref, List<TravailEnFile> travaux) async {
  if (travaux.isEmpty) return;
  final l = context.l10n;
  try {
    final docs = await _documents(context, ref);
    final motifs = await ref.read(listesRepoProvider).surveillerMotifs(TypeMotif.pause, inclureInactifs: false).first;
    if (!context.mounted) return;
    final octets = await docs.fichesSuiveuses(travaux, motifsPause: motifs, libelleMotif: l.libelleMotif);
    final imprime = await Printing.layoutPdf(onLayout: (_) async => octets, name: '${l.ficheSuiveuse} ${travaux.first.numero}');
    if (imprime) {
      await ref.read(atelierRepoProvider).enregistrerImpressions(travaux, acteur: ref.read(acteurProvider));
      if (context.mounted) afficherMessage(context, l.fichesImprimees(travaux.length));
    }
  } catch (e) {
    if (context.mounted) afficherMessage(context, l.erreurImpression('$e'), erreur: true);
  }
}

Future<void> imprimerBl(BuildContext context, WidgetRef ref, BonLivraison b) async {
  final l = context.l10n;
  try {
    final docs = await _documents(context, ref);
    final db = ref.read(databaseProvider);
    final client = await (db.select(db.clients)..where((c) => c.id.equals(b.livraison.clientId))).getSingle();
    final prix = ref.read(sessionProvider)?.permissions.a(Droit.voirPrix) ?? false;
    final octets = await docs.bonLivraison(b, client: client, avecPrix: prix);
    await Printing.layoutPdf(onLayout: (_) async => octets, name: b.livraison.numeroBl);
  } catch (e) {
    if (context.mounted) afficherMessage(context, l.erreurImpression('$e'), erreur: true);
  }
}

Future<void> imprimerDevis(BuildContext context, WidgetRef ref, DevisDetail d) async {
  final l = context.l10n;
  try {
    final docs = await _documents(context, ref);
    final db = ref.read(databaseProvider);
    final client = await (db.select(db.clients)..where((c) => c.id.equals(d.devis.clientId))).getSingle();
    final octets = await docs.devis(d, client: client);
    await Printing.layoutPdf(onLayout: (_) async => octets, name: d.devis.numero ?? 'devis');
  } catch (e) {
    if (context.mounted) afficherMessage(context, l.erreurImpression('$e'), erreur: true);
  }
}
