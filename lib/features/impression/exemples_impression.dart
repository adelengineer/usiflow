import 'dart:typed_data';

import '../../data/db/database.dart';
import '../../data/repositories/atelier_repository.dart';
import '../../data/repositories/devis_repository.dart';
import '../../data/repositories/journee_repository.dart';
import '../../data/repositories/livraisons_repository.dart';
import '../../data/repositories/rapport_repository.dart';
import '../../l10n/l10n.dart';
import 'documents_pdf.dart';
import 'modele_impression.dart';

/// Données d'EXEMPLE pour l'aperçu des modèles d'impression (Paramètres → Impression).
/// Rien n'est enregistré ; les montants ne sont que des exemples d'affichage.
class ExemplesImpression {
  ExemplesImpression(this.maintenant);
  final DateTime maintenant;

  DateTime get _t => maintenant;

  Client get client => Client(
        id: 'exemple-client',
        createdAt: _t,
        updatedAt: _t,
        rev: 0,
        supprime: false,
        societe: 'Client Exemple SARL',
        societeNormalisee: 'client exemple sarl',
        adresse: 'Zone industrielle, Blida',
        nif: '000000000000000',
        rc: '00/00-0000000B00',
        nis: '000000000000000',
        articleImposition: '00000000000',
        actif: true,
      );

  BonLivraison get bon => BonLivraison(
        livraison: Livraison(
          id: 'exemple-bl',
          createdAt: _t,
          updatedAt: _t,
          rev: 0,
          supprime: false,
          numeroBl: 'BL-${_t.year}-00042',
          clientId: 'exemple-client',
          date: _t,
          recuPar: 'M. Exemple',
          statut: 'valide',
        ),
        societe: 'Client Exemple SARL',
        lignes: const [
          (numero: 'CMD-2026-00120-01', designation: 'Axe Ø40 h7', quantite: 10, prixUnitaire: 1500),
          (numero: 'CMD-2026-00120-02', designation: 'Bride DN80', quantite: 4, prixUnitaire: 3200),
          (numero: 'CMD-2026-00121-01', designation: 'Douille bronze', quantite: 20, prixUnitaire: 450),
        ],
      );

  Facture facture({double? tvaPct}) {
    final ht = bon.montant;
    return Facture(
      id: 'exemple-facture',
      createdAt: _t,
      updatedAt: _t,
      rev: 0,
      supprime: false,
      numero: 'FAC-${_t.year}-00042',
      clientId: 'exemple-client',
      livraisonId: 'exemple-bl',
      date: _t,
      montantHt: ht,
      tauxTvaPct: tvaPct,
      montantTtc: tvaPct == null ? ht : double.parse((ht * (1 + tvaPct / 100)).toStringAsFixed(2)),
      statut: 'emise',
    );
  }

  DevisDetail get devis => DevisDetail(
        devis: DevisEntete(
          id: 'exemple-devis',
          createdAt: _t,
          updatedAt: _t,
          rev: 0,
          supprime: false,
          numero: 'DEV-${_t.year}-00042',
          clientId: 'exemple-client',
          date: _t,
          validiteJours: 30,
          statut: 'brouillon',
          version: 1,
        ),
        societe: 'Client Exemple SARL',
        lignes: [
          for (final (i, (d, r, q, p)) in [('Axe Ø40 h7', 'AX-40', 10, 1500.0), ('Bride DN80', 'BR-80', 4, 3200.0)].indexed)
            DevisLigne(
              id: 'exemple-ligne-$i',
              createdAt: _t,
              updatedAt: _t,
              rev: 0,
              supprime: false,
              devisId: 'exemple-devis',
              ordre: i,
              designation: d,
              reference: r,
              quantite: q,
              prixUnitaire: p,
            ),
        ],
      );

  List<TravailEnFile> get travaux => [
        TravailEnFile(
          affectation: Affectation(
            id: 'exemple-affectation',
            createdAt: _t,
            updatedAt: _t,
            rev: 0,
            supprime: false,
            operationId: 'exemple-operation',
            machineId: 'exemple-machine',
            ouvrierId: 'exemple-ouvrier',
            quantite: 10,
            rangFile: 1,
            statut: 'en_file',
            retouche: false,
          ),
          pieceId: 'exemple-piece',
          numero: 'CMD-2026-00120-01',
          designation: 'Axe Ø40 h7',
          operation: 'Tournage',
          priorite: 'normale',
          delai: _t.add(const Duration(days: 5)),
          machineNom: 'Tour CN 1',
          ouvrierNom: 'Ouvrier exemple',
          brut: 'Rond Ø45 × 120',
        ),
      ];

  RapportSemaine get rapport => RapportSemaine(
        debut: RapportRepository.lundi(_t),
        fin: RapportRepository.lundi(_t).add(const Duration(days: 7)),
        commandesRecues: 12,
        piecesCommandees: 30,
        blEmis: 5,
        piecesLivrees: 22,
        montantLivreHt: 48600,
        encaisse: 31000,
        piecesControlees: 25,
        piecesRejetees: 1,
        enRetard: const [],
        arrets: const ArretsDuJour(arrets: [], parMotif: [], parOuvrier: [], parMachine: []),
        trs: const [],
      );

  /// PDF d'exemple du document [type] avec les réglages de [docs].
  Future<Uint8List> pdf(DocumentsPdf docs, TypeDocument type, {List<Motif> motifsPause = const [], double? tvaPct}) => switch (type) {
        TypeDocument.facture => docs.facture(facture(tvaPct: tvaPct), bon, client: client),
        TypeDocument.bonLivraison => docs.bonLivraison(bon, client: client, avecPrix: true),
        TypeDocument.devis => docs.devis(devis, client: client),
        TypeDocument.ficheSuiveuse => docs.fichesSuiveuses(travaux, motifsPause: motifsPause, libelleMotif: docs.l.libelleMotif),
        TypeDocument.rapport => docs.rapportSemaine(rapport, libelleMotif: (m) => m == null ? docs.l.motifInconnu : docs.l.libelleMotif(m)),
      };
}
