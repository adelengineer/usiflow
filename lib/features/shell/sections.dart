import 'package:material_ui/material_ui.dart';

import '../../domain/etapes.dart';
import '../../domain/permissions.dart';
import '../../l10n/l10n.dart';

/// Écrans du PC (barre latérale de la maquette), dans l'ordre d'affichage.
enum Section {
  todo('a-faire', Icons.bolt_outlined),
  suivi('suivi', Icons.view_kanban_outlined),
  commandes('commandes', Icons.receipt_long_outlined),
  devis('devis', Icons.request_quote_outlined),
  preparation('preparation', Icons.architecture),
  affectation('affectation', Icons.precision_manufacturing_outlined),
  saisie('saisie', Icons.edit_note_outlined),
  sousTraitance('sous-traitance', Icons.outbound_outlined),
  journee('journee', Icons.today_outlined),
  achats('achats', Icons.shopping_cart_outlined),
  stock('stock', Icons.warehouse_outlined),
  controle('controle', Icons.fact_check_outlined),
  tarification('tarification', Icons.calculate_outlined),
  livraison('livraison', Icons.local_shipping_outlined),
  archive('archive', Icons.inventory_2_outlined),
  notifications('notifications', Icons.notifications_outlined),
  parametres('parametres', Icons.settings_outlined);

  const Section(this.chemin, this.icone);
  final String chemin;
  final IconData icone;

  String get route => '/app/$chemin';

  /// Étape représentée par l'écran (pour sa couleur), null pour les écrans transverses.
  String? get etape => switch (this) {
    commandes => 'commande',
    devis => 'tarification',
    preparation => 'ingenieur',
    achats || stock => 'achats',
    affectation || saisie || journee || sousTraitance => 'fabrication',
    controle => 'controle',
    tarification => 'tarification',
    livraison => 'livraison',
    archive => 'archive',
    _ => null,
  };

  static Section? depuisChemin(String c) {
    for (final s in values) {
      if (s.chemin == c) return s;
    }
    return null;
  }

  /// Qui voit quel écran (dérivé des permissions du rôle).
  bool autorisee(Permissions p) => switch (this) {
    todo => p.a(Droit.affecter) || p.estAdmin,
    suivi => EtapeCode.values.any(p.voit),
    commandes => p.voit(EtapeCode.commande),
    devis => p.voit(EtapeCode.commande) && p.a(Droit.voirPrix),
    preparation => p.voit(EtapeCode.ingenieur),
    affectation => p.a(Droit.affecter),
    saisie => p.a(Droit.affecter),
    sousTraitance => p.a(Droit.affecter),
    journee => p.a(Droit.affecter),
    achats => p.voit(EtapeCode.achats),
    stock => p.voit(EtapeCode.achats),
    controle => p.voit(EtapeCode.controle),
    tarification => p.voit(EtapeCode.tarification) && p.a(Droit.voirPrix),
    livraison => p.voit(EtapeCode.livraison) || p.voit(EtapeCode.paiement),
    archive => p.voit(EtapeCode.archive),
    notifications => p.a(Droit.affecter),
    parametres => p.a(Droit.parametres),
  };

  String titre(AppLocalizations l) => switch (this) {
    todo => l.navTodo,
    suivi => l.navSuivi,
    commandes => l.navCommandes,
    devis => l.navDevis,
    preparation => l.navPreparation,
    affectation => l.navAffectation,
    saisie => l.navSaisie,
    sousTraitance => l.navSousTraitance,
    journee => l.navJournee,
    achats => l.navAchats,
    stock => l.navStock,
    controle => l.navControle,
    tarification => l.navTarification,
    livraison => l.navLivraison,
    archive => l.navArchive,
    notifications => l.navNotifications,
    parametres => l.navParametres,
  };

  String sousTitre(AppLocalizations l) => switch (this) {
    todo => l.sousTitreTodo,
    suivi => l.sousTitreSuivi,
    commandes => l.sousTitreCommandes,
    devis => l.sousTitreDevis,
    preparation => l.sousTitrePreparation,
    affectation => l.sousTitreAffectation,
    saisie => l.sousTitreSaisie,
    sousTraitance => l.sousTitreSousTraitance,
    journee => l.sousTitreJournee,
    achats => l.sousTitreAchats,
    stock => l.sousTitreStock,
    controle => l.sousTitreControle,
    tarification => l.sousTitreTarification,
    livraison => l.sousTitreLivraison,
    archive => l.sousTitreArchive,
    notifications => l.sousTitreNotifications,
    parametres => l.sousTitreParametres,
  };

  /// Conseils de la visite guidée (une ligne = un conseil).
  String visite(AppLocalizations l) => switch (this) {
        todo => l.visiteTodo,
        suivi => l.visiteSuivi,
        commandes => l.visiteCommandes,
        devis => l.visiteDevis,
        preparation => l.visitePreparation,
        affectation => l.visiteAffectation,
        saisie => l.visiteSaisie,
        sousTraitance => l.visiteSousTraitance,
        journee => l.visiteJournee,
        achats => l.visiteAchats,
        stock => l.visiteStock,
        controle => l.visiteControle,
        tarification => l.visiteTarification,
        livraison => l.visiteLivraison,
        archive => l.visiteArchive,
        notifications => l.visiteNotifications,
        parametres => l.visiteParametres,
      };

  /// Premier écran après connexion = « que dois-je faire maintenant » pour CE rôle (§ 5).
  static Section accueil(Permissions p) {
    for (final s in values) {
      if (s.autorisee(p)) return s;
    }
    return suivi;
  }
}

/// Icône du métier de l'utilisateur connecté (badge sur le logo), déduite de ses droits :
/// la plus « haute » responsabilité l'emporte.
IconData iconeMetier(Permissions p) {
  if (p.estAdmin) return Icons.admin_panel_settings;
  if (p.a(Droit.affecter)) return Icons.assignment_ind;
  if (p.confirme(EtapeCode.ingenieur)) return Icons.architecture;
  if (p.confirme(EtapeCode.controle)) return Icons.straighten;
  if (p.confirme(EtapeCode.achats)) return Icons.inventory_2;
  if (p.confirme(EtapeCode.tarification) || p.confirme(EtapeCode.paiement)) return Icons.payments;
  if (p.confirme(EtapeCode.livraison)) return Icons.local_shipping;
  if (p.confirme(EtapeCode.commande)) return Icons.receipt_long;
  return Icons.handyman;
}

/// Groupes de la barre latérale, dans l'ordre du parcours d'une pièce.
/// Notifications (cloche en haut) et Paramètres (fixé en bas) n'y sont pas.
enum GroupeNav {
  general([Section.todo, Section.suivi]),
  bureau([Section.devis, Section.commandes]),
  preparation([Section.preparation, Section.achats, Section.stock]),
  production([Section.affectation, Section.saisie, Section.sousTraitance, Section.journee]),
  cloture([Section.controle, Section.tarification, Section.livraison, Section.archive]);

  const GroupeNav(this.sections);
  final List<Section> sections;

  String titre(AppLocalizations l) => switch (this) {
    general => l.groupeGeneral,
    bureau => l.groupeBureau,
    preparation => l.groupePreparation,
    production => l.groupeProduction,
    cloture => l.groupeCloture,
  };
}
