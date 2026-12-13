import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../../core/util/horloge.dart';
import '../../data/db/database.dart';
import '../../data/repositories/atelier_repository.dart';
import '../../data/repositories/devis_repository.dart';
import '../../data/repositories/listes_repository.dart';
import '../../data/repositories/livraisons_repository.dart';
import '../../data/repositories/parametres_repository.dart';
import '../../data/repositories/rapport_repository.dart';
import '../../domain/permissions.dart';
import '../../l10n/l10n.dart';
import '../../providers.dart';
import '../commun/widgets.dart';
import 'documents_pdf.dart';
import 'modele_impression.dart';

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

/// Langue d'impression du document : celle du modèle, sinon celle de l'utilisateur.
AppLocalizations localisationDocument(AppLocalizations utilisateur, ModeleImpression m) => switch (m.langue) {
      LangueDocument.utilisateur => utilisateur,
      LangueDocument.fr => lookupAppLocalizations(const Locale('fr')),
      LangueDocument.ar => lookupAppLocalizations(const Locale('ar')),
      LangueDocument.en => lookupAppLocalizations(const Locale('en')),
    };

/// Générateur de PDF avec les réglages d'impression de l'atelier (Paramètres → Impression).
Future<DocumentsPdf> documentsPdf(ParametresRepository parametres, AppLocalizations l, TypeDocument type) async {
  final reglages = await ModelesImpressionRepository(parametres).charger();
  return DocumentsPdf(
    l: localisationDocument(l, reglages.modele(type)),
    polices: await chargerPolicesPdf(),
    atelier: await InfosAtelier.charger(parametres),
    reglages: reglages,
  );
}

Future<DocumentsPdf> _documents(BuildContext context, WidgetRef ref, TypeDocument type) =>
    documentsPdf(ref.read(parametresRepoProvider), context.l10n, type);

/// Imprime (aperçu + choix de l'imprimante) les fiches suiveuses et les note « non rendues ».
Future<void> imprimerFiches(BuildContext context, WidgetRef ref, List<TravailEnFile> travaux) async {
  if (travaux.isEmpty) return;
  final l = context.l10n;
  try {
    final docs = await _documents(context, ref, TypeDocument.ficheSuiveuse);
    final motifs = await ref.read(listesRepoProvider).surveillerMotifs(TypeMotif.pause, inclureInactifs: false).first;
    if (!context.mounted) return;
    final octets = await docs.fichesSuiveuses(travaux, motifsPause: motifs, libelleMotif: docs.l.libelleMotif);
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
    final docs = await _documents(context, ref, TypeDocument.bonLivraison);
    final db = ref.read(databaseProvider);
    final client = await (db.select(db.clients)..where((c) => c.id.equals(b.livraison.clientId))).getSingle();
    final prix = ref.read(sessionProvider)?.permissions.a(Droit.voirPrix) ?? false;
    final octets = await docs.bonLivraison(b, client: client, avecPrix: prix);
    await Printing.layoutPdf(onLayout: (_) async => octets, name: b.livraison.numeroBl);
  } catch (e) {
    if (context.mounted) afficherMessage(context, l.erreurImpression('$e'), erreur: true);
  }
}

Future<void> imprimerFacture(BuildContext context, WidgetRef ref, Facture f, BonLivraison b) async {
  final l = context.l10n;
  try {
    final docs = await _documents(context, ref, TypeDocument.facture);
    final db = ref.read(databaseProvider);
    final client = await (db.select(db.clients)..where((c) => c.id.equals(f.clientId))).getSingle();
    final octets = await docs.facture(f, b, client: client);
    await Printing.layoutPdf(onLayout: (_) async => octets, name: f.numero);
  } catch (e) {
    if (context.mounted) afficherMessage(context, l.erreurImpression('$e'), erreur: true);
  }
}

Future<void> imprimerDevis(BuildContext context, WidgetRef ref, DevisDetail d) async {
  final l = context.l10n;
  try {
    final docs = await _documents(context, ref, TypeDocument.devis);
    final db = ref.read(databaseProvider);
    final client = await (db.select(db.clients)..where((c) => c.id.equals(d.devis.clientId))).getSingle();
    final octets = await docs.devis(d, client: client);
    await Printing.layoutPdf(onLayout: (_) async => octets, name: d.devis.numero ?? 'devis');
  } catch (e) {
    if (context.mounted) afficherMessage(context, l.erreurImpression('$e'), erreur: true);
  }
}

/// PDF du rapport de la semaine qui contient [jour] (sans écran : utilisé aussi
/// par l'enregistrement automatique du lundi).
Future<Uint8List> pdfRapportSemaine({
  required AppDatabase db,
  required ParametresRepository parametres,
  required AppLocalizations l,
  required DateTime jour,
  Horloge? horloge,
}) async {
  final r = await RapportRepository(db, horloge: horloge).semaine(jour);
  final docs = await documentsPdf(parametres, l, TypeDocument.rapport);
  final ld = docs.l;
  return docs.rapportSemaine(r, libelleMotif: (m) => m == null ? ld.motifInconnu : ld.libelleMotif(m));
}

/// Enregistre le rapport dans `<dossier des données>/Rapports/` et renvoie le chemin.
Future<String> enregistrerRapportSemaine(Directory dossierExport, DateTime lundiSemaine, Uint8List octets) async {
  final d = Directory('${dossierExport.path}${Platform.pathSeparator}Rapports');
  await d.create(recursive: true);
  final nom = 'Rapport semaine ${lundiSemaine.year}-${lundiSemaine.month.toString().padLeft(2, '0')}-${lundiSemaine.day.toString().padLeft(2, '0')}.pdf';
  final f = File('${d.path}${Platform.pathSeparator}$nom');
  final tmp = File('${f.path}.tmp');
  await tmp.writeAsBytes(octets, flush: true);
  await tmp.rename(f.path);
  return f.path;
}

/// Aperçu / impression du rapport de la semaine, et copie dans le dossier des données.
Future<void> imprimerRapportSemaine(BuildContext context, WidgetRef ref, DateTime jour) async {
  final l = context.l10n;
  try {
    final octets = await pdfRapportSemaine(
      db: ref.read(databaseProvider),
      parametres: ref.read(parametresRepoProvider),
      l: l,
      jour: jour,
      horloge: ref.read(horlogeProvider),
    );
    final dossier = await ref.read(dossierExportProvider.future);
    if (dossier != null) {
      try {
        final chemin = await enregistrerRapportSemaine(dossier, RapportRepository.lundi(jour), octets);
        if (context.mounted) afficherMessage(context, l.rapportEnregistre(chemin));
      } on FileSystemException catch (_) {
        // Dossier indisponible : l'aperçu s'ouvre quand même.
      }
    }
    await Printing.layoutPdf(onLayout: (_) async => octets, name: l.rapportSemaineTitre);
  } catch (e) {
    if (context.mounted) afficherMessage(context, l.erreurImpression('$e'), erreur: true);
  }
}
