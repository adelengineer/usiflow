import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../core/util/periode.dart';
import '../../core/util/texte.dart';

import '../../l10n/l10n.dart';
import '../../providers.dart';
import 'choix_periode.dart';

export '../../core/util/texte.dart';

/// Nom du client, ou « ••• » pour qui n'a pas le droit « Voir le nom des clients ».
/// Sert aussi aux recherches : taper un nom caché ne trouve rien.
String nomClient(BuildContext context, String societe) =>
    ProviderScope.containerOf(context, listen: false).read(voitClientsProvider) ? societe : clientMasque;
const clientMasque = '•••';

/// Filtres communs à toutes les listes de travail : texte, client, machine, en retard, période.
class FiltreListe {
  const FiltreListe({this.texte = '', this.clientId, this.machineId, this.enRetard = false, this.periode});
  final String texte;
  final String? clientId;
  final String? machineId;
  final bool enRetard;
  final Periode? periode;

  static const vide = FiltreListe();

  bool get actif => texte.isNotEmpty || clientId != null || machineId != null || enRetard || periode != null;

  FiltreListe avec({
    String? texte,
    String? Function()? clientId,
    String? Function()? machineId,
    bool? enRetard,
    Periode? Function()? periode,
  }) => FiltreListe(
    texte: texte ?? this.texte,
    clientId: clientId == null ? this.clientId : clientId(),
    machineId: machineId == null ? this.machineId : machineId(),
    enRetard: enRetard ?? this.enRetard,
    periode: periode == null ? this.periode : periode(),
  );

  /// Tous les mots tapés doivent se trouver dans [champs] (sans tenir compte de la casse ni des accents).
  bool contient(List<String?> champs) => correspond(texte, champs);

  @override
  bool operator ==(Object other) =>
      other is FiltreListe &&
      other.texte == texte &&
      other.clientId == clientId &&
      other.machineId == machineId &&
      other.enRetard == enRetard &&
      other.periode == periode;

  @override
  int get hashCode => Object.hash(texte, clientId, machineId, enRetard, periode);
}

/// Champ de recherche d'une liste : loupe, croix pour effacer. Le texte affiché suit
/// toujours [valeur] (filtre gardé en revenant sur l'écran, ou effacé par « Aller à la pièce »).
class ChampRechercheListe extends StatefulWidget {
  const ChampRechercheListe({
    super.key,
    required this.valeur,
    required this.onChange,
    this.aide,
    this.largeur = 300,
    this.cleChamp,
    this.attente = Duration.zero,
    this.autofocus = false,
  });
  final String valeur;
  final ValueChanged<String> onChange;
  final String? aide;

  /// Ouvrir le clavier tout de suite (recherche demandée depuis un autre écran).
  final bool autofocus;

  /// Largeur fixe ; null = toute la place disponible.
  final double? largeur;
  final Key? cleChamp;

  /// Pause de frappe avant de lancer la recherche (recherche en SQL).
  final Duration attente;

  @override
  State<ChampRechercheListe> createState() => _ChampRechercheListeState();
}

class _ChampRechercheListeState extends State<ChampRechercheListe> {
  late final TextEditingController _c;
  late String _envoye;
  Timer? _minuterie;

  /// Dès l'ouverture, pas au premier usage : sinon un filtre gardé puis effacé par
  /// « Effacer les filtres » laissait l'ancien texte dans le champ.
  @override
  void initState() {
    super.initState();
    _c = TextEditingController(text: widget.valeur);
    _envoye = widget.valeur;
  }

  @override
  void didUpdateWidget(ChampRechercheListe ancien) {
    super.didUpdateWidget(ancien);
    // Changé ailleurs (pas l'écho de notre propre frappe).
    if (widget.valeur != ancien.valeur && widget.valeur != _envoye) {
      _minuterie?.cancel();
      _envoye = widget.valeur;
      _c.text = widget.valeur;
    }
  }

  @override
  void dispose() {
    _minuterie?.cancel();
    _c.dispose();
    super.dispose();
  }

  void _envoyer(String v) {
    _envoye = v.trim();
    widget.onChange(_envoye);
  }

  void _change(String v) {
    setState(() {});
    _minuterie?.cancel();
    if (widget.attente == Duration.zero) {
      _envoyer(v);
    } else {
      _minuterie = Timer(widget.attente, () {
        if (mounted) _envoyer(v);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final champ = TextField(
      autofocus: widget.autofocus,
      key: widget.cleChamp,
      controller: _c,
      onChanged: _change,
      decoration: InputDecoration(
        prefixIcon: const Icon(Icons.search),
        hintText: widget.aide ?? context.l10n.rechercherPiece,
        isDense: true,
        suffixIcon: _c.text.isEmpty
            ? null
            : IconButton(
                key: const Key('recherche-effacer'),
                tooltip: context.l10n.effacerRecherche,
                visualDensity: VisualDensity.compact,
                icon: const Icon(Icons.close, size: 18),
                onPressed: () {
                  _minuterie?.cancel();
                  _c.clear();
                  setState(() {});
                  _envoyer('');
                },
              ),
      ),
    );
    return widget.largeur == null ? champ : SizedBox(width: widget.largeur, child: champ);
  }
}

/// Bouton « Client : Tous ▾ » : ouvre une liste avec sa propre recherche (des centaines de clients).
class FiltreChoix extends StatelessWidget {
  const FiltreChoix({
    super.key,
    required this.libelle,
    required this.icone,
    required this.choix,
    required this.valeur,
    required this.onChange,
  });
  final String libelle;
  final IconData icone;

  /// id → nom.
  final Map<String, String> choix;
  final String? valeur;
  final ValueChanged<String?> onChange;

  @override
  Widget build(BuildContext context) {
    final nom = valeur == null ? null : (choix[valeur] ?? '—');
    return InputChip(
      avatar: Icon(icone, size: 18, color: nom == null ? AppColors.texteSecondaire : AppColors.bleuNuit),
      label: Text(nom ?? libelle, overflow: TextOverflow.ellipsis),
      selected: nom != null,
      showCheckmark: false,
      deleteIconBoxConstraints: const BoxConstraints(minWidth: 36),
      deleteButtonTooltipMessage: context.l10n.effacerFiltre,
      onDeleted: nom == null ? null : () => onChange(null),
      onPressed: () async {
        final r = await showDialog<({String? id})>(
          context: context,
          builder: (_) => _DialogChoix(titre: libelle, choix: choix, valeur: valeur),
        );
        if (r != null) onChange(r.id);
      },
    );
  }
}

class _DialogChoix extends StatefulWidget {
  const _DialogChoix({required this.titre, required this.choix, required this.valeur});
  final String titre;
  final Map<String, String> choix;
  final String? valeur;

  @override
  State<_DialogChoix> createState() => _DialogChoixState();
}

class _DialogChoixState extends State<_DialogChoix> {
  String _texte = '';

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final visibles = [
      for (final e in widget.choix.entries)
        if (correspond(_texte, [e.value])) e,
    ]..sort((a, b) => normaliser(a.value).compareTo(normaliser(b.value)));
    return AlertDialog(
      title: Text(widget.titre),
      content: SizedBox(
        width: 380,
        height: 420,
        child: Column(
          children: [
            TextField(
              key: const Key('choix-recherche'),
              autofocus: true,
              decoration: InputDecoration(prefixIcon: const Icon(Icons.search), hintText: l.rechercherDansListe, isDense: true),
              onChanged: (v) => setState(() => _texte = v),
              onSubmitted: (_) {
                if (visibles.length == 1) Navigator.of(context).pop((id: visibles.single.key));
              },
            ),
            const SizedBox(height: 8),
            Expanded(
              child: ListView(
                children: [
                  if (_texte.isEmpty)
                    ListTile(
                      key: const Key('choix-tous'),
                      dense: true,
                      title: Text(l.filtreTous),
                      selected: widget.valeur == null,
                      onTap: () => Navigator.of(context).pop((id: null)),
                    ),
                  for (final e in visibles)
                    ListTile(
                      key: Key('choix-${e.key}'),
                      dense: true,
                      title: Text(e.value),
                      selected: widget.valeur == e.key,
                      onTap: () => Navigator.of(context).pop((id: e.key)),
                    ),
                  if (visibles.isEmpty)
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text(l.aucunResultatFiltre, style: const TextStyle(color: AppColors.texteSecondaire)),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
      actions: [TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l.actionAnnuler))],
    );
  }
}

/// Recherche + filtres (client, machine, en retard) d'une liste, avec « Effacer les filtres ».
class BarreFiltres extends StatelessWidget {
  const BarreFiltres({
    super.key,
    required this.filtre,
    required this.onChange,
    this.clients = const {},
    this.machines = const {},
    this.avecRetard = true,
    this.libelleDate,
    this.maintenant,
    this.aide,
    this.largeur = 300,
    this.cleChamp,
    this.attente = Duration.zero,
  });
  final FiltreListe filtre;
  final ValueChanged<FiltreListe> onChange;

  /// id → nom des clients / machines présents dans la liste (vide : pas de filtre).
  final Map<String, String> clients, machines;
  final bool avecRetard;

  /// Recherche par date (mois, année, du … au …) : ce que la date désigne. null = pas de filtre.
  final String? libelleDate;
  final DateTime? maintenant;
  final String? aide;
  final double? largeur;
  final Key? cleChamp;
  final Duration attente;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final champ = ChampRechercheListe(
      cleChamp: cleChamp,
      valeur: filtre.texte,
      aide: aide,
      largeur: largeur,
      attente: attente,
      onChange: (t) => onChange(filtre.avec(texte: t)),
    );
    final puces = [
      if ((clients.length > 1 || filtre.clientId != null) && ProviderScope.containerOf(context, listen: false).read(voitClientsProvider))
        FiltreChoix(
          key: const Key('filtre-client'),
          libelle: l.client,
          icone: Icons.business_outlined,
          choix: clients,
          valeur: filtre.clientId,
          onChange: (v) => onChange(filtre.avec(clientId: () => v)),
        ),
      if (machines.length > 1 || filtre.machineId != null)
        FiltreChoix(
          key: const Key('filtre-machine'),
          libelle: l.machine,
          icone: Icons.precision_manufacturing_outlined,
          choix: machines,
          valeur: filtre.machineId,
          onChange: (v) => onChange(filtre.avec(machineId: () => v)),
        ),
      if (avecRetard)
        FilterChip(
          key: const Key('filtre-retard'),
          avatar: filtre.enRetard ? null : const Icon(Icons.warning_amber_rounded, size: 18, color: AppColors.rouge),
          label: Text(l.filtreEnRetard),
          selected: filtre.enRetard,
          onSelected: (v) => onChange(filtre.avec(enRetard: v)),
        ),
      if (libelleDate != null)
        FiltrePeriode(
          key: const Key('filtre-periode'),
          libelle: libelleDate!,
          valeur: filtre.periode,
          maintenant: maintenant ?? DateTime.now(),
          onChange: (v) => onChange(filtre.avec(periode: () => v)),
        ),
      if (filtre.actif)
        TextButton.icon(
          key: const Key('filtres-effacer'),
          onPressed: () => onChange(FiltreListe.vide),
          icon: const Icon(Icons.filter_alt_off_outlined, size: 18),
          label: Text(l.effacerFiltres),
        ),
    ];
    if (largeur != null) {
      return Wrap(spacing: 8, runSpacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: [champ, ...puces]);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        champ,
        if (puces.isNotEmpty) ...[const SizedBox(height: 6), Wrap(spacing: 6, runSpacing: 6, children: puces)],
      ],
    );
  }
}

/// Liste vide à cause des filtres : on le dit, avec le bouton pour tout revoir.
class AucunResultat extends StatelessWidget {
  const AucunResultat({super.key, required this.onEffacer, this.autre});
  final VoidCallback onEffacer;

  /// Autre piste proposée sous « Effacer les filtres ».
  final Widget? autre;

  @override
  Widget build(BuildContext context) => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.search_off, size: 44, color: AppColors.bordureChamp),
        const SizedBox(height: 10),
        Text(context.l10n.aucunResultatFiltre, style: const TextStyle(color: AppColors.texteSecondaire)),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          key: const Key('aucun-resultat-effacer'),
          onPressed: onEffacer,
          icon: const Icon(Icons.filter_alt_off_outlined, size: 18),
          label: Text(context.l10n.effacerFiltres),
        ),
        if (autre != null) ...[const SizedBox(height: 8), autre!],
      ],
    ),
  );
}
