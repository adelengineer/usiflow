import 'dart:async';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:printing/printing.dart';

import '../../core/theme/app_theme.dart';
import '../../data/db/database.dart';
import '../../data/repositories/listes_repository.dart';
import '../../l10n/l10n.dart';
import '../../providers.dart';
import '../commun/widgets.dart';
import '../impression/documents_pdf.dart';
import '../impression/exemples_impression.dart';
import '../impression/impression.dart';
import '../impression/modele_impression.dart';

/// Paramètres → Impression : chaque atelier règle ses documents imprimés (logo, cachet,
/// couleur, textes, colonnes, papier, langue) avec un aperçu en direct sur un exemple.
class ImpressionTab extends ConsumerStatefulWidget {
  const ImpressionTab({super.key});

  @override
  ConsumerState<ImpressionTab> createState() => _ImpressionTabState();
}

class _ImpressionTabState extends ConsumerState<ImpressionTab> {
  ReglagesImpression? _reglages;
  final Map<TypeDocument, ModeleImpression> _modeles = {};
  final Set<TypeDocument> _modifies = {};
  bool _imagesModifiees = false;
  TypeDocument _type = TypeDocument.facture;
  int _version = 0;
  Timer? _attente;
  final _titre = TextEditingController();
  final _entete = TextEditingController();
  final _pied = TextEditingController();
  final _mentions = TextEditingController();
  final _hex = TextEditingController();
  Uint8List? _logo;
  Uint8List? _cachet;
  List<Motif> _motifs = const [];
  double? _tva;
  InfosAtelier? _infos;

  ModelesImpressionRepository get _repo => ModelesImpressionRepository(ref.read(parametresRepoProvider));
  ModeleImpression get _m => _modeles[_type] ?? ModeleImpression.parDefaut(_type);

  /// Aperçu PDF réel désactivé sous `flutter test` (pas de moteur de rendu PDF natif).
  static final _sousTest = Platform.environment.containsKey('FLUTTER_TEST');

  @override
  void initState() {
    super.initState();
    _charger();
  }

  Future<void> _charger() async {
    final r = await _repo.charger();
    if (!mounted) return;
    setState(() {
      _reglages = r;
      _modeles
        ..clear()
        ..addAll(r.modeles);
      _logo = r.logo;
      _cachet = r.cachet;
      _modifies.clear();
      _imagesModifiees = false;
      _remplirChamps();
    });
    // Détails de l'exemple (légende des motifs, taux de TVA) : l'aperçu se met à jour ensuite.
    final tva = await ref.read(encaissementsRepoProvider).tauxTva();
    final infos = await InfosAtelier.charger(ref.read(parametresRepoProvider));
    final motifs = await ref.read(listesRepoProvider).motifs(TypeMotif.pause, inclureInactifs: false);
    if (!mounted) return;
    _motifs = motifs;
    _tva = tva;
    setState(() => _infos = infos);
    _rafraichir(immediat: true);
  }

  @override
  void dispose() {
    _attente?.cancel();
    for (final c in [_titre, _entete, _pied, _mentions, _hex]) {
      c.dispose();
    }
    super.dispose();
  }

  void _remplirChamps() {
    _titre.text = _m.titre ?? '';
    _entete.text = _m.texteEntete ?? '';
    _pied.text = _m.piedPage ?? '';
    _mentions.text = _m.mentions ?? '';
    _hex.text = _hexDe(_m.couleur);
  }

  static String _hexDe(int c) => '#${(c & 0xFFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase()}';

  void _changer(ModeleImpression m, {bool immediat = false}) {
    setState(() {
      _modeles[_type] = m;
      _modifies.add(_type);
    });
    _rafraichir(immediat: immediat);
  }

  /// Aperçu recalculé 400 ms après la dernière frappe.
  void _rafraichir({bool immediat = false}) {
    _attente?.cancel();
    if (immediat) {
      setState(() => _version++);
    } else {
      _attente = Timer(const Duration(milliseconds: 400), () {
        if (mounted) setState(() => _version++);
      });
    }
  }

  ReglagesImpression get _courants => ReglagesImpression(modeles: Map.of(_modeles), logo: _logo, cachet: _cachet);

  Future<Uint8List> _apercu() async {
    final l = context.l10n;
    final parametres = ref.read(parametresRepoProvider);
    final r = _courants;
    final docs = DocumentsPdf(
      l: localisationDocument(l, r.modele(_type)),
      polices: await chargerPolicesPdf(),
      atelier: await InfosAtelier.charger(parametres),
      reglages: r,
    );
    return ExemplesImpression(ref.read(horlogeProvider).maintenant()).pdf(docs, _type, motifsPause: _motifs, tvaPct: _tva);
  }

  Future<void> _enregistrer() async {
    final l = context.l10n;
    final app = ref.read(configAppareilProvider).appareilId;
    try {
      for (final t in _modifies) {
        await _repo.ecrire(_modeles[t] ?? ModeleImpression.parDefaut(t), appareilId: app);
      }
      if (_imagesModifiees) {
        await _repo.ecrireImage(ModelesImpressionRepository.cleLogo, _logo, appareilId: app);
        await _repo.ecrireImage(ModelesImpressionRepository.cleCachet, _cachet, appareilId: app);
      }
      setState(() {
        _modifies.clear();
        _imagesModifiees = false;
      });
      if (mounted) afficherMessage(context, l.enregistre);
    } on Object catch (e) {
      if (mounted) afficherMessage(context, l.erreurInattendue('$e'), erreur: true);
    }
  }

  Future<void> _reinitialiser() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(c.l10n.impReinitialiserTitre),
        content: Text(c.l10n.impReinitialiserAide),
        actions: [
          TextButton(onPressed: () => Navigator.of(c).pop(false), child: Text(c.l10n.actionAnnuler)),
          FilledButton(
            key: const Key('impression-reinitialiser-ok'),
            onPressed: () => Navigator.of(c).pop(true),
            child: Text(c.l10n.impReinitialiser),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    _changer(ModeleImpression.parDefaut(_type), immediat: true);
    setState(_remplirChamps);
  }

  Future<void> _choisirImage({required bool logo}) async {
    final l = context.l10n;
    final f = await FilePicker.pickFile(
      dialogTitle: logo ? l.impLogo : l.impCachet,
      type: FileType.custom,
      allowedExtensions: const ['png', 'jpg', 'jpeg'],
    );
    if (f == null || !mounted) return;
    final octets = await f.xFile.readAsBytes();
    if (!mounted) return;
    if (octets.length > ModelesImpressionRepository.tailleMaxImage) {
      afficherMessage(context, l.impImageTropLourde(ModelesImpressionRepository.tailleMaxImage ~/ 1024), erreur: true);
      return;
    }
    if (imagePdf(octets) == null) {
      afficherMessage(context, l.impImageIllisible, erreur: true);
      return;
    }
    setState(() {
      if (logo) {
        _logo = octets;
      } else {
        _cachet = octets;
      }
      _imagesModifiees = true;
    });
    _rafraichir(immediat: true);
  }

  void _retirerImage({required bool logo}) {
    setState(() {
      if (logo) {
        _logo = null;
      } else {
        _cachet = null;
      }
      _imagesModifiees = true;
    });
    _rafraichir(immediat: true);
  }

  Future<void> _imprimerExemple() async {
    final l = context.l10n;
    try {
      final octets = await _apercu();
      if (mounted) await apercuPdf(context, octets, l.impExemple);
    } on Object catch (e) {
      if (mounted) afficherMessage(context, l.erreurImpression('$e'), erreur: true);
    }
  }

  String _nomDocument(TypeDocument t) {
    final l = context.l10n;
    return switch (t) {
      TypeDocument.facture => l.factureTitre,
      TypeDocument.bonLivraison => l.bonLivraison,
      TypeDocument.devis => l.devisTitre,
      TypeDocument.ficheSuiveuse => l.ficheSuiveuse,
      TypeDocument.rapport => l.rapportSemaineTitre,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    if (_reglages == null) return const Center(child: CircularProgressIndicator());
    final modifiable = ref.watch(peutModifierParametresProvider);
    final large = MediaQuery.sizeOf(context).width >= 1100;
    final formulaire = _formulaire(context, modifiable);
    final apercu = _blocApercu(context);
    final enAttente = _modifies.isNotEmpty || _imagesModifiees;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            for (final t in TypeDocument.values)
              ChoiceChip(
                key: Key('impression-doc-${t.name}'),
                label: Text(_nomDocument(t)),
                selected: _type == t,
                onSelected: (_) {
                  setState(() {
                    _type = t;
                    _remplirChamps();
                  });
                  _rafraichir(immediat: true);
                },
              ),
            const SizedBox(width: 12),
            if (modifiable) ...[
              FilledButton.icon(
                key: const Key('impression-enregistrer'),
                onPressed: enAttente ? _enregistrer : null,
                icon: const Icon(Icons.save_outlined),
                label: Text(l.actionEnregistrer),
              ),
              OutlinedButton.icon(
                key: const Key('impression-reinitialiser'),
                onPressed: _reinitialiser,
                icon: const Icon(Icons.restart_alt),
                label: Text(l.impReinitialiser),
              ),
            ],
            OutlinedButton.icon(
              key: const Key('impression-exemple'),
              onPressed: _imprimerExemple,
              icon: const Icon(Icons.print_outlined),
              label: Text(l.impImprimerExemple),
            ),
            if (enAttente)
              Text(
                l.impNonEnregistre,
                style: const TextStyle(color: AppColors.orange, fontWeight: FontWeight.w600),
              ),
          ],
        ),
        const SizedBox(height: 12),
        Expanded(
          child: large
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(width: 470, child: formulaire),
                    const SizedBox(width: 16),
                    Expanded(child: apercu),
                  ],
                )
              : ListView(
                  children: [
                    SizedBox(height: 900, child: formulaire),
                    const SizedBox(height: 16),
                    SizedBox(height: 700, child: apercu),
                  ],
                ),
        ),
      ],
    );
  }

  Widget _blocApercu(BuildContext context) {
    final l = context.l10n;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            color: AppColors.neutreFond,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            child: Text(l.impApercuExemple, style: const TextStyle(fontSize: 12, color: AppColors.neutreTexte)),
          ),
          Expanded(
            child: _sousTest
                ? Center(key: const Key('impression-apercu'), child: Text('${_nomDocument(_type)} · v$_version'))
                : PdfPreview(
                    key: ValueKey('impression-apercu-$_type-$_version'),
                    build: (_) => _apercu(),
                    useActions: false,
                    canChangePageFormat: false,
                    canChangeOrientation: false,
                    canDebug: false,
                    allowSharing: false,
                    allowPrinting: false,
                    dynamicLayout: false,
                    maxPageWidth: 640,
                  ),
          ),
        ],
      ),
    );
  }

  Widget _formulaire(BuildContext context, bool modifiable) {
    final l = context.l10n;
    final m = _m;
    final t = _type;
    final colonnes = m.colonnesCompletes;
    final obligatoires = ModeleImpression.colonnesObligatoires(t);
    Widget titreSection(String s) => Padding(
      padding: const EdgeInsets.only(top: 18, bottom: 6),
      child: Text(
        s,
        style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.bleuNuit),
      ),
    );
    Widget interrupteur(String cle, String libelle, bool valeur, ModeleImpression Function(bool) appliquer) => SwitchListTile(
      key: Key('impression-$cle'),
      dense: true,
      contentPadding: EdgeInsets.zero,
      title: Text(libelle),
      value: valeur,
      onChanged: modifiable ? (v) => _changer(appliquer(v), immediat: true) : null,
    );
    Widget champ(
      String cle,
      TextEditingController c,
      String libelle,
      ModeleImpression Function(String) appliquer, {
      String? aide,
      int lignes = 1,
    }) => Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: TextField(
        key: Key('impression-$cle'),
        controller: c,
        enabled: modifiable,
        minLines: lignes,
        maxLines: lignes == 1 ? 1 : lignes + 3,
        decoration: InputDecoration(labelText: libelle, helperText: aide, helperMaxLines: 2, alignLabelWithHint: lignes > 1),
        onChanged: (v) => _changer(appliquer(v)),
      ),
    );
    final documentAvecClient = t == TypeDocument.facture || t == TypeDocument.bonLivraison || t == TypeDocument.devis;

    // Coordonnées officielles manquantes (Paramètres → Entreprise).
    final manquantes = <String>[
      if (_infos != null && documentAvecClient)
        for (final (cle, nom) in [
          ('nom_atelier', l.nomAtelier),
          ('adresse_atelier', l.adresse),
          ('nif', 'NIF'),
          ('nis', 'NIS'),
          ('rc', 'RC'),
          ('article_imposition', 'AI'),
          if (t == TypeDocument.facture) ('rib', 'RIB'),
        ])
          if (_infos!.valeurs[cle] == null) nom,
    ];
    return ListView(
      key: const Key('impression-formulaire'),
      padding: const EdgeInsetsDirectional.only(end: 8),
      children: [
        if (manquantes.isNotEmpty) ...[Bandeau.alerte(l.impInfosManquantes(manquantes.join(', '))), const SizedBox(height: 8)],
        if (t == TypeDocument.facture && _infos != null && _tva == null) ...[Bandeau(l.impTvaNonReglee), const SizedBox(height: 8)],
        // ---------------------------------------------------------------- Images communes
        titreSection(l.impImagesCommunes),
        Text(l.impImagesAide, style: const TextStyle(fontSize: 12, color: AppColors.texteSecondaire)),
        const SizedBox(height: 8),
        _ligneImage(context, cle: 'logo', libelle: l.impLogo, octets: _logo, modifiable: modifiable, logo: true),
        const SizedBox(height: 8),
        _ligneImage(context, cle: 'cachet', libelle: l.impCachet, octets: _cachet, modifiable: modifiable, logo: false),

        // ---------------------------------------------------------------- Apparence
        titreSection(l.impApparence),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final c in ModeleImpression.couleursProposees)
              InkWell(
                key: Key('impression-couleur-${_hexDe(c).substring(1)}'),
                customBorder: const CircleBorder(),
                onTap: modifiable
                    ? () {
                        _hex.text = _hexDe(c);
                        _changer(m.copie(couleur: c), immediat: true);
                      }
                    : null,
                child: Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    color: Color(c),
                    shape: BoxShape.circle,
                    border: Border.all(color: m.couleur == c ? AppColors.ambre : Colors.white, width: 3),
                    boxShadow: const [BoxShadow(color: Color(0x22000000), blurRadius: 2)],
                  ),
                ),
              ),
            SizedBox(
              width: 120,
              child: TextField(
                key: const Key('impression-couleur-hex'),
                controller: _hex,
                enabled: modifiable,
                inputFormatters: [FilteringTextInputFormatter.allow(RegExp('[#0-9a-fA-F]')), LengthLimitingTextInputFormatter(7)],
                decoration: InputDecoration(labelText: l.impCouleur, isDense: true),
                onChanged: (v) {
                  final h = v.replaceAll('#', '');
                  if (h.length == 6) {
                    final n = int.tryParse(h, radix: 16);
                    if (n != null) _changer(m.copie(couleur: 0xFF000000 | n));
                  }
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Text(l.impTaille, style: const TextStyle(fontSize: 12, color: AppColors.texteSecondaire)),
        const SizedBox(height: 4),
        SegmentedButton<TaillePolice>(
          key: const Key('impression-taille'),
          segments: [
            ButtonSegment(value: TaillePolice.petite, label: Text(l.impTaillePetite)),
            ButtonSegment(value: TaillePolice.normale, label: Text(l.impTailleNormale)),
            ButtonSegment(value: TaillePolice.grande, label: Text(l.impTailleGrande)),
          ],
          selected: {m.taille},
          onSelectionChanged: modifiable ? (s) => _changer(m.copie(taille: s.first), immediat: true) : null,
        ),
        interrupteur('logo-afficher', l.impAfficherLogo, m.logo, (v) => m.copie(logo: v)),
        if (m.logo) ...[
          SegmentedButton<PositionLogo>(
            key: const Key('impression-position-logo'),
            segments: [
              ButtonSegment(value: PositionLogo.debut, label: Text(l.impPositionDebut)),
              ButtonSegment(value: PositionLogo.centre, label: Text(l.impPositionCentre)),
              ButtonSegment(value: PositionLogo.fin, label: Text(l.impPositionFin)),
            ],
            selected: {m.positionLogo},
            onSelectionChanged: modifiable ? (s) => _changer(m.copie(positionLogo: s.first), immediat: true) : null,
          ),
          Row(
            children: [
              Text(l.impHauteurLogo, style: const TextStyle(fontSize: 12, color: AppColors.texteSecondaire)),
              Expanded(
                child: Slider(
                  key: const Key('impression-hauteur-logo'),
                  min: ModeleImpression.hauteurLogoMin,
                  max: ModeleImpression.hauteurLogoMax,
                  divisions: 9,
                  value: m.hauteurLogo,
                  label: '${(m.hauteurLogo * 25.4 / 72).round()} mm',
                  onChanged: modifiable ? (v) => _changer(m.copie(hauteurLogo: v)) : null,
                ),
              ),
            ],
          ),
        ],
        Row(
          children: [
            Text(l.impPapier, style: const TextStyle(fontSize: 12, color: AppColors.texteSecondaire)),
            const SizedBox(width: 10),
            SegmentedButton<FormatPapier>(
              key: const Key('impression-papier'),
              segments: const [
                ButtonSegment(value: FormatPapier.a4, label: Text('A4')),
                ButtonSegment(value: FormatPapier.a5, label: Text('A5')),
              ],
              selected: {m.formatEffectif},
              onSelectionChanged: modifiable ? (s) => _changer(m.copie(format: s.first), immediat: true) : null,
            ),
          ],
        ),
        Row(
          children: [
            Text(l.impMarges, style: const TextStyle(fontSize: 12, color: AppColors.texteSecondaire)),
            Expanded(
              child: Slider(
                key: const Key('impression-marges'),
                min: ModeleImpression.margeMinMm,
                max: ModeleImpression.margeMaxMm,
                divisions: 25,
                value: m.margeEffectiveMm.clamp(ModeleImpression.margeMinMm, ModeleImpression.margeMaxMm),
                label: '${m.margeEffectiveMm.round()} mm',
                onChanged: modifiable ? (v) => _changer(m.copie(margeMm: v.roundToDouble())) : null,
              ),
            ),
            Text('${m.margeEffectiveMm.round()} mm'),
          ],
        ),
        const SizedBox(height: 6),
        DropdownButtonFormField<LangueDocument>(
          key: const Key('impression-langue'),
          initialValue: m.langue,
          decoration: InputDecoration(labelText: l.impLangue, helperText: l.impLangueAide, helperMaxLines: 2),
          items: [
            DropdownMenuItem(value: LangueDocument.utilisateur, child: Text(l.impLangueUtilisateur)),
            const DropdownMenuItem(value: LangueDocument.fr, child: Text('Français')),
            const DropdownMenuItem(value: LangueDocument.ar, child: Text('العربية')),
            const DropdownMenuItem(value: LangueDocument.en, child: Text('English')),
          ],
          onChanged: modifiable ? (v) => _changer(m.copie(langue: v), immediat: true) : null,
        ),

        // ---------------------------------------------------------------- Textes
        titreSection(l.impTextes),
        champ('titre', _titre, l.impTitre, (v) => m.copie(titre: v), aide: l.impTitreAide(_nomDocument(t))),
        champ('entete', _entete, l.impTexteEntete, (v) => m.copie(texteEntete: v), aide: l.impTexteEnteteAide, lignes: 2),
        champ('pied', _pied, l.impPiedPage, (v) => m.copie(piedPage: v), aide: l.impPiedPageAide, lignes: 2),
        champ(
          'mentions',
          _mentions,
          t == TypeDocument.facture ? l.mentionsFacture : l.impMentions,
          (v) => m.copie(mentions: v),
          aide: t == TypeDocument.facture ? l.mentionsFactureAide : l.impMentionsAide,
          lignes: 2,
        ),

        // ---------------------------------------------------------------- Contenu
        titreSection(l.impContenu),
        interrupteur('coordonnees', l.impCoordonnees, m.coordonnees, (v) => m.copie(coordonnees: v)),
        if (documentAvecClient) interrupteur('fiscal', l.impFiscal, m.fiscal, (v) => m.copie(fiscal: v)),
        if (t == TypeDocument.facture || t == TypeDocument.devis) interrupteur('rib', l.impRib, m.rib, (v) => m.copie(rib: v)),
        if (t == TypeDocument.facture) interrupteur('lettres', l.impMontantLettres, m.montantLettres, (v) => m.copie(montantLettres: v)),
        if (documentAvecClient) ...[
          interrupteur('signatures', l.impSignatures, m.signatures, (v) => m.copie(signatures: v)),
          if (m.signatures) interrupteur('cachet-afficher', l.impAfficherCachet, m.cachet, (v) => m.copie(cachet: v)),
        ],
        interrupteur('numero-page', l.impNumeroPage, m.numeroPage, (v) => m.copie(numeroPage: v)),
        if (t == TypeDocument.ficheSuiveuse) ...[
          interrupteur('qr', l.impQr, m.qr, (v) => m.copie(qr: v)),
          interrupteur('legende', l.impLegendeMotifs, m.legendeMotifs, (v) => m.copie(legendeMotifs: v)),
          Row(
            children: [
              Text(l.impLignesFiche, style: const TextStyle(fontSize: 12, color: AppColors.texteSecondaire)),
              Expanded(
                child: Slider(
                  key: const Key('impression-lignes-fiche'),
                  min: ModeleImpression.lignesFicheMin.toDouble(),
                  max: ModeleImpression.lignesFicheMax.toDouble(),
                  divisions: ModeleImpression.lignesFicheMax - ModeleImpression.lignesFicheMin,
                  value: m.lignesFiche.toDouble(),
                  label: '${m.lignesFiche}',
                  onChanged: modifiable ? (v) => _changer(m.copie(lignesFiche: v.round())) : null,
                ),
              ),
              Text('${m.lignesFiche}'),
            ],
          ),
        ],

        // ---------------------------------------------------------------- Colonnes
        if (colonnes.isNotEmpty) ...[
          titreSection(l.impColonnes),
          Text(l.impColonnesAide, style: const TextStyle(fontSize: 12, color: AppColors.texteSecondaire)),
          const SizedBox(height: 6),
          ReorderableListView(
            key: const Key('impression-colonnes'),
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            buildDefaultDragHandles: false,
            onReorderItem: (ancien, nouveau) {
              if (!modifiable) return;
              final liste = [...colonnes];
              final c = liste.removeAt(ancien);
              liste.insert(nouveau, c);
              _changer(m.copie(colonnes: liste), immediat: true);
            },
            children: [
              for (final (i, c) in colonnes.indexed)
                _LigneColonne(
                  key: ValueKey('col-$t-${c.id}'),
                  index: i,
                  colonne: c,
                  titreStandard: _titreStandard(c.id),
                  obligatoire: obligatoires.contains(c.id),
                  modifiable: modifiable,
                  onChange: (nouvelle) {
                    final liste = [...colonnes]..[i] = nouvelle;
                    _changer(m.copie(colonnes: liste), immediat: nouvelle.visible != c.visible);
                  },
                ),
            ],
          ),
        ],
        const SizedBox(height: 24),
      ],
    );
  }

  String _titreStandard(String id) {
    final l = context.l10n;
    return switch (id) {
      'numero' => l.numero,
      'designation' => l.designation,
      'reference' => l.reference,
      'quantite' => l.quantite,
      'prixUnitaire' => l.prixUnitaire,
      'montant' => l.montant,
      'date' => l.date,
      'debut' => l.debut,
      'fin' => l.fin,
      'pause' => l.typeMotifPause,
      'motif' => l.motifCode,
      'quantiteOk' => l.quantiteOk,
      'signature' => l.signature,
      _ => id,
    };
  }

  Widget _ligneImage(
    BuildContext context, {
    required String cle,
    required String libelle,
    required Uint8List? octets,
    required bool modifiable,
    required bool logo,
  }) {
    final l = context.l10n;
    return Row(
      children: [
        Container(
          width: 84,
          height: 52,
          decoration: BoxDecoration(
            border: Border.all(color: AppColors.bordure),
            borderRadius: BorderRadius.circular(6),
            color: Colors.white,
          ),
          child: octets == null
              ? const Icon(Icons.image_outlined, color: AppColors.texteSecondaire)
              : Padding(
                  padding: const EdgeInsets.all(4),
                  child: Image.memory(octets, fit: BoxFit.contain),
                ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(libelle, style: const TextStyle(fontWeight: FontWeight.w600)),
        ),
        if (modifiable) ...[
          TextButton(
            key: Key('impression-$cle-choisir'),
            onPressed: () => _choisirImage(logo: logo),
            child: Text(l.impChoisirImage),
          ),
          if (octets != null)
            IconButton(
              key: Key('impression-$cle-retirer'),
              tooltip: l.impRetirerImage,
              onPressed: () => _retirerImage(logo: logo),
              icon: const Icon(Icons.delete_outline, color: AppColors.rouge),
            ),
        ],
      ],
    );
  }
}

/// Une colonne : poignée de déplacement, affichée ou non, titre personnalisé.
class _LigneColonne extends StatefulWidget {
  const _LigneColonne({
    super.key,
    required this.index,
    required this.colonne,
    required this.titreStandard,
    required this.obligatoire,
    required this.modifiable,
    required this.onChange,
  });
  final int index;
  final ColonneModele colonne;
  final String titreStandard;
  final bool obligatoire;
  final bool modifiable;
  final ValueChanged<ColonneModele> onChange;

  @override
  State<_LigneColonne> createState() => _LigneColonneState();
}

class _LigneColonneState extends State<_LigneColonne> {
  late final _libelle = TextEditingController(text: widget.colonne.libelle ?? '');

  @override
  void didUpdateWidget(covariant _LigneColonne old) {
    super.didUpdateWidget(old);
    final v = widget.colonne.libelle ?? '';
    if (v != _libelle.text) _libelle.text = v;
  }

  @override
  void dispose() {
    _libelle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = widget.colonne;
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          ReorderableDragStartListener(
            index: widget.index,
            enabled: widget.modifiable,
            child: const Padding(
              padding: EdgeInsets.all(6),
              child: Icon(Icons.drag_indicator, color: AppColors.texteSecondaire),
            ),
          ),
          Checkbox(
            key: Key('impression-colonne-${c.id}'),
            value: c.visible,
            onChanged: widget.modifiable && !widget.obligatoire ? (v) => widget.onChange(c.copie(visible: v ?? true)) : null,
          ),
          SizedBox(width: 110, child: Text(widget.titreStandard, overflow: TextOverflow.ellipsis)),
          const SizedBox(width: 8),
          Expanded(
            child: TextField(
              key: Key('impression-colonne-${c.id}-titre'),
              controller: _libelle,
              enabled: widget.modifiable && c.visible,
              decoration: InputDecoration(isDense: true, hintText: l.impTitreColonne),
              onChanged: (v) => widget.onChange(v.trim().isEmpty ? c.copie(effacerLibelle: true) : c.copie(libelle: v)),
            ),
          ),
        ],
      ),
    );
  }
}
