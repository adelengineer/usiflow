import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../data/repositories/clients_repository.dart';
import '../../l10n/l10n.dart';
import '../../providers.dart';
import '../commun/widgets.dart';

class _FiltreClients extends Notifier<({String texte, bool archives})> {
  @override
  ({String texte, bool archives}) build() => (texte: '', archives: false);
  void texte(String t) => state = (texte: t, archives: state.archives);
  void basculerArchives() => state = (texte: state.texte, archives: !state.archives);
}

final _filtreClientsProvider = NotifierProvider<_FiltreClients, ({String texte, bool archives})>(_FiltreClients.new);

final clientsListeProvider = StreamProvider<List<ClientDetail>>((ref) {
  final f = ref.watch(_filtreClientsProvider);
  return ref.watch(clientsRepoProvider).surveiller(filtre: f.texte, inclureArchives: f.archives);
});

String messageErreurClient(AppLocalizations l, ErreurClient e) => switch (e) {
  ErreurClient.societeVide || ErreurClient.contactSansNom => l.champObligatoire,
  ErreurClient.doublon => l.erreurClientDoublon,
  ErreurClient.margeNegative => l.erreurValeurNegative,
  ErreurClient.fusionIdentique => l.erreurFusionIdentique,
};

/// Paramètres → Clients : sociétés, contacts, informations fiscales facultatives, fusion de doublons.
class ClientsTab extends ConsumerWidget {
  const ClientsTab({super.key});

  Future<void> _ouvrir(BuildContext context, [ClientDetail? existant]) async {
    final nom = await showDialog<String>(
      context: context,
      builder: (_) => ClientDialog(existant: existant),
    );
    if (nom != null && context.mounted) afficherMessage(context, context.l10n.clientEnregistre(nom));
  }

  Future<void> _fusionner(BuildContext context, WidgetRef ref, ClientDetail source) async {
    final l = context.l10n;
    final autres = (await ref.read(clientsRepoProvider).lister()).where((c) => c.client.id != source.client.id).toList();
    if (!context.mounted) return;
    final cible = await showDialog<ClientDetail>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: Text(l.fusionnerTitre(source.client.societe)),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 12),
            child: Text(l.fusionnerAide, style: const TextStyle(fontSize: 13, color: AppColors.texteSecondaire)),
          ),
          if (autres.isEmpty) Padding(padding: const EdgeInsets.all(24), child: Text(l.aucunClient)),
          for (final c in autres)
            SimpleDialogOption(
              key: Key('fusion-cible-${c.client.id}'),
              onPressed: () => Navigator.of(ctx).pop(c),
              child: Text(c.client.societe, style: const TextStyle(fontWeight: FontWeight.w600)),
            ),
        ],
      ),
    );
    if (cible == null || !context.mounted) return;
    await ref.read(clientsRepoProvider).fusionner(sourceId: source.client.id, cibleId: cible.client.id, acteur: ref.read(acteurProvider));
    if (context.mounted) afficherMessage(context, l.clientsFusionnes(source.client.societe, cible.client.societe));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final modifiable = ref.watch(peutModifierReferentielProvider);
    final filtre = ref.watch(_filtreClientsProvider);
    final liste = ref.watch(clientsListeProvider);
    final repo = ref.read(clientsRepoProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BarreOnglet(
          aide: l.aideClients,
          actions: [
            FilledButton.icon(
              key: const Key('ajouter-client'),
              onPressed: modifiable ? () => _ouvrir(context) : null,
              icon: const Icon(Icons.add_business_outlined),
              label: Text(l.nouveauClient),
            ),
            SizedBox(
              width: 280,
              child: TextField(
                key: const Key('recherche-client'),
                decoration: InputDecoration(prefixIcon: const Icon(Icons.search), hintText: l.rechercherClient, isDense: true),
                onChanged: ref.read(_filtreClientsProvider.notifier).texte,
              ),
            ),
            FilterChip(
              label: Text(l.afficherArchives),
              selected: filtre.archives,
              onSelected: (_) => ref.read(_filtreClientsProvider.notifier).basculerArchives(),
            ),
          ],
        ),
        Expanded(
          child: liste.when(
            skipLoadingOnReload: true,
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Bandeau.erreur(l.erreurInattendue('$e')),
            data: (clients) => clients.isEmpty
                ? Align(alignment: AlignmentDirectional.topStart, child: Bandeau(l.aucunClient))
                : Card(
                    child: ListView.separated(
                      itemCount: clients.length,
                      separatorBuilder: (_, _) => const Divider(),
                      itemBuilder: (context, i) {
                        final d = clients[i];
                        final c = d.client;
                        final acteur = ref.read(acteurProvider);
                        return ListTile(
                          key: Key('client-${c.id}'),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                          leading: CircleAvatar(
                            backgroundColor: c.actif ? AppColors.infoFond : AppColors.neutreFond,
                            child: Text(
                              initiales(c.societe),
                              style: TextStyle(color: c.actif ? AppColors.bleuNuit : AppColors.neutreTexte, fontWeight: FontWeight.w700),
                            ),
                          ),
                          title: Text(c.societe, style: const TextStyle(fontWeight: FontWeight.w700)),
                          subtitle: Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Wrap(
                              spacing: 6,
                              runSpacing: 6,
                              children: [
                                if (c.telephone != null)
                                  Etiquette(
                                    c.telephone!,
                                    icone: Icons.phone_outlined,
                                    fond: AppColors.neutreFond,
                                    couleur: AppColors.neutreTexte,
                                  ),
                                if (c.nif != null) Etiquette('NIF ${c.nif}', fond: AppColors.neutreFond, couleur: AppColors.neutreTexte),
                                for (final nom in {for (final k in d.contacts) k.nom}) Etiquette(nom),
                                Etiquette(l.nombreCommandes(d.nombreCommandes), fond: AppColors.neutreFond, couleur: AppColors.neutreTexte),
                                if (c.margePct != null)
                                  Etiquette(l.margeClient(c.margePct!.toStringAsFixed(1).replaceFirst(RegExp(r'\.0$'), ''))),
                                if (!c.actif) Etiquette(l.etatArchive, fond: AppColors.alerteFond, couleur: AppColors.alerteTexte),
                              ],
                            ),
                          ),
                          trailing: !modifiable
                              ? null
                              : Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    if (c.actif) ...[
                                      IconButton(
                                        key: Key('modifier-client-${c.id}'),
                                        tooltip: l.actionModifier,
                                        onPressed: () => _ouvrir(context, d),
                                        icon: const Icon(Icons.edit_outlined),
                                      ),
                                      IconButton(
                                        key: Key('fusionner-${c.id}'),
                                        tooltip: l.actionFusionner,
                                        onPressed: () => _fusionner(context, ref, d),
                                        icon: const Icon(Icons.merge_type),
                                      ),
                                      IconButton(
                                        key: Key('retirer-client-${c.id}'),
                                        tooltip: '${l.actionArchiver} / ${l.actionSupprimer}',
                                        onPressed: () async {
                                          final archive = await repo.aDesDocuments(c.id);
                                          if (!context.mounted || !await confirmerRetrait(context, c.societe, archive: archive)) return;
                                          final r = await repo.retirer(c.id, acteur: acteur);
                                          if (context.mounted) {
                                            afficherMessage(
                                              context,
                                              r == ResultatRetraitClient.supprime
                                                  ? l.clientSupprime(c.societe)
                                                  : l.clientArchive(c.societe),
                                              onAnnuler: () => repo.reactiver(c.id, acteur: acteur),
                                            );
                                          }
                                        },
                                        icon: const Icon(Icons.delete_outline, color: AppColors.rouge),
                                      ),
                                    ] else
                                      TextButton(
                                        onPressed: () => repo.reactiver(c.id, acteur: acteur),
                                        child: Text(l.actionReactiver),
                                      ),
                                  ],
                                ),
                        );
                      },
                    ),
                  ),
          ),
        ),
      ],
    );
  }
}

class _LigneContact {
  _LigneContact({this.id, String? nom, String? telephone, String? email})
    : nom = TextEditingController(text: nom),
      telephone = TextEditingController(text: telephone),
      email = TextEditingController(text: email);
  final String? id;
  final TextEditingController nom;
  final TextEditingController telephone;
  final TextEditingController email;

  void dispose() {
    nom.dispose();
    telephone.dispose();
    email.dispose();
  }
}

/// Création / modification d'un client. Renvoie le nom de la société.
class ClientDialog extends ConsumerStatefulWidget {
  const ClientDialog({super.key, this.existant});
  final ClientDetail? existant;

  @override
  ConsumerState<ClientDialog> createState() => _ClientDialogState();
}

class _ClientDialogState extends ConsumerState<ClientDialog> {
  final _form = GlobalKey<FormState>();
  late final _c = widget.existant?.client;
  late final _societe = TextEditingController(text: _c?.societe);
  late final _tel = TextEditingController(text: _c?.telephone);
  late final _adresse = TextEditingController(text: _c?.adresse);
  late final _nif = TextEditingController(text: _c?.nif);
  late final _rc = TextEditingController(text: _c?.rc);
  late final _nis = TextEditingController(text: _c?.nis);
  late final _ai = TextEditingController(text: _c?.articleImposition);
  late final _marge = TextEditingController(text: _c?.margePct?.toString());
  late final List<_LigneContact> _contacts = [
    for (final k in widget.existant?.contacts ?? const []) _LigneContact(id: k.id, nom: k.nom, telephone: k.telephone, email: k.email),
  ];
  bool _enCours = false;
  String? _erreur;

  @override
  void dispose() {
    for (final c in [_societe, _tel, _adresse, _nif, _rc, _nis, _ai, _marge]) {
      c.dispose();
    }
    for (final k in _contacts) {
      k.dispose();
    }
    super.dispose();
  }

  Future<void> _enregistrer() async {
    if (!_form.currentState!.validate()) return;
    setState(() {
      _enCours = true;
      _erreur = null;
    });
    final l = context.l10n;
    final saisie = SaisieClient(
      societe: _societe.text,
      telephone: _tel.text,
      adresse: _adresse.text,
      nif: _nif.text,
      rc: _rc.text,
      nis: _nis.text,
      articleImposition: _ai.text,
      margePct: double.tryParse(_marge.text.replaceAll(',', '.')),
      contacts: [for (final k in _contacts) SaisieContact(id: k.id, nom: k.nom.text, telephone: k.telephone.text, email: k.email.text)],
    );
    final repo = ref.read(clientsRepoProvider);
    final acteur = ref.read(acteurProvider);
    try {
      if (widget.existant == null) {
        await repo.creer(saisie, acteur: acteur);
      } else {
        await repo.modifier(widget.existant!.client.id, saisie, acteur: acteur);
      }
      if (mounted) Navigator.of(context).pop(_societe.text.trim());
    } on ClientException catch (e) {
      setState(() => _erreur = messageErreurClient(l, e.erreur));
    } finally {
      if (mounted) setState(() => _enCours = false);
    }
  }

  Widget _champ(TextEditingController c, String libelle, {Key? key, TextInputType? clavier}) => TextFormField(
    key: key,
    controller: c,
    keyboardType: clavier,
    decoration: InputDecoration(labelText: libelle),
  );

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final fiscal = [_nif, _rc, _nis, _ai].any((c) => c.text.isNotEmpty);
    return AlertDialog(
      title: Text(widget.existant == null ? l.nouveauClient : l.modifierClient),
      content: SizedBox(
        width: 620,
        child: Form(
          key: _form,
          // Une erreur affichée s'efface dès que la valeur est corrigée.
          autovalidateMode: AutovalidateMode.onUserInteractionIfError,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  key: const Key('c-societe'),
                  controller: _societe,
                  autofocus: true,
                  decoration: InputDecoration(labelText: '${l.societe} *'),
                  validator: (v) => (v == null || v.trim().isEmpty) ? l.champObligatoire : null,
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _champ(_tel, l.telephone, key: const Key('c-tel'), clavier: TextInputType.phone),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        key: const Key('c-marge'),
                        controller: _marge,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))],
                        decoration: InputDecoration(
                          labelText: l.margePropre,
                          suffixText: '%',
                          helperText: l.margePropreAide,
                          helperMaxLines: 2,
                        ),
                        validator: (v) =>
                            (v == null || v.isEmpty || double.tryParse(v.replaceAll(',', '.')) != null) ? null : l.erreurNombre,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _champ(_adresse, l.adresse),
                const SizedBox(height: 8),
                ExpansionTile(
                  tilePadding: EdgeInsets.zero,
                  initiallyExpanded: fiscal,
                  title: Text(l.infosFiscales, style: const TextStyle(fontWeight: FontWeight.w700)),
                  subtitle: Text(l.infosFiscalesAide, style: const TextStyle(fontSize: 12)),
                  children: [
                    Row(
                      children: [
                        Expanded(child: _champ(_nif, 'NIF', key: const Key('c-nif'))),
                        const SizedBox(width: 12),
                        Expanded(child: _champ(_rc, 'RC')),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(child: _champ(_nis, 'NIS')),
                        const SizedBox(width: 12),
                        Expanded(child: _champ(_ai, l.articleImposition)),
                      ],
                    ),
                    const SizedBox(height: 8),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: Text(l.contacts, style: const TextStyle(fontWeight: FontWeight.w700)),
                    ),
                    TextButton.icon(
                      key: const Key('c-ajouter-contact'),
                      onPressed: () => setState(() => _contacts.add(_LigneContact())),
                      icon: const Icon(Icons.person_add_alt, size: 18),
                      label: Text(l.ajouterContact),
                    ),
                  ],
                ),
                if (_contacts.isEmpty) Text(l.aucunContact, style: const TextStyle(fontSize: 12, color: AppColors.texteSecondaire)),
                for (final (i, k) in _contacts.indexed)
                  Padding(
                    key: ObjectKey(k),
                    padding: const EdgeInsets.only(top: 8),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          flex: 3,
                          child: TextFormField(
                            key: Key('c-contact-nom-$i'),
                            controller: k.nom,
                            decoration: InputDecoration(labelText: '${l.nom} *', isDense: true),
                            validator: (v) => (v == null || v.trim().isEmpty) ? l.champObligatoire : null,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          flex: 2,
                          child: TextFormField(
                            controller: k.telephone,
                            decoration: InputDecoration(labelText: l.telephone, isDense: true),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          flex: 3,
                          child: TextFormField(
                            controller: k.email,
                            decoration: InputDecoration(labelText: l.email, isDense: true),
                          ),
                        ),
                        IconButton(
                          tooltip: l.actionSupprimer,
                          onPressed: () {
                            final retire = _contacts.removeAt(i);
                            setState(() {});
                            WidgetsBinding.instance.addPostFrameCallback((_) => retire.dispose());
                          },
                          icon: const Icon(Icons.close),
                        ),
                      ],
                    ),
                  ),
                if (_erreur != null) ...[const SizedBox(height: 12), Bandeau.erreur(_erreur!)],
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l.actionAnnuler)),
        FilledButton(key: const Key('c-enregistrer'), onPressed: _enCours ? null : _enregistrer, child: Text(l.actionEnregistrer)),
      ],
    );
  }
}
