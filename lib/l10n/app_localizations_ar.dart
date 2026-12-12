// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appName => 'UsiFlow';

  @override
  String get actionEnregistrer => 'حفظ';

  @override
  String get actionAnnuler => 'إلغاء';

  @override
  String get actionFermer => 'إغلاق';

  @override
  String get actionModifier => 'تعديل';

  @override
  String get actionSupprimer => 'حذف';

  @override
  String get actionArchiver => 'أرشفة';

  @override
  String get actionReactiver => 'إعادة التفعيل';

  @override
  String get actionAjouter => '+ إضافة';

  @override
  String get actionContinuer => 'متابعة';

  @override
  String get actionRetour => 'رجوع';

  @override
  String get actionReessayer => 'إعادة المحاولة';

  @override
  String get actionConfirmer => 'تأكيد';

  @override
  String get actionAnnulerToast => 'تراجع';

  @override
  String get champObligatoire => 'حقل إجباري';

  @override
  String get marqueObligatoire => '* إجباري';

  @override
  String get optionnel => 'اختياري';

  @override
  String get oui => 'نعم';

  @override
  String get non => 'لا';

  @override
  String get jamais => 'أبدًا';

  @override
  String get langue => 'اللغة';

  @override
  String get langueFr => 'Français';

  @override
  String get langueAr => 'العربية';

  @override
  String get langueEn => 'English';

  @override
  String erreurInattendue(String detail) {
    return 'حدث خطأ: $detail';
  }

  @override
  String get chargement => 'جارٍ التحميل…';

  @override
  String get modeTitre => 'كيف سيُستعمل هذا الجهاز؟';

  @override
  String get modeSousTitre =>
      'يتم هذا الاختيار مرة واحدة، ويمكن تغييره لاحقًا من Paramètres ← Appareils.';

  @override
  String get modeServeur => 'Serveur (الحاسوب الرئيسي)';

  @override
  String get modeServeurDesc =>
      'يحمل قاعدة البيانات والـ plans والـ licence. Serveur واحد فقط في الورشة، والأجهزة الأخرى تتصل به عبر الشبكة المحلية دون إنترنت.';

  @override
  String get modePosteClient => 'Poste client (حاسوب آخر في المكتب)';

  @override
  String get modePosteClientDesc =>
      'يتصل بالـ Serveur، ويستمر في العمل دون اتصال بنسخة محلية، ويرسل العمليات عند عودة الشبكة.';

  @override
  String get modeTelephone => 'هاتف / لوحة في الورشة';

  @override
  String get modeTelephoneDesc =>
      'للعمال: دخول بالـ PIN، أزرار كبيرة، يعمل دون اتصال.';

  @override
  String get modeUnSeulServeur =>
      'تنبيه: Serveur واحد فقط في الورشة. إذا كان موجودًا، اختر « Poste client ».';

  @override
  String get assistantTitre => 'التشغيل الأول للـ Serveur';

  @override
  String get assistantSousTitre =>
      'معلومتان تكفيان للبدء. الآلات والعمال والزبائن تُضاف بعد ذلك في Paramètres.';

  @override
  String get assistantAtelier => 'ورشتك';

  @override
  String get nomAtelier => 'اسم الورشة';

  @override
  String get assistantResponsable => 'حساب المسؤول (Admin)';

  @override
  String get assistantCreer => 'إنشاء وفتح UsiFlow';

  @override
  String get nom => 'الاسم';

  @override
  String get nomComplet => 'الاسم واللقب';

  @override
  String get identifiant => 'المعرّف (الدخول من الحاسوب)';

  @override
  String get motDePasse => 'كلمة السر';

  @override
  String get motDePasseConfirmation => 'تأكيد كلمة السر';

  @override
  String get motDePasseConserver => 'اتركه فارغًا لعدم التغيير';

  @override
  String pin(int longueur) {
    return 'PIN الهاتف ($longueur أرقام)';
  }

  @override
  String get fonction => 'الوظيفة (نص حر)';

  @override
  String get roles => 'الأدوار';

  @override
  String get fichePapierDefaut => 'ورقة المتابعة افتراضيًا';

  @override
  String get fichePapierDefautAide =>
      'يفتح طباعة الـ fiche suiveuse عند كل تعيين. لا يمنع الطباعة لغيره.';

  @override
  String erreurMotDePasseCourt(int min) {
    return '$min أحرف على الأقل.';
  }

  @override
  String get erreurMotsDePasseDifferents => 'كلمتا السر غير متطابقتين.';

  @override
  String erreurPin(int longueur) {
    return 'يجب أن يتكون الـ PIN من $longueur أرقام بالضبط.';
  }

  @override
  String get erreurIdentifiantPris => 'هذا المعرّف مستعمل من قبل.';

  @override
  String get erreurAucunAcces =>
      'يلزم وسيلة دخول واحدة على الأقل: كلمة سر (حاسوب) أو PIN (هاتف).';

  @override
  String get erreurMotDePasseSansIdentifiant =>
      'كلمة سر الحاسوب تحتاج إلى معرّف.';

  @override
  String get erreurAucunRole => 'اختر دورًا واحدًا على الأقل.';

  @override
  String get connexionServeurTitre => 'الاتصال بالـ Serveur';

  @override
  String get connexionServeurSousTitre =>
      'الـ Serveur هو الحاسوب الرئيسي للورشة. يجب أن يكون مشغَّلًا وعلى نفس الشبكة (Wi-Fi أو كابل).';

  @override
  String get adresseServeur => 'عنوان IP للـ Serveur';

  @override
  String get adresseServeurExemple => 'مثال 192.168.1.10';

  @override
  String get port => 'المنفذ (Port)';

  @override
  String get nomAppareil => 'اسم هذا الجهاز';

  @override
  String get nomAppareilExemple => 'مثال: هاتف Tour CN 1';

  @override
  String get codeAppairage => 'رمز الربط';

  @override
  String get codeAppairageAide =>
      'يظهر على الـ Serveur: Paramètres ← Appareils ← ربط جهاز.';

  @override
  String get testerConnexion => 'اختبار الاتصال';

  @override
  String serveurTrouve(String atelier) {
    return 'تم العثور على الـ Serveur: $atelier';
  }

  @override
  String get serveurInjoignable =>
      'تعذّر الوصول إلى الـ Serveur. تحقق من العنوان والـ Wi-Fi وأن UsiFlow مفتوح على الـ Serveur.';

  @override
  String versionIncompatible(String serveur, String local) {
    return 'نسختان مختلفتان: حدّث UsiFlow على هذا الجهاز (Serveur: $serveur، الجهاز: $local).';
  }

  @override
  String get appairer => 'ربط ومزامنة';

  @override
  String get codeInvalide =>
      'رمز الربط غير صحيح أو منتهي. أنشئ رمزًا جديدًا على الـ Serveur.';

  @override
  String get appareilDesactive => 'تم تعطيل هذا الجهاز من طرف المسؤول.';

  @override
  String get synchronisationEnCours => 'جارٍ المزامنة…';

  @override
  String synchronisationReussie(int lignes) {
    return 'تم استلام $lignes عنصر من الـ Serveur.';
  }

  @override
  String get connexionTitre => 'تسجيل الدخول';

  @override
  String get seConnecter => 'دخول';

  @override
  String get erreurIdentifiants => 'المعرّف أو كلمة السر غير صحيحة.';

  @override
  String erreurVerrouille(int minutes) {
    return 'محاولات كثيرة. أعد المحاولة بعد $minutes دقيقة أو اطلب من المسؤول.';
  }

  @override
  String get erreurCompteArchive => 'هذا الحساب مؤرشف.';

  @override
  String erreurPinIncorrect(int restants) {
    return 'PIN غير صحيح. بقيت $restants محاولة.';
  }

  @override
  String get quiEtesVous => 'من أنت؟';

  @override
  String get dernier => 'الأخير';

  @override
  String get codePin => 'رمز PIN';

  @override
  String get effacer => 'مسح';

  @override
  String get ok => 'OK';

  @override
  String get aucunUtilisateurPin =>
      'لا يوجد مستخدم له PIN. يضيفه المسؤول في Paramètres ← Utilisateurs.';

  @override
  String get changerUtilisateur => 'تغيير المستخدم';

  @override
  String get deconnexion => 'تسجيل الخروج';

  @override
  String get rechercher => 'بحث: رقم الطلبية، القطعة، الـ BL، الشركة…';

  @override
  String get rechercheAucun => 'لا توجد نتائج.';

  @override
  String get rechercheAide =>
      'النتائج تظهر أثناء الكتابة · Entrée يفتح البطاقة';

  @override
  String get nouvelleCommande => '+ طلبية جديدة';

  @override
  String serveurActif(int appareils) {
    return 'الـ Serveur يعمل · $appareils جهاز مربوط';
  }

  @override
  String get posteConnecte => 'متصل بالـ Serveur';

  @override
  String get horsLigne => 'غير متصل (Hors ligne)';

  @override
  String actionsEnAttente(int n) {
    return '$n عملية تنتظر الإرسال';
  }

  @override
  String get toutEstEnvoye => 'كل شيء أُرسل';

  @override
  String get sauvegardeNonConfiguree => 'النسخ الاحتياطي: يجب ضبطه';

  @override
  String get moduleAVenirTitre => 'وحدة قيد الإنشاء';

  @override
  String get moduleAVenir =>
      'هذه الشاشة تأتي في مرحلة البناء القادمة. قاعدة البيانات جاهزة لها من الآن.';

  @override
  String get accesRefuse => 'ليس لديك صلاحية لهذه الشاشة.';

  @override
  String get navTodo => 'ماذا أفعل الآن';

  @override
  String get sousTitreTodo => 'ما يحتاج إلى إجراء الآن';

  @override
  String get navSuivi => 'تتبع القطع';

  @override
  String get sousTitreSuivi => 'كل القطع الجارية حسب المرحلة';

  @override
  String get navCommandes => 'الطلبيات (Commandes)';

  @override
  String get sousTitreCommandes => 'الشركة أولًا ثم القطعة';

  @override
  String get navAffectation => 'التوزيع (Affectation)';

  @override
  String get sousTitreAffectation => 'اسحب القطعة نحو آلة';

  @override
  String get navSaisie => 'إدخال ورقة المتابعة';

  @override
  String get sousTitreSaisie => 'ورقة تُملأ عند الآلة ثم تُدخل هنا';

  @override
  String get navAchats => 'المشتريات (Achats)';

  @override
  String get sousTitreAchats => 'المواد المطلوب شراؤها مجمعة حسب المادة';

  @override
  String get navControle => 'المراقبة (Contrôle)';

  @override
  String get sousTitreControle => 'القطع المنتهية، الأقدم والمستعجلة أولًا';

  @override
  String get navTarification => 'التسعير (Tarification)';

  @override
  String get sousTitreTarification => 'القطع المقبولة: الحساب ثم تحديد السعر';

  @override
  String get navLivraison => 'التسليم والدفع';

  @override
  String get sousTitreLivraison => 'BL لكل زبون ثم الدفعات الكاملة أو الجزئية';

  @override
  String get navArchive => 'الأرشيف';

  @override
  String get sousTitreArchive => 'القطع المسلمة والمدفوعة';

  @override
  String get navNotifications => 'الإشعارات';

  @override
  String get sousTitreNotifications =>
      'القطع المرفوضة لإعادة التعيين، والتنبيهات';

  @override
  String get navParametres => 'الإعدادات (Paramètres)';

  @override
  String get sousTitreParametres =>
      'كل شيء قابل للتعديل، لا شيء مكتوب داخل الكود';

  @override
  String get tuileAAffecter => 'للتعيين';

  @override
  String get tuileAideAAffecter => 'جاهزة، بدون آلة';

  @override
  String get tuileRejetees => 'مرفوضة';

  @override
  String get tuileAideRejetees => 'عائدة من المراقبة';

  @override
  String get tuileEnRetard => 'متأخرة';

  @override
  String get tuileAideEnRetard => 'تجاوزت الأجل';

  @override
  String get tuileTempsAVerifier => 'زمن للتحقق';

  @override
  String get tuileAideTempsAVerifier => 'غير مُدخل أو خارج الدوام';

  @override
  String get tuileMatiereNonAchetee => 'مادة لم تُشترَ';

  @override
  String get tuileAideMatiereNonAchetee => 'بانتظار المشتريات';

  @override
  String get tuileFichesNonRendues => 'أوراق لم تُرجَع';

  @override
  String get tuileAideFichesNonRendues => 'مطبوعة ولم تُدخل بعد';

  @override
  String get machines => 'الآلات';

  @override
  String get aucuneMachine =>
      'لا توجد آلات بعد. تُضاف في Paramètres ← Machines.';

  @override
  String get machineActive => 'في الخدمة';

  @override
  String get machineEnPanne => 'معطّلة';

  @override
  String bienvenue(String nom) {
    return 'مرحبًا $nom';
  }

  @override
  String get etapeCommande => 'الطلبية (Commande)';

  @override
  String get etapeIngenieur => 'التحضير (Ingénieur)';

  @override
  String get etapeAchats => 'شراء المادة (Achats)';

  @override
  String get etapeFabrication => 'التصنيع (Fabrication)';

  @override
  String get etapeControle => 'المراقبة (Contrôle)';

  @override
  String get etapeTarification => 'التسعير (Tarification)';

  @override
  String get etapeLivraison => 'التسليم (Livraison)';

  @override
  String get etapePaiement => 'الدفع (Paiement)';

  @override
  String get etapeArchive => 'الأرشيف (Archive)';

  @override
  String get roleResponsable => 'المسؤول (Responsable)';

  @override
  String get roleIngenieur => 'المهندس (Méthodes)';

  @override
  String get roleAchats => 'المشتريات (Achats)';

  @override
  String get roleOuvrier => 'العامل (Ouvrier)';

  @override
  String get roleControle => 'مراقبة الجودة';

  @override
  String get roleFacturation => 'التسعير والفوترة';

  @override
  String get roleLivraison => 'التسليم (Livraison)';

  @override
  String get droitAdmin => 'كل الصلاحيات (Admin)';

  @override
  String get droitVoirPrix => 'رؤية الأسعار';

  @override
  String get droitVoirClients => 'رؤية الزبائن';

  @override
  String get droitAffecter => 'التعيين (Affecter)';

  @override
  String get droitRetourArriere => 'التراجع (Retour arrière)';

  @override
  String get droitParametres => 'الإعدادات (Paramètres)';

  @override
  String get motifPanne => 'عطل (Panne)';

  @override
  String get motifManqueMatiere => 'نقص المادة';

  @override
  String get motifReglage => 'ضبط (Réglage)';

  @override
  String get motifAttenteControle => 'انتظار المراقبة';

  @override
  String get motifPause => 'استراحة';

  @override
  String get motifCoupure => 'انقطاع الكهرباء';

  @override
  String get motifCoteHorsTolerance => 'cote خارج التسامح';

  @override
  String get motifEtatSurface => 'حالة السطح (État de surface)';

  @override
  String get motifConfirmeParErreur => 'تأكيد بالخطأ';

  @override
  String get motifErreurSaisie => 'خطأ في الإدخال';

  @override
  String get motifDemandeClient => 'طلب الزبون';

  @override
  String get motifAutre => 'سبب آخر';

  @override
  String get prioriteUrgente => 'مستعجلة';

  @override
  String get prioriteNormale => 'عادية';

  @override
  String get prioriteBasse => 'منخفضة';

  @override
  String get ongletUtilisateurs => 'المستخدمون';

  @override
  String get ongletRoles => 'الأدوار';

  @override
  String get ongletAppareils => 'الأجهزة';

  @override
  String get ongletMachines => 'الآلات';

  @override
  String get ongletEtapes => 'المراحل';

  @override
  String get ongletMotifs => 'الأسباب';

  @override
  String get ongletTarification => 'التسعير';

  @override
  String get ongletNumerotation => 'الترقيم';

  @override
  String get ongletEntreprise => 'المؤسسة';

  @override
  String get colNom => 'الاسم';

  @override
  String get colFonction => 'الوظيفة';

  @override
  String get colRoles => 'الأدوار';

  @override
  String get colConnexion => 'الدخول';

  @override
  String get colEtat => 'الحالة';

  @override
  String get colType => 'النوع';

  @override
  String get colDerniereSynchro => 'آخر مزامنة';

  @override
  String get etatActif => 'نشط';

  @override
  String get etatArchive => 'مؤرشف';

  @override
  String get etatDesactive => 'معطّل';

  @override
  String get connexionPc => 'حاسوب';

  @override
  String get connexionPin => 'PIN';

  @override
  String get afficherArchives => 'عرض المؤرشفين';

  @override
  String get nouvelUtilisateur => 'مستخدم جديد';

  @override
  String get modifierUtilisateur => 'تعديل المستخدم';

  @override
  String get regleSuppression =>
      'المستخدم بدون historique يُحذف نهائيًا؛ ومن له historique يُؤرشف (تبقى قطعه وأزمنته باسمه).';

  @override
  String get dernierAdmin =>
      'غير ممكن: هذا آخر مسؤول نشط. أعطِ دور المسؤول لشخص آخر أولًا.';

  @override
  String get pasSoiMeme => 'لا يمكنك أرشفة أو حذف حسابك.';

  @override
  String utilisateurEnregistre(String nom) {
    return 'تم حفظ المستخدم: $nom';
  }

  @override
  String utilisateurSupprime(String nom) {
    return 'تم حذف المستخدم: $nom';
  }

  @override
  String utilisateurArchive(String nom) {
    return 'تمت أرشفة المستخدم: $nom';
  }

  @override
  String utilisateurReactive(String nom) {
    return 'تمت إعادة تفعيل المستخدم: $nom';
  }

  @override
  String get aucunUtilisateur => 'لا يوجد مستخدمون.';

  @override
  String get rolesAide =>
      'الأدوار السبعة نماذج جاهزة قابلة للتعديل. الوظيفة نص حر، والصلاحيات تأتي من الدور.';

  @override
  String get nouveauRole => 'دور جديد (اسم حر)';

  @override
  String get creerRole => '+ إنشاء الدور';

  @override
  String get nomRole => 'اسم الدور';

  @override
  String get rolePersonnalise => 'مخصص';

  @override
  String get roleSysteme =>
      'كل الصلاحيات، غير قابلة للتعديل (المسؤول يجب أن يتحكم دائمًا في كل شيء).';

  @override
  String get etapesVisibles => 'رؤية المراحل';

  @override
  String get etapesConfirmables => 'تأكيد المراحل';

  @override
  String get droitsGlobaux => 'الصلاحيات';

  @override
  String roleUtilisePar(int n) {
    return 'يستعمله $n مستخدم';
  }

  @override
  String get roleEnregistre => 'تم حفظ الدور';

  @override
  String get roleSupprime => 'تم حذف الدور';

  @override
  String get roleArchive => 'تمت أرشفة الدور (مرتبط بـ historique)';

  @override
  String get roleUtiliseImpossible => 'هذا الدور ما زال مُعطى لمستخدمين نشطين.';

  @override
  String get appairerAppareil => 'ربط جهاز';

  @override
  String codeAffiche(String code, int minutes) {
    return 'الرمز: $code · صالح $minutes دقيقة';
  }

  @override
  String get codeAppairageExplication =>
      'على الهاتف أو الـ Poste client، اختر الوضع ثم أدخل العنوان وهذا الرمز.';

  @override
  String get adresseCeServeur => 'عنوان هذا الـ Serveur';

  @override
  String get aucunAppareil => 'لا يوجد جهاز مربوط.';

  @override
  String get typeTelephone => 'هاتف';

  @override
  String get typePosteClient => 'Poste client';

  @override
  String get typePosteAdmin => 'Poste admin';

  @override
  String get typeServeur => 'Serveur';

  @override
  String get desactiverAppareil => 'تعطيل';

  @override
  String get activerAppareil => 'تفعيل';

  @override
  String get appareilDesactiveOk =>
      'تم تعطيل الجهاز: لن يستطيع المزامنة بعد الآن.';

  @override
  String get modificationSurServeur =>
      'للقراءة فقط على هذا الجهاز: التعديلات تتم على الـ Serveur. الإرسال من الـ Postes clients يأتي مع وحدة المزامنة الكاملة.';

  @override
  String get synchroniserMaintenant => 'مزامنة الآن';

  @override
  String get pieceSuivante => 'القطعة التالية';

  @override
  String get aucunePiece => 'لا توجد قطع في طابورك حاليًا.';

  @override
  String get aucunePieceAide =>
      'المسؤول يعيّن القطع من الحاسوب، وتظهر هنا في المزامنة القادمة.';

  @override
  String get scannerFiche => 'مسح fiche (QR)';

  @override
  String get connecteAuPc => 'متصل بالحاسوب';

  @override
  String get actionDesactiver => 'تعطيل';

  @override
  String get actionFusionner => 'دمج مع…';

  @override
  String get actionRenommer => 'إعادة التسمية';

  @override
  String get monter => 'للأعلى';

  @override
  String get descendre => 'للأسفل';

  @override
  String get libelle => 'التسمية';

  @override
  String get telephone => 'الهاتف';

  @override
  String get email => 'البريد الإلكتروني';

  @override
  String get adresse => 'العنوان';

  @override
  String get erreurNombre => 'رقم غير صالح';

  @override
  String get erreurValeurNegative => 'لا يمكن أن تكون القيمة سالبة';

  @override
  String get ongletClients => 'الزبائن';

  @override
  String get modificationPartielleSurPoste =>
      'من هذا الحاسوب يمكنك تعديل Machines وClients وÉtapes وMotifs. أما Utilisateurs وRôles وAppareils فتُعدَّل من الـ Serveur.';

  @override
  String get nouvelleMachine => 'آلة جديدة';

  @override
  String get modifierMachine => 'تعديل الآلة';

  @override
  String get aideMachines =>
      'لكل آلة عمالها المؤهَّلون: هم فقط من يمكن تكليفهم عليها. الآلة التي سبق استعمالها تُؤرشَف ولا تُحذف.';

  @override
  String get nomMachine => 'اسم الآلة';

  @override
  String get nomMachineAide => 'كما يسمّيها العمال (مثال: Tour CN 1)';

  @override
  String get typeMachine => 'النوع';

  @override
  String get typeMachineAide => 'اختر أو اكتب نوعًا خاصًا بك';

  @override
  String get typesMachineSuggeres =>
      'Tour CN|Tour conventionnel|Centre d’usinage|Fraiseuse CN|Fraiseuse conventionnelle|Rectifieuse|Perceuse|Électroérosion';

  @override
  String get commandeNumerique => 'التحكم الرقمي (CN)';

  @override
  String get commandeNumeriqueAide => 'مثال: Fanuc 0i-TF. فارغ = آلة تقليدية';

  @override
  String get tauxHoraire => 'السعر بالساعة';

  @override
  String get tauxHoraireAide => 'يُستعمل لحساب السعر. لا توجد قيمة افتراضية.';

  @override
  String get tauxNonSaisi => 'السعر غير مُدخل';

  @override
  String tauxParHeure(String taux) {
    return '$taux دج/سا';
  }

  @override
  String get ouvriersMachine => 'العمال المؤهَّلون';

  @override
  String get ouvriersMachineAide => 'العمال الذين يعرفون العمل على هذه الآلة.';

  @override
  String get aucunOuvrierMachine => 'لا يوجد عامل مؤهَّل';

  @override
  String get declarerPanne => 'التصريح بعطل';

  @override
  String get remettreEnService => 'إعادة للخدمة';

  @override
  String machineEnregistree(String nom) {
    return 'تم حفظ الآلة « $nom »';
  }

  @override
  String machineDeclareeEnPanne(String nom) {
    return 'تم التصريح بعطل « $nom »';
  }

  @override
  String machineRemiseEnService(String nom) {
    return 'أُعيدت « $nom » للخدمة';
  }

  @override
  String machineSupprimee(String nom) {
    return 'حُذفت الآلة « $nom » (لم تُستعمل)';
  }

  @override
  String machineArchivee(String nom) {
    return 'أُرشفت الآلة « $nom » (سجلها محفوظ)';
  }

  @override
  String get erreurMachineNomPris => 'توجد آلة بهذا الاسم';

  @override
  String get machinesOuvrier => 'آلات هذا العامل';

  @override
  String get machinesOuvrierAide => 'اختر الآلات التي يستطيع العمل عليها.';

  @override
  String get machinesOuvrierAucune => 'لا توجد آلات: أضفها من تبويب Machines.';

  @override
  String get nouveauClient => 'زبون جديد';

  @override
  String get modifierClient => 'تعديل الزبون';

  @override
  String get aideClients =>
      'المعلومات الجبائية اختيارية. الزبون الذي له طلبيات يُؤرشف ولا يُحذف. في حالة التكرار (« SARL X » و« X ») استعمل الدمج.';

  @override
  String get aucunClient => 'لا يوجد زبائن.';

  @override
  String get rechercherClient => 'الشركة، الهاتف، NIF…';

  @override
  String get societe => 'الشركة';

  @override
  String get margePropre => 'هامش خاص بهذا الزبون';

  @override
  String get margePropreAide => 'فارغ = هامش طريقة التسعير';

  @override
  String margeClient(String pct) {
    return 'هامش $pct %';
  }

  @override
  String get infosFiscales => 'المعلومات الجبائية';

  @override
  String get infosFiscalesAide =>
      'اختيارية: تُملأ فقط إذا كنت تصدر فواتير رسمية.';

  @override
  String get articleImposition => 'Article d’imposition';

  @override
  String get contacts => 'جهات الاتصال';

  @override
  String get ajouterContact => 'إضافة جهة اتصال';

  @override
  String get aucunContact => 'لا توجد جهة اتصال (اختياري).';

  @override
  String nombreCommandes(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n طلبية',
      few: '$n طلبيات',
      two: 'طلبيتان',
      one: 'طلبية واحدة',
      zero: 'لا طلبيات',
    );
    return '$_temp0';
  }

  @override
  String clientEnregistre(String nom) {
    return 'تم حفظ الزبون « $nom »';
  }

  @override
  String clientSupprime(String nom) {
    return 'حُذف الزبون « $nom » (لا وثائق)';
  }

  @override
  String clientArchive(String nom) {
    return 'أُرشف الزبون « $nom » (وثائقه محفوظة)';
  }

  @override
  String get erreurClientDoublon =>
      'هذا الزبون موجود (نفس الاسم). عدّله أو استعمل الدمج.';

  @override
  String get erreurFusionIdentique => 'اختر زبونًا آخر';

  @override
  String fusionnerTitre(String nom) {
    return 'دمج « $nom » مع…';
  }

  @override
  String get fusionnerAide =>
      'تنتقل طلبياته وجهات اتصاله وقطعه ودفعاته إلى الزبون المختار. يختفي من القوائم ويبقى في السجل.';

  @override
  String clientsFusionnes(String source, String cible) {
    return 'دُمج « $source » في « $cible »';
  }

  @override
  String get aideEtapes =>
      'أعد التسمية أو الترتيب أو أوقف مرحلة حسب ورشتك. Commande وFabrication وContrôle مقفلة. مرحلة غير إجبارية = يمكن تجاوزها لقطعة ما.';

  @override
  String get etapeVerrouillee => 'مرحلة مقفلة: مستعملة وإجبارية دائمًا';

  @override
  String get etapeUtilisee => 'مستعملة';

  @override
  String get etapeObligatoire => 'إجبارية';

  @override
  String get renommerEtape => 'إعادة تسمية المرحلة';

  @override
  String get renommerEtapeAide =>
      'اتركه فارغًا للرجوع إلى الاسم الأصلي المترجم.';

  @override
  String get erreurEtapeVerrouillee => 'هذه المرحلة مقفلة';

  @override
  String get erreurOrdreEtapes =>
      'ترتيب غير ممكن: Commande أولًا، Archive أخيرًا، وFabrication قبل Contrôle.';

  @override
  String get aideMotifs =>
      'تُعرض هذه القوائم على العامل (التوقف)، والمراقب (الرفض)، والرجوع للخلف والإلغاء. السبب المعطّل لا يُعرض لكنه يبقى في السجل.';

  @override
  String get typeMotifPause => 'توقف';

  @override
  String get typeMotifRejet => 'رفض';

  @override
  String get typeMotifRetour => 'رجوع للخلف';

  @override
  String get typeMotifAnnulation => 'إلغاء';

  @override
  String get nouveauMotif => 'سبب جديد…';

  @override
  String get aucunMotif => 'لا يوجد سبب في هذه القائمة.';

  @override
  String get motifDesactive => 'معطّل: لم يعد يُعرض';

  @override
  String get renommerMotif => 'إعادة تسمية السبب';

  @override
  String get renommerMotifAide =>
      'اتركه فارغًا للرجوع إلى التسمية الأصلية المترجمة.';

  @override
  String get erreurMotifDoublon => 'هذا السبب موجود';

  @override
  String get badgeMetier => 'عملك في UsiFlow (حسب أدوارك)';
}
