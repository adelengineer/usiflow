import 'package:material_ui/material_ui.dart';

/// Fichier de thème unique d'UsiFlow : couleurs, polices, tailles.
///
/// Toute la charte de la maquette est ici. Changer une couleur ou une taille
/// = modifier UNE ligne de ce fichier.
abstract final class AppColors {
  // Charte (maquette validée)
  static const Color bleuNuit = Color(0xFF0F2A44); // barre latérale, titres
  static const Color bleuAcier = Color(0xFF1F5F8B); // action principale
  static const Color ambre = Color(0xFFF2B35B); // logo, accent
  static const Color vert = Color(0xFF15803D); // OK, conforme, connecté, DÉBUT
  static const Color orange = Color(0xFFB45309); // pause, hors ligne
  static const Color rouge = Color(0xFFB91C1C); // retard, erreur
  static const Color fond = Color(0xFFF3F5F7); // fond des écrans

  // Dérivées utilisées par la maquette
  static const Color texte = Color(0xFF1B2733);
  static const Color texteSecondaire = Color(0xFF5B6B7B);
  static const Color bordure = Color(0xFFD5DCE3);
  static const Color bordureChamp = Color(0xFFB8C3CE);
  static const Color separateur = Color(0xFFE6EAEE);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color navActif = Color(0xFF23476E);
  static const Color navTexte = Color(0xFFC9D6E3);
  static const Color badge = Color(0xFF3B6A93);
  static const Color rejete = Color(0xFFC2410C); // rejetée au contrôle
  static const Color infoFond = Color(0xFFE8EFF6);
  static const Color alerteFond = Color(0xFFFFF4E5);
  static const Color alerteTexte = Color(0xFF7A3E00);
  static const Color erreurFond = Color(0xFFFDECEC);
  static const Color succesFond = Color(0xFFE8F5EC);
  static const Color neutreFond = Color(0xFFEEF1F4);
  static const Color neutreTexte = Color(0xFF4A5866);
  static const Color ouvrier = Color(0xFF6D28D9); // noms d'ouvriers, toujours avec l'icône personne
  static const Color enLigne = Color(0xFF4ADE80); // point « serveur actif » sur fond bleu nuit

  // Palette validée par Adel (2026-12-12) : une couleur par ÉTAPE…
  static const Color etapeCommande = Color(0xFF1F5F8B);
  static const Color etapePreparation = Color(0xFF7E3AF2);
  static const Color etapeAchats = Color(0xFFC2410C);
  static const Color etapeFabrication = Color(0xFF0F766E);
  static const Color etapeControle = Color(0xFFBE185D);
  static const Color etapeTarification = Color(0xFF854D0E);
  static const Color etapeLivraison = Color(0xFF4338CA);
  static const Color etapePaiement = Color(0xFF15803D);
  static const Color etapeArchive = Color(0xFF64748B);

  // … et une couleur par STATUT (texte sur fond clair).
  static const Color statutEnCours = Color(0xFF15803D);
  static const Color statutEnCoursFond = Color(0xFFDCFCE7);
  static const Color statutPause = Color(0xFFB45309);
  static const Color statutPauseFond = Color(0xFFFEF3C7);
  static const Color statutPasCommence = Color(0xFF475467);
  static const Color statutPasCommenceFond = Color(0xFFE4E7EC);
  static const Color statutRetard = Color(0xFFB91C1C);
  static const Color statutRetardFond = Color(0xFFFEE2E2);
  static const Color statutRejete = Color(0xFF7F1D1D);
  static const Color statutRejeteFond = Color(0xFFFECACA);
  static const Color statutTermine = Color(0xFF0F2A44);
  static const Color statutTermineFond = Color(0xFFDBEAFE);
}

/// Couleur d'une étape d'après son code (`commande`, `ingenieur`…) ; étape inconnue = bleu acier.
Color couleurEtape(String code) => switch (code) {
  'commande' => AppColors.etapeCommande,
  'ingenieur' => AppColors.etapePreparation,
  'achats' => AppColors.etapeAchats,
  'fabrication' => AppColors.etapeFabrication,
  'controle' => AppColors.etapeControle,
  'tarification' => AppColors.etapeTarification,
  'livraison' => AppColors.etapeLivraison,
  'paiement' => AppColors.etapePaiement,
  'archive' => AppColors.etapeArchive,
  _ => AppColors.bleuAcier,
};

abstract final class AppFonts {
  static const String latin = 'IBMPlexSans';
  static const String arabe = 'IBMPlexSansArabic';

  /// Police principale selon la langue ; l'autre sert de repli pour les
  /// termes mélangés (ex. « الـ gamme »).
  static String principale(Locale locale) => locale.languageCode == 'ar' ? arabe : latin;
  static List<String> repli(Locale locale) => [locale.languageCode == 'ar' ? latin : arabe];
}

abstract final class AppSizes {
  static const double rayon = 8; // boutons, champs
  static const double rayonCarte = 12;
  static const double hauteurBouton = 44; // cible tactile minimale (PC)
  static const double hauteurChamp = 44;
  static const double largeurBarreLaterale = 252;
  static const double hauteurBoutonAtelier = 96; // boutons « gants » sur téléphone
  static const double touchePin = 76; // touches du clavier PIN
  static const double espace = 16;

  /// Place sous la dernière ligne d'une liste : ses boutons passent au-dessus d'un message.
  static const EdgeInsets basDeListe = EdgeInsets.only(bottom: 76);
}

/// Construit le ThemeData d'UsiFlow pour une langue donnée.
ThemeData buildAppTheme(Locale locale) {
  final font = AppFonts.principale(locale);
  final fallback = AppFonts.repli(locale);
  final scheme = ColorScheme.fromSeed(seedColor: AppColors.bleuAcier, brightness: Brightness.light).copyWith(
    primary: AppColors.bleuAcier,
    onPrimary: Colors.white,
    secondary: AppColors.ambre,
    onSecondary: AppColors.bleuNuit,
    error: AppColors.rouge,
    surface: AppColors.surface,
    onSurface: AppColors.texte,
    outline: AppColors.bordureChamp,
    outlineVariant: AppColors.bordure,
  );

  final base = ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: AppColors.fond,
    fontFamily: font,
    fontFamilyFallback: fallback,
    visualDensity: VisualDensity.standard,
  );

  final shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppSizes.rayon));
  const minSize = Size(64, AppSizes.hauteurBouton);
  // Police explicite : un style de bouton sans famille remplace celle du thème
  // (sous Windows le texte des boutons sortait en Segoe UI).
  final btnText = TextStyle(fontFamily: font, fontFamilyFallback: fallback, fontWeight: FontWeight.w700, fontSize: 14);

  OutlineInputBorder border(Color c, [double w = 1]) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(AppSizes.rayon),
    borderSide: BorderSide(color: c, width: w),
  );

  return base.copyWith(
    textTheme: base.textTheme.apply(bodyColor: AppColors.texte, displayColor: AppColors.bleuNuit),
    appBarTheme: const AppBarTheme(backgroundColor: AppColors.bleuNuit, foregroundColor: Colors.white, elevation: 0, centerTitle: false),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.bleuAcier,
        foregroundColor: Colors.white,
        minimumSize: minSize,
        shape: shape,
        textStyle: btnText,
        padding: const EdgeInsets.symmetric(horizontal: 16),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.bleuAcier,
        side: const BorderSide(color: AppColors.bleuAcier),
        minimumSize: minSize,
        shape: shape,
        textStyle: btnText,
        padding: const EdgeInsets.symmetric(horizontal: 14),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(foregroundColor: AppColors.bleuAcier, minimumSize: minSize, shape: shape, textStyle: btnText),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      isDense: false,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      border: border(AppColors.bordureChamp),
      enabledBorder: border(AppColors.bordureChamp),
      focusedBorder: border(AppColors.bleuAcier, 2),
      errorBorder: border(AppColors.rouge),
      focusedErrorBorder: border(AppColors.rouge, 2),
      labelStyle: TextStyle(fontFamily: font, fontFamilyFallback: fallback, color: AppColors.texteSecondaire),
      hintStyle: TextStyle(fontFamily: font, fontFamilyFallback: fallback, color: AppColors.texteSecondaire),
    ),
    cardTheme: CardThemeData(
      color: Colors.white,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSizes.rayonCarte),
        side: const BorderSide(color: AppColors.bordure),
      ),
    ),
    dividerTheme: const DividerThemeData(color: AppColors.separateur, thickness: 1, space: 1),
    dialogTheme: DialogThemeData(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppSizes.rayonCarte)),
    ),
    datePickerTheme: DatePickerThemeData(
      headerHelpStyle: TextStyle(fontFamily: font, fontFamilyFallback: fallback, fontSize: 11),
      headerHeadlineStyle: TextStyle(fontFamily: font, fontFamilyFallback: fallback, fontSize: 20, fontWeight: FontWeight.w600),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      width: 520,
      backgroundColor: AppColors.bleuNuit,
      contentTextStyle: TextStyle(fontFamily: font, fontFamilyFallback: fallback, color: Colors.white),
      actionTextColor: AppColors.ambre,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppSizes.rayon)),
    ),
    chipTheme: base.chipTheme.copyWith(
      side: const BorderSide(color: AppColors.bordure),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
    ),
    tabBarTheme: TabBarThemeData(
      labelColor: AppColors.bleuNuit,
      unselectedLabelColor: AppColors.texteSecondaire,
      indicatorColor: AppColors.bleuAcier,
      labelStyle: TextStyle(fontFamily: font, fontFamilyFallback: fallback, fontWeight: FontWeight.w700),
      unselectedLabelStyle: TextStyle(fontFamily: font, fontFamilyFallback: fallback),
    ),
  );
}
