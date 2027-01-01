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
  String get santeOnglet => 'سلامة البرنامج والمساعدة';

  @override
  String get santeTitre => 'فحص سلامة البرنامج';

  @override
  String get santeAide =>
      'يتم عند كل تشغيل. ينبّهك UsiFlow هنا وفي أعلى الشاشة قبل أن توقف المشكلة عملك.';

  @override
  String get santeRefaire => 'افحص الآن';

  @override
  String get santeEnCours => 'الفحص جارٍ…';

  @override
  String get santeBase => 'قاعدة البيانات';

  @override
  String get santeBaseOk => 'سليمة';

  @override
  String get santeBaseInconnue => 'لم يتم فحصها بعد. أعد المحاولة بعد قليل.';

  @override
  String get santeBaseKo =>
      'قاعدة البيانات متضررة. أوقف الإدخال، ثم استرجع آخر نسخة احتياطية من الإعدادات ← النسخ الاحتياطي على حاسوب الخادم.';

  @override
  String get santeBaseKoClient =>
      'بيانات هذا الجهاز متضررة. أوقف الإدخال على هذا الجهاز وأخبر المسؤول. حاسوب الخادم غير معني.';

  @override
  String get santeBaseKoCourt => 'قاعدة البيانات متضررة';

  @override
  String get santeEspace => 'المساحة المتبقية في القرص';

  @override
  String santeEspaceLibre(String taille) {
    return '$taille متبقية';
  }

  @override
  String get santeEspaceInconnu => 'الحجم غير معروف على هذا الجهاز';

  @override
  String santeEspaceFaible(String taille) {
    return 'لم يبقَ في القرص سوى $taille. احذف ملفات لا تحتاجها: بلا مساحة لا يستطيع UsiFlow التسجيل ولا النسخ الاحتياطي.';
  }

  @override
  String get santeEspaceCourt => 'القرص شبه ممتلئ';

  @override
  String get santeSauvegarde => 'آخر نسخة احتياطية';

  @override
  String get santeSauvegardeAucune =>
      'لا توجد بعد. تتم الأولى تلقائياً بعد دقيقة من التشغيل.';

  @override
  String get rapportTitre => 'تقرير خطأ';

  @override
  String get rapportBouton => 'إرسال تقرير خطأ';

  @override
  String get rapportCarteAide =>
      'هل واجهت مشكلة في UsiFlow؟ يجمع هذا الزر التفاصيل التقنية في ملف واحد ترسله إلى الدعم.';

  @override
  String get rapportDescription => 'ماذا حدث؟';

  @override
  String get rapportConfidentialite =>
      'لا يحتوي الملف على أسماء الزبائن ولا الأسعار ولا المخططات ولا مفتاح الرخصة ولا كلمات المرور. يحتوي على النص الذي تكتبه أعلاه. لا يُرسل أي شيء دون علمك.';

  @override
  String get rapportVoir => 'عرض المحتوى';

  @override
  String get rapportCreer => 'إنشاء الملف';

  @override
  String get rapportPartager => 'مشاركة الملف';

  @override
  String rapportPret(String nom) {
    return 'الملف جاهز: $nom. أرفقه برسالتك إلى الدعم (واتساب أو البريد الإلكتروني).';
  }

  @override
  String get rapportOuvrirDossier => 'فتح المجلد';

  @override
  String rapportEchec(String detail) {
    return 'تعذّر إنشاء الملف: $detail';
  }

  @override
  String get secoursTitre => 'لا يستطيع UsiFlow فتح بياناته';

  @override
  String get secoursEndommagee =>
      'قاعدة البيانات متضررة (انقطاع الكهرباء، قرص يتلف…). نسخك الاحتياطية محفوظة على حدة: اختر الأحدث.';

  @override
  String get secoursEndommageeClient =>
      'بيانات هذا الجهاز متضررة. العمل الذي أُرسل إلى حاسوب الخادم لم يضع. أنشئ تقريراً واتصل بالدعم.';

  @override
  String get secoursAutre =>
      'أغلق UsiFlow ثم افتحه من جديد. إذا عادت الرسالة، أنشئ تقريراً واتصل بالدعم. لا تحذف أي شيء.';

  @override
  String secoursAucuneCopie(String dossier) {
    return 'لم يتم العثور على نسخ احتياطية في: $dossier';
  }

  @override
  String get secoursAutreDossier => 'البحث في مجلد آخر';

  @override
  String get secoursPerte =>
      'ما أُدخل بعد هذه النسخة يجب إعادته، إلا ما تستطيع الهواتف والحواسيب الأخرى إرجاعه. وتبقى القاعدة الحالية محفوظة جانباً.';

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
      'يتصل بالخادم، ويستمر في العمل دون اتصال بنسخة محلية، ويرسل العمليات عند عودة الشبكة.';

  @override
  String get modeTelephone => 'هاتف / لوحة في الورشة';

  @override
  String get modeTelephoneDesc =>
      'للعمال: دخول بالـ PIN، أزرار كبيرة، يعمل دون اتصال.';

  @override
  String get modeUnSeulServeur =>
      'تنبيه: Serveur واحد فقط في الورشة. إذا كان موجودًا، اختر « Poste client ».';

  @override
  String get assistantTitre => 'التشغيل الأول للخادم';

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
  String get erreurMotsDePasseDifferents => 'كلمتا المرور غير متطابقتين.';

  @override
  String erreurPin(int longueur) {
    return 'يجب أن يتكون الـ PIN من $longueur أرقام بالضبط.';
  }

  @override
  String get erreurIdentifiantPris => 'هذا المعرّف مستعمل من قبل.';

  @override
  String get erreurAucunAcces =>
      'يلزم كلمة سر (حاسوب) أو PIN (هاتف). وحده العامل بلا هاتف لا يحتاجهما.';

  @override
  String get erreurMotDePasseSansIdentifiant =>
      'كلمة سر الحاسوب تحتاج إلى معرّف.';

  @override
  String get erreurAucunRole => 'اختر دورًا واحدًا على الأقل.';

  @override
  String get connexionServeurTitre => 'الاتصال بالخادم';

  @override
  String get connexionServeurSousTitre =>
      'الخادم هو الحاسوب الرئيسي للورشة. يجب أن يكون مشغَّلًا وعلى نفس الشبكة (Wi-Fi أو كابل).';

  @override
  String get adresseServeur => 'عنوان IP للخادم';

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
      'يظهر على الخادم: Paramètres ← Appareils ← ربط جهاز.';

  @override
  String get testerConnexion => 'اختبار الاتصال';

  @override
  String serveurTrouve(String atelier) {
    return 'تم العثور على الخادم: $atelier';
  }

  @override
  String get serveurInjoignable =>
      'تعذّر الوصول إلى الخادم. تحقق من العنوان والـ Wi-Fi وأن UsiFlow مفتوح على الخادم.';

  @override
  String versionIncompatible(String serveur, String local) {
    return 'نسختان مختلفتان: حدّث UsiFlow على هذا الجهاز (Serveur: $serveur، الجهاز: $local).';
  }

  @override
  String get appairer => 'ربط ومزامنة';

  @override
  String get codeInvalide =>
      'رمز الربط غير صحيح أو منتهي. أنشئ رمزًا جديدًا على الخادم.';

  @override
  String get appareilDesactive => 'تم تعطيل هذا الجهاز من طرف المسؤول.';

  @override
  String get synchronisationEnCours => 'جارٍ المزامنة…';

  @override
  String synchronisationReussie(int lignes) {
    return 'تم استلام $lignes عنصر من الخادم.';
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
  String get rechercher => 'بحث: الرقم، القطعة، BL، الشركة…';

  @override
  String get rechercheAucun => 'لا توجد نتائج.';

  @override
  String get rechercheAide =>
      'Enter أو نقرة: الذهاب إلى القطعة · ⓘ: فتح بطاقتها';

  @override
  String get nouvelleCommande => 'طلبية جديدة';

  @override
  String serveurActif(int appareils) {
    return 'الخادم يعمل · $appareils جهاز مربوط';
  }

  @override
  String get posteConnecte => 'متصل بالخادم';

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
  String get sousTitreSaisie => 'بدء أو إيقاف أو إدخال وقت عامل بدون هاتف';

  @override
  String get navAchats => 'المشتريات (Achats)';

  @override
  String get sousTitreAchats => 'المواد المطلوب شراؤها، قطعة بقطعة';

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
  String get nouveauRole => 'دور جديد';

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
  String get adresseCeServeur => 'عنوان هذا الخادم';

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
      'للقراءة فقط على هذا الجهاز: التعديلات تتم على الخادم. الإرسال من الـ Postes clients يأتي مع وحدة المزامنة الكاملة.';

  @override
  String get synchroniserMaintenant => 'مزامنة الآن';

  @override
  String get pieceSuivante => 'القطعة التالية';

  @override
  String get aucunePiece => 'لا توجد قطع في طابورك حاليًا.';

  @override
  String get aucunePieceAide =>
      'المسؤول يكلّف القطع. ستظهر هنا عند المزامنة القادمة.';

  @override
  String get scannerFiche => 'مسح رمز البطاقة';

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
      'من هذا الحاسوب يمكنك تعديل Machines وClients وÉtapes وMotifs. أما Utilisateurs وRôles وAppareils فتُعدَّل من الخادم.';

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
  String get articleImposition => 'المادة الجبائية (AI)';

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

  @override
  String get navPreparation => 'التحضير';

  @override
  String get sousTitrePreparation => 'مسار التصنيع، الخام والمادة لكل قطعة';

  @override
  String get erreurEtapeIntrouvable => 'المرحلة غير موجودة';

  @override
  String get erreurDejaDerniere => 'القطعة في المرحلة الأخيرة';

  @override
  String get erreurDejaPremiere => 'القطعة في المرحلة الأولى';

  @override
  String get erreurMotifObligatoire => 'السبب إجباري';

  @override
  String get erreurQuantite => 'كمية غير صالحة';

  @override
  String get erreurAchatObligatoire => 'أدخل أولًا كمية المادة المشتراة';

  @override
  String get erreurFabricationNonTerminee =>
      'لم تنته كل العمليات (من الحاسوب: « Passer sans temps »)';

  @override
  String get erreurPrixObligatoire => 'حدد السعر أولًا';

  @override
  String get erreurMachineEnPanne => 'هذه الآلة معطّلة';

  @override
  String get erreurOuvrierNonHabilite => 'هذا العامل غير مؤهَّل على هذه الآلة';

  @override
  String get erreurAffectationTerminee => 'هذا العمل منتهٍ أو مسحوب';

  @override
  String get erreurPasEnCours => 'هذا العمل ليس قيد التنفيذ';

  @override
  String get erreurDejaEnCours => 'هذا العمل قيد التنفيذ مسبقًا';

  @override
  String get erreurLivraisonServeurSeul =>
      'وصل التسليم يُنشأ على الخادم (ترقيم موحّد)';

  @override
  String get erreurRienALivrer => 'لا توجد كمية للتسليم';

  @override
  String get erreurHeures => 'يجب أن تكون ساعة النهاية بعد ساعة البداية';

  @override
  String get erreurCommandeSansClient => 'اختر الزبون';

  @override
  String get erreurCommandeSansLigne => 'أضف قطعة واحدة على الأقل';

  @override
  String get erreurDelai => 'لا يمكن أن يكون الأجل قبل تاريخ الطلبية';

  @override
  String get erreurDelaiManquant => 'اختر أجل التسليم';

  @override
  String get erreurMatiereNomPris => 'توجد مادة بهذا الاسم';

  @override
  String get erreurNumeroDescendant =>
      'يجب أن يكون الرقم أكبر من آخر رقم مستعمل (لا يُعاد استعمال أي رقم)';

  @override
  String get motifObligatoireAide => 'اختر سببًا أو اكتبه: يبقى في السجل.';

  @override
  String get precision => 'تفصيل';

  @override
  String get retourArriere => 'رجوع للخلف';

  @override
  String get retourFait => 'أُعيدت القطعة إلى المرحلة السابقة';

  @override
  String get matiereClientCourt => 'مادة الزبون';

  @override
  String get tempsNonSaisi => 'الوقت غير مُدخل';

  @override
  String get quantite => 'الكمية';

  @override
  String get quantiteFaite => 'الكمية المنجزة';

  @override
  String get quantiteAcceptee => 'المقبولة';

  @override
  String get quantiteLivree => 'المسلَّمة';

  @override
  String get delai => 'الأجل';

  @override
  String get reference => 'المرجع';

  @override
  String get brut => 'الخام';

  @override
  String get brutAide => 'مثال: Rond Ø40 × 120، 42CrMo4';

  @override
  String get tempsReel => 'الوقت الفعلي';

  @override
  String minutes(String m) {
    return '$m دقيقة';
  }

  @override
  String get historique => 'السجل';

  @override
  String get systeme => 'النظام';

  @override
  String get numero => 'الرقم';

  @override
  String get colonneEtape => 'المرحلة';

  @override
  String get designation => 'التسمية';

  @override
  String get prioriteLibelle => 'الأولوية';

  @override
  String get rechercherPiece => 'الرقم، القطعة، الزبون…';

  @override
  String pieceAvancee(String numero) {
    return '$numero ← المرحلة التالية';
  }

  @override
  String get etapeSuivante => 'المرحلة التالية';

  @override
  String get aucunePieceEtape => 'لا توجد قطع في هذه المرحلة.';

  @override
  String get aucunePieceActive => 'لا توجد قطع جارية. أنشئ طلبية للبدء.';

  @override
  String get valider => 'تأكيد';

  @override
  String get enregistre => 'تم الحفظ';

  @override
  String get aucune => 'لا شيء';

  @override
  String get indifferent => 'أي نوع';

  @override
  String get actionPreparation => 'تم تحضير المسار';

  @override
  String get actionAffectation => 'كُلّفت على آلة';

  @override
  String get actionAffectationRetouche => 'كُلّفت للإصلاح';

  @override
  String get actionFinPointage => 'انتهى العمل (تسجيل)';

  @override
  String get actionControleConforme => 'المراقبة مطابقة';

  @override
  String get actionControleRejet => 'المراقبة: رفض';

  @override
  String get actionLivraison => 'سُلّمت (BL)';

  @override
  String get rechercherCommande => 'رقم، زبون، سند الطلب، قطعة…';

  @override
  String get aucuneCommande => 'لا توجد طلبيات. اضغط « Nouvelle commande ».';

  @override
  String get numeroProvisoire => 'رقم مؤقت';

  @override
  String nombrePieces(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n قطعة',
      few: '$n قطع',
      two: 'قطعتان',
      one: 'قطعة واحدة',
      zero: 'لا قطع',
    );
    return '$_temp0';
  }

  @override
  String get commandeTerminee => 'منتهية';

  @override
  String commandeValidee(String numero) {
    return 'تم تأكيد الطلبية $numero';
  }

  @override
  String validerCommande(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'تأكيد $n قطع',
      one: 'تأكيد قطعة',
    );
    return '$_temp0';
  }

  @override
  String get commandeCreee => 'تم إنشاء الطلبية';

  @override
  String get contact => 'جهة الاتصال';

  @override
  String get matiereClient => 'المادة يوفرها الزبون';

  @override
  String get matiereClientAide => 'ستُتجاوز مرحلة Achats';

  @override
  String get etapeSociete => '1. الشركة';

  @override
  String get etapePieces => '2. القطع';

  @override
  String get ajouterPiece => 'إضافة قطعة';

  @override
  String get creerCommande => 'إنشاء الطلبية';

  @override
  String get suggestionsClient => 'تُقترح القطع التي صُنعت سابقًا لهذا الزبون';

  @override
  String get aidePreparation =>
      'صف العمليات بالترتيب (مثال: Tournage، Fraisage) والخام. سيختار الموزّع آلة كل عملية.';

  @override
  String get gamme => 'المسار';

  @override
  String get gammeEnregistree => 'تم حفظ المسار';

  @override
  String get matiere => 'المادة';

  @override
  String get operations => 'العمليات';

  @override
  String get operationsAide => 'سطر لكل عملية. فارغ = عملية واحدة « Usinage ».';

  @override
  String get operationExemple => 'مثال: Tournage ébauche';

  @override
  String get ajouterOperation => 'إضافة عملية';

  @override
  String get operationTerminee => 'منتهية';

  @override
  String get operationEnCours => 'قيد التنفيذ';

  @override
  String get operationParDefaut => 'تشغيل';

  @override
  String get aideAchats =>
      'أدخل الكمية المشتراة فعلًا: تُستعمل في حساب التكلفة الحقيقية.';

  @override
  String get aucunAchat => 'لا توجد مادة للشراء.';

  @override
  String get matiereAchetee => 'تم شراء المادة';

  @override
  String get quantiteAchetee => 'الكمية المشتراة';

  @override
  String get uniteKg => 'كغ';

  @override
  String get uniteM => 'م';

  @override
  String get unitePiece => 'قطعة';

  @override
  String get fournisseur => 'المورّد';

  @override
  String get prixAchatTotal => 'السعر الإجمالي المدفوع';

  @override
  String get prixAchatAide => 'اختياري';

  @override
  String get aideControle =>
      'مراقبة 100 % أو بالعيّنة. الكمية المرفوضة تُعيد القطعة إلى Fabrication للإصلاح (السبب إجباري).';

  @override
  String get aucunControle => 'لا توجد قطع للمراقبة.';

  @override
  String get controler => 'مراقبة';

  @override
  String get controle100 => '100 %';

  @override
  String get controleEchantillon => 'عيّنة';

  @override
  String get quantiteControlee => 'الكمية المراقَبة';

  @override
  String get quantiteRejetee => 'الكمية المرفوضة';

  @override
  String get motifRejet => 'سبب الرفض';

  @override
  String get rejetRetourFabrication =>
      'ستعود القطعة إلى Fabrication وتظهر في Notifications لإعادة تكليفها.';

  @override
  String get rejeter => 'رفض';

  @override
  String get controleConforme => 'سُجّلت المراقبة: مطابقة';

  @override
  String get controleRejete => 'سُجّل الرفض: القطعة تعود إلى Fabrication';

  @override
  String faiteAcceptee(int faite, int acceptee) {
    return 'المنجزة: $faite · المقبولة: $acceptee';
  }

  @override
  String get aideTarification =>
      'أنت من يحدد سعر الوحدة. الوقت الفعلي المسجَّل معروض لمساعدتك.';

  @override
  String get fixerPrix => 'تحديد السعر';

  @override
  String get prixUnitaire => 'سعر الوحدة بدون رسم (دج)';

  @override
  String get prixUnitaireDa => 'السعر للقطعة (دج)';

  @override
  String get prixUnitaireAide => 'خارج الرسوم';

  @override
  String get prixNonSaisi => 'السعر غير مُدخل';

  @override
  String get aucuneArchive => 'لا توجد قطع مؤرشفة.';

  @override
  String aAffecterTitre(int n) {
    return 'للتوزيع ($n)';
  }

  @override
  String piecesRejetees(int n) {
    return 'قطع مرفوضة لإعادة التكليف ($n)';
  }

  @override
  String get rienAAffecter => 'كل شيء مُكلَّف.';

  @override
  String get aucuneRejetee => 'لا توجد قطع مرفوضة.';

  @override
  String get rejetee => 'مرفوضة';

  @override
  String get affecter => 'تكليف';

  @override
  String get affectationFaite => 'وُضعت القطعة في طابور الآلة';

  @override
  String get machine => 'الآلة';

  @override
  String get ouvrier => 'العامل';

  @override
  String get enPremier => 'في المقدمة';

  @override
  String get enPremierAide => 'تتقدم على الطابور (استعجال)';

  @override
  String get fileVide => 'الطابور فارغ';

  @override
  String get enCours => 'قيد التنفيذ';

  @override
  String get enPause => 'متوقف';

  @override
  String get enFile => 'في الانتظار';

  @override
  String get retouche => 'إصلاح';

  @override
  String get retirerDeLaFile => 'سحب من الطابور';

  @override
  String get aideSaisie =>
      'لعامل بدون هاتف (أو هاتفه مغلق): ابدأ عمله أو أوقفه أو أنهه من هنا، أو انسخ بطاقته الورقية بزر «البداية والنهاية». يُحسب الوقت للعامل.';

  @override
  String fichesASaisir(int n) {
    return 'الأعمال على الآلات ($n)';
  }

  @override
  String get aucuneFiche => 'لا توجد أعمال في الطابور.';

  @override
  String get saisirFiche => 'إدخال البطاقة';

  @override
  String get pointeSurTelephone => 'مسجَّل على الهاتف';

  @override
  String get ficheSaisie => 'تم إدخال البطاقة';

  @override
  String get debut => 'البداية';

  @override
  String get fin => 'النهاية';

  @override
  String get passerSansTemps => 'تمرير بدون وقت';

  @override
  String get passerSansTempsAide =>
      'لقطعة منتهية لم يُسجَّل وقتها: تمر إلى Contrôle مع علامة « temps non saisi ».';

  @override
  String get sansTempsAvertissement =>
      'سيكون الوقت الفعلي لهذه القطعة مجهولًا: تقارير الوقت والتكلفة الحقيقية ستكون خاطئة بالنسبة لها. يُسجَّل هذا الإجراء في السجل.';

  @override
  String get jaiCompris => 'فهمت';

  @override
  String get ongletALivrer => 'للتسليم';

  @override
  String get ongletBons => 'وصولات التسليم';

  @override
  String get ongletAEncaisser => 'للتحصيل';

  @override
  String get rienALivrer => 'لا شيء للتسليم حاليًا.';

  @override
  String get blSurServeur =>
      'وصولات التسليم تُنشأ على الخادم (ترقيم موحّد). هنا يمكنك الاطلاع عليها.';

  @override
  String disponibleSur(int dispo, int total) {
    return '$dispo جاهزة / $total';
  }

  @override
  String get aLivrer => 'للتسليم';

  @override
  String get recuPar => 'استلمه';

  @override
  String get creerBl => 'إنشاء BL';

  @override
  String blCree(String numero) {
    return 'تم إنشاء وصل التسليم $numero';
  }

  @override
  String get aucunBl => 'لا توجد وصولات تسليم.';

  @override
  String get rienAEncaisser => 'لا شيء للتحصيل.';

  @override
  String get marquerPayee => 'مدفوعة';

  @override
  String marqueePayee(String numero) {
    return '$numero مدفوعة ← مؤرشفة';
  }

  @override
  String ensuite(int n) {
    return 'بعد ذلك ($n)';
  }

  @override
  String get pasCommence => 'لم يبدأ';

  @override
  String get debutBouton => 'بداية';

  @override
  String get repriseBouton => 'استئناف';

  @override
  String get pauseBouton => 'توقف';

  @override
  String get finBouton => 'نهاية';

  @override
  String get pourquoiPause => 'لماذا التوقف؟';

  @override
  String get combienFaites => 'كم قطعة جيدة؟';

  @override
  String get travailTermine => 'انتهى العمل';

  @override
  String get vueKanban => 'Kanban';

  @override
  String get vueTableau => 'جدول';

  @override
  String get ongletMatieres => 'المواد';

  @override
  String get aideEntreprise =>
      'تظهر هذه المعلومات على وصولات التسليم والفواتير. كلها اختيارية.';

  @override
  String get aideNumerotation =>
      'الأرقام يعطيها الخادم فقط. إذا كان لديك ترقيم سابق (دفتر، برنامج قديم) أدخل آخر رقم مستعمل هذه السنة: نواصل بعده. لا يمكن النزول أبدًا.';

  @override
  String get serieCommandes => 'الطلبيات';

  @override
  String get serieBl => 'وصولات التسليم';

  @override
  String get serieFactures => 'الفواتير';

  @override
  String prochainNumero(String numero) {
    return 'التالي: $numero';
  }

  @override
  String get prefixe => 'البادئة';

  @override
  String get reprendreNumerotation => 'مواصلة ترقيم سابق';

  @override
  String get dernierNumeroUtilise => 'آخر رقم مستعمل هذه السنة';

  @override
  String get dernierNumeroAide => 'مثال: 154 ← التالية 155';

  @override
  String get aideMatieres =>
      'نوعيات المواد وآخر سعر معروف لها (دج لكل كغ أو متر). لا يوجد سعر افتراضي. المادة المعطّلة تبقى في السجل.';

  @override
  String get nouvelleMatiere => 'مادة جديدة';

  @override
  String get modifierMatiere => 'تعديل المادة';

  @override
  String get aucuneMatiere => 'لا توجد مواد.';

  @override
  String get nomMatiere => 'النوعية';

  @override
  String get nomMatiereAide => 'مثال: 42CrMo4، C45، Inox 304L، AlMg3';

  @override
  String get forme => 'الشكل';

  @override
  String get formeAide => 'مثال: rond، plat، tube، hexagone';

  @override
  String get ficheSuiveuse => 'بطاقة المتابعة';

  @override
  String get bonLivraison => 'وصل التسليم';

  @override
  String get date => 'التاريخ';

  @override
  String get motifCode => 'السبب (رمز)';

  @override
  String get quantiteOk => 'الكمية الجيدة';

  @override
  String get signature => 'الإمضاء';

  @override
  String get ficheAideImpression =>
      'تُملأ عند كل توقف وعند النهاية. تُسلَّم للمكتب لإدخالها قبل المراقبة.';

  @override
  String get client => 'الزبون';

  @override
  String get montant => 'المبلغ (دج)';

  @override
  String get totalHt => 'المجموع خارج الرسوم';

  @override
  String get signatureAtelier => 'إمضاء وختم الورشة';

  @override
  String get signatureClient => 'استلمه (الاسم، الإمضاء)';

  @override
  String fichesImprimees(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'طُبعت $n بطاقات: تُدخل عند عودتها',
      one: 'طُبعت بطاقة واحدة: تُدخل عند عودتها',
    );
    return '$_temp0';
  }

  @override
  String erreurImpression(String detail) {
    return 'تعذّرت الطباعة: $detail';
  }

  @override
  String get imprimer => 'طباعة';

  @override
  String get imprimerFiche => 'طباعة البطاقة';

  @override
  String get imprimerFiles => 'طباعة بطاقات هذه الآلة';

  @override
  String get imprimerToutes => 'طباعة كل البطاقات';

  @override
  String get ficheImprimee => 'بطاقة مطبوعة، تنتظر الإدخال';

  @override
  String get aideMethodeTarif =>
      'السعر النهائي تقرره دائمًا شخص. إذا فعّلت الحساب، يقترح UsiFlow سعرًا انطلاقًا من أسعارك ومشترياتك أنت. كل تعديل يُنشئ نسخة جديدة: الأسعار السابقة تحتفظ بنسختها.';

  @override
  String get proposerPrix => 'اقتراح سعر محسوب';

  @override
  String get proposerPrixAide => 'معطّل = السعر يُدخل يدويًا بالكامل';

  @override
  String get elementTemps => 'وقت الآلة';

  @override
  String get elementTempsAide =>
      'الوقت الفعلي المسجَّل × السعر بالساعة لكل آلة (Paramètres → Machines)';

  @override
  String get elementMatiere => 'المادة';

  @override
  String get elementMatiereAide => 'الأسعار المدفوعة المُدخلة في Achats';

  @override
  String get elementExterieur => 'مصاريف خارجية (مناولة)';

  @override
  String get margeParDefaut => 'الهامش الافتراضي';

  @override
  String get margeParDefautAide =>
      'فارغ = 0 %. الهامش الخاص بالزبون (Paramètres → Clients) يحل محله.';

  @override
  String get formuleTarif =>
      'السعر المقترح للقطعة = (Σ الدقائق ÷ 60 × السعر دج/سا + المادة دج + المصاريف الخارجية دج) × (1 + الهامش %) ÷ الكمية';

  @override
  String get aucuneMethodeTarif =>
      'لا توجد طريقة حساب: السعر يُدخل يدويًا (Paramètres → Tarification).';

  @override
  String margeLibelle(String pct) {
    return 'الهامش $pct %';
  }

  @override
  String totalPieces(int n) {
    return 'المجموع ($n قطعة)';
  }

  @override
  String get prixPropose => 'السعر المقترح للقطعة';

  @override
  String get manqueTaux => 'آلة مستعملة ليس لها سعر بالساعة: وقتها غير محسوب.';

  @override
  String get manqueTemps => 'الوقت غير مُدخل لهذه القطعة: تكلفة الوقت ناقصة.';

  @override
  String get manquePrixMatiere => 'عملية شراء بدون سعر: تكلفة المادة ناقصة.';

  @override
  String get ongletSauvegarde => 'النسخ الاحتياطي';

  @override
  String get aideSauvegarde =>
      'يحفظ الخادم نسخة تلقائيًا مرة في اليوم في هذا المجلد (يُنصح بقرص ثانٍ). انسخ هذا المجلد أيضًا بانتظام على مفتاح USB.';

  @override
  String get sauvegardeSurServeur => 'يُضبط النسخ الاحتياطي على الخادم.';

  @override
  String get sauvegardeAncienne =>
      'لا توجد نسخة منذ أكثر من 48 ساعة: اضغط « Sauvegarder maintenant » وتحقق من المجلد.';

  @override
  String derniereSauvegarde(String date) {
    return 'آخر نسخة: $date';
  }

  @override
  String get dossierSauvegarde => 'مجلد النسخ';

  @override
  String get dossierSauvegardeAide =>
      'مثال: D:\\UsiFlow-Sauvegardes (قرص غير قرص Windows)';

  @override
  String get sauvegardesConservees => 'العدد المحفوظ';

  @override
  String get sauvegarderMaintenant => 'نسخ الآن';

  @override
  String sauvegardeFaite(String nom) {
    return 'تم النسخ: $nom';
  }

  @override
  String erreurSauvegarde(String detail) {
    return 'تعذّر النسخ: $detail';
  }

  @override
  String get aucuneSauvegarde => 'لا توجد نسخ حاليًا.';

  @override
  String get restaurer => 'استرجاع';

  @override
  String restaurerTitre(String nom) {
    return 'استرجاع $nom؟';
  }

  @override
  String get restaurerAvertissement =>
      'كل ما أُنجز بعد هذه النسخة سيضيع على الخادم. تُحفظ القاعدة الحالية بجانبها (« avant-restauration »). الأرقام المعطاة سابقًا لن يُعاد استعمالها أبدًا.';

  @override
  String get restaurationPrete => 'الاسترجاع جاهز';

  @override
  String get restaurationPreteAide =>
      'سيُغلق UsiFlow. أعد تشغيله: ستُسترجع النسخة قبل الفتح.';

  @override
  String get fermerUsiflow => 'إغلاق UsiFlow';

  @override
  String get erreurIpVide =>
      'أدخل عنوان IP للخادم (يظهر على حاسوب الخادم: Paramètres → Appareils).';

  @override
  String get erreurIpInvalide =>
      'عنوان IP غير صالح: 4 أعداد من 0 إلى 255 (مثال 192.168.1.10). انسخ العنوان الظاهر على حاسوب الخادم.';

  @override
  String get erreurNomAppareilVide =>
      'أعطِ اسمًا لهذا الجهاز (مثال: Téléphone tour 1).';

  @override
  String get erreurCodeSixChiffres =>
      'رمز الربط من 6 أرقام (يظهر 10 دقائق على حاسوب الخادم).';

  @override
  String get adresseADistance => 'عن بُعد (NetBird)';

  @override
  String get accesDistance => 'الوصول عن بُعد';

  @override
  String get accesDistanceInactif =>
      'لهاتف خارج الورشة (4G، Wi-Fi آخر): شبكة NetBird الخاصة، مجانية.';

  @override
  String accesDistanceActif(String adresse) {
    return 'مُفعّل. العنوان الذي يُعطى للأجهزة البعيدة: $adresse';
  }

  @override
  String get commentFaire => 'كيف أفعل؟';

  @override
  String get guideNetbirdIntro =>
      'ينشئ NetBird شبكة خاصة مشفّرة بين هذا الحاسوب والهواتف البعيدة، وكأنها داخل الورشة. لا حاجة لفتح أي منفذ، ويعمل أيضًا بـ 4G.';

  @override
  String get guideNetbird1 =>
      'أنشئ حسابًا مجانيًا على app.netbird.io (بحساب Google أو بريد إلكتروني).';

  @override
  String get guideNetbird2 =>
      'على حاسوب الخادم هذا: حمّل NetBird من netbird.io/download، ثبّته وسجّل الدخول بهذا الحساب. اتركه يبدأ مع Windows.';

  @override
  String get guideNetbird3 =>
      'على كل هاتف بعيد: ثبّت « NetBird » من Play Store وسجّل الدخول بنفس الحساب (أو ادعُ الشخص من app.netbird.io → Users).';

  @override
  String get guideNetbird4 =>
      'ارجع هنا: يظهر العنوان « À distance » (100.x.x.x) باللون الأخضر. على الهاتف أدخل هذا العنوان مع الرمز ذي 6 أرقام. وهو يعمل أيضًا داخل الورشة.';

  @override
  String get guideNetbird5 =>
      'يجب أن يبقى NetBird مشغّلًا على الحاسوب والهاتف. وإلا يعمل الهاتف دون اتصال ويرسل كل شيء عند العودة.';

  @override
  String get guideNetbirdNote =>
      'الخطة المجانية لـ NetBird: 5 مستخدمين، 100 جهاز (حسب أسعار NetBird في ديسمبر 2026، تحقق منها على netbird.io/pricing). فقط أجهزة حسابك تستطيع الوصول للخادم.';

  @override
  String get adresseServeurDistanceAide =>
      'خارج الورشة: استعمل العنوان « À distance » 100.x.x.x (NetBird).';

  @override
  String get motDePasseOublie => 'نسيت كلمة المرور؟';

  @override
  String get recuperationTitre => 'استرجاع حساب المسؤول';

  @override
  String get recuperationExplication =>
      'لإثبات أنك تملك هذا الحاسوب (Serveur)، كتب UsiFlow رمزًا من 8 أرقام في ملف داخل مجلد بياناته. افتح هذا الملف واكتب الرمز أدناه (صالح 15 دقيقة).';

  @override
  String get ouvrirDossier => 'فتح المجلد';

  @override
  String get codeRecuperation => 'الرمز (8 أرقام)';

  @override
  String get verifier => 'تحقّق';

  @override
  String get recuperationChoisirCompte =>
      'اختر حساب المسؤول وكلمة المرور الجديدة.';

  @override
  String get nouveauMotDePasse => 'كلمة المرور الجديدة';

  @override
  String get confirmerMotDePasse => 'تأكيد كلمة المرور';

  @override
  String get erreurCodeRecuperation => 'الرمز غير صحيح.';

  @override
  String get erreurCodeExpire =>
      'انتهت صلاحية الرمز أو أُلغي. كُتب رمز جديد في الملف.';

  @override
  String recuperationReussie(String identifiant) {
    return 'تم تغيير كلمة المرور. سجّل الدخول بالمعرّف « $identifiant ».';
  }

  @override
  String get recuperationAucunAdmin =>
      'لا يوجد أي مسؤول نشط في قاعدة البيانات.';

  @override
  String get recuperationPosteClient => 'تُسترجع كلمة المرور من حاسوب الخادم.';

  @override
  String get ajouterPlan => 'إضافة الرسم';

  @override
  String get voirPlan => 'عرض الرسم';

  @override
  String get remplacerPlan => 'استبدال (مؤشر جديد)';

  @override
  String planIndice(String indice) {
    return 'الرسم · المؤشر $indice';
  }

  @override
  String planEnregistre(String indice) {
    return 'تم حفظ الرسم (المؤشر $indice).';
  }

  @override
  String get erreurFormatPlan =>
      'صيغة غير مدعومة: PDF أو صورة (JPG، PNG…) أو CAO (DXF، DWG، STEP، IGES، STL، SolidWorks…).';

  @override
  String erreurPlanTropGros(int max) {
    return 'الملف كبير جدًا (الحد الأقصى $max ميغابايت).';
  }

  @override
  String get chargementPlan => 'جارٍ تحميل الرسم…';

  @override
  String get erreurPlanServeur =>
      'الرسم غير متاح: لا يمكن الوصول إلى الخادم. أعد المحاولة عندما تكون على Wi-Fi الورشة.';

  @override
  String get erreurPlanIntrouvable => 'ملف الرسم غير موجود على هذا الحاسوب.';

  @override
  String get actionPlanAjoute => 'أُضيف الرسم';

  @override
  String get actionPlanRemplace => 'استُبدل الرسم (مؤشر جديد)';

  @override
  String get scannerQr => 'مسح رمز QR';

  @override
  String get scannerQrServeur => 'امسح رمز QR الخاص بالخادم';

  @override
  String get scannerQrConsigne =>
      'وجّه الكاميرا نحو رمز QR الظاهر على حاسوب الخادم: Paramètres ← Appareils ← Appairer un appareil.';

  @override
  String get scannerQrAide =>
      'أو امسح هذا الرمز بالهاتف: يُملأ العنوان والرمز تلقائيًا.';

  @override
  String get qrNonReconnu => 'هذا الرمز ليس رمز ربط UsiFlow.';

  @override
  String get qrLuSuite => 'اكتب اسم الجهاز ثم اضغط « Appairer ».';

  @override
  String get rechercheServeur => 'جارٍ البحث عن الخادم على شبكة Wi-Fi…';

  @override
  String get aucunServeurTrouve =>
      'لم يُعثر على الخادم تلقائيًا: امسح رمز QR أو اكتب العنوان.';

  @override
  String get serveursTrouves => 'تم العثور على الخادم في شبكة Wi-Fi:';

  @override
  String get rechercherANouveau => 'بحث';

  @override
  String get pointAccesPc => 'نقطة اتصال من الحاسوب (بدون راوتر)';

  @override
  String get pointAccesInactif =>
      'لا يوجد راوتر؟ يمكن لهذا الحاسوب أن ينشئ بنفسه شبكة Wi-Fi للهواتف.';

  @override
  String pointAccesActif(String adresse) {
    return 'مُفعّل: الهواتف المتصلة بشبكة الحاسوب تستعمل $adresse.';
  }

  @override
  String get ouvrirReglagesWindows => 'فتح إعداد Windows';

  @override
  String get guidePointAccesIntro =>
      'يستطيع Windows تحويل هذا الحاسوب إلى نقطة اتصال Wi-Fi (« Point d’accès mobile »): تتصل به الهواتف مباشرة بدون راوتر.';

  @override
  String get guidePointAcces1 =>
      'اضغط « Ouvrir le réglage Windows » (Paramètres ← Réseau et Internet ← Point d’accès mobile).';

  @override
  String get guidePointAcces2 =>
      'سجّل اسم الشبكة وكلمة المرور (زر « Modifier » لتغييرهما)، ثم فعّل نقطة الاتصال.';

  @override
  String get guidePointAcces3 => 'على كل هاتف: اتصل بهذه الشبكة عبر Wi-Fi.';

  @override
  String get guidePointAcces4 =>
      'في UsiFlow على الهاتف: يُعثر على الخادم تلقائيًا (أو امسح رمز QR). العنوان المعتاد: 192.168.137.1.';

  @override
  String get guidePointAccesNote =>
      'الحدود: 8 أجهزة افتراضيًا (Windows)، يلزم وجود بطاقة Wi-Fi في الحاسوب، والمدى أقصر من الراوتر. قد يطلب Windows أن يكون الحاسوب متصلًا بشبكة لتفعيل نقطة الاتصال.';

  @override
  String fichierCaoAjoute(String nom) {
    return 'تم إرفاق ملف CAO: $nom';
  }

  @override
  String get fichierCaoSurPc =>
      'ملف CAO: يُفتح على الحاسوب (SolidWorks، AutoCAD، برنامج FAO…).';

  @override
  String get ouvrirAvecLogiciel => 'فتح بالبرنامج المثبّت على الحاسوب';

  @override
  String get fichiersJoints => 'الرسومات والملفات';

  @override
  String get ajouterFichier => 'إضافة (PDF، صورة، CAO)';

  @override
  String get actionFichierCaoAjoute => 'أُرفق ملف CAO';

  @override
  String get exportExcelTitre => 'تصدير Excel حسب الشركة';

  @override
  String get exportExcelAide =>
      'مجلد لكل شركة: ملف Excel الخاص بها (الطلبات، الحالة، التسليمات، الدفعات) مع رسوماتها وملفات CAO مرتبطة. يُحدَّث كل يوم ويُقرأ حتى بدون UsiFlow.';

  @override
  String get dossierExport => 'مجلد بيانات Excel';

  @override
  String get exporterMaintenant => 'تصدير الآن';

  @override
  String get changerDossier => 'تغيير المجلد';

  @override
  String get exportJamais => 'لم يتم التصدير بعد.';

  @override
  String dernierExport(String date) {
    return 'آخر تصدير: $date';
  }

  @override
  String exportFait(int classeurs, int fichiers) {
    return 'اكتمل التصدير: $classeurs ملف Excel، و$fichiers رسم/ملف منسوخ.';
  }

  @override
  String exportFichiersOuverts(int n) {
    return '$n ملف Excel مفتوح: أغلق Excel ثم أعد التصدير.';
  }

  @override
  String get navJournee => 'اليوم';

  @override
  String get sousTitreJournee => 'حضور العمال وتوقفات اليوم مع أسبابها.';

  @override
  String get jourPrecedent => 'اليوم السابق';

  @override
  String get jourSuivant => 'اليوم التالي';

  @override
  String get aujourdhui => 'اليوم';

  @override
  String get presenceTitre => 'الحضور';

  @override
  String presentsCompte(int n) {
    return '$n حاضر';
  }

  @override
  String get aucunePresence => 'لم يبدأ أحد يومه.';

  @override
  String presentDepuis(String heure) {
    return 'حاضر منذ $heure';
  }

  @override
  String get arretsDuJour => 'توقفات اليوم';

  @override
  String totalArrets(String duree) {
    return 'المجموع $duree';
  }

  @override
  String get aucunArret => 'لا توجد توقفات في هذا اليوم.';

  @override
  String get parMotif => 'حسب السبب';

  @override
  String get parOuvrier => 'حسب العامل';

  @override
  String get parMachine => 'حسب الآلة';

  @override
  String get detailArrets => 'التفاصيل';

  @override
  String get motifInconnu => 'سبب غير معروف';

  @override
  String get debutJournee => 'بداية الدوام';

  @override
  String get finJournee => 'نهاية الدوام';

  @override
  String get finJourneeQuestion => 'إنهاء دوامك؟';

  @override
  String get bonneJournee => 'يوم موفق!';

  @override
  String get aDemain => 'إلى الغد!';

  @override
  String get erreurJourneeTravailEnCours =>
      'هناك عمل جارٍ: اضغط أولاً PAUSE أو FIN.';

  @override
  String get erreurJourneeDejaCommencee => 'دوامك بدأ بالفعل.';

  @override
  String get erreurJourneePasCommencee => 'دوامك لم يبدأ بعد.';

  @override
  String get alertesDelaiTitre => 'تنبيهات الآجال';

  @override
  String enRetardCompte(int n) {
    return '$n متأخرة';
  }

  @override
  String bientotCompte(int n) {
    return '$n قريباً';
  }

  @override
  String bientotTitre(int n) {
    return 'الأجل بعد أقل من $n يوم';
  }

  @override
  String nouvellePieceEnRetard(String piece) {
    return 'قطعة متأخرة: $piece';
  }

  @override
  String get joursAlerteDelai => 'التنبيه قبل الأجل (أيام)';

  @override
  String get joursAlerteDelaiAide => '0 = فقط عند تجاوز الأجل';

  @override
  String get enMarche => 'قيد التشغيل';

  @override
  String get machineLibre => 'متوقفة (فارغة)';

  @override
  String get travailCommence => 'بدأ العمل!';

  @override
  String get glisserIci => 'أفلت هنا للتعيين';

  @override
  String get prevenirClient => 'إعلام الزبون (WhatsApp)';

  @override
  String get modeleWhatsApp => 'نص رسالة WhatsApp';

  @override
  String get aucunTelephoneClient =>
      'لا يوجد رقم مسجّل لهذا الزبون: اكتبه (وأضفه في الإعدادات ← الزبائن).';

  @override
  String get numeroInvalide => 'رقم غير صالح';

  @override
  String get message => 'الرسالة';

  @override
  String get whatsAppAide =>
      'يُفتح WhatsApp والرسالة جاهزة: راجعها ثم اضغط إرسال.';

  @override
  String get ouvrirWhatsApp => 'فتح WhatsApp';

  @override
  String get whatsAppIndisponible =>
      'تعذّر فتح WhatsApp أو المتصفح على هذا الجهاز.';

  @override
  String get modeleWhatsAppDefaut =>
      'السلام عليكم [client]،\nقطعكم جاهزة:\n[pieces]\nيمكنكم المرور لاستلامها.\n[atelier]';

  @override
  String get modeleWhatsAppAide =>
      'فارغ = الرسالة الافتراضية. الحقول المعوَّضة: [client]، [pieces]، [atelier].';

  @override
  String get modeDemo => 'وضع التجربة (Démo)';

  @override
  String get demoAide =>
      'يحمّل ورشة وهمية (زبائن، آلات، عمال، قطع في كل المراحل، تسجيلات وقت) لتجربة كل شيء دون إدخال. الأرقام DEMO-… : ترقيمك الحقيقي لا يتأثر.';

  @override
  String demoChargeeAide(String comptes, String pin) {
    return 'بيانات الديمو موجودة. كل الحسابات: كلمة السر demo1234 على الحاسوب، و PIN $pin على الهاتف. حسابات المكتب: $comptes. احذف الديمو قبل العمل الحقيقي.';
  }

  @override
  String get demoSuffixe => 'تجربة';

  @override
  String get demoCharger => 'تحميل التجربة';

  @override
  String get demoChargee =>
      'تم تحميل التجربة: افتح À faire و Affectation و Suivi و Journée.';

  @override
  String get demoRetirer => 'حذف التجربة';

  @override
  String get demoRetirerQuestion =>
      'ستُحذف كل بيانات التجربة (بياناتك الحقيقية تبقى).';

  @override
  String get demoRetiree => 'تم حذف التجربة.';

  @override
  String get ecranAtelier => 'شاشة الورشة (TV)';

  @override
  String get machinesArretees => 'متوقفة';

  @override
  String enFileCompte(int n) {
    return '$n في الانتظار';
  }

  @override
  String get aucuneAlerteDelai => 'لا توجد قطع متأخرة.';

  @override
  String get visiteTitre => 'كيف تستعمل هذه الشاشة';

  @override
  String get visiteCompris => 'فهمت';

  @override
  String get visiteRevoir => 'مساعدة هذه الشاشة';

  @override
  String get visiteTodo =>
      'كل بطاقة تعدّ ما ينتظر إجراءً: اضغط عليها للذهاب إليه.\nتتغير ألوان الآلات مباشرة: أخضر تعمل، برتقالي متوقفة مؤقتاً، أحمر معطلة.\n« Écran atelier (TV) » يعرض كل شيء بشكل كبير على شاشة في الورشة.';

  @override
  String get visiteSuivi =>
      'Kanban أو Tableau: اختيارك يُحفظ.\nاسحب بطاقة إلى العمود التالي لتقديم القطعة، أو إلى السابق للرجوع (يُطلب السبب).\nاضغط على قطعة لرؤية بطاقتها ورسمها وسجلّها.';

  @override
  String get visiteCommandes =>
      'طلب جديد: Ctrl+N. اختر الزبون، فتُقترح قطعه السابقة.\nيمكن أن يحتوي الطلب على عدة أسطر (قطع) بالكمية والأجل والأولوية.\n« Valider » يرسل القطع إلى المرحلة التالية.';

  @override
  String get visitePreparation =>
      'أضف الرسم (PDF أو صورة أو ملف CAO): سيظهر في كل المراحل وعلى الهاتف.\nحدّد العمليات (gamme) ونوع الآلة.\nالخام (أبعاد المادة) يساعد قسم المشتريات.';

  @override
  String get visiteAffectation =>
      'في الأعلى: البحث والفلاتر (الزبون، الآلة، المتأخرة) في القائمة وفي كل طوابير الآلات.\nاسحب قطعة من « À affecter » إلى قائمة آلة؛ واسحب الأسطر لتغيير الترتيب.\nعامل بدون هاتف أو هاتفه منطفئ: بدء وإيقاف مؤقت وإنهاء على كل سطر؛ « إنهاء » يمرّر القطعة إلى المرحلة التالية.';

  @override
  String get visiteSaisie =>
      'هنا يُدخل وقت العمال بدون هاتف: مباشرة (بدء، إيقاف، إنهاء) أو حسب البطاقة الورقية (البداية والنهاية).\nأدخل التاريخ وساعة البداية والنهاية والكمية المنجزة.\nالعمل غير المنتهي يُبقي القطعة في التصنيع (إلا « passer sans temps »).';

  @override
  String get visiteJournee =>
      'الحضور: من بدأ ومن أنهى دوامه على الهاتف.\nتوقفات اليوم: كل PAUSE ومدتها، والمجاميع حسب السبب والعامل والآلة.\nغيّر اليوم بالأسهم.';

  @override
  String get visiteAchats =>
      'كل قطعة تنتظر مادتها: أدخل الكمية المشتراة (إجباري) والمورد.\nمادة يوفرها الزبون: تُتجاوز هذه المرحلة.\nخطأ؟ الرجوع يلغي الشراء دون حذف أي شيء.';

  @override
  String get visiteControle =>
      'راقب الكمية: كلها جيدة ← المرحلة التالية.\nالرفض: السبب إجباري؛ تعود القطعة للتصنيع وتظهر في الإشعارات.\nالوقت غير المُدخل يُشار إليه هنا.';

  @override
  String get visiteTarification =>
      'السعر المقترح يأتي من الأوقات الحقيقية المسجلة (الطريقة قابلة للضبط في الإعدادات).\nيمكنك تعديله: اكتب سعر القطعة الواحدة أو سعر الكمية كاملة، ويُحسب الآخر.\nهامش الزبون يتقدم على الهامش العام.';

  @override
  String get visiteLivraison =>
      'القطع الجاهزة مجمعة حسب الزبون: التسليم الجزئي ممكن، وBL يرقّمه الخادم.\nالبحث وفلتر الزبون يعملان في التبويبات الأربعة.\nتبويب « BL »: كل وصل يبيّن هل دُفع؛ و« À encaisser »: سجّل الدفعات ولو جزئية.';

  @override
  String get visiteArchive =>
      'القطع المسلّمة والمدفوعة هنا مع كامل سجلها.\nالبحث (Ctrl+K) يجد القطعة بالرقم أو الاسم أو الزبون.\nتصدير Excel حسب الشركة في الإعدادات ← النسخ الاحتياطي.';

  @override
  String get visiteNotifications =>
      'القطع المرفوضة في المراقبة، يجب إعادة تعيينها.\nاضغط « Affecter » لاختيار آلة وعامل للتصحيح.\nوقت التصحيح يُحسب على حدة.';

  @override
  String get visiteParametres =>
      'ابدأ بـ Entreprise ثم Machines ثم Utilisateurs (عمال برمز PIN).\nAppareils: رمز QR يُمسح بالهواتف.\n« Charger la démo » في Entreprise للتجربة بورشة وهمية.';

  @override
  String get minParPiece => 'دقيقة/قطعة';

  @override
  String get minParPieceAide =>
      'الوقت المقدَّر لكل قطعة (اختياري): للمقارنة بين المقدَّر والحقيقي ولحساب TRS.';

  @override
  String get tempsEstime => 'الوقت المقدَّر';

  @override
  String get ecartEstime => 'الفرق حقيقي / مقدَّر';

  @override
  String get trsTitre => 'TRS الآلات (المردودية)';

  @override
  String get periodeJour => 'اليوم';

  @override
  String periodeJours(int n) {
    return '$n يوم';
  }

  @override
  String get trsFormules =>
      'التوفر = التشغيل / (التشغيل + التوقفات المسجلة) · الأداء = Σ(الكمية المنجزة × الدقائق المقدرة لكل قطعة) / التشغيل · الجودة = (المراقَبة − المرفوضة) / المراقَبة · TRS = D × P × Q (Q = 100 % إن لم تكن هناك مراقبة).';

  @override
  String get trsAucuneDonnee => 'لا توجد تسجيلات وقت في هذه الفترة.';

  @override
  String get trsSansEstimation =>
      'الأداء « — »: أضف الدقائق المقدَّرة لكل قطعة في الـ gamme (Préparation).';

  @override
  String get trsDisponibilite => 'التوفر';

  @override
  String get trsPerformance => 'الأداء';

  @override
  String get trsQualite => 'الجودة';

  @override
  String get arrets => 'التوقفات';

  @override
  String get navDevis => 'عروض الأسعار (Devis)';

  @override
  String get sousTitreDevis =>
      'سعر مقترح انطلاقاً من الأوقات الحقيقية للقطع المنجزة سابقاً.';

  @override
  String get visiteDevis =>
      'اختر الزبون واكتب اسم القطعة ثم « Calculer »: يبحث UsiFlow عن آخر القطع المماثلة وأوقاتها الحقيقية.\nالسعر المقترح = (تكلفة الوقت + المادة) للقطعة × (1 + الهامش)؛ يمكنك تعديله.\nاطبع العرض PDF؛ عند القبول يتحول إلى طلب بنقرة واحدة.';

  @override
  String get devisAide =>
      'يستعمل الحساب الأوقات المسجلة، وسعر الساعة للآلات (الإعدادات ← الآلات)، وسعر المادة المشتراة، والهامش (الزبون، وإلا طريقة التسعير).';

  @override
  String get nouveauDevis => 'عرض سعر جديد';

  @override
  String get aucunDevis => 'لا توجد عروض أسعار بعد.';

  @override
  String get devisBrouillon => 'مسودة';

  @override
  String get devisEnvoye => 'مُرسل';

  @override
  String get devisAccepte => 'مقبول';

  @override
  String get devisRefuse => 'مرفوض';

  @override
  String get devisMarquerEnvoye => 'تعليم كمُرسل';

  @override
  String get devisMarquerAccepte => 'تعليم كمقبول';

  @override
  String get devisMarquerRefuse => 'تعليم كمرفوض';

  @override
  String get devisVersCommande => 'إنشاء الطلب';

  @override
  String get devisConverti => 'تم إنشاء الطلب من العرض.';

  @override
  String get devisEnregistre => 'تم حفظ العرض.';

  @override
  String get ajouterLigne => 'إضافة سطر';

  @override
  String get calculer => 'احسب';

  @override
  String get jours => 'أيام';

  @override
  String get note => 'ملاحظة';

  @override
  String get marge => 'الهامش';

  @override
  String get devisValidite => 'الصلاحية';

  @override
  String devisValiditeJours(int n) {
    return '$n يوم';
  }

  @override
  String devisBase(int n) {
    return 'متوسط $n قطعة منجزة سابقاً';
  }

  @override
  String get devisCoutTemps => 'الوقت';

  @override
  String get devisAucuneReference =>
      'لا توجد قطعة مماثلة منجزة بأوقات مسجلة: أدخل السعر.';

  @override
  String get devisTauxManquant => 'سعر الساعة ناقص لآلة (تكلفة الوقت ناقصة)';

  @override
  String get devisTitre => 'عرض سعر';

  @override
  String get devisProvisoire => 'عرض (رقم قادم)';

  @override
  String get devisBonPourAccord => 'موافقة الزبون';

  @override
  String get serieDevis => 'عروض الأسعار';

  @override
  String get rapportSemaineTitre => 'تقرير الأسبوع';

  @override
  String get rapportSemaineBouton => 'تقرير الأسبوع (PDF)';

  @override
  String get rapportCommandesRecues => 'الطلبات المستلمة';

  @override
  String get rapportPieces => 'قطع';

  @override
  String get rapportPiecesLivrees => 'القطع المسلّمة';

  @override
  String get rapportMontantLivre => 'المبلغ المسلَّم HT';

  @override
  String get rapportEncaisse => 'المحصَّل';

  @override
  String get rapportTempsArret => 'وقت التوقف';

  @override
  String get rapportArretsParMotif => 'التوقفات حسب السبب';

  @override
  String get rapportMotif => 'السبب';

  @override
  String get rapportNombre => 'العدد';

  @override
  String get rapportDuree => 'المدة';

  @override
  String rapportEnregistre(String chemin) {
    return 'تم حفظ التقرير: $chemin';
  }

  @override
  String get ongletLicence => 'الترخيص';

  @override
  String get licenceStatutEssai => 'فترة التجربة';

  @override
  String get licenceStatutActive => 'الترخيص مفعّل';

  @override
  String get licenceStatutAlerte => 'الترخيص سينتهي قريبا';

  @override
  String get licenceStatutGrace => 'انتهى الترخيص: مهلة إضافية';

  @override
  String get licenceStatutExpiree => 'انتهى الترخيص: قراءة فقط';

  @override
  String licenceJoursRestants(int n) {
    return 'بقي $n يوم';
  }

  @override
  String licenceGraceRestante(int n) {
    return 'قراءة فقط بعد $n يوم';
  }

  @override
  String licenceFinLe(String date) {
    return 'صالح حتى $date';
  }

  @override
  String licenceSociete(String nom) {
    return 'الشركة: $nom';
  }

  @override
  String get licenceLectureSeuleAide =>
      'يمكنك الاطلاع على كل شيء وطباعته وتصديره وإكمال القطع الجارية. الطلبات والعروض الجديدة متوقفة حتى التجديد.';

  @override
  String get licenceHorlogeReculee =>
      'ساعة هذا الحاسوب أقدم من آخر تاريخ مسجَّل: تحقق من تاريخ Windows.';

  @override
  String get licenceCodeMachine => 'رمز الجهاز';

  @override
  String get licenceCodeMachineAide =>
      'أرسل هذا الرمز مع وصل الدفع لتستلم مفتاح الترخيص.';

  @override
  String licencePrix(String prix) {
    return 'السعر: $prix دج في السنة، كل شيء غير محدود (مستخدمون، آلات، أجهزة).';
  }

  @override
  String get licenceCopier => 'نسخ';

  @override
  String get licenceCopie => 'تم النسخ';

  @override
  String get licenceImporter => 'تثبيت الترخيص';

  @override
  String get licenceCleChamp => 'مفتاح الترخيص (USF1…)';

  @override
  String get licenceFichier => 'فتح ملف ‎.lic';

  @override
  String licenceInstallee(String date) {
    return 'تم تثبيت الترخيص: صالح حتى $date';
  }

  @override
  String get licenceErreurFormat =>
      'المفتاح غير مقروء: انسخه كاملا (يبدأ بـ USF1).';

  @override
  String get licenceErreurSignature => 'مفتاح غير صالح: التوقيع غير مطابق.';

  @override
  String get licenceErreurMachine =>
      'هذا المفتاح صُنع لحاسوب آخر (رمز جهاز مختلف).';

  @override
  String get licencePosteClient =>
      'الترخيص مثبت على السرفر. هذا الجهاز يتبع حالته.';

  @override
  String get licenceEditeurTitre => 'المطوّر: إنشاء ترخيص';

  @override
  String get licenceEditeurAide =>
      'يظهر فقط على الحاسوب الذي يحتوي ملف usiflow-editeur.key. لا تعطِ هذا الملف لأحد أبدا.';

  @override
  String get licenceEditeurCodeClient => 'رمز جهاز الزبون';

  @override
  String get licenceEditeurSociete => 'شركة الزبون';

  @override
  String get licenceEditeurFin => 'آخر يوم صالح';

  @override
  String get licenceEditeurGenerer => 'إنشاء المفتاح';

  @override
  String licenceEditeurEnregistre(String chemin) {
    return 'تم حفظ الملف: $chemin';
  }

  @override
  String licenceBandeauEssai(int n) {
    return 'تجربة: بقي $n يوم';
  }

  @override
  String licenceBandeauAlerte(int n) {
    return 'الترخيص: بقي $n يوم';
  }

  @override
  String licenceBandeauGrace(int n) {
    return 'انتهى الترخيص: قراءة فقط بعد $n يوم';
  }

  @override
  String get licenceBandeauExpiree => 'انتهى الترخيص: قراءة فقط';

  @override
  String get licenceRenouveler => 'تجديد';

  @override
  String get licenceBloque =>
      'انتهى الترخيص: الإنشاء متوقف (الإعدادات ← الترخيص).';

  @override
  String get demoGrande => 'عرض كبير (اختبار الضغط)';

  @override
  String get demoGrandeAide =>
      '32 آلة، 40 عاملا، 520 طلبية على مدى شهرين: كل المراحل ممتلئة حتى الأرشيف، والآلات تعمل الآن. حوالي 30 ثانية إلى دقيقتين.';

  @override
  String get demoGrandeCharger => 'تحميل العرض الكبير';

  @override
  String demoGrandeProgression(int fait, int total) {
    return 'محاكاة الورشة: اليوم $fait من $total';
  }

  @override
  String demoGrandeChargee(String comptes) {
    return 'تم تحميل الديمو الكبيرة. كل الحسابات: كلمة السر demo1234 على الحاسوب، و PIN 1111 على الهاتف. حسابات المكتب: $comptes.';
  }

  @override
  String get factureTitre => 'فاتورة';

  @override
  String get dateLivraison => 'تاريخ التسليم';

  @override
  String get tva => 'TVA';

  @override
  String get totalTtc => 'المجموع TTC';

  @override
  String get netAPayer => 'الصافي للدفع';

  @override
  String get erreurMontant => 'المبلغ غير صالح.';

  @override
  String get erreurDepasseReste => 'المبلغ أكبر من الباقي على وصل التسليم هذا.';

  @override
  String get erreurBlAnnule => 'وصل التسليم هذا ملغى.';

  @override
  String get erreurFactureServeur =>
      'الفاتورة يرقّمها السرفر: أنشئها على حاسوب السرفر.';

  @override
  String get erreurBlSansPrix =>
      'وصل التسليم بلا أسعار: حدّد الأسعار في التسعير.';

  @override
  String get modeEspeces => 'نقدا';

  @override
  String get modeCcp => 'CCP';

  @override
  String get modeCheque => 'شيك';

  @override
  String get modeVirement => 'تحويل بنكي';

  @override
  String get modeBaridiMob => 'BaridiMob';

  @override
  String piecesSoldeesAArchiver(int n) {
    return '$n قطعة مدفوعة بانتظار الأرشفة';
  }

  @override
  String get archiver => 'أرشفة';

  @override
  String resteAEncaisserTotal(String montant, int n) {
    return 'الباقي للتحصيل: $montant ($n وصل)';
  }

  @override
  String get aPayerTtc => 'للدفع (TTC)';

  @override
  String get dejaPaye => 'المدفوع';

  @override
  String get reste => 'الباقي';

  @override
  String get annulerPaiement => 'إلغاء هذه الدفعة';

  @override
  String get encaisser => 'تحصيل';

  @override
  String get paiementPartielAide => 'يمكن الدفع الجزئي: يبقى الباقي للتحصيل.';

  @override
  String get modePaiement => 'طريقة الدفع';

  @override
  String get notePaiement => 'رقم الشيك، المرجع…';

  @override
  String paiementEnregistre(String montant) {
    return 'تم تسجيل دفعة $montant';
  }

  @override
  String get factureParametres => 'الفاتورة';

  @override
  String get tvaPct => 'نسبة TVA';

  @override
  String get tvaPctAide =>
      'فارغ = فاتورة بدون TVA. مثال: 19 (النسبة العادية في الجزائر).';

  @override
  String get mentionsFacture => 'ملاحظات أسفل الفاتورة';

  @override
  String get mentionsFactureAide =>
      'شروط الدفع، الغرامات، رأس المال… (اختياري).';

  @override
  String get ficheInconnue =>
      'البطاقة غير معروفة على هذا الهاتف: انتظر المزامنة ثم أعد المحاولة.';

  @override
  String get ficheTerminee => 'هذا العمل انتهى بالفعل.';

  @override
  String ficheAutreOuvrier(String nom) {
    return 'هذه البطاقة مخصصة لـ $nom.';
  }

  @override
  String get qrFicheNonReconnu => 'هذا الرمز ليس بطاقة متابعة UsiFlow.';

  @override
  String get copieExterneTitre => 'نسخة على مفتاح USB / قرص خارجي';

  @override
  String get copieExterneAide =>
      'أدخل مفتاح USB أو قرصا خارجيا ثم اختره: ينشئ UsiFlow فيه مجلد UsiFlow-Sauvegardes مع نسخة احتياطية جديدة. احفظ المفتاح خارج الورشة. تذكير بعد 7 أيام بدون نسخة.';

  @override
  String get copierSurCle => 'نسخ على مفتاح USB…';

  @override
  String copieExterneFaite(String chemin) {
    return 'تم حفظ النسخة: $chemin';
  }

  @override
  String derniereCopieExterne(String date) {
    return 'آخر نسخة خارجية: $date';
  }

  @override
  String get aucuneCopieExterne => 'لا توجد نسخة خارجية بعد.';

  @override
  String get rappelCopieExterne => 'نسخة USB مطلوبة';

  @override
  String get rappelCopieExterneAide =>
      'لا توجد نسخة على مفتاح USB منذ 7 أيام أو أكثر: الإعدادات ← النسخ الاحتياطي.';

  @override
  String get sauvegardePosteAide =>
      'يحتفظ هذا الجهاز كل يوم بنسخة احتياطية من قاعدته المتزامنة في مجلد Sauvegardes ضمن بياناته. إذا ضاع حاسوب الخادم: ثبّت UsiFlow بوضع الخادم على حاسوب آخر، ضع آخر نسخة من هذا الجهاز في مجلد Sauvegardes الخاص به، ثم اضغط استعادة.';

  @override
  String get ongletImpression => 'الطباعة';

  @override
  String get impressionVoirOnglet =>
      'الشعار والختم والملاحظات والأعمدة وتنسيق الفاتورة: الإعدادات ← الطباعة.';

  @override
  String get impReinitialiser => 'العودة إلى النموذج الأصلي';

  @override
  String get impReinitialiserTitre => 'العودة إلى النموذج الأصلي؟';

  @override
  String get impReinitialiserAide =>
      'تعود إعدادات هذه الوثيقة إلى تنسيق UsiFlow الأصلي (يبقى الشعار والختم). اضغط حفظ بعدها للتطبيق.';

  @override
  String get impLogo => 'شعار الورشة';

  @override
  String get impCachet => 'الختم / التوقيع الممسوح';

  @override
  String impImageTropLourde(int ko) {
    return 'الصورة كبيرة جدا: $ko كيلوبايت كحد أقصى. صغّرها ثم أعد المحاولة.';
  }

  @override
  String get impImageIllisible => 'صورة غير مقروءة: اختر ملف PNG أو JPEG.';

  @override
  String get impExemple => 'مثال طباعة';

  @override
  String get impImprimerExemple => 'طباعة مثال';

  @override
  String get impNonEnregistre => 'تعديلات غير محفوظة';

  @override
  String get impApercuExemple => 'معاينة على بيانات مثال (لا يُحفظ شيء)';

  @override
  String get impImagesCommunes => 'الصور (لكل الوثائق)';

  @override
  String get impImagesAide =>
      'PNG أو JPEG، 400 كيلوبايت كحد أقصى. يُطبع الختم تحت « توقيع الورشة ».';

  @override
  String get impChoisirImage => 'اختيار…';

  @override
  String get impRetirerImage => 'إزالة';

  @override
  String get impApparence => 'المظهر';

  @override
  String get impCouleur => 'اللون';

  @override
  String get impTaille => 'حجم النص';

  @override
  String get impTaillePetite => 'صغير';

  @override
  String get impTailleNormale => 'عادي';

  @override
  String get impTailleGrande => 'كبير';

  @override
  String get impAfficherLogo => 'إظهار الشعار';

  @override
  String get impPositionDebut => 'البداية';

  @override
  String get impPositionCentre => 'الوسط';

  @override
  String get impPositionFin => 'النهاية';

  @override
  String get impHauteurLogo => 'حجم الشعار';

  @override
  String get impPapier => 'الورق';

  @override
  String get impMarges => 'الهوامش';

  @override
  String get impLangue => 'لغة الوثيقة';

  @override
  String get impLangueAide => '« لغة المستخدم »: لغة الشخص الذي يطبع.';

  @override
  String get impLangueUtilisateur => 'لغة المستخدم';

  @override
  String get impTextes => 'النصوص';

  @override
  String get impTitre => 'عنوان الوثيقة';

  @override
  String impTitreAide(String nom) {
    return 'فارغ = « $nom ».';
  }

  @override
  String get impTexteEntete => 'نص تحت اسم الورشة';

  @override
  String get impTexteEnteteAide => 'مثال: النشاط، شعار، اعتماد.';

  @override
  String get impPiedPage => 'تذييل الصفحة';

  @override
  String get impPiedPageAide => 'يُطبع أسفل كل صفحة.';

  @override
  String get impMentions => 'ملاحظات';

  @override
  String get impMentionsAide => 'تُطبع بعد الجدول (شروط، ضمان…).';

  @override
  String get impContenu => 'المحتوى';

  @override
  String get impCoordonnees => 'عنوان وهاتف وبريد الورشة';

  @override
  String get impFiscal => 'NIF وNIS وRC وAI للورشة';

  @override
  String get impRib => 'RIB';

  @override
  String get impMontantLettres => 'المبلغ بالحروف';

  @override
  String get impSignatures => 'منطقة التوقيعات';

  @override
  String get impAfficherCachet => 'الختم تحت توقيع الورشة';

  @override
  String get impNumeroPage => 'رقم الصفحة';

  @override
  String get impQr => 'رمز QR (للمسح بالهاتف)';

  @override
  String get impLegendeMotifs => 'دليل رموز الأسباب';

  @override
  String get impLignesFiche => 'أسطر للملء';

  @override
  String get impColonnes => 'أعمدة الجدول';

  @override
  String get impColonnesAide =>
      'اسحب ⠿ لتغيير الترتيب، ألغِ التحديد للإخفاء، واكتب عنوانا آخر عند الحاجة. الأعمدة الرمادية إلزامية.';

  @override
  String get impTitreColonne => 'عنوان مخصص (فارغ = الافتراضي)';

  @override
  String get demoGrandeRemplacer => 'استبدالها بالعرض الكبير';

  @override
  String autresMachines(int n) {
    return 'آلات أخرى ($n)';
  }

  @override
  String operationNumero(int n, int total, String nom) {
    return 'العملية $n/$total · $nom';
  }

  @override
  String get operationsSuivantesAide =>
      'تُكلَّف العملية التالية بمجرد أن تكون كل كمية هذه العملية على آلات: يمكنها العمل في نفس الوقت (كل قطعة تنتهي تمر إلى الآلة التالية).';

  @override
  String get decisionRetouche => 'إعادة التشغيل';

  @override
  String get decisionRebut => 'إتلاف (رفض نهائي)';

  @override
  String rejetRetoucheAide(int n, int ok) {
    return '$ok مقبولة تواصل؛ $n تعود إلى التصنيع لإعادة التشغيل (تظهر في الإشعارات). يمكن تسليم المقبولة من الآن.';
  }

  @override
  String rejetRebutAide(int n, int ok) {
    return '$ok مقبولة تواصل؛ $n تُتلف ولا يُعاد صنعها. تتقدم القطعة عندما تساوي المقبولة + المتلفة الكمية.';
  }

  @override
  String controleRebut(int n) {
    return '$n متلفة، والسليمة تواصل';
  }

  @override
  String aRetoucherSur(int n, int total) {
    return '$n لإعادة التشغيل (من $total)';
  }

  @override
  String erreurQuantiteFaite(int max) {
    return 'الكمية المنجزة كبيرة جدا: $max كحد أقصى لهذا العمل.';
  }

  @override
  String get fermer => 'إغلاق';

  @override
  String get enregistrerPdf => 'حفظ كملف PDF';

  @override
  String get pdfEnregistre => 'تم حفظ ملف PDF.';

  @override
  String get droitTimbre => 'حق الطابع';

  @override
  String get totalAvecTimbre => 'المجموع للدفع (نقدا)';

  @override
  String get timbreTitre => 'حق الطابع (الدفع نقدا)';

  @override
  String get timbrePct => 'النسبة';

  @override
  String get timbreMin => 'الحد الأدنى';

  @override
  String get timbreMax => 'الحد الأقصى';

  @override
  String get timbreAide =>
      'يُضبط حسب قانون المالية الساري (فارغ = بدون طابع). يُضاف إلى الفاتورة عندما يُدفع وصل التسليم نقدا: الطابع = المبلغ مع الرسوم × النسبة / 100، محصور بين الحد الأدنى والأقصى، مقرّب إلى الدينار.';

  @override
  String impInfosManquantes(String liste) {
    return 'للإكمال في الإعدادات ← المؤسسة لوثائق رسمية: $liste.';
  }

  @override
  String get impTvaNonReglee =>
      'الرسم على القيمة المضافة غير مضبوط: تعرض الفاتورة « الصافي للدفع » بدون رسم. اضبط النسبة في الإعدادات ← المؤسسة.';

  @override
  String pieceAvanceeVers(String numero, String etape) {
    return '$numero ← $etape';
  }

  @override
  String pageEcran(int page, int total) {
    return 'الصفحة $page / $total';
  }

  @override
  String get glisserPourRedimensionner =>
      'اسحب للتكبير أو التصغير (نقرتان: الحجم الأصلي)';

  @override
  String get colonnes => 'الأعمدة';

  @override
  String colonnesMasquees(int n) {
    return 'الأعمدة ($n مخفية)';
  }

  @override
  String get disposition => 'ترتيب الشاشة';

  @override
  String get reinitialiserDisposition => 'إعادة ترتيب الشاشة الأصلي';

  @override
  String get dispositionReinitialisee => 'تمت إعادة الترتيب الأصلي';

  @override
  String get replierMenu => 'طيّ القائمة';

  @override
  String get deplierMenu => 'فتح القائمة';

  @override
  String get groupeGeneral => 'عام';

  @override
  String get groupeBureau => 'المكتب';

  @override
  String get groupePreparation => 'التحضير';

  @override
  String get groupeProduction => 'الإنتاج';

  @override
  String get groupeCloture => 'الإنهاء';

  @override
  String get fournisseursConnus => 'موردون سبق التعامل معهم';

  @override
  String quantiteProposee(String calcul) {
    return 'مقترح: $calcul';
  }

  @override
  String get utiliser => 'استعمال';

  @override
  String get precedent => 'السابق';

  @override
  String get suivant => 'التالي';

  @override
  String get afficherMotDePasse => 'إظهار / إخفاء كلمة السر';

  @override
  String get ouvrirMenu => 'فتح القائمة';

  @override
  String get moinsUn => 'ناقص 1';

  @override
  String get plusUn => 'زائد 1';

  @override
  String get choisirMachineDabord =>
      'اختر آلة أولاً: يظهر هنا العمال المؤهلون لها.';

  @override
  String get rechercherFiche => 'الرقم، القطعة، الآلة، العامل…';

  @override
  String resteAAffecter(int reste, int total) {
    return 'المتبقي $reste / $total بدون آلة';
  }

  @override
  String dejaSurMachines(int n) {
    return 'على $n آلة حالياً';
  }

  @override
  String get partagerAutreMachine => 'تقسيم: + آلة أخرى';

  @override
  String get partagerAide =>
      'نفس العملية على عدة آلات في نفس الوقت: اختر الآلة والعامل والكمية، ثم « + آلة أخرى ».';

  @override
  String get partagerEgal => 'تقسيم بالتساوي';

  @override
  String totalPartage(int total, int reste) {
    return 'المجموع: $total / $reste';
  }

  @override
  String resteEnAttente(int n) {
    return '$n ستبقى في « للتكليف »';
  }

  @override
  String get retirerLigne => 'حذف هذا السطر';

  @override
  String get erreurDejaAffectee => 'كل الكمية لديها آلة مسبقاً.';

  @override
  String get erreurQuantiteSansMachine =>
      'الكمية كبيرة: أكثر مما تبقى بدون آلة.';

  @override
  String get erreurMachineEnDouble => 'نفس الآلة مختارة مرتين.';

  @override
  String get erreurProvenance =>
      'أدخل الكمية المأخوذة من المخزن و/أو المشتراة.';

  @override
  String get matierePrete => 'المادة جاهزة';

  @override
  String get provenanceMatiere => 'مصدر المادة';

  @override
  String get provenanceAchat => 'مشتراة';

  @override
  String get provenanceStock => 'من المخزن';

  @override
  String get provenanceLesDeux => 'مخزن + شراء';

  @override
  String get quantiteStock => 'الكمية المأخوذة من المخزن';

  @override
  String get valeurStock => 'قيمة المادة المأخوذة من المخزن';

  @override
  String get valeurStockAide => 'اختياري. تُحسب في تكلفة مادة القطعة.';

  @override
  String resteAAcheter(String calcul) {
    return 'المتبقي للشراء: $calcul';
  }

  @override
  String achatDetailStock(String q) {
    return 'مخزن: $q';
  }

  @override
  String achatDetailAchat(String q) {
    return 'مشترى: $q';
  }

  @override
  String get unite => 'الوحدة';

  @override
  String get erreurStockInsuffisant => 'الكمية في المخزن غير كافية.';

  @override
  String get erreurOperationPrecedente =>
      'العملية السابقة لم تُكلَّف بكل كميتها بعد.';

  @override
  String get erreurStockDimension => 'أدخل المقاس (مثلاً Ø50، Plat 40×10).';

  @override
  String get erreurStockDoublon =>
      'هذه المادة موجودة مسبقاً: أضف الكمية بـ « Entrée ».';

  @override
  String get erreurStockInactif => 'المادة معطّلة.';

  @override
  String get navStock => 'المخزن (Stock)';

  @override
  String get sousTitreStock =>
      'المادة في المخزن: المخزون الأولي، بقايا وفضلات الطلبيات';

  @override
  String get visiteStock =>
      'مادة المخزن = نوع مادة بمقاس معيّن (C45 · Ø50). الكمية = مجموع الدخول والخروج.\n« Entrée »: المخزون الأولي، بقايا طلبية سابقة، شراء للمخزن.\nفي Achats، « Du stock » يُخرج مادة القطعة؛ والتراجع يُرجعها.\n« Inventaire »: أدخل ما تعدّه، ويُسجَّل الفرق.';

  @override
  String get aucunArticleStock =>
      'لا توجد مواد في المخزن. أضف موادك: قضبان، بقايا الطلبيات السابقة، فضلات.';

  @override
  String get nouvelArticle => 'مادة جديدة';

  @override
  String get modifierArticle => 'تعديل المادة';

  @override
  String get dimension => 'المقاس';

  @override
  String get dimensionAide => 'مثلاً Ø50، Plat 40×10، Tube 60×5، Tôle ép. 10';

  @override
  String get emplacement => 'المكان';

  @override
  String get disponible => 'المتوفر';

  @override
  String get stockEntree => 'إدخال';

  @override
  String get stockSortie => 'إخراج';

  @override
  String get stockInventaire => 'جرد';

  @override
  String get stockMouvements => 'الحركات';

  @override
  String get quantiteComptee => 'الكمية المعدودة';

  @override
  String ecartInventaire(String ecart) {
    return 'تم تسجيل الفرق: $ecart';
  }

  @override
  String get aucunEcart => 'لا فرق: لا شيء للتصحيح.';

  @override
  String get origine => 'المصدر';

  @override
  String get origineInitial => 'مخزون أولي';

  @override
  String get origineReste => 'بقايا / فضلات طلبية';

  @override
  String get origineAchat => 'مشترى للمخزن';

  @override
  String get originePiece => 'خروج لقطعة';

  @override
  String get origineInventaire => 'جرد';

  @override
  String get origineAnnulation => 'إرجاع (إلغاء)';

  @override
  String get origineManuel => 'أخرى';

  @override
  String get afficherInactifs => 'إظهار المواد المعطّلة';

  @override
  String get rechercherStock => 'المادة، المقاس، المكان…';

  @override
  String get articleStock => 'مادة من المخزن';

  @override
  String get articleNonSuivi => 'غير متابعة في المخزن';

  @override
  String disponibleStock(String q) {
    return 'المتوفر: $q';
  }

  @override
  String get mettreResteEnStock => 'البقايا ← المخزن';

  @override
  String resteDeLaPiece(String numero) {
    return 'بقايا $numero';
  }

  @override
  String get articleExistantOuNouveau => 'المادة (أو أنشئها في شاشة Stock)';

  @override
  String enFluxPretes(int n, int total, String op) {
    return 'تدفق: $n / $total جاهزة ($op)';
  }

  @override
  String get enFluxAide =>
      'يمكن بدء هذه العملية بينما السابقة مستمرة: كل قطعة تنتهي تمر إلى هنا.';

  @override
  String get pretesSuivanteBouton => 'قطع جاهزة للعملية التالية';

  @override
  String get combienPretes => 'كم قطعة أنجزت حتى الآن (جاهزة للعملية التالية)؟';

  @override
  String pretesSignalees(int n) {
    return '$n جاهزة للتالية';
  }

  @override
  String get pretesEnvoyees => 'تم: الآلة التالية ترى هذه القطع.';

  @override
  String get actionPretesSuivante => 'قطع جاهزة للعملية التالية';

  @override
  String get actionStockEntree => 'إدخال للمخزن';

  @override
  String get actionStockSortie => 'إخراج من المخزن';

  @override
  String get motifAttenteIngenieur => 'انتظار المهندس (مشكلة مُبلَّغ عنها)';

  @override
  String get erreurPremiereNonValidee => 'يجب أولاً مراقبة القطعة الأولى.';

  @override
  String get erreurPremiereEnAttente =>
      'القطعة الأولى عند المراقبة: انتظر الرد.';

  @override
  String get erreurHorodatage =>
      'وقت غير ممكن (في المستقبل، أو قبل التسجيل السابق).';

  @override
  String get erreurDejaControlee =>
      'المراقبة قررت بالفعل: اطلب من المسؤول (تراجع).';

  @override
  String get erreurControleNonTermine => 'راقب القطعة أولاً (صفحة المراقبة).';

  @override
  String get erreurLivraisonNonTerminee =>
      'سلّم القطعة أولاً: أنشئ وصل التسليم BL (صفحة التسليم والدفع).';

  @override
  String get erreurPaiementNonTermine =>
      'سجّل دفع الـ BL أولاً (صفحة التسليم والدفع).';

  @override
  String get erreurMachineIdentique => 'اختر آلة أخرى أو عاملاً آخر.';

  @override
  String get erreurAccordObligatoire =>
      'اذكر من قبِل الـ dérogation عند الزبون.';

  @override
  String get reglageBouton => 'RÉGLAGE';

  @override
  String get reglageAide =>
      'تحضير الآلة (التركيب، الأدوات، البرنامج): زمن يُحسب منفصلاً.';

  @override
  String get enReglage => 'Réglage جارٍ';

  @override
  String get debutSerieBouton => 'DÉBUT السلسلة';

  @override
  String get jaiOublieDebut => 'نسيت DÉBUT: بدأت على الساعة…';

  @override
  String get heureDeclaree => 'وقت مُصرَّح به: سيتحقق منه المسؤول.';

  @override
  String get premierePreteBouton => 'القطعة الأولى جاهزة';

  @override
  String get premiereAFaireTexte =>
      'اصنع القطعة الأولى ثم أرسلها للمراقبة قبل السلسلة.';

  @override
  String get premiereAttenteTexte => 'القطعة الأولى عند المراقبة: انتظر الرد.';

  @override
  String get premiereRefuseeTexte =>
      'القطعة الأولى مرفوضة: صحّح ثم أرسل قطعة أولى من جديد.';

  @override
  String get premiereEnvoyee => 'أُرسلت القطعة الأولى للمراقبة.';

  @override
  String get piecesBonnes => 'القطع الجيدة';

  @override
  String get piecesRatees => 'القطع الفاسدة';

  @override
  String get motifRebutLabel => 'لماذا؟ (أداة مكسورة، خطأ في الضبط…)';

  @override
  String get signalerProbleme => 'الإبلاغ عن مشكلة';

  @override
  String get problemeAide =>
      'صِف المشكلة: يصلها المكتب، وتتوقف الآلة في انتظار الرد.';

  @override
  String get problemeEnvoye => 'أُرسلت المشكلة إلى المكتب.';

  @override
  String get finParErreur => 'FIN بالخطأ؟ استئناف';

  @override
  String get finAnnulee => 'أُلغيت FIN: يستأنف العمل.';

  @override
  String get dernierTravailTermine => 'آخر عمل منتهٍ';

  @override
  String get releveTitre => 'Relève: آلات زملائي';

  @override
  String get prendreReleve => 'استلام العمل';

  @override
  String get releveCombien => 'كم قطعة صنعها الفريق السابق؟';

  @override
  String get relevePrise => 'تم الاستلام: يستمر العمل باسمك.';

  @override
  String get jaiVu => 'رأيت';

  @override
  String get notifReponse => 'رد المكتب';

  @override
  String get notifPlanModifie => 'الـ plan تغيّر';

  @override
  String get notifRetrait => 'سُحبت القطعة من قائمتك';

  @override
  String get notifTransfert => 'عمل محوَّل';

  @override
  String get notifInterruption => 'توقف العمل بسبب طلبية مستعجلة';

  @override
  String get notifPremiere => 'قطعة أولى للمراقبة';

  @override
  String get notifPremiereValidee => 'القطعة الأولى مقبولة: أكمل السلسلة';

  @override
  String get notifPremiereRefusee => 'القطعة الأولى مرفوضة';

  @override
  String get notifProbleme => 'مشكلة مُبلَّغ عنها';

  @override
  String get notifRebutMachine => 'قطع فاسدة في الآلة (تحضير المادة)';

  @override
  String get notifConflitSynchro => 'تعارض بين الأجهزة (بدون شبكة)';

  @override
  String get conflitTravailSurRetiree =>
      'العامل سجّل هذا العمل بدون شبكة بينما المكتب كان قد سحبه. وقته محفوظ: تحقق هل هناك affectation أخرى ستصنع نفس القطع مرتين.';

  @override
  String get conflitFinAnnuleeRefusee =>
      '«FIN par erreur» ضُغطت بدون شبكة بعد الـ Contrôle: رُفضت وبقيت FIN. استعمل «Retour arrière» إذا كان يجب أن تعود القطعة إلى Fabrication.';

  @override
  String get conflitFinDoublon =>
      'FIN مرتين لنفس العمل (الهاتف والـ fiche الورقية). أُبقيت FIN الهاتف وأُلغيت الأخرى (ظاهرة في السجل).';

  @override
  String conflitTropPercu(String bl, String montant) {
    return 'BL $bl دُفع مرتين من جهازين بدون شبكة: $montant DA زائدة، وُضعت في رصيد الـ client.';
  }

  @override
  String horlogeDecalee(int minutes) {
    return 'ساعة الجهاز مختلفة بـ $minutes دقيقة: فعّل «الوقت التلقائي».';
  }

  @override
  String get codeAnnuleEssais =>
      'أُلغي الرمز: وصلت رموز خاطئة كثيرة. ربما يحاول جهاز غريب الاتصال. اعرض رمزًا جديدًا.';

  @override
  String get miseAJourRequise =>
      'الـ PC Serveur وهذا الجهاز ليس لهما نفس نسخة UsiFlow: حدّث الاثنين. لا يضيع شيء في الانتظار.';

  @override
  String get sauvegardeEndommagee =>
      'هذه النسخة تالفة (انقطاع أثناء الكتابة؟): اختر نسخة أقدم.';

  @override
  String conflitDroitsRefuses(String qui, String quoi) {
    return 'رفض الـ Serveur تعديلًا: $qui لا يملك صلاحية «$quoi». لم يُسجَّل شيء؛ أعطه الصلاحية في Paramètres ← Rôles أو أعد العملية بالحساب الصحيح.';
  }

  @override
  String get droitPaiement => 'تسجيل دفعة';

  @override
  String get droitPrix => 'تحديد سعر';

  @override
  String get droitFacture => 'إصدار فاتورة';

  @override
  String get disquePlein =>
      'القرص ممتلئ: لا يستطيع UsiFlow حفظ أي شيء. حرّر مساحة (صور، فيديو، Téléchargements، نسخ قديمة) ثم أعد المحاولة. لم يضع شيء.';

  @override
  String get disquePleinCourt => 'القرص ممتلئ';

  @override
  String get sauvegardeEchoueeCourt => 'النسخ الاحتياطي متوقف';

  @override
  String get sauvegardeEchouee =>
      'فشلت آخر نسخة احتياطية تلقائية: افتح Paramètres ← Sauvegarde وتحقق من المجلد والمساحة الحرة.';

  @override
  String get erreurDepassePrecedente =>
      'عدد أكبر مما أعطته العملية السابقة (منتهية أو مُعلنة «جاهزة»). تحقق من الكمية، أو اطلب من الآلة السابقة أن تعلن قطعها الجاهزة.';

  @override
  String get depassePrecedenteConfirmer =>
      'العملية السابقة لم تُعطِ بعد هذا العدد من القطع. هل تعلنه رغم ذلك؟ سيتحقق المكتب.';

  @override
  String get declarerQuandMeme => 'أعلن رغم ذلك';

  @override
  String conflitDepassePrecedente(String op, String prec, String n) {
    return '$op: $n قطعة أُعلنت زيادة على ما أعطته $prec. تبقى القطعة في Fabrication: تحقق في «Pointages à vérifier» (تأكيد أو تصحيح الكمية).';
  }

  @override
  String get corrigerQuantite => 'تصحيح الكمية';

  @override
  String excedentFlux(int n) {
    return '$n زيادة على العملية السابقة';
  }

  @override
  String conflitSurplus(String piece, String n, String cible) {
    return '$piece: $n قطعة أُعلنت زيادة على $cible المطلوبة (هاتف غير متصل عمل على مهمة سُحبت أو أُلغيت). لا شيء يُحسب مرتين: تحقق من آخر FIN في «Pointages à vérifier».';
  }

  @override
  String get erreurSynchroInterne =>
      'تعذّرت المزامنة: خطأ في هذا الجهاز (ليس الشبكة). أعد تشغيل التطبيق؛ وإن استمر فاتصل بالمسؤول.';

  @override
  String travailNonEnvoye(int n, int min) {
    return '$n عملية لم تُرسل بعد إلى الـ PC منذ $min دقيقة. لا تحذف التطبيق واقترب من Wi-Fi الورشة.';
  }

  @override
  String appareilPasSynchro(int h) {
    return 'لم يتزامن منذ $h ساعة: ربما لم يصل عمله بعد';
  }

  @override
  String get exportExcelEchoueCourt => 'لم يُصدَّر Excel';

  @override
  String get exportExcelEchoue =>
      'فشل export Excel اليومي (المجلد غير موجود أو نُزع مفتاح USB؟). تحقق من المجلد في Paramètres → Sauvegarde ثم «Exporter maintenant».';

  @override
  String get erreurMachineAuTravail => 'آلة ما زالت تعمل على هذه القطعة.';

  @override
  String get machineAuTravailConfirmer =>
      'آلة ما زالت تعمل على هذه القطعة (DÉBUT مسجّل). إذا رجعت، يُسحب عملها من الطابور ويُنبَّه العامل؛ وإن وصلت FIN بعد ذلك يُنبَّه المكتب. هل ترجع رغم ذلك؟';

  @override
  String get reculerQuandMeme => 'ارجع رغم ذلك';

  @override
  String get matiereRevientAuStock =>
      'أُخذت مادة من المخزن لهذه القطعة. هل تعود إلى المخزن، أم قُطعت / استُعملت؟';

  @override
  String get matiereRemiseAuStock => 'تعود إلى المخزن';

  @override
  String get matiereDejaUtilisee => 'قُطعت / استُعملت';

  @override
  String synchroEnCours(int n) {
    return 'جارٍ استلام البيانات… $n سطر';
  }

  @override
  String get notifCommandeModifiee => 'الطلبية تغيّرت';

  @override
  String get interrompreUrgence => 'إيقاف من أجل طلبية مستعجلة…';

  @override
  String interrompreAide(int n) {
    return 'الباقي ($n) يعود إلى القائمة، مباشرة بعد أول عمل منتظر.';
  }

  @override
  String get dejaFaites => 'القطع المنجزة';

  @override
  String get travailInterrompu => 'توقف العمل: الباقي ينتظر في القائمة.';

  @override
  String get transferer => 'تحويل…';

  @override
  String get transfererTitre => 'تحويل العمل';

  @override
  String get transfererAide =>
      'إذا بدأ: يُغلق الزمن بالكمية المنجزة، والباقي يذهب للعامل الجديد.';

  @override
  String get versOuvrier => 'إلى العامل';

  @override
  String get versMachine => 'على الآلة';

  @override
  String get transfertFait => 'تم تحويل العمل.';

  @override
  String get deplacerFile => 'نقل القائمة…';

  @override
  String get deplacerFileTitre => 'نقل القائمة إلى آلة أخرى';

  @override
  String get deplacerFileAide =>
      'تتحرك فقط الأعمال التي لم تبدأ. العمل الذي بدأ يُحوَّل.';

  @override
  String get memesOuvriers => 'نفس العمال';

  @override
  String fileDeplacee(int n) {
    return 'نُقل $n عمل.';
  }

  @override
  String get annulerFinPc => 'إلغاء FIN (خطأ)';

  @override
  String get premieresAValider => 'قطع أولى للمصادقة';

  @override
  String get controlesIntermediaires => 'مراقبة بعد عملية';

  @override
  String controleApresOp(String op) {
    return 'مراقبة بعد $op';
  }

  @override
  String get refuser => 'رفض';

  @override
  String get premiereValideeMsg => 'القطعة الأولى مقبولة: يكمل العامل.';

  @override
  String get premiereRefuseeMsg => 'القطعة الأولى مرفوضة: تم إعلام العامل.';

  @override
  String get decisionRefaire => 'Rebut يُعاد صنعه';

  @override
  String get decisionDerogation => 'Dérogation من الزبون';

  @override
  String get derogationAccord => 'قبِلها (عند الزبون)';

  @override
  String rejetRefaireAide(int n) {
    return '$n قطعة فاسدة ستُعاد: يعود التصنيع لها من العملية الأولى.';
  }

  @override
  String derogationAide(int n) {
    return '$n قطعة خارج التولرانس قبلها الزبون: تُحسب جيدة وتُذكر في BL.';
  }

  @override
  String get passerEn100 => 'مراقبة الباقي 100 %';

  @override
  String controleIntermediaireRetoucheAide(int n) {
    return '$n قطعة تعود للـ retouche على نفس الآلة؛ العملية التالية تنتظر.';
  }

  @override
  String get controleFait => 'سُجلت المراقبة.';

  @override
  String sousDerogation(int n, String qui) {
    return 'منها $n تحت dérogation ($qui)';
  }

  @override
  String get optPremiere => 'القطعة الأولى';

  @override
  String get optPremiereAide => 'المراقب يصادق على القطعة الأولى قبل السلسلة.';

  @override
  String get optControleApres => 'مراقبة بعدها';

  @override
  String get optControleApresAide => 'مراقبة بعد هذه العملية وقبل التالية.';

  @override
  String get messagesAtelier => 'رسائل الورشة';

  @override
  String get aucunMessage => 'لا توجد رسائل من الورشة.';

  @override
  String get repondre => 'رد';

  @override
  String get reponseLabel => 'الرد على العامل';

  @override
  String get reponseEnvoyee => 'أُرسل الرد إلى العامل.';

  @override
  String get marquerVu => 'تمت المشاهدة';

  @override
  String get tuileMessages => 'رسائل الورشة';

  @override
  String get tuileAideMessages => 'مشاكل مُبلَّغ عنها، قطع فاسدة';

  @override
  String get tuileControlesAtelier => 'مراقبات في الورشة';

  @override
  String get tuileAideControlesAtelier => 'قطع أولى، مراقبة بعد عملية';

  @override
  String get pointagesAVerifier => 'تسجيلات للتحقق';

  @override
  String get pointagesAVerifierAide => 'خارج أوقات العمل، أو وقت من الذاكرة';

  @override
  String get aucunPointageAVerifier => 'لا توجد تسجيلات للتحقق.';

  @override
  String get corrigerHeure => 'تصحيح الوقت';

  @override
  String get cEstJuste => 'صحيح';

  @override
  String get pointageCorrige => 'صُحح الوقت (القديم يبقى في السجل).';

  @override
  String get travauxOuverts => 'أعمال بقيت مفتوحة (FIN منسية؟)';

  @override
  String get fermerALHeure => 'إغلاق على الساعة…';

  @override
  String depuisLe(String h) {
    return 'منذ $h';
  }

  @override
  String typePointage(String t, String h) {
    return '$t على $h';
  }

  @override
  String get pointageReglage => 'Réglage';

  @override
  String get pointageReprise => 'استئناف';

  @override
  String get pointagePause => 'توقف';

  @override
  String get pointageFin => 'نهاية';

  @override
  String get pointageDebut => 'بداية';

  @override
  String get noteFichePerdue => 'بطاقة ضائعة';

  @override
  String get noteHeureDeclaree => 'وقت مُصرَّح';

  @override
  String get fichePerdue => 'البطاقة ضائعة أو غير مقروءة: أوقات من الذاكرة';

  @override
  String get fichePerdueAide => 'ستُعلَّم الأوقات « للتحقق ».';

  @override
  String get horairesTitre => 'أوقات العمل';

  @override
  String get horairesAide =>
      'أي زمن خارج هذه الأوقات (FIN منسية مساءً، عمل ليلاً أو في يوم راحة) يُعلَّم « للتحقق ».';

  @override
  String get heureDebut => 'البداية';

  @override
  String get heureFin => 'النهاية';

  @override
  String get pauseDejeuner => 'استراحة الغداء (اختيارية)';

  @override
  String get joursRepos => 'أيام الراحة';

  @override
  String get toleranceMinutes => 'هامش السماح (دقيقة)';

  @override
  String get horairesEnregistres => 'سُجلت الأوقات.';

  @override
  String get heureInvalide => 'الصيغة HH:MM';

  @override
  String get actionReglage => 'بدء الـ réglage';

  @override
  String get actionFinAnnulee => 'إلغاء FIN (خطأ)';

  @override
  String get actionPremierePrete => 'أُرسلت القطعة الأولى للمراقبة';

  @override
  String get actionPremiereValidee => 'القطعة الأولى مقبولة';

  @override
  String get actionPremiereRefusee => 'القطعة الأولى مرفوضة';

  @override
  String get actionInterruption => 'توقف بسبب طلبية مستعجلة';

  @override
  String get actionTransfert => 'تحويل العمل';

  @override
  String get actionReleve => 'تسليم بين الفرق';

  @override
  String get actionProblemeSignale => 'مشكلة من الورشة';

  @override
  String get actionProblemeTraite => 'المكتب عالج المشكلة';

  @override
  String get actionPointageCorrige => 'تصحيح وقت التسجيل';

  @override
  String get actionPointageValide => 'تم التحقق من التسجيل';

  @override
  String get actionControleDerogation => 'مراقبة: مقبول تحت dérogation';

  @override
  String get actionControleRebut => 'مراقبة: rebut';

  @override
  String get actionControle100 => 'المراقبة صارت 100 %';

  @override
  String get actionControleIntermediaire => 'مراقبة بعد عملية';

  @override
  String get natureUsinage => 'تشغيل (Usinage)';

  @override
  String get natureTraitementThermique =>
      'معالجة حرارية (Traitement thermique)';

  @override
  String get natureTraitementSurface => 'معالجة السطح (Traitement de surface)';

  @override
  String get natureRectification => 'تجليخ (Rectification)';

  @override
  String get natureSoudure => 'لحام (Soudure)';

  @override
  String get naturePeinture => 'طلاء (Peinture)';

  @override
  String get natureMontage => 'تركيب (Montage)';

  @override
  String get natureAutre => 'أخرى';

  @override
  String get natureLabel => 'نوع العملية';

  @override
  String get dansAtelier => 'في الورشة';

  @override
  String get chezSousTraitant => 'Sous-traitance (خارج الورشة)';

  @override
  String get sousTraitantLabel => 'المناول (Sous-traitant)';

  @override
  String get ongletNaturesOperation => 'أنواع العمليات';

  @override
  String get naturesAide =>
      'تشغيل، معالجة حرارية، معالجة السطح… حدّد لكل نوع إن كان يُنجز في الورشة أو خارجها افتراضياً (يمكن تغييره في كل gamme).';

  @override
  String get ajouterNature => 'إضافة نوع';

  @override
  String get nouvelleNatureTitre => 'نوع عملية جديد';

  @override
  String get dehorsParDefaut => 'خارج الورشة افتراضياً';

  @override
  String get sousTraitantHabituel => 'المناول المعتاد';

  @override
  String get naturesEnregistrees => 'تم حفظ أنواع العمليات.';

  @override
  String get navSousTraitance => 'Sous-traitance';

  @override
  String get sousTitreSousTraitance =>
      'العمليات المنجزة خارج الورشة: الإرسال، الرجوع، التأخير';

  @override
  String get visiteSousTraitance =>
      'على اليسار: القطع الجاهزة للإرسال إلى مناول (معالجة حرارية، زنك…).\nإرسال: الكمية، المناول، تاريخ الرجوع المتوقع.\nعلى اليمين: الدفعات الموجودة في الخارج؛ بالأحمر إذا تأخر الرجوع.\nاستلام: القطع الجيدة والمرفوضة؛ المرفوضة تُعاد.';

  @override
  String aEnvoyerTitre(int n) {
    return 'للإرسال ($n)';
  }

  @override
  String chezSousTraitantsTitre(int n) {
    return 'عند المناولين ($n)';
  }

  @override
  String get rienAEnvoyer => 'لا توجد قطع للإرسال.';

  @override
  String get aucunEnvoi => 'لا توجد دفعات عند المناولين.';

  @override
  String get envoyer => 'إرسال';

  @override
  String get envoyerTitre => 'إرسال إلى المناول';

  @override
  String get retourPrevu => 'الرجوع المتوقع';

  @override
  String get numeroBon => 'رقم الوصل (اختياري)';

  @override
  String get coutDa => 'التكلفة (دج)';

  @override
  String envoyablesTexte(int n) {
    return '$n قطعة جاهزة للإرسال';
  }

  @override
  String get envoiFait => 'تم إرسال الدفعة.';

  @override
  String get reception => 'استلام';

  @override
  String get receptionTitre => 'رجوع من عند المناول';

  @override
  String get recuesBonnes => 'المستلمة الجيدة';

  @override
  String get refuseesARenvoyer => 'المرفوضة (تُعاد)';

  @override
  String get defautConstate => 'العيب الملاحظ';

  @override
  String get receptionFaite => 'تم تسجيل الاستلام.';

  @override
  String resteChezSousTraitant(int n) {
    return 'الباقي ($n) يبقى عند المناول.';
  }

  @override
  String get annulerEnvoi => 'إلغاء الإرسال';

  @override
  String get envoiAnnule => 'أُلغي الإرسال.';

  @override
  String get retourEnRetard => 'الرجوع متأخر';

  @override
  String partiLe(String d) {
    return 'أُرسل يوم $d';
  }

  @override
  String retourLe(String d) {
    return 'الرجوع المتوقع يوم $d';
  }

  @override
  String get erreurOperationExterne =>
      'هذه العملية تُنجز عند مناول: أرسلها من شاشة Sous-traitance.';

  @override
  String get erreurFournisseurObligatoire => 'اذكر المناول.';

  @override
  String get tuileSousTraitance => 'Sous-traitance';

  @override
  String get tuileAideSousTraitance => 'دفعات للإرسال أو رجوع متأخر';

  @override
  String etiquetteSousTraitance(String f) {
    return 'Sous-traitance · $f';
  }

  @override
  String get actionSousTraitanceEnvoi => 'أُرسلت إلى المناول';

  @override
  String get actionSousTraitanceReception => 'رجعت من عند المناول';

  @override
  String get actionSousTraitanceAnnulee => 'أُلغي الإرسال إلى المناول';

  @override
  String commandesFournisseurTitre(int n) {
    return 'طلبيات الموردين الجارية ($n)';
  }

  @override
  String get aucuneCommandeFournisseur => 'لا توجد طلبيات في انتظار الاستلام.';

  @override
  String get besoinAAcheter => 'احتياج للشراء (أدوات…)';

  @override
  String get besoinExemple => 'مثال: Plaquette CNMG 120408، foret Ø8,5';

  @override
  String get besoinNote => 'تم تسجيل الاحتياج في المشتريات';

  @override
  String get outillage => 'أدوات (Outillage)';

  @override
  String get aCommander => 'للطلب';

  @override
  String get commander => 'اطلب';

  @override
  String get commanderAuFournisseur => 'اطلب من المورد';

  @override
  String get commanderTitre => 'طلبية للمورد';

  @override
  String get commandeEnvoyee => 'تم تسجيل الطلبية';

  @override
  String get quantiteCommandee => 'الكمية المطلوبة';

  @override
  String get dateLivraisonPrevue => 'تاريخ الاستلام الموعود';

  @override
  String recuSur(String q) {
    return 'استُلم $q';
  }

  @override
  String prevuLe(String d) {
    return 'موعود في $d';
  }

  @override
  String get livraisonEnRetard => 'متأخر';

  @override
  String nonConformeTexte(String q, String motif) {
    return '$q غير مطابق: $motif';
  }

  @override
  String get bcfAide => 'اختر أسطرا لنفس المورد لإنشاء Bon de commande';

  @override
  String get bcfUnSeulFournisseur => 'Bon de commande واحد = مورد واحد فقط';

  @override
  String bcfBouton(int n) {
    return 'Bon de commande ($n)';
  }

  @override
  String get bcfCree => 'تم إنشاء Bon de commande';

  @override
  String get imprimerBcf => 'طباعة Bon de commande';

  @override
  String get bonCommandeFournisseur => 'Bon de commande';

  @override
  String get annulerAchat => 'إلغاء هذا السطر';

  @override
  String get achatAnnule => 'تم إلغاء السطر';

  @override
  String manqueMatiereTexte(
    String numero,
    String designation,
    String machine,
    String ouvrier,
    String heure,
  ) {
    return 'نقص مادة: $numero · $designation — $machine ($ouvrier) منذ $heure';
  }

  @override
  String resteARecevoir(String q) {
    return 'المتبقي للاستلام $q';
  }

  @override
  String get recuConforme => 'مستلم مطابق';

  @override
  String get recuNonConforme => 'مرفوض (غير مطابق)';

  @override
  String get nonConformeAide => 'على المورد تعويضها: تبقى للاستلام.';

  @override
  String resteAttendu(String q) {
    return 'لا يزال منتظرا: $q';
  }

  @override
  String get numeroCoulee => 'رقم الصب (Coulée)';

  @override
  String get numeroCertificat => 'رقم شهادة المادة';

  @override
  String get lancerPartielTitre => 'أطلق التصنيع بالمادة المستلمة';

  @override
  String get lancerPartielAide =>
      'جزء فقط يذهب للتصنيع؛ باقي القطع تُوزّع عند استلام بقية المادة.';

  @override
  String get piecesALancer => 'عدد القطع التي تنطلق الآن';

  @override
  String piecesEnAttenteMatiere(int n) {
    return '$n قطعة ستنتظر المادة';
  }

  @override
  String get lancer => 'أطلق';

  @override
  String get plusDActions => 'إجراءات أخرى';

  @override
  String lanceePartiellement(int n, int total) {
    return 'أُطلق: $n / $total (المادة منتظرة)';
  }

  @override
  String get tuileAchatsRetard => 'مشتريات للمتابعة';

  @override
  String get histAchatBesoin => 'تسجيل احتياج للشراء';

  @override
  String get histAchatCommande => 'طُلب من المورد';

  @override
  String get histAchatReception => 'استلام المادة';

  @override
  String get histAchatReceptionNonConforme => 'استلام مادة غير مطابقة';

  @override
  String get histAchatAnnule => 'إلغاء سطر شراء';

  @override
  String get histBcfCree => 'إنشاء Bon de commande للمورد';

  @override
  String get histLancementComplet => 'كل المادة موجودة: انطلقت كل القطع';

  @override
  String get tuileAideAchatsRetard => 'تسليمات متأخرة، آلات بلا مادة';

  @override
  String get reparation => 'إصلاح';

  @override
  String get reparationAide => 'إصلاح / تعديل قطعة الزبون';

  @override
  String get reparationAideDetail =>
      'قطعة جلبها الزبون: لا شراء للمادة. أضف صورة القطعة بزر Plan.';

  @override
  String get etatReception => 'حالة القطعة عند الاستلام';

  @override
  String get erreurTravailEnCours =>
      'آلة تعمل على هذه القطعة: أنهِ أو أوقف العمل أولا.';

  @override
  String get erreurSousLeDejaFait => 'أقل مما أُنجز أو قيد الإنجاز.';

  @override
  String get erreurPieceTropAvancee =>
      'القطعة متقدمة جدا لهذا التغيير (مراقَبة، مسلَّمة أو ملغاة).';

  @override
  String get prixConvenu => 'السعر المتفق عليه للقطعة';

  @override
  String prixConvenuGain(String cout, String ecart) {
    return 'الكلفة الحقيقية $cout للقطعة: ربح $ecart للقطعة';
  }

  @override
  String prixConvenuPerte(String cout, String ecart) {
    return 'الكلفة الحقيقية $cout للقطعة: خسارة $ecart للقطعة';
  }

  @override
  String get erreurDevisDejaConverti => 'هذا الـ devis تحوّل بالفعل إلى طلبية.';

  @override
  String get erreurDevisPasModifiable =>
      'devis مستبدل أو مرفوض أو محوّل: أنشئ نسخة جديدة.';

  @override
  String get motifSaisie => 'السبب';

  @override
  String get modifierCommande => 'تعديل الكمية / الأجل / السعر';

  @override
  String get modifierCommandeAide =>
      'قطع أكثر: تذهب إلى « À affecter » ويُسجَّل احتياج مادة في Achats. أقل: يُنقص طابور الآلات. يُشعَر العمال المعنيون.';

  @override
  String get modifierCommandeExemple =>
      'مثال: الزبون غيّر من 50 إلى 80 (مكالمة 15/12)';

  @override
  String get commandeModifiee => 'تم تعديل الطلبية';

  @override
  String get delaiCommande => 'أجل الطلبية';

  @override
  String get delaiDeLaCommande => 'أجل الطلبية';

  @override
  String get delaiLigneAide => 'أجل خاص بهذا السطر (وإلا أجل الطلبية)';

  @override
  String dejaFaitOuEnCours(int n) {
    return 'منجز / قيد الإنجاز: $n';
  }

  @override
  String get annulerCommande => 'إلغاء الطلبية';

  @override
  String get annulerCommandeAide =>
      'القطع التي لم تبدأ تُلغى؛ المادة المأخوذة من المخزن ترجع إليه والمشتريات المنتظرة تُلغى.';

  @override
  String get annulerCommandeFaites => 'للقطع المنجزة اختر:';

  @override
  String piecesFinies(int n) {
    return '$n منجزة';
  }

  @override
  String get sortLivrer => 'الزبون يأخذها';

  @override
  String get sortStock => 'إلى المخزن';

  @override
  String get sortRebut => 'Rebut (تالف)';

  @override
  String get commandeAnnulee => 'تم إلغاء الطلبية';

  @override
  String get commandeAnnuleeCourt => 'ملغاة';

  @override
  String get bcClient => 'Bon de commande الزبون';

  @override
  String get bcClientCourt => 'BC';

  @override
  String get bcClientNumero => 'رقم BC الزبون';

  @override
  String get bcClientAide => 'يمكن إضافته لاحقا؛ يُطبع في BL والفاتورة';

  @override
  String get bcClientManquant => 'BC الزبون ناقص';

  @override
  String get joindreBcClient => 'إرفاق BC (PDF / صورة)';

  @override
  String get bcClientJoint => 'تم إرفاق BC';

  @override
  String get ouvrirBcClient => 'فتح BC الزبون';

  @override
  String get commandeOuverte => 'طلبية مفتوحة (cadre)';

  @override
  String get commandeOuverteAide =>
      'نفس القطعة تُسلَّم على دفعات، لكل دفعة أجلها';

  @override
  String get ajouterTranche => 'إضافة دفعة / سطر';

  @override
  String get reprendreLigne => 'انسخ السطر (plan، brut)';

  @override
  String get trancheAjoutee => 'أضيف السطر: صادق عليه لإطلاقه';

  @override
  String get repeterEnTranches => 'كرّر على دفعات…';

  @override
  String get tranchesAide => 'يُنسخ السطر: دفعة لكل أجل (نفس الكمية).';

  @override
  String get nombreTranches => 'عدد الدفعات';

  @override
  String get joursEntreTranches => 'عدد الأيام بين دفعتين';

  @override
  String get devisExpire => 'منتهي الصلاحية';

  @override
  String get devisRemplace => 'مستبدل';

  @override
  String get devisARelancer => 'للمتابعة مع الزبون';

  @override
  String get devisRelance => 'تمت متابعة الزبون';

  @override
  String get devisRelanceFaite => 'سُجّلت المتابعة';

  @override
  String get devisNouvelleVersion => 'نسخة جديدة';

  @override
  String get devisNouvelleVersionFaite => 'أُنشئت نسخة جديدة (مسودة)';

  @override
  String get devisModifierLignes => 'تعديل الكميات والأسعار';

  @override
  String get refusPourquoi => 'لماذا رفض الزبون؟';

  @override
  String get refusPrix => 'السعر مرتفع';

  @override
  String get refusDelai => 'الأجل طويل';

  @override
  String get refusConcurrent => 'ذهب لمنافس';

  @override
  String get refusProjetAnnule => 'المشروع أُلغي';

  @override
  String get refusSansReponse => 'لا رد';

  @override
  String get refusAutre => 'أخرى';

  @override
  String get refusExemple => 'مثال: المنافس بـ 4 000 DA';

  @override
  String get conversionAide =>
      'ألغِ تحديد الأسطر التي لا يأخذها الزبون؛ غيّر الكمية عند الحاجة. سعر الـ devis يصبح السعر المتفق عليه.';

  @override
  String get tuileDevisARelancer => 'Devis للمتابعة';

  @override
  String get tuileAideDevisARelancer => 'أُرسلت بلا رد منذ أيام';

  @override
  String get joursRelanceDevis => 'متابعة devis بلا رد بعد (أيام)';

  @override
  String get histCommandeModifiee => 'تعديل الطلبية';

  @override
  String get histCommandeAnnulee => 'إلغاء الطلبية';

  @override
  String get histPieceAnnulee => 'إلغاء السطر';

  @override
  String get histLigneAjoutee => 'إضافة سطر';

  @override
  String get histBcClient => 'رقم BC الزبون';

  @override
  String get droitLivrerSansPrix => 'التسليم بدون سعر (يُحدَّد السعر لاحقًا)';

  @override
  String get acompte => 'تسبيق';

  @override
  String get acompteAide =>
      'مال مستلم قبل التسليم. يصبح رصيدًا للزبون يُخصم تلقائيًا من وصولات التسليم القادمة.';

  @override
  String acompteEnregistre(String montant) {
    return 'تم تسجيل تسبيق بقيمة $montant';
  }

  @override
  String get ajouterFraisDivers => 'إضافة مصاريف متفرقة (نقل، تغليف…)';

  @override
  String get fraisDiversLibelle => 'مصاريف متفرقة';

  @override
  String facturerRetouche(String min) {
    return 'فوترة إعادة التصحيح ($min د)';
  }

  @override
  String get facturerRetoucheAide =>
      'افتراضيًا، وقت إعادة التصحيح لا يُفوتر للزبون (خطأ الورشة).';

  @override
  String get annulerBl => 'إلغاء وصل التسليم';

  @override
  String get annulerBlAide =>
      'يبقى الرقم مع عبارة « ملغى ». تعود القطع إلى « للتسليم ». تُلغى الفاتورة أيضًا. إن وُجدت دفعات ألغِها أولًا.';

  @override
  String get blAnnule => 'ملغى';

  @override
  String blAnnuleOk(String bl) {
    return 'تم إلغاء $bl';
  }

  @override
  String get aucunClientARelancer => 'لا يوجد زبون عليه دين';

  @override
  String get chequeEcheance => 'تاريخ الاستحقاق';

  @override
  String get chequeEncaisse => 'تم التحصيل';

  @override
  String get chequeNonEncaisse => 'شيك لم يُحصَّل بعد';

  @override
  String get chequeRejete => 'مرفوض';

  @override
  String chequesEnAttente(int n) {
    return 'شيكات للإيداع في البنك ($n)';
  }

  @override
  String get commandeFacultative => 'الطلبية (اختياري)';

  @override
  String get credit => 'رصيد';

  @override
  String get debit => 'مدين';

  @override
  String get solde => 'الرصيد';

  @override
  String get soldeDu => 'الرصيد المستحق';

  @override
  String get soldeInitial => 'الرصيد في البداية';

  @override
  String get decisionRetour => 'القرار';

  @override
  String get encaissementGlobal => 'تحصيل إجمالي';

  @override
  String get encaissementGlobalAide =>
      'دفعة واحدة لعدة وصولات: تسدّد الأقدم أولًا. ما يزيد يصبح رصيدًا للزبون.';

  @override
  String versementReparti(int n, String credit) {
    return 'وُزّع على $n وصل؛ رصيد الزبون: $credit';
  }

  @override
  String get enregistrerQuandMeme => 'حفظ رغم ذلك';

  @override
  String get modifConcurrenteTitre => 'تم تعديلها في الأثناء';

  @override
  String modifConcurrenteTexte(String qui, String heure) {
    return 'قام $qui بتعديل هذه القطعة على الساعة $heure بينما كانت هذه النافذة مفتوحة. قد تحلّ تغييراتك محل تغييراته.';
  }

  @override
  String get erreurBlDejaFacture =>
      'الوصل مفوتر بالفعل: لا يمكن تغيير التخفيض.';

  @override
  String get erreurBlDejaPaye => 'توجد دفعات على هذا الوصل: ألغِها أولًا.';

  @override
  String get erreurBlPrixManquant =>
      'سطر في الوصل بدون سعر بعد: حدّده في Tarification قبل الفاتورة.';

  @override
  String get erreurLivraisonSansPrix =>
      'قطعة بدون سعر: يلزم حق « التسليم بدون سعر » (اطلبه من المسؤول).';

  @override
  String get erreurPasUnCheque => 'هذه الدفعة ليست شيكًا في الانتظار.';

  @override
  String get erreurRemise =>
      'تخفيض غير صالح (سالب أو أكبر من الوصل أو مما تبقى بعد الدفعات).';

  @override
  String get erreurRienARegler => 'لا شيء للتسوية في هذا الوصل.';

  @override
  String get licenceCopierDemandeTransfert => 'نسخ طلب النقل';

  @override
  String get licenceTransfertTitre => 'رخصة جهاز آخر';

  @override
  String get licenceTransfertAide =>
      'البيانات قادمة من جهاز آخر (تغيير الجهاز، استرجاع). أرسل طلب النقل إلى الناشر: يرسل مفتاحًا لهذا الجهاز بنفس تاريخ النهاية. ثبّته أدناه.';

  @override
  String licenceTransfertAlerte(int n) {
    return 'رخصة جهاز آخر: باقي $n يوم لنقلها';
  }

  @override
  String licenceBandeauTransfert(int n) {
    return 'رخصة للنقل: $n يوم';
  }

  @override
  String get modeAvoir => 'تخفيض لصالح الزبون (Avoir)';

  @override
  String get modeCredit => 'رصيد الزبون';

  @override
  String get modePerte => 'سُجّل كخسارة';

  @override
  String get montantAvoir => 'مبلغ الـ avoir';

  @override
  String get ongletClientsARelancer => 'زبائن للتذكير';

  @override
  String get passerEnPerte => 'دين غير قابل للتحصيل';

  @override
  String passerEnPerteAide(String montant) {
    return 'لن يدفع الزبون $montant المتبقية: تُسجَّل كخسارة، يُغلق الوصل وتُؤرشف قطعه. خارج مجموع المحصَّل.';
  }

  @override
  String get piece => 'القطعة';

  @override
  String get quantiteRevenue => 'الكمية المرتجعة';

  @override
  String surLivrees(int n) {
    return 'من $n مسلَّمة في هذا الوصل';
  }

  @override
  String get recuLe => 'استُلم يوم';

  @override
  String get releveCompte => 'كشف حساب';

  @override
  String get remise => 'تخفيض';

  @override
  String get remiseAide => '0 = بدون تخفيض. يظهر في الوصل والفاتورة.';

  @override
  String get remiseBl => 'تخفيض على الوصل';

  @override
  String get remiseEnregistree => 'تم تسجيل التخفيض';

  @override
  String get resteDu => 'المتبقي';

  @override
  String get retourAvoir => 'Avoir (لا يُعاد شيء)';

  @override
  String get retourAvoirAide =>
      'يُخصم المبلغ مما على الزبون؛ والزائد يصبح رصيدًا له.';

  @override
  String get retourClient => 'إرجاع من الزبون';

  @override
  String get retourEnregistre => 'تم تسجيل الإرجاع';

  @override
  String get retourRefabrication => 'إعادة صنع القطع';

  @override
  String get retourRefabricationAide =>
      'تُعاد من العملية الأولى ثم تُسلَّم بدون فاتورة جديدة.';

  @override
  String get retourRetouche => 'إعادة التصحيح';

  @override
  String get retourRetoucheAide =>
      'رجوع إلى Fabrication (مثل رفض في المراقبة) ثم مراقبة وإعادة تسليم بدون فاتورة جديدة.';

  @override
  String relivreesSansFacture(int n) {
    return '$n لإعادة التسليم بدون فاتورة';
  }

  @override
  String get sansPrix => 'بدون سعر';

  @override
  String get sansPrixAide =>
      'يُحدَّد السعر لاحقًا في Tarification ويُنقل إلى هذا الوصل قبل الفاتورة.';

  @override
  String get total => 'المجموع';

  @override
  String get totalBrut => 'المجموع الخام';

  @override
  String get tranche0a30 => '0–30 يوم';

  @override
  String get tranche31a60 => '31–60 يوم';

  @override
  String get tranche61a90 => '61–90 يوم';

  @override
  String get trancheplus90 => '> 90 يوم';

  @override
  String utiliserCredit(String montant) {
    return 'استعمال الرصيد ($montant)';
  }

  @override
  String get chequesAEncaisser => 'شيكات للتحصيل';

  @override
  String get tuileAideChequesEchus => 'شيكات حلّ أجلها، تُودَع في البنك';

  @override
  String get histBlAnnule => 'إلغاء وصل التسليم';

  @override
  String get histChequeEncaisse => 'تحصيل شيك';

  @override
  String get histChequeRejete => 'رفض شيك';

  @override
  String afficherPlus(int n) {
    return 'عرض المزيد ($n معروضة)';
  }

  @override
  String get devisSupprimerBrouillon => 'حذف المسودة';

  @override
  String devisSupprimerTitre(String numero) {
    return 'حذف عرض السعر $numero؟';
  }

  @override
  String get devisSupprimerTexte =>
      'يُحذف عرض السعر من القائمة. إن كان يحلّ محل نسخة سابقة، تعود تلك النسخة مسودة قابلة للتعديل.';

  @override
  String get devisSupprime => 'حُذفت المسودة';

  @override
  String get effacerRecherche => 'مسح البحث';

  @override
  String get effacerFiltre => 'إزالة هذا الفلتر';

  @override
  String get effacerFiltres => 'مسح الفلاتر';

  @override
  String get rechercherDansListe => 'ابحث في القائمة…';

  @override
  String get filtreTous => 'الكل';

  @override
  String get filtreEnRetard => 'متأخرة';

  @override
  String get aucunResultatFiltre => 'لا توجد نتائج بهذا البحث أو هذه الفلاتر';

  @override
  String get allerALaPiece => 'اذهب إلى القطعة';

  @override
  String get fichePieceTitre => 'بطاقة القطعة';

  @override
  String get alertesAide =>
      'انقر على قطعة للذهاب إلى مكانها في البرنامج. أيقونة التقويم تغيّر موعد تسليمها.';

  @override
  String get changerDelai => 'تغيير موعد التسليم';

  @override
  String delaiActuel(String date) {
    return 'الموعد الحالي: $date';
  }

  @override
  String nouveauDelai(String date) {
    return 'الموعد الجديد: $date';
  }

  @override
  String get choisirNouvelleDate => 'اختر التاريخ الجديد';

  @override
  String get delaiCettePiece => 'هذه القطعة فقط';

  @override
  String delaiTouteCommande(int n) {
    return 'كامل الطلبية ($n قطع)';
  }

  @override
  String delaiAussiPropres(int n) {
    return 'أيضا للأسطر التي لها موعد خاص بها ($n)';
  }

  @override
  String get pourquoi => 'لماذا؟';

  @override
  String get raisonDelaiClient => 'طلب الزبون';

  @override
  String get raisonDelaiMatiere => 'تأخر المادة';

  @override
  String get raisonDelaiAtelier => 'تأخر الورشة';

  @override
  String delaiChange(String numero, String date) {
    return '$numero: موعد التسليم الجديد $date';
  }

  @override
  String get notifBureauPause => 'المكتب أوقف هذا العمل مؤقتا';

  @override
  String get notifBureauFin => 'المكتب أنهى هذا العمل';

  @override
  String get premiereAuControle => 'القطعة الأولى عند المراقبة: انتظر الجواب';

  @override
  String get pcDemarrer => 'بدء';

  @override
  String get pcReprendre => 'استئناف';

  @override
  String get pcPause => 'توقيف مؤقت';

  @override
  String get pcTerminer => 'إنهاء';

  @override
  String get pcDebutEtFin => 'البداية والنهاية';

  @override
  String get pcDemarrerTitre => 'بدء العمل';

  @override
  String get pcReprendreTitre => 'استئناف العمل';

  @override
  String get pcPauseTitre => 'توقيف مؤقت';

  @override
  String get pcTerminerTitre => 'إنهاء العمل';

  @override
  String pcFaitDemarrer(String numero) {
    return '$numero: الوقت يُحسب الآن';
  }

  @override
  String pcFaitPause(String numero) {
    return '$numero: متوقف مؤقتا';
  }

  @override
  String pcFaitTerminer(String numero) {
    return '$numero: انتهى العمل';
  }

  @override
  String pcEnPauseDepuis(String heure) {
    return 'متوقف مؤقتا منذ $heure';
  }

  @override
  String pcEnMarcheDepuis(String heure) {
    return 'يعمل منذ $heure';
  }

  @override
  String get pcQuand => 'في أي ساعة؟';

  @override
  String get pcMaintenant => 'الآن';

  @override
  String get pcAutreHeure => 'ساعة أخرى';

  @override
  String get pcHeureFuture => 'هذه الساعة لم تأت بعد.';

  @override
  String pcHeureAvant(String heure) {
    return 'اختر ساعة بعد $heure (آخر تسجيل).';
  }

  @override
  String get pcQuantiteBonne => 'القطع الجيدة المنجزة';

  @override
  String pcResteRevient(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n قطعة لم تُنجز: تعود إلى « للتوزيع ».',
      few: '$n قطع لم تُنجز: تعود إلى « للتوزيع ».',
      two: 'قطعتان لم تُنجزا: تعودان إلى « للتوزيع ».',
      one: 'قطعة واحدة لم تُنجز: تعود إلى « للتوزيع ».',
    );
    return '$_temp0';
  }

  @override
  String get pcTerminerAide =>
      'يتوقف الوقت. إذا كانت آخر عملية، تنتقل القطعة إلى المرحلة التالية.';

  @override
  String get finLeLendemain => 'في اليوم الموالي';

  @override
  String get rechercherTravail => 'رقم، قطعة، زبون، عامل…';

  @override
  String trouvees(int n) {
    return '$n نتيجة';
  }

  @override
  String get aucunDansCetteFile => 'لا شيء هنا بهذا البحث';

  @override
  String suiviLimite(int n) {
    return 'تُعرض $n قطعة الأكثر استعجالا. استعمل البحث أو الفلاتر لإيجاد الباقي.';
  }

  @override
  String get etatNonPaye => 'غير مدفوع';

  @override
  String get etatPartiel => 'مدفوع جزئيا';

  @override
  String get etatPaye => 'مدفوع';

  @override
  String get etatPerte => 'خسارة';

  @override
  String get etatChequeAttente => 'صك في الانتظار';

  @override
  String resteAPayer(String montant) {
    return 'الباقي $montant';
  }

  @override
  String get rechercherLivraison => 'رقم، BL، زبون، تسمية…';

  @override
  String get toutLivrer => 'الكل';

  @override
  String get rienLivrer => 'لا شيء';

  @override
  String get allerEncaisser => 'الذهاب إلى الدفع';

  @override
  String get prixParPiece => 'سعر القطعة الواحدة';

  @override
  String prixQuantiteTotale(int n) {
    return 'سعر $n قطعة معًا';
  }

  @override
  String get prixTotalHt => 'السعر الإجمالي HT (دج)';

  @override
  String prixSoitTotal(String montant, int n) {
    return 'أي $montant HT لـ $n قطعة';
  }

  @override
  String prixSoitUnitaire(String montant, int n) {
    return 'أي $montant HT للقطعة (× $n)';
  }

  @override
  String get rechercherAchat => 'مادة، مورّد، قطعة، BCF…';

  @override
  String get rechercherSousTraitance => 'رقم، زبون، مناول…';

  @override
  String get rechercherDevis => 'رقم، زبون، تسمية…';

  @override
  String get actionPointageBureau => 'وقت أُدخل من المكتب (PC)';

  @override
  String get tempsNonSaisiListe =>
      'قطع مُرّرت « بدون وقت »: تكلفتها الحقيقية ناقصة. تحقّق من سعرها في Tarification.';

  @override
  String get rechercheParametres => 'اسم، دور، آلة…';

  @override
  String get historiqueVide => 'لا توجد حركة بعد.';

  @override
  String retirerTitre(String nom) {
    return 'هل تريد حذف « $nom »؟';
  }

  @override
  String get retirerArchive =>
      'تم استعماله من قبل: سيُؤرشف. يبقى سجله ويمكنك إعادة تفعيله من «عرض المؤرشفين».';

  @override
  String get retirerSupprime =>
      'لم يُستعمل أبدًا: سيُحذف. لديك بضع ثوانٍ للتراجع.';

  @override
  String desactiverAppareilTitre(String nom) {
    return 'هل تريد تعطيل « $nom »؟';
  }

  @override
  String get desactiverAppareilTexte =>
      'لن يتمكن هذا الجهاز من الاتصال حتى تعيد تفعيله من هنا.';

  @override
  String get pausePremiere => 'الاستراحة: البداية';

  @override
  String get pauseDerniere => 'الاستراحة: النهاية';

  @override
  String get rechercherCourt => 'بحث…';

  @override
  String get alertesAppareil => 'تنبيهات هذا الحاسوب';

  @override
  String get deconnexionCourt => 'خروج';

  @override
  String get formeRond => 'دائري';

  @override
  String get formeCarre => 'مربع';

  @override
  String get formeHexagone => 'سداسي';

  @override
  String get formePlat => 'مسطح';

  @override
  String get formeTube => 'أنبوب';

  @override
  String get formeTole => 'صفيحة';

  @override
  String get formeAutre => 'أخرى';

  @override
  String get coteDiametre => 'القطر Ø (مم)';

  @override
  String get coteDiametreExt => 'القطر الخارجي Ø (مم)';

  @override
  String get coteCote => 'الضلع (مم)';

  @override
  String get coteEntrePlats => 'بين المسطحين (مم)';

  @override
  String get coteLargeur => 'العرض (مم)';

  @override
  String get coteEpaisseur => 'السُّمك (مم)';

  @override
  String get dimensionLibre => 'وصف القياس';

  @override
  String get dimensionLibreAide => 'مثال: زاوية 40×40×4، خام سباكة';

  @override
  String nombreDimensions(int n) {
    return '$n قياسات';
  }

  @override
  String get sansMatiere => 'مادة غير محددة';

  @override
  String get stockVide => 'فارغ';

  @override
  String get toutesLesFormes => 'كل الأشكال';

  @override
  String get formeStock => 'الشكل';

  @override
  String get rechercherMatiere => 'المادة، الشكل…';

  @override
  String get rechercherMachine => 'اسم الآلة، النوع، العامل…';

  @override
  String get anneePrecedente => 'السنة السابقة';

  @override
  String get anneeSuivante => 'السنة التالية';

  @override
  String touteLAnnee(String an) {
    return 'كل سنة $an';
  }

  @override
  String get entreDeuxDates => 'من … إلى …';

  @override
  String get dateDeCommande => 'تاريخ الطلبية';

  @override
  String get dateDuDevis => 'تاريخ عرض السعر';

  @override
  String get dateDuBl => 'تاريخ سند التسليم';

  @override
  String livreeLe(String date) {
    return 'سُلّمت في $date';
  }

  @override
  String archiveeLe(String date) {
    return 'أُرشفت في $date';
  }

  @override
  String commandeeLe(String date) {
    return 'طُلبت في $date';
  }

  @override
  String get commandesEnCours => 'الجارية';

  @override
  String get commandesTerminees => 'المنتهية';

  @override
  String get commandesToutes => 'الكل';

  @override
  String get chercherPartout => 'البحث في كل الطلبيات';

  @override
  String get delaiPropre => 'أجل خاص';

  @override
  String delaiPropreLe(String date) {
    return 'الأجل: $date';
  }

  @override
  String get enTranches => 'تكرار على دفعات';

  @override
  String get reparationCourt => 'تصليح';

  @override
  String get sectionAAffecter => 'العملية الأولى';

  @override
  String get sectionOperationsSuivantes => 'العمليات التالية';

  @override
  String affecterOp(int n) {
    return 'تكليف العملية $n';
  }

  @override
  String affecterReste(int n) {
    return 'تكليف الباقي ($n)';
  }

  @override
  String affecterOpReste(String op, int n) {
    return 'العملية $op: الباقي ($n)';
  }

  @override
  String get autresActions => 'إجراءات أخرى';

  @override
  String get bienDemarrerTitre => 'ابدأ من هنا';

  @override
  String get bienDemarrerAide =>
      'اتبع هذه الخطوات مرة واحدة. تختفي البطاقة عند الانتهاء.';

  @override
  String get bienDemarrerEntreprise => 'المؤسسة: الاسم والعنوان والهاتف';

  @override
  String get bienDemarrerMachines => 'أضف آلاتك';

  @override
  String get bienDemarrerUtilisateurs => 'أضف المستخدمين وأدوارهم';

  @override
  String get bienDemarrerTelephone => 'اربط هاتفاً (QR)';

  @override
  String get bienDemarrerCommande => 'أنشئ أول طلبية';

  @override
  String get bienDemarrerDemo => 'جرّب أولاً بالديمو';

  @override
  String get bienDemarrerMasquer => 'إخفاء';

  @override
  String bienDemarrerFaites(int n) {
    return '$n من 5';
  }

  @override
  String get telSuivi => 'المتابعة';

  @override
  String get telMonTravail => 'عملي';

  @override
  String get telPlus => 'المزيد';

  @override
  String get telLectureSeule =>
      'للعرض فقط: اطلب من المسؤول حق « تعديل » لهذه الشاشة.';

  @override
  String get telSansEcran => 'حسابك ليس له شاشة في الهاتف بعد.';

  @override
  String get telSansEcranAide =>
      'يفتحها المسؤول من الحاسوب: الإعدادات ← المستخدمون ← الصلاحيات.';

  @override
  String telHorsLigne(String h) {
    return 'تعذر الاتصال بالحاسوب. هذه قائمة الساعة $h.';
  }

  @override
  String get telHorsLigneVide =>
      'تعذر الاتصال بالحاسوب. هذه الشاشة تحتاج إلى Wi-Fi الورشة.';

  @override
  String get telReponsePerdue =>
      'لم يصل رد من الحاسوب. اضغط مرة أخرى: لن تتكرر العملية مرتين.';

  @override
  String get telDroitRefuse => 'لم يعد لديك هذا الحق. اسأل المسؤول.';

  @override
  String get telDejaFait => 'القطعة تقدمت من قبل (من الحاسوب أو من هاتف آخر).';

  @override
  String get telMiseAJourPc => 'حدّث UsiFlow على الحاسوب لاستعمال هذه الشاشة.';

  @override
  String telEnRetard(int n) {
    return 'القطع المتأخرة ($n)';
  }

  @override
  String get telAucunRetard => 'لا توجد قطعة متأخرة.';

  @override
  String get telMachineLibre => 'فارغة';

  @override
  String get telRien => 'لا يوجد عمل هنا الآن.';

  @override
  String get telAffecterA => 'توجيه إلى';

  @override
  String telReste(int n) {
    return 'بقي $n';
  }

  @override
  String telAffectee(String numero, String ouvrier) {
    return 'تم توجيه $numero إلى $ouvrier';
  }

  @override
  String get telAucuneMachine => 'لا توجد آلة متوفرة مع عامل.';

  @override
  String get telCommentaire => 'تعليق';

  @override
  String get telCommentaires => 'التعليقات';

  @override
  String get telCommentaireAjoute => 'تمت إضافة التعليق';

  @override
  String get telPhoto => 'صورة';

  @override
  String get telPrendrePhoto => 'التقاط صورة';

  @override
  String get telChoisirPhoto => 'اختيار من المعرض';

  @override
  String get telPhotoAjoutee => 'أُرفقت الصورة بالقطعة';

  @override
  String get telPhotoDefaut => 'صورة العيب';

  @override
  String get telPhotoPrete => 'الصورة جاهزة';

  @override
  String get telPhotoImpossible =>
      'تعذر أخذ الصورة. اسمح بالكاميرا من إعدادات الهاتف.';

  @override
  String get telControler => 'مراقبة';

  @override
  String telAControler(int n) {
    return 'للمراقبة: $n';
  }

  @override
  String telPretes(int n) {
    return 'جاهزة: $n';
  }

  @override
  String get telLivrer => 'تسليم';

  @override
  String get telLivrerTitre => 'تسجيل التسليم';

  @override
  String get telClientMasque => 'زبون (الاسم مخفي)';

  @override
  String accesTitre(String nom) {
    return 'صلاحيات $nom';
  }

  @override
  String get accesBouton => 'الصلاحيات (الحاسوب والهاتف)';

  @override
  String get accesAide =>
      'الدور يعطي البداية. هنا تضبط هذا الشخص فقط. كل تغيير يُسجَّل في السجل.';

  @override
  String get accesPc => 'على الحاسوب';

  @override
  String get accesDroits => 'حقوق خاصة';

  @override
  String get accesTelephone => 'على الهاتف';

  @override
  String get accesTelephoneAide =>
      'شاشات Tarification وPaiement وDevis تعرض الأسعار: مخفية عن الجميع حتى تفتحها هنا. يلزم أيضا رمز PIN.';

  @override
  String get accesResponsable => 'المسؤول يحتفظ بكل الحقوق على الحاسوب.';

  @override
  String get niveauCache => 'مخفي';

  @override
  String get niveauVoir => 'عرض';

  @override
  String get niveauModifier => 'تعديل';

  @override
  String get accesCommeRole => 'العودة إلى الدور';

  @override
  String accesEnregistre(String nom) {
    return 'حُفظت صلاحيات $nom';
  }

  @override
  String get accesRegle => 'صلاحيات خاصة';

  @override
  String get actionCommentaire => 'تعليق';

  @override
  String get actionPhotoAjoutee => 'أُضيفت صورة';

  @override
  String get telReconnecter =>
      'تغيّر رمز PIN أو انتهى الاتصال. اضغط « تغيير المستخدم » ثم أدخل رمزك.';

  @override
  String get telPinAbsent =>
      'هذا الحساب بلا رمز PIN. يضيفه المسؤول من الحاسوب: الإعدادات ← المستخدمون.';

  @override
  String get telConnexionPc =>
      'هذا الحساب يتصل عبر الحاسوب: تحقق من Wi-Fi الورشة.';

  @override
  String get demoGrandePrete =>
      'تم تحميل الديمو الكبيرة. لتغيير الحساب: اخرج ثم اضغط على حساب.';

  @override
  String get demoAncienne =>
      'هذه الديمو من نسخة قديمة: تنقصها حسابات المكتب أو شاشاتها على الهاتف. أعد تحميلها (بياناتك الحقيقية تبقى).';

  @override
  String get demoRecharger => 'إعادة تحميل الديمو';

  @override
  String get telPreparer => 'تحضير الـ Gamme';

  @override
  String get telModifierGamme => 'تعديل الـ Gamme';

  @override
  String get telEnvoyerSuite => 'إرسال إلى المرحلة التالية';

  @override
  String telEnvoyee(String numero) {
    return 'أُرسلت $numero إلى المرحلة التالية';
  }

  @override
  String get telSansGamme =>
      'لا توجد أي عملية: الورشة لن تعرف ماذا تفعل. هل ترسلها رغم ذلك؟';

  @override
  String get telPhotoPlan => 'صورة الرسم';

  @override
  String get telPhotoPiece => 'صورة القطعة';

  @override
  String get telPlanAjoute => 'أُضيف الرسم إلى القطعة';

  @override
  String get telModifiee =>
      'عُدّلت القطعة على الحاسوب أو من زميل أثناء كتابتك.';

  @override
  String telOperationN(int n) {
    return 'العملية $n';
  }

  @override
  String get telMatierePrete => 'المادة جاهزة';

  @override
  String get telMotifRetour => 'لماذا تُرجعها؟';

  @override
  String get telPlusOptions => 'إعدادات أكثر';

  @override
  String get telQueFaire => 'ماذا نفعل؟';

  @override
  String get loginChoisirNom => 'اختيار اسمي من القائمة';

  @override
  String get loginChercherNom => 'ابحث عن اسم…';

  @override
  String get demoIncomplete =>
      'توقف تحميل البيانات التجريبية قبل النهاية: هي فارغة أو ناقصة. أعد تحميلها بنقرة واحدة.';

  @override
  String demoEchec(String erreur) {
    return 'تعذّر تحميل البيانات التجريبية أو إزالتها: $erreur';
  }

  @override
  String get demoAvecTravail =>
      'توجد طلبيات حقيقية: أزل البيانات التجريبية حتى لا تختلط بعملك. طلبياتك لن تُمسّ.';

  @override
  String get telPersonnes => 'الأشخاص';

  @override
  String get telClientsMasques => 'أسماء الزبائن مخفية لهذا الحساب.';

  @override
  String get telLicenceExpiree =>
      'انتهت الرخصة: لا يمكن إنشاء Commande أو Devis جديد.';

  @override
  String get telChoisirClient => 'اختر الزبون';

  @override
  String get telDateLivraison => 'تاريخ التسليم';

  @override
  String get telPourquoiDelai => 'لماذا يتغير الأجل؟';

  @override
  String get telChangerDelai => 'تغيير الأجل';

  @override
  String get telEnregistrerEnvoyer => 'حفظ وإرسال';

  @override
  String get telEnregistrerSeul => 'حفظ دون إرسال';

  @override
  String telCommandeCreee(String numero) {
    return 'تم إنشاء الطلبية $numero';
  }

  @override
  String telPieceN(int n) {
    return 'القطعة $n';
  }

  @override
  String get telReparation => 'إصلاح قطعة للزبون';

  @override
  String telStockEnregistre(String q) {
    return 'تم تسجيل المخزون: $q';
  }

  @override
  String get telQuantiteDepart => 'الكمية الأولية';

  @override
  String get telAvecSousTraitant => 'عند المناولين';

  @override
  String telPrixFixe(String numero) {
    return 'تم تحديد سعر $numero';
  }

  @override
  String get telAucunPaiement => 'كل شيء مدفوع.';

  @override
  String telResteTotal(String montant) {
    return 'الباقي للتحصيل: $montant';
  }

  @override
  String telPayeSur(String paye, String montant) {
    return 'المدفوع: $paye من $montant';
  }

  @override
  String get telEcheanceCheque => 'تاريخ الشيك';

  @override
  String get telCalculerPrix => 'اقتراح السعر';

  @override
  String telDevisCree(String numero) {
    return 'تم إنشاء العرض $numero';
  }

  @override
  String get telAPreparer => 'جاهز للإرسال';

  @override
  String get telPiecesDuClient => 'صُنعت سابقا لهذا الزبون';

  @override
  String get telSansPin => 'بدون رمز PIN: لا يمكنه الدخول من الهاتف بعد.';

  @override
  String get telReglerAcces => 'ضبط الصلاحيات';

  @override
  String get accesMontrePrix => 'يعرض الأسعار';

  @override
  String pcAMettreAJour(String pc, String ici) {
    return 'الحاسوب ما زال على النسخة $pc: ثبّت النسخة $ici عليه أيضا.';
  }

  @override
  String appareilAMettreAJour(String pc, String ici) {
    return 'الحاسوب على النسخة $pc: حدّث هذا الجهاز (نسخته $ici).';
  }

  @override
  String tuileAAffecterDetail(int n, int total) {
    return '$n بدون آلة · $total عمليات تالية';
  }

  @override
  String compteBl(int n) {
    return '$n BL';
  }

  @override
  String ratees(int n) {
    return '$n قطعة';
  }

  @override
  String erreurQuantiteMax(String piece, int n) {
    return '$piece: $n على الأكثر';
  }

  @override
  String prixRebutDeduit(int n, int total) {
    return '$n قطعة تالفة لن تُسلَّم: السعر للقطع الصالحة ($total).';
  }

  @override
  String get telChoisirOuvrier => 'اختر العامل';

  @override
  String get telAucunOuvrierAide =>
      'لا يوجد عامل مؤهَّل لهذه الآلة. اختر آلة أخرى، أو أضفها إلى عامل من الإعدادات على الحاسوب.';

  @override
  String telBonjour(String nom) {
    return 'مرحبا $nom';
  }

  @override
  String telAutresRoles(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n دورا آخر',
      few: '$n أدوار أخرى',
      two: 'دوران آخران',
      one: 'دور آخر',
    );
    return '$_temp0';
  }

  @override
  String get telAccueil => 'الرئيسية';

  @override
  String get telMesEcrans => 'شاشاتي';

  @override
  String get telMesEcransAide => 'فقط ما فتحه لك المسؤول';

  @override
  String get telScanner => 'مسح QR';

  @override
  String get telConnecte => 'متصل';

  @override
  String telAEnvoyer(int n) {
    return '$n للإرسال';
  }

  @override
  String get telChercherPiece => 'ابحث عن قطعة أو عميل…';

  @override
  String get telChercherPieceSeule => 'ابحث عن قطعة…';

  @override
  String get telAFaire => 'للإنجاز الآن';

  @override
  String get telToutFait => 'لا شيء ينتظر، كل شيء منجز.';

  @override
  String get telRetards => 'متأخرة';

  @override
  String telPlusAncienne(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'الأقدم: $n يوما',
      few: 'الأقدم: $n أيام',
      two: 'الأقدم: يومان',
      one: 'الأقدم: يوم واحد',
    );
    return '$_temp0';
  }

  @override
  String get telTitreAffectation => 'للتوزيع';

  @override
  String get telAideAffectation => 'جاهزة وبلا آلة';

  @override
  String get telTitrePreparation => 'للتحضير';

  @override
  String get telAidePreparation => 'المخطط والـ gamme والخام';

  @override
  String get telTitreAchats => 'للشراء';

  @override
  String get telAideAchats => 'مادة ناقصة';

  @override
  String get telTitreControle => 'للمراقبة';

  @override
  String get telAideControle => 'أنهاها العمال';

  @override
  String get telTitreLivraison => 'للتسليم';

  @override
  String get telAideLivraison => 'مراقَبة وجاهزة';

  @override
  String get telTitreCommandes => 'طلبات للتأكيد';

  @override
  String get telAideCommandes => 'لم تُرسل بعد إلى الورشة';

  @override
  String get telTitreSousTraitance => 'المناولة';

  @override
  String get telAideSousTraitance => 'للإرسال، أو عودة متأخرة';

  @override
  String get telTitreTarification => 'أسعار للتحديد';

  @override
  String get telAideTarification => 'مراقَبة وبلا سعر';

  @override
  String get telTitrePaiement => 'للتحصيل';

  @override
  String get telAidePaiement => 'وصولات تسليم غير مدفوعة';

  @override
  String get telAtelierMaintenant => 'الورشة الآن';

  @override
  String get telEnMarche => 'تعمل';

  @override
  String get telEnPauseMin => 'متوقفة مؤقتا';

  @override
  String get telLibres => 'حرة';

  @override
  String get telEnPanne => 'معطلة';

  @override
  String get telGroupeAtelier => 'الورشة';

  @override
  String get telGroupeCommandes => 'الطلبات والمادة';

  @override
  String get telGroupeArgent => 'المال';

  @override
  String get telGroupeReglages => 'الإعدادات';

  @override
  String telRetardJours(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'متأخرة بـ $n يوما',
      few: 'متأخرة بـ $n أيام',
      two: 'متأخرة بيومين',
      one: 'متأخرة بيوم',
    );
    return '$_temp0';
  }

  @override
  String get telAujourdhui => 'اليوم';

  @override
  String telDansJours(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'بعد $n يوما',
      few: 'بعد $n أيام',
      two: 'بعد يومين',
      one: 'بعد يوم',
    );
    return '$_temp0';
  }

  @override
  String telNbPieces(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n قطعة',
      few: '$n قطع',
      two: 'قطعتان',
      one: 'قطعة واحدة',
    );
    return '$_temp0';
  }

  @override
  String get telPlanJoint => 'المخطط مرفق';

  @override
  String get telPiecesMot => 'قطع';

  @override
  String telMinutes(int n) {
    return '$n د';
  }

  @override
  String get telParPiece => 'للقطعة';

  @override
  String get telEnsuite => 'بعدها';

  @override
  String telMinutesTexte(String m) {
    return '$m د';
  }

  @override
  String demoMasqueeTravail(int n) {
    return 'مخفي: $n commande جارية. يعود وضع الديمو عندما تنتهي أو تُلغى، حتى لا يختلط بعملك.';
  }

  @override
  String get pinSansTelephone => 'فارغ: بلا هاتف، fiche ورقية';

  @override
  String get receptionFournisseurTitre => 'استلام المادة';

  @override
  String auMaximum(int n) {
    return '$n على الأكثر';
  }

  @override
  String tropRecues(int recues, int envoyees) {
    return 'أدخلت $recues بينما أُرسلت $envoyees فقط';
  }

  @override
  String get remiseTropGrande => 'الخصم أكبر من مجموع الـ BL';

  @override
  String controleReste(int n, int m) {
    return 'قُبلت $n، وبقيت $m للمراقبة';
  }

  @override
  String photoDu(String date) {
    return 'صورة $date';
  }

  @override
  String voirPhotos(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'عرض $n صورة',
      few: 'عرض $n صور',
      two: 'عرض الصورتين',
      one: 'عرض الصورة',
    );
    return '$_temp0';
  }
}
