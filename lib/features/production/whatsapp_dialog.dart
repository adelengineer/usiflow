import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/theme/app_theme.dart';
import '../../core/util/whatsapp.dart';
import '../../data/repositories/livraisons_repository.dart';
import '../../l10n/l10n.dart';
import '../../providers.dart';
import '../commun/widgets.dart';

/// Clé `parametre` du message type (Paramètres → Entreprise) ; vide = message par défaut traduit.
const cleModeleWhatsApp = 'modele_whatsapp';

/// Couleur officielle du bouton WhatsApp.
const couleurWhatsApp = Color(0xFF25D366);

/// Bouton « WhatsApp » : prévient le client que ses pièces sont prêtes.
class BoutonWhatsApp extends StatelessWidget {
  const BoutonWhatsApp({super.key, required this.clientId, required this.societe, required this.pieces});
  final String clientId;
  final String societe;
  final List<PieceALivrer> pieces;

  @override
  Widget build(BuildContext context) => OutlinedButton.icon(
    key: Key('whatsapp-$clientId'),
    style: OutlinedButton.styleFrom(
      foregroundColor: const Color(0xFF128C7E),
      side: const BorderSide(color: couleurWhatsApp),
    ),
    onPressed: () => showDialog<void>(
      context: context,
      builder: (_) => DialogWhatsApp(clientId: clientId, societe: societe, pieces: pieces),
    ),
    icon: const Icon(Icons.chat_outlined),
    label: Text(context.l10n.prevenirClient),
  );
}

class DialogWhatsApp extends ConsumerStatefulWidget {
  const DialogWhatsApp({super.key, required this.clientId, required this.societe, required this.pieces});
  final String clientId;
  final String societe;
  final List<PieceALivrer> pieces;

  @override
  ConsumerState<DialogWhatsApp> createState() => _DialogWhatsAppState();
}

class _DialogWhatsAppState extends ConsumerState<DialogWhatsApp> {
  final _numero = TextEditingController();
  final _texte = TextEditingController();
  List<({String nom, String telephone})> _connus = const [];
  bool _charge = false;

  @override
  void initState() {
    super.initState();
    _charger();
  }

  Future<void> _charger() async {
    final l = context.l10n;
    final params = ref.read(parametresRepoProvider);
    final modele = await params.lire<Object>(cleModeleWhatsApp);
    final atelier = await params.lire<Object>('nom_atelier');
    _connus = await ref.read(clientsRepoProvider).telephones(widget.clientId);
    final lignes = [
      for (final p in widget.pieces)
        if (p.disponible > 0) '• ${p.piece.numero ?? p.commandeNumero} ${p.piece.designation} × ${p.disponible}',
    ].join('\n');
    _texte.text = WhatsApp.remplir(modele is String && modele.trim().isNotEmpty ? modele : l.modeleWhatsAppDefaut, {
      'client': widget.societe,
      'pieces': lignes,
      'atelier': atelier is String ? atelier : '',
    }).trim();
    if (_connus.isNotEmpty) _numero.text = _connus.first.telephone;
    if (mounted) setState(() => _charge = true);
  }

  @override
  void dispose() {
    _numero.dispose();
    _texte.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final numero = WhatsApp.numeroInternational(_numero.text);
    return AlertDialog(
      title: Row(
        children: [
          const Icon(Icons.chat, color: couleurWhatsApp),
          const SizedBox(width: 8),
          Expanded(child: Text('${l.prevenirClient} · ${widget.societe}')),
        ],
      ),
      content: !_charge
          ? const SizedBox(height: 80, child: Center(child: CircularProgressIndicator()))
          : SizedBox(
              width: 520,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (_connus.length > 1)
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        for (final c in _connus)
                          ChoiceChip(
                            label: Text('${c.nom} · ${c.telephone}'),
                            selected: _numero.text == c.telephone,
                            onSelected: (_) => setState(() => _numero.text = c.telephone),
                          ),
                      ],
                    ),
                  if (_connus.length > 1) const SizedBox(height: 10),
                  TextField(
                    key: const Key('whatsapp-numero'),
                    controller: _numero,
                    keyboardType: TextInputType.phone,
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      labelText: l.telephone,
                      helperText: _connus.isEmpty ? l.aucunTelephoneClient : null,
                      errorText: _numero.text.isNotEmpty && numero == null ? l.numeroInvalide : null,
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    key: const Key('whatsapp-texte'),
                    controller: _texte,
                    minLines: 5,
                    maxLines: 10,
                    decoration: InputDecoration(labelText: l.message, alignLabelWithHint: true),
                  ),
                  const SizedBox(height: 8),
                  Text(l.whatsAppAide, style: const TextStyle(fontSize: 12, color: AppColors.texteSecondaire)),
                ],
              ),
            ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l.actionAnnuler)),
        FilledButton.icon(
          key: const Key('whatsapp-ouvrir'),
          style: FilledButton.styleFrom(backgroundColor: const Color(0xFF128C7E)),
          onPressed: numero == null
              ? null
              : () async {
                  final ok = await launchUrl(WhatsApp.lien(numero, _texte.text), mode: LaunchMode.externalApplication);
                  if (!context.mounted) return;
                  if (!ok) {
                    afficherMessage(context, l.whatsAppIndisponible, erreur: true);
                    return;
                  }
                  Navigator.of(context).pop();
                },
          icon: const Icon(Icons.send),
          label: Text(l.ouvrirWhatsApp),
        ),
      ],
    );
  }
}
