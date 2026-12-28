import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' show NumberFormat;
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../data/db/database.dart';
import '../../data/repositories/listes_repository.dart';
import '../../data/repositories/suivi_repository.dart';
import '../../data/repositories/tarification_repository.dart';
import '../../domain/achat_propose.dart';
import '../../domain/natures_operation.dart';
import '../../domain/etapes.dart';
import '../../domain/permissions.dart';
import '../../l10n/l10n.dart';
import '../../providers.dart';
import '../commun/widgets.dart';
import '../settings/machines_tab.dart';
import 'commandes_page.dart';
import '../../data/repositories/stock_repository.dart';
import 'commun_production.dart';
import 'messages_atelier.dart';
import '../../data/repositories/atelier_repository.dart' show TravailEnFile, CasReelsAtelier;
import '../../data/repositories/flux_repository.dart' show ControleIntermediaireAFaire, OptionsOperation;
import 'stock_page.dart';
import 'journee_page.dart' show formatDuree;
import 'plan_widgets.dart';
import 'achats_suivi.dart';
import '../commun/disposition.dart';

part 'preparation_page.dart';
part 'achats_page.dart';
part 'controle_page.dart';
part 'tarification_page.dart';

/// Pièces actuellement à une étape (les plus urgentes d'abord).
final piecesEtapeProvider = StreamProvider.family<List<PieceSuivi>, String>(
  (ref, etape) => ref.watch(suiviRepoProvider).surveiller(etape: etape, inclureArchives: etape == EtapeCode.archive.name),
);

/// Pièces d'une étape, filtrées en SQL (recherche sur toute la base), [limite] lignes au plus.
/// Archive : les dernières archivées d'abord.
typedef RequeteEtape = ({String etape, String filtre, int limite});
final piecesEtapeFiltreesProvider = StreamProvider.family<List<PieceSuivi>, RequeteEtape>((ref, q) {
  final archive = q.etape == EtapeCode.archive.name;
  return ref
      .watch(suiviRepoProvider)
      .surveiller(etape: q.etape, filtre: q.filtre, inclureArchives: archive, limite: q.limite, recentesDAbord: archive);
});

/// Taille d'une page de l'écran d'étape (« Afficher plus » charge la suivante).
const taillePageEtape = 200;

final matieresActivesProvider = StreamProvider<List<Matiere>>((ref) => ref.watch(matieresRepoProvider).surveiller());

/// Le retour arrière est permis à qui confirme l'étape, ou a le droit « Retour arrière ».
bool peutReculer(WidgetRef ref, String etape) {
  final p = ref.watch(sessionProvider)?.permissions;
  if (p == null) return false;
  final e = EtapeCode.depuisCode(etape);
  return p.a(Droit.retourArriere) || (e != null && p.confirme(e));
}

/// Squelette commun des écrans d'étape : liste filtrable + actions par pièce.
class PageEtape extends ConsumerStatefulWidget {
  const PageEtape({super.key, required this.etape, required this.vide, required this.actions, this.aide, this.infos});
  final EtapeCode etape;
  final String vide;
  final String? aide;
  final List<Widget> Function(BuildContext context, WidgetRef ref, PieceSuivi p) actions;
  final Widget? Function(BuildContext context, WidgetRef ref, PieceSuivi p)? infos;

  @override
  ConsumerState<PageEtape> createState() => _PageEtapeState();
}

class _PageEtapeState extends ConsumerState<PageEtape> {
  String _filtre = '';
  int _limite = taillePageEtape;
  Timer? _attente;

  @override
  void dispose() {
    _attente?.cancel();
    super.dispose();
  }

  /// La recherche part en SQL après une courte pause de frappe (pas une requête par touche).
  void _rechercher(String v) {
    _attente?.cancel();
    _attente = Timer(const Duration(milliseconds: 300), () {
      if (!mounted) return;
      setState(() {
        _filtre = v.trim().toLowerCase();
        _limite = taillePageEtape;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final liste = ref.watch(piecesEtapeFiltreesProvider((etape: widget.etape.name, filtre: _filtre, limite: _limite)));
    final recul = widget.etape != EtapeCode.archive && peutReculer(ref, widget.etape.name);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BarreOnglet(
          aide: widget.aide,
          actions: [
            SizedBox(
              width: 300,
              child: TextField(
                decoration: InputDecoration(prefixIcon: const Icon(Icons.search), hintText: l.rechercherPiece, isDense: true),
                onChanged: _rechercher,
              ),
            ),
          ],
        ),
        Expanded(
          child: liste.when(
            skipLoadingOnReload: true,
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Bandeau.erreur(l.erreurInattendue('$e')),
            data: (pieces) {
              if (pieces.isEmpty) return ListeVide(widget.vide);
              final plus = pieces.length >= _limite;
              return Card(
                child: ListView.separated(
                  itemCount: pieces.length + (plus ? 1 : 0),
                  separatorBuilder: (_, _) => const Divider(),
                  itemBuilder: (context, i) {
                    if (i == pieces.length) {
                      return Padding(
                        padding: const EdgeInsets.all(12),
                        child: Center(
                          child: OutlinedButton.icon(
                            key: const Key('etape-afficher-plus'),
                            onPressed: () => setState(() => _limite += taillePageEtape),
                            icon: const Icon(Icons.expand_more),
                            label: Text(l.afficherPlus(pieces.length)),
                          ),
                        ),
                      );
                    }
                    final p = pieces[i];
                    return LignePiece(
                      p: p,
                      sousTitre: widget.infos?.call(context, ref, p),
                      actions: [
                        ...widget.actions(context, ref, p),
                        if (recul) BoutonRetour(pieceId: p.piece.id),
                      ],
                    );
                  },
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

Widget _boutonAvancer(BuildContext context, WidgetRef ref, PieceSuivi p, {String? libelle}) {
  final l = context.l10n;
  return FilledButton.tonalIcon(
    key: Key('avancer-${p.piece.id}'),
    onPressed: () => executerAvance(
      context,
      ref,
      () => ref.read(fluxRepoProvider).avancer(p.piece.id, acteur: ref.read(acteurProvider)),
      pieceId: p.piece.id,
      numero: p.numero,
    ),
    icon: const Icon(Icons.arrow_forward),
    label: Text(libelle ?? l.etapeSuivante),
  );
}

// ======================================================================= Archive
class ArchivePage extends ConsumerWidget {
  const ArchivePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final prix = aLeDroit(ref, Droit.voirPrix);
    return PageEtape(
      etape: EtapeCode.archive,
      vide: l.aucuneArchive,
      infos: (context, _, p) => !prix || p.piece.prixFinal == null
          ? null
          : Text('${montantDa(context, p.piece.prixFinal!)} / ${l.unitePiece}', style: const TextStyle(fontSize: 12)),
      actions: (_, _, _) => const [],
    );
  }
}
