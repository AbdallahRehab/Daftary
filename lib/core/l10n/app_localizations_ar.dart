// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get finEduCalcCompoundTitle => 'حاسبة النمو المركب';

  @override
  String get finEduCalcCompoundIntro =>
      'شاهد كيف يمكن أن ينمو مبلغ شهري ثابت مع الوقت بمعدل تختاره أنت، مع تركيب شهري.';

  @override
  String get finEduCalcDoublingTitle => 'حاسبة مدة التضاعف';

  @override
  String get finEduCalcDoublingIntro =>
      'قدّر تقريبًا عدد السنوات اللازمة لتضاعف المال بمعدل سنوي ثابت تختاره أنت.';

  @override
  String get finEduCalcSavingsRateTitle => 'حاسبة نسبة الادخار';

  @override
  String get finEduCalcSavingsRateIntro =>
      'احسب النسبة التي يتم ادخارها من الدخل، باستخدام أرقام تُدخلها بنفسك.';

  @override
  String get finEduCalcMonthlyContributionLabel => 'المبلغ الشهري (جنيه)';

  @override
  String get finEduCalcAnnualRateLabel => 'معدل النمو السنوي (%)';

  @override
  String get finEduCalcYearsLabel => 'المدة (بالسنوات)';

  @override
  String get finEduCalcIncomeLabel => 'الدخل (جنيه)';

  @override
  String get finEduCalcSavingsAmountLabel => 'المبلغ المدخر (جنيه)';

  @override
  String get finEduCalcCalculate => 'احسب';

  @override
  String get finEduCalcPrefillFromSavingsGoal => 'ابدأ من مبلغ هدف الادخار';

  @override
  String get finEduCalcPrefillHint =>
      'يملأ المبلغ كنقطة بداية فقط — يمكنك تغييره بحرية.';

  @override
  String get finEduCalcErrorRequired => 'أدخل قيمة';

  @override
  String get finEduCalcErrorInvalidNumber => 'أدخل رقمًا صحيحًا';

  @override
  String get finEduCalcErrorWholeYears => 'أدخل عددًا صحيحًا من السنوات';

  @override
  String get finEduCalcErrorAmountPositive => 'أدخل مبلغًا أكبر من صفر';

  @override
  String get finEduCalcErrorRateNegative => 'لا يمكن أن يكون المعدل سالبًا';

  @override
  String get finEduCalcErrorRatePositive =>
      'أدخل معدلًا أكبر من صفر — مدة التضاعف غير معرّفة عند 0%';

  @override
  String get finEduCalcErrorYearsPositive => 'أدخل مدة لا تقل عن سنة واحدة';

  @override
  String get finEduCalcErrorIncomePositive => 'أدخل دخلًا أكبر من صفر';

  @override
  String get finEduCalcErrorSavingsNegative =>
      'لا يمكن أن يكون المبلغ المدخر سالبًا';

  @override
  String get finEduCalcErrorResultTooLarge =>
      'هذه المدخلات تنتج رقمًا أكبر من أن يُعرض. جرّب مبلغًا أو معدلًا أو مدة أصغر.';

  @override
  String get finEduCalcResultFutureValue => 'الإجمالي المتوقع';

  @override
  String get finEduCalcResultTotalContributed => 'إجمالي المساهمات';

  @override
  String get finEduCalcResultTotalGrowth => 'إجمالي النمو';

  @override
  String get finEduCalcResultDoublingYears => 'مدة التضاعف التقريبية';

  @override
  String get finEduCalcResultSavingsRate => 'نسبة الادخار';

  @override
  String finEduCalcYearsValue(String years) {
    return '$years سنة';
  }

  @override
  String finEduCalcPercentValue(String percent) {
    return '$percent٪';
  }

  @override
  String get finEduCalcIllustrativeNote =>
      'للتوضيح فقط — يفترض معدلًا ثابتًا؛ العوائد الفعلية تتغير وغير مضمونة';

  @override
  String get finEduCalcHighRateNote =>
      'هذا المعدل مرتفع بشكل غير معتاد. النتيجة للتوضيح فقط — نادرًا ما تستمر عوائد بهذا الارتفاع.';

  @override
  String get finEduCalcRuleOf72Note =>
      'تقدير تقريبي باستخدام قاعدة 72 (72 ÷ المعدل السنوي)، وليس رقمًا دقيقًا.';

  @override
  String get finEduCalcSavingsAboveIncomeNote =>
      'المبلغ المدخر أكبر من الدخل المُدخل، لذلك النسبة أعلى من 100%.';

  @override
  String get finEduCalcSavingsRateNote =>
      'محسوبة فقط من الرقمين اللذين أدخلتهما.';

  @override
  String get finEduTitle => 'التثقيف المالي';

  @override
  String get finEduSettingsSectionTitle => 'تعلّم';

  @override
  String get finEduSettingsEntrySubtitle => 'مقالات وحاسبات توضيحية';

  @override
  String get finEduDisclaimer =>
      'لأغراض تعليمية عامة فقط. هذا المحتوى ليس نصيحة مالية أو استثمارية مخصصة لك.';

  @override
  String get finEduTopicsSectionTitle => 'الموضوعات';

  @override
  String get finEduToolsSectionTitle => 'الحاسبات';

  @override
  String get finEduCompoundGrowthTileTitle => 'النمو المركب';

  @override
  String get finEduCompoundGrowthTileSubtitle =>
      'شاهد كيف يمكن أن ينمو مبلغ شهري منتظم مع الوقت';

  @override
  String get finEduDoublingTimeTileTitle => 'مدة التضاعف';

  @override
  String get finEduDoublingTimeTileSubtitle =>
      'قدّر المدة اللازمة لتضاعف المال باستخدام قاعدة ٧٢';

  @override
  String get finEduSavingsRateTileTitle => 'نسبة الادخار';

  @override
  String get finEduSavingsRateTileSubtitle =>
      'احسب نسبة الدخل التي يتم ادخارها';

  @override
  String get finEduLoadErrorTitle => 'تعذّر تحميل هذا المحتوى';

  @override
  String get finEduLoadErrorMessage =>
      'حدث خطأ أثناء فتح المحتوى المضمّن. يرجى المحاولة مرة أخرى.';

  @override
  String get finEduRetry => 'حاول مرة أخرى';

  @override
  String get finEduEmptyCategoryTitle => 'لا توجد مقالات بعد';

  @override
  String get finEduEmptyCategoryMessage => 'ستظهر مقالات هذا الموضوع هنا.';

  @override
  String get appTitle => 'دفتري';

  @override
  String get commonSave => 'حفظ';

  @override
  String get commonCancel => 'إلغاء';

  @override
  String get commonMoreActions => 'المزيد';

  @override
  String get commonDelete => 'حذف';

  @override
  String get commonEdit => 'تعديل';

  @override
  String get commonArchive => 'أرشفة';

  @override
  String get commonRetry => 'حاول مرة أخرى';

  @override
  String get commonUndo => 'تراجع';

  @override
  String get errorLoadTitle => 'تعذّر تحميل المحتوى';

  @override
  String get errorCache =>
      'تعذّر قراءة بياناتك أو حفظها على هذا الجهاز. حاول مرة أخرى.';

  @override
  String get errorNotFound => 'هذا العنصر لم يعد موجودًا. ربما تم حذفه.';

  @override
  String get errorValidation =>
      'بعض البيانات غير صحيحة. راجعها وحاول مرة أخرى.';

  @override
  String get errorUnknown => 'حدث خطأ ما. حاول مرة أخرى.';

  @override
  String get errorSyncNetwork =>
      'لا يوجد اتصال بالإنترنت. بياناتك محفوظة على هذا الجهاز وستتم مزامنتها عند عودة الاتصال.';

  @override
  String get errorSyncTimeout =>
      'استغرقت السحابة وقتًا طويلًا للرد. سنحاول مرة أخرى قريبًا.';

  @override
  String get errorSyncServer =>
      'تواجه الخدمة السحابية مشكلة الآن. سنحاول مرة أخرى قريبًا.';

  @override
  String get errorSyncUnauthorized =>
      'انتهت جلستك السحابية. سجّل الدخول مرة أخرى لمتابعة المزامنة.';

  @override
  String get errorSyncForbidden => 'حسابك السحابي لا يسمح بهذا التغيير.';

  @override
  String get errorSyncRejected =>
      'تعذّر على السحابة قبول هذا التغيير. راجعه وحاول مرة أخرى.';

  @override
  String get errorSyncConflict =>
      'تم تغيير هذا السجل على جهاز آخر. اختر النسخة التي تريد الاحتفاظ بها.';

  @override
  String get peopleListTitle => 'الأشخاص';

  @override
  String get searchPeopleHint => 'ابحث عن شخص';

  @override
  String get filterAll => 'الكل';

  @override
  String get filterTheyOweYou => 'لك عندهم';

  @override
  String get filterYouOweThem => 'عليك لهم';

  @override
  String get filterSettled => 'خالصين';

  @override
  String get peopleSortTooltip => 'ترتيب';

  @override
  String get peopleSortByName => 'بالاسم';

  @override
  String get peopleSortByAmount => 'الأكبر مبلغًا الأول';

  @override
  String get emptyPeopleTitle => 'لا يوجد أشخاص بعد';

  @override
  String get emptyPeopleMessage =>
      'أضف شخصًا لتبدأ في تتبع الأموال التي تعطيها أو تستلمها معه.';

  @override
  String get peopleNoMatchTitle => 'لا يوجد أشخاص مطابقون';

  @override
  String get peopleNoMatchMessage =>
      'لا يوجد أشخاص يطابقون بحثك أو عامل التصفية. جرّب اسمًا أو حالة مختلفة.';

  @override
  String get peopleClearFiltersAction => 'مسح البحث وعامل التصفية';

  @override
  String get archivedPeopleAction => 'الأشخاص المؤرشفون';

  @override
  String personArchivedMessage(String name) {
    return 'تمت أرشفة $name. يمكنك العثور عليه في الأشخاص المؤرشفين.';
  }

  @override
  String get addPersonAction => 'إضافة شخص';

  @override
  String get personFormCreateTitle => 'شخص جديد';

  @override
  String get personFormEditTitle => 'تعديل الشخص';

  @override
  String get nameLabel => 'الاسم';

  @override
  String get nameRequiredError => 'أدخل الاسم';

  @override
  String get personRequiredError => 'اختر شخصًا أو أنشئ شخصًا جديدًا';

  @override
  String get phoneLabel => 'رقم الهاتف (اختياري)';

  @override
  String get contactPickAction => 'اختار من جهات الاتصال';

  @override
  String get contactPickFailed =>
      'ماقدرناش نفتح جهات الاتصال. اكتب الرقم بنفسك.';

  @override
  String get relationshipTagLabel => 'العلاقة (اختياري)';

  @override
  String get notesLabel => 'ملاحظات (اختياري)';

  @override
  String get deletePersonAction => 'حذف الشخص';

  @override
  String get deleteBlockedTitle => 'لا يمكن حذف هذا الشخص';

  @override
  String get deleteBlockedMessage =>
      'لهذا الشخص معاملات مسجلة. قم بأرشفته بدلًا من ذلك للحفاظ على سجله.';

  @override
  String get archiveInsteadAction => 'أرشفة بدلًا من الحذف';

  @override
  String get relationshipFamily => 'عائلة';

  @override
  String get relationshipFriend => 'صديق';

  @override
  String get relationshipColleague => 'زميل';

  @override
  String get relationshipCustomer => 'عميل';

  @override
  String get relationshipSupplier => 'مورّد';

  @override
  String get relationshipOther => 'أخرى';

  @override
  String get duplicateWarningTitle => 'تكرار محتمل';

  @override
  String get duplicateWarningMessage =>
      'يوجد في قائمتك شخص باسم مشابه. هل هو الشخص نفسه؟';

  @override
  String get duplicateUseExisting => 'استخدام الشخص الموجود';

  @override
  String get duplicateCreateNew => 'إنشاء شخص جديد على أي حال';

  @override
  String get editCurrencyConfirmTitle => 'تغيير العملة؟';

  @override
  String editCurrencyConfirmMessage(String amount, String from, String to) {
    return 'المبلغ هيتسجل $amount $to من غير تحويل من $from — متأكد؟';
  }

  @override
  String get editTypeConfirmTitle => 'تغيّر النوع؟';

  @override
  String get editTypeConfirmToIncome =>
      'المصروف ده هيتحسب دخل، فإجماليات الشهر بتاعه هتتغير.';

  @override
  String get editTypeConfirmToExpense =>
      'الدخل ده هيتحسب مصروف، فإجماليات الشهر بتاعه هتتغير.';

  @override
  String get transactionDuplicateTitle => 'ممكن يكون مكرر';

  @override
  String get transactionDuplicateMessage =>
      'إنت سجلت نفس المبلغ ده مع الشخص ده في نفس اليوم. تحب تسجله تاني؟';

  @override
  String get transactionFormCreateTitle => 'تسجيل معاملة';

  @override
  String get transactionFormEditTitle => 'تعديل المعاملة';

  @override
  String get amountLabel => 'المبلغ';

  @override
  String get amountInvalidError => 'أدخل مبلغًا أكبر من صفر، بحد أقصى 12 رقمًا';

  @override
  String get directionGiven => 'اديت';

  @override
  String get directionReceived => 'خدت';

  @override
  String get dateLabel => 'التاريخ';

  @override
  String get dueDateLabel => 'ميعاد السداد (اختياري)';

  @override
  String get dueDateNone => 'من غير ميعاد';

  @override
  String get dueDateClear => 'شيل ميعاد السداد';

  @override
  String dueDateOn(String date) {
    return 'السداد: $date';
  }

  @override
  String get noteLabel => 'ملاحظة (اختياري)';

  @override
  String get personLabel => 'الشخص';

  @override
  String get createPersonInlineAction => 'إنشاء شخص جديد';

  @override
  String get savedConfirmation => 'تم الحفظ';

  @override
  String get editedLabel => 'معدَّل';

  @override
  String get repaymentLabel => 'سداد';

  @override
  String get repaymentFormTitle => 'سداد جزء أو كل المبلغ';

  @override
  String get recordRepaymentAction => 'تسجيل سداد';

  @override
  String personDetailTheyOweYou(String name, String amount) {
    return '$name مديون لك بمبلغ $amount';
  }

  @override
  String personDetailYouOweThem(String name, String amount) {
    return 'أنت مديون لـ $name بمبلغ $amount';
  }

  @override
  String get personDetailSettled => 'خالصين';

  @override
  String balanceAfterTheyOweYou(String amount) {
    return 'بعدها ليك عنده $amount';
  }

  @override
  String balanceAfterYouOweThem(String amount) {
    return 'بعدها عليك له $amount';
  }

  @override
  String get balanceAfterSettled => 'بعدها مفيش فلوس بينكم';

  @override
  String get statementShareAction => 'ابعت كشف حساب';

  @override
  String get statementShareFailed => 'المشاركة مفتحتش. جرّب تاني.';

  @override
  String get forgiveAction => 'سامح في الباقي';

  @override
  String get forgivenByThemAction => 'سامحني في الباقي';

  @override
  String forgiveConfirmMessage(String name, String amount) {
    return '$name مش هيبقى عليه ليك $amount. هتفضل مكتوبة في السجل إنها مسامحة، مش سداد.';
  }

  @override
  String forgivenByThemConfirmMessage(String name, String amount) {
    return 'مش هيبقى عليك لـ$name $amount. هتفضل مكتوبة في السجل إنها مسامحة، مش سداد.';
  }

  @override
  String get forgiveConfirmAction => 'سامح';

  @override
  String get forgivenLabel => 'مسامحة';

  @override
  String get statementPageTitle => 'كشف الحساب';

  @override
  String get statementShareImageAction => 'ابعت كصورة';

  @override
  String get statementShareTextAction => 'ابعت كنص';

  @override
  String statementEarlier(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count حركة أقدم مش مكتوبة هنا',
      few: '$count حركات أقدم مش مكتوبة هنا',
      two: 'حركتين أقدم مش مكتوبين هنا',
      one: 'حركة واحدة أقدم مش مكتوبة هنا',
    );
    return '$_temp0';
  }

  @override
  String get statementMadeWith => 'معمول بدفتري';

  @override
  String get personWhatsAppAction => 'واتساب';

  @override
  String get personCallAction => 'اتصال';

  @override
  String get personContactFailed => 'مش قادر أفتحه. اتأكد إن التطبيق متثبّت.';

  @override
  String personSocialYouGaveMore(String amount) {
    return 'مجاملات بينكم: إنت دافع $amount زيادة';
  }

  @override
  String personSocialTheyGaveMore(String amount) {
    return 'مجاملات بينكم: دافعلك $amount زيادة';
  }

  @override
  String get personSocialEven => 'مجاملات بينكم: متساوية';

  @override
  String statementTitle(String name) {
    return 'كشف حساب: $name';
  }

  @override
  String statementAsOf(String date) {
    return 'لحد $date';
  }

  @override
  String statementIGave(String amount) {
    return 'أنا اديتك $amount';
  }

  @override
  String statementYouGave(String amount) {
    return 'إنت اديتني $amount';
  }

  @override
  String statementILetGo(String amount) {
    return 'سامحتك في $amount';
  }

  @override
  String statementYouLetGo(String amount) {
    return 'سامحتني في $amount';
  }

  @override
  String statementYouOweMe(String amount) {
    return 'الباقي عليك: $amount';
  }

  @override
  String statementIOweYou(String amount) {
    return 'الباقي عليّا: $amount';
  }

  @override
  String get statementSettled => 'كده إحنا خالصين.';

  @override
  String get historyEmptyTitle => 'لا توجد معاملات بعد';

  @override
  String historyEmptyMessage(String name) {
    return 'سجّل معاملة مع $name لتبدأ في تتبع رصيدك.';
  }

  @override
  String get recordTransactionAction => 'تسجيل معاملة';

  @override
  String get deleteTransactionConfirmTitle => 'هل تريد حذف هذه المعاملة؟';

  @override
  String get deleteTransactionConfirmMessage =>
      'ستُحذف من سجل هذا الشخص. لا يمكن التراجع عن ذلك.';

  @override
  String get deleteTransactionTooltip => 'حذف المعاملة';

  @override
  String rowMenuTooltip(String name) {
    return 'خيارات $name';
  }

  @override
  String get overviewTitle => 'نظرة عامة';

  @override
  String get overviewTotalOwedToYou => 'ليك عند الناس';

  @override
  String get overviewTotalYouOwe => 'عليك للناس';

  @override
  String get overviewSectionTheyOweYou => 'لك عندهم';

  @override
  String get overviewSectionYouOweThem => 'عليك لهم';

  @override
  String get overviewAllSettledTitle => 'كله خالص';

  @override
  String get overviewAllSettledMessage =>
      'مفيش فلوس مستحقة بينك وبين حد دلوقتي.';

  @override
  String get archivedLabel => 'مؤرشف';

  @override
  String get archivedPeopleTitle => 'الأشخاص المؤرشفون';

  @override
  String get archivedEmptyTitle => 'لا يوجد أشخاص مؤرشفون';

  @override
  String get archivedEmptyMessage =>
      'الأشخاص الذين تقوم بأرشفتهم سيظهرون هنا، مع الاحتفاظ الكامل بسجلهم.';

  @override
  String get restoreAction => 'استعادة';

  @override
  String get settingsTitle => 'الإعدادات';

  @override
  String get languageSectionTitle => 'اللغة';

  @override
  String get languageEnglish => 'الإنجليزية';

  @override
  String get languageArabic => 'العربية';

  @override
  String get languageSameAsDevice => 'زي الموبايل';

  @override
  String get settingsSaveFailed =>
      'تعذّر حفظ اختيار اللغة. هو مفعّل الآن لكنه قد يعود كما كان عند فتح التطبيق مرة أخرى — جرّب اختياره من جديد.';

  @override
  String get themeSectionTitle => 'المظهر';

  @override
  String get themeLight => 'فاتح';

  @override
  String get themeDark => 'داكن';

  @override
  String get themeSystemDefault => 'افتراضي النظام';

  @override
  String get themeSaveFailed =>
      'تعذّر حفظ اختيار المظهر. هو مفعّل الآن لكنه قد يعود كما كان عند فتح التطبيق مرة أخرى — جرّب اختياره من جديد.';

  @override
  String onboardingStepProgress(int current, int total) {
    return 'الخطوة $current من $total';
  }

  @override
  String get onboardingMoneyBetweenPeopleTitle => 'مين ليك عنده، ومين له عندك';

  @override
  String get onboardingMoneyBetweenPeopleDescription =>
      'اكتب اديت إيه وخدت إيه. دفتري بيحسب الباقي مع كل واحد، ويفكّرك يوم السداد، ويبعتله كشف حساب واضح.';

  @override
  String get onboardingIncomeExpenseTitle => 'اعرف فلوسك بتروح فين';

  @override
  String get onboardingIncomeExpenseDescription =>
      'سجّل دخلك ومصروفاتك، واعمل ميزانية للشهر، ووفّر للي نفسك فيه.';

  @override
  String get onboardingPrivateTitle => 'كله على موبايلك';

  @override
  String get onboardingPrivateDescription =>
      'من غير حساب ومن غير إنترنت. والنسخ الاحتياطي اختياري، وإنت اللي تقرر.';

  @override
  String get onboardingBackAction => 'رجوع';

  @override
  String get onboardingNextAction => 'التالي';

  @override
  String get onboardingGetStartedAction => 'ابدأ الآن';

  @override
  String get onboardingSkipAction => 'تخطي';

  @override
  String get financeOverviewCardTitle => 'هذا الشهر';

  @override
  String get financeAddExpenseAction => 'إضافة مصروف';

  @override
  String get financeAddIncomeAction => 'إضافة دخل';

  @override
  String get financeAddFirstEntryAction => 'أضف أول سجل';

  @override
  String get financeViewAllAction => 'عرض الكل';

  @override
  String get financeEntryFormExpenseTitle => 'إضافة مصروف';

  @override
  String get financeEntryFormIncomeTitle => 'إضافة دخل';

  @override
  String get financeEntryFormEditTitle => 'تعديل السجل';

  @override
  String get financeTypeExpense => 'مصروف';

  @override
  String get financeTypeIncome => 'دخل';

  @override
  String get financeCategoryLabel => 'الفئة';

  @override
  String get financeCategoryRequiredError => 'اختر فئة';

  @override
  String get financeManageCategoriesAction => 'إدارة الفئات';

  @override
  String get financeNoCategoriesTitle => 'لا توجد فئات بعد';

  @override
  String get financeNoCategoriesMessage => 'أنشئ فئة لتبدأ تسجيل مدخلاتك.';

  @override
  String get financeCategoryManagementTitle => 'الفئات';

  @override
  String get financeCategoryFormCreateTitle => 'فئة جديدة';

  @override
  String get financeCategoryFormEditTitle => 'تعديل الفئة';

  @override
  String get financeCategoryNameLabel => 'اسم الفئة';

  @override
  String get financeCategoryNameRequiredError => 'أدخل اسم الفئة';

  @override
  String get financeCategoryIconLabel => 'الأيقونة';

  @override
  String get financeCategoryIconRequiredError => 'اختر أيقونة';

  @override
  String get financeCategoryTypeLabel => 'النوع';

  @override
  String financeCategoryDuplicateError(String name) {
    return 'لديك بالفعل فئة باسم \"$name\".';
  }

  @override
  String get financeCategorySectionActive => 'نشطة';

  @override
  String get financeCategorySectionArchived => 'مؤرشفة';

  @override
  String get financeAddCategoryAction => 'إضافة فئة';

  @override
  String get financeRemoveCategoryAction => 'إزالة الفئة';

  @override
  String get financeRemoveCategoryConfirmTitle => 'إزالة هذه الفئة؟';

  @override
  String get financeRemoveCategoryConfirmMessage =>
      'إذا كانت هناك أي مدخلات تستخدم هذه الفئة، فسيتم أرشفتها للحفاظ على سجلّها. وإلا فسيتم حذفها.';

  @override
  String get financeCategoryArchivedNotice =>
      'مؤرشفة — مخفية عن المدخلات الجديدة، ومحفوظة للمدخلات الحالية.';

  @override
  String get financePeriodThisMonth => 'هذا الشهر';

  @override
  String get financePeriodLastMonth => 'الشهر الماضي';

  @override
  String get financePeriodCustom => 'نطاق مخصص';

  @override
  String get financePeriodStartLabel => 'من';

  @override
  String get financePeriodEndLabel => 'إلى';

  @override
  String get financeSummaryTotalIncome => 'إجمالي الدخل';

  @override
  String get financeSummaryTotalExpense => 'إجمالي المصروفات';

  @override
  String get financeSummaryNet => 'الباقي';

  @override
  String get financeOverspentLabel => 'صرفت أكتر من دخلك';

  @override
  String get financeBreakdownTitle => 'حسب الفئة';

  @override
  String financeBreakdownShare(String percent) {
    return '$percent٪ من الإجمالي';
  }

  @override
  String get financeHistoryTitle => 'السجل';

  @override
  String get financeFilterTypeLabel => 'النوع';

  @override
  String get financeFilterCategoryLabel => 'الفئة';

  @override
  String get financeClearFiltersAction => 'مسح عوامل التصفية';

  @override
  String get financeEmptyTitle => 'لسه مفيش دخل أو مصروفات';

  @override
  String get financeEmptyMessage => 'سجّل دخلك ومصروفاتك لترى أين تذهب أموالك.';

  @override
  String get financeNoMatchTitle => 'لا توجد مدخلات مطابقة';

  @override
  String get financeNoMatchMessage =>
      'لا توجد مدخلات تطابق عوامل التصفية التي اخترتها. جرّب فترة أو فئة مختلفة.';

  @override
  String get financeDeleteEntryConfirmTitle => 'حذف هذا السجل؟';

  @override
  String get financeDeleteEntryConfirmMessage =>
      'سيتم تحديث إجمالياتك فورًا. يمكنك التراجع خلال ثوانٍ قليلة.';

  @override
  String get financeEntryDeletedMessage => 'تم حذف السجل';

  @override
  String get financeCategoryRent => 'الإيجار';

  @override
  String get financeCategoryElectricity => 'الكهرباء';

  @override
  String get financeCategoryWater => 'المياه';

  @override
  String get financeCategoryInternet => 'الإنترنت';

  @override
  String get financeCategoryPhone => 'الهاتف';

  @override
  String get financeCategoryGroceries => 'البقالة';

  @override
  String get financeCategoryTransportation => 'المواصلات';

  @override
  String get financeCategoryFuel => 'الوقود';

  @override
  String get financeCategoryMedical => 'الرعاية الصحية';

  @override
  String get financeCategoryEducation => 'التعليم';

  @override
  String get financeCategoryEntertainment => 'الترفيه';

  @override
  String get financeCategoryShopping => 'التسوق';

  @override
  String get financeCategoryRestaurants => 'المطاعم';

  @override
  String get financeCategorySubscriptions => 'الاشتراكات';

  @override
  String get financeCategoryFamily => 'الأسرة';

  @override
  String get financeCategoryOther => 'أخرى';

  @override
  String get financeCategorySalary => 'الراتب';

  @override
  String get financeCategoryFreelance => 'العمل الحر';

  @override
  String get financeCategoryBusiness => 'الأعمال';

  @override
  String get financeCategoryBonus => 'المكافأة';

  @override
  String get financeCategoryGift => 'هدية';

  @override
  String get financeCategoryOtherIncome => 'دخل آخر';

  @override
  String notificationBudgetNearLimitTitle(String category) {
    return 'ميزانية $category تقترب من حدّها';
  }

  @override
  String notificationBudgetNearLimitBody(String category, String percent) {
    return 'استخدمت $percent٪ من ميزانية $category هذا الشهر.';
  }

  @override
  String notificationBudgetExceededTitle(String category) {
    return 'تجاوزت ميزانية $category';
  }

  @override
  String notificationBudgetExceededBody(String category, String percent) {
    return 'أنفقت $percent٪ من ميزانية $category هذا الشهر.';
  }

  @override
  String notificationBudgetExceededNoPlanBody(String category) {
    return 'لديك مصروفات على $category هذا الشهر رغم أنه لم يُخصَّص لها أي مبلغ.';
  }

  @override
  String notificationSavingsBehindPaceTitle(String goal) {
    return 'هدف $goal متأخر عن خطته';
  }

  @override
  String notificationSavingsBehindPaceBody(String goal, int months) {
    String _temp0 = intl.Intl.pluralLogic(
      months,
      locale: localeName,
      other: '$months شهر',
      many: '$months شهرًا',
      few: '$months أشهر',
      two: 'شهرين',
      one: 'شهرًا واحدًا',
    );
    return 'بوتيرتك الحالية ستبلغ هدف $goal متأخرًا $_temp0 عن الموعد المخطط.';
  }

  @override
  String notificationSavingsAheadOfPaceTitle(String goal) {
    return 'هدف $goal يسبق موعده';
  }

  @override
  String notificationSavingsAheadOfPaceBody(String goal, int months) {
    String _temp0 = intl.Intl.pluralLogic(
      months,
      locale: localeName,
      other: '$months شهر',
      many: '$months شهرًا',
      few: '$months أشهر',
      two: 'شهرين',
      one: 'شهر واحد',
    );
    return 'أحسنت — أنت في طريقك لبلوغ هدف $goal قبل موعده بـ$_temp0.';
  }

  @override
  String notificationSavingsAchievedTitle(String goal) {
    return 'تحقق الهدف: $goal';
  }

  @override
  String notificationSavingsAchievedBody(String goal) {
    return 'وفّرت المبلغ كله لهدف $goal. برافو!';
  }

  @override
  String get notificationSettingsTitle => 'الإشعارات';

  @override
  String get notificationSettingsEntrySubtitle =>
      'تنبيهات الميزانية ومتابعة أهداف التوفير وساعات الهدوء';

  @override
  String get notificationSettingsMasterTitle => 'التذكيرات';

  @override
  String get notificationSettingsMasterOffDescription =>
      'مقفولة في الأول. شغّلها عشان نفكّرك يوم ميعاد السداد، ولما ميزانية تقرّب تخلص أو هدف توفير يبعد عن خطته. كله بيتحسب على موبايلك من بياناتك إنت.';

  @override
  String get notificationSettingsMasterOnDescription =>
      'هنفكّرك يوم ميعاد السداد، ولما حاجة تتغير في ميزانياتك أو أهدافك.';

  @override
  String get notificationSettingsCategoriesHeader =>
      'ما الذي تريد التنبيه بشأنه';

  @override
  String get notificationBudgetWarningsTitle => 'تنبيهات الميزانية';

  @override
  String get notificationBudgetWarningsSubtitle =>
      'عندما تقترب فئة من حدها الشهري أو تتجاوزه';

  @override
  String get notificationSavingsCheckInsTitle => 'متابعة أهداف التوفير';

  @override
  String get notificationSavingsCheckInsSubtitle =>
      'عندما يتأخر هدف عن خطته أو يسبقها، أو عند تحقيقه';

  @override
  String get notificationQuietHoursTitle => 'ساعات الهدوء';

  @override
  String get notificationQuietHoursSubtitle =>
      'أجِّل الإشعارات خلال هذه الساعات وأرسلها بعدها';

  @override
  String get notificationQuietHoursFrom => 'من';

  @override
  String get notificationQuietHoursTo => 'إلى';

  @override
  String get notificationQuietHoursNextDay => 'اليوم التالي';

  @override
  String get notificationPermissionRationaleTitle => 'السماح بالإشعارات؟';

  @override
  String get notificationPermissionRationaleMessage =>
      'دفتري محتاج إذنك عشان يعرض التذكيرات دي. هي عن سلفك وميزانياتك وأهداف توفيرك بس، ومفيش حاجة بتخرج من موبايلك.';

  @override
  String get notificationPermissionRationaleConfirm => 'متابعة';

  @override
  String get notificationPermissionDeniedTitle => 'الإشعارات محظورة';

  @override
  String get notificationPermissionDeniedMessage =>
      'جهازك لا يسمح لدفتري بعرض الإشعارات، لذلك لن يصلك شيء رغم تفعيل التذكيرات. اسمح بالإشعارات من إعدادات جهازك لتبدأ في تلقيها.';

  @override
  String get notificationPermissionDeniedAction => 'فتح إعدادات الجهاز';

  @override
  String get notificationSettingsSaveFailed =>
      'تعذّر حفظ إعدادات الإشعارات. حاول مرة أخرى.';

  @override
  String get notificationSettingsLoadFailed => 'تعذّر تحميل إعدادات الإشعارات.';

  @override
  String get notificationBudgetNoLongerExists => 'هذه الميزانية لم تعد موجودة.';

  @override
  String notificationRepaymentTitle(String name) {
    return 'النهارده ميعاد السداد مع $name';
  }

  @override
  String get notificationRepaymentTheyPayBody =>
      'المفروض ترجعلك فلوسك النهارده.';

  @override
  String get notificationRepaymentYouPayBody =>
      'المفروض ترجّع الفلوس النهارده.';

  @override
  String get notificationSavingsGoalNoLongerExists =>
      'هدف التوفير هذا لم يعد موجودًا.';

  @override
  String get currencyFieldLabel => 'العملة';

  @override
  String get rateNeededTitle => 'الإجمالي غير متاح — يلزم سعر صرف';

  @override
  String rateNeededMessage(String currencies) {
    return 'أضف سعر صرف لـ $currencies لعرض هذا الإجمالي. سجلاتك آمنة ولم تتغير.';
  }

  @override
  String get rateNeededAction => 'تعيين سعر الصرف';

  @override
  String get currencySettingsTitle => 'العملة';

  @override
  String get currencySettingsEntrySubtitle => 'العملة الأساسية وأسعار الصرف';

  @override
  String get primaryCurrencyLabel => 'العملة الأساسية';

  @override
  String get primaryCurrencyDescription =>
      'تُعرض كل الإجماليات والأرصدة بهذه العملة.';

  @override
  String get primaryCurrencyChange => 'تغيير';

  @override
  String get primaryCurrencyChanged => 'تم تحديث العملة الأساسية';

  @override
  String get primaryCurrencySwitchRateTitle => 'يلزم سعر صرف';

  @override
  String primaryCurrencySwitchRateMessage(String previous, String next) {
    return 'لديك سجلات بعملة $previous. أدخل قيمة واحد $previous بعملة $next حتى تظل إجمالياتك صحيحة.';
  }

  @override
  String get exchangeRatesTitle => 'أسعار الصرف';

  @override
  String get exchangeRatesManualDisclosure =>
      'أنت من يُدخل الأسعار ولا تُجلب تلقائيًا أبدًا. حدّثها متى شئت.';

  @override
  String get exchangeRatesEmpty => 'لا توجد أسعار صرف بعد';

  @override
  String get exchangeRateAdd => 'إضافة سعر';

  @override
  String get exchangeRateEditTitle => 'سعر الصرف';

  @override
  String exchangeRateValueLabel(String from, String to) {
    return 'قيمة 1 $from بعملة $to';
  }

  @override
  String exchangeRateLastUpdated(String date) {
    return 'آخر تحديث $date';
  }

  @override
  String get exchangeRateInvalid => 'أدخل سعرًا أكبر من صفر';

  @override
  String get exchangeRateSave => 'حفظ';

  @override
  String get exchangeRateRemove => 'حذف السعر';

  @override
  String get exchangeRateRemoveConfirm =>
      'ستصبح الإجماليات التي تحتاج هذا السعر غير متاحة حتى تضيفه مرة أخرى. لن تتغير سجلاتك.';

  @override
  String get exchangeRateSaveFailed => 'تعذر حفظ سعر الصرف. حاول مرة أخرى.';

  @override
  String get currencySettingsLoadFailed => 'تعذر تحميل إعدادات العملة.';

  @override
  String get primaryCurrencyChangeFailed =>
      'تعذر تغيير العملة الأساسية. حاول مرة أخرى.';

  @override
  String get splashTagline => 'كل أخذ وعطاء في دفتر واحد';

  @override
  String get splashErrorMessage => 'تعذّر إكمال فتح دفتري. حاول مرة أخرى.';

  @override
  String get appearanceSectionTitle => 'التأثيرات المرئية';

  @override
  String get liquidGlassTitle => 'الزجاج السائل';

  @override
  String get liquidGlassSubtitle => 'تأثير زجاجي مصنفر على الأشرطة والأزرار';

  @override
  String get glassSaveFailed =>
      'تعذّر حفظ إعداد الزجاج. سيظل مطبقًا حتى تغلق التطبيق.';

  @override
  String get glassTransparencyTitle => 'شفافية الزجاج';

  @override
  String get glassIntensityTitle => 'قوة الزجاج';

  @override
  String get glassLevelLow => 'منخفضة';

  @override
  String get glassLevelMedium => 'متوسطة';

  @override
  String get glassLevelHigh => 'عالية';

  @override
  String get glassPreviewTitle => 'معاينة';

  @override
  String get glassPreviewSemantics =>
      'نموذج لتأثير الزجاج السائل بإعداداتك الحالية';

  @override
  String get syncConflictBadgeLabel => 'تعارض';

  @override
  String get syncConflictBadgeSemantics =>
      'تم تعديله على جهاز آخر. اختر النسخة التي تريد الاحتفاظ بها.';

  @override
  String get syncConflictSheetTitle => 'تم التعديل على جهازين';

  @override
  String get syncConflictSheetMessage =>
      'تم تعديل هذا السجل على هذا الجهاز وعلى جهاز آخر. اختر النسخة التي تريد الاحتفاظ بها. تُحفظ النسخة الأخرى في السجل.';

  @override
  String get syncConflictMineLabel => 'هذا الجهاز';

  @override
  String get syncConflictTheirsLabel => 'جهاز آخر';

  @override
  String get syncConflictKeepMine => 'الاحتفاظ بنسختي';

  @override
  String get syncConflictKeepTheirs => 'الاحتفاظ بالنسخة الأخرى';

  @override
  String get syncConflictDeletedLabel => 'محذوف';

  @override
  String conflictGoalAmount(String amount) {
    return 'في الهدف: $amount';
  }

  @override
  String get conflictDirectionContribution => 'إيداع في الهدف';

  @override
  String get conflictDirectionWithdrawal => 'سحب من الهدف';

  @override
  String get syncConflictResolveFailed => 'تعذّر حل التعارض. حاول مرة أخرى.';

  @override
  String get syncSettingsTitle => 'النسخ الاحتياطي والمزامنة';

  @override
  String get syncStatusUpToDate => 'كل شيء محدَّث';

  @override
  String syncStatusPending(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count تغيير في انتظار المزامنة',
      few: '$count تغييرات في انتظار المزامنة',
      two: 'تغييران في انتظار المزامنة',
      one: 'تغيير واحد في انتظار المزامنة',
    );
    return '$_temp0';
  }

  @override
  String get syncStatusSyncing => 'جارٍ المزامنة…';

  @override
  String get syncStatusOffline =>
      'غير متصل. التغييرات محفوظة على هذا الجهاز وستتم مزامنتها لاحقًا.';

  @override
  String get syncStatusRetrying =>
      'تعذّر الوصول إلى السحابة. ستتم المحاولة مرة أخرى قريبًا.';

  @override
  String get syncStatusFailed => 'تعذّرت مزامنة بعض التغييرات';

  @override
  String get syncStatusConflict => 'بعض السجلات تحتاج إلى مراجعتك';

  @override
  String get syncStatusAuthRequired =>
      'انتهت جلستك السحابية. ستُستأنف المزامنة بعد تسجيل الدخول مرة أخرى.';

  @override
  String get syncStatusOff => 'المزامنة متوقفة. تبقى بياناتك على هذا الجهاز.';

  @override
  String get syncStatusUnavailable =>
      'النسخ الاحتياطي السحابي غير متاح في هذا الإصدار.';

  @override
  String get syncStatusUnreadable => 'تعذّرت قراءة بعض بيانات السحابة';

  @override
  String get syncProblemUnreadableMessage =>
      'تعذّر على هذا الإصدار من التطبيق قراءة بعض البيانات القادمة من أجهزتك الأخرى. لم يُفقد أي شيء. حدّث التطبيق وستستمر المزامنة.';

  @override
  String syncLastSynced(String dateTime) {
    return 'آخر مزامنة $dateTime';
  }

  @override
  String get syncNeverSynced => 'لم تتم المزامنة بعد';

  @override
  String get syncCountPending => 'في الانتظار';

  @override
  String get syncCountFailed => 'فشلت';

  @override
  String get syncCountConflicts => 'تعارضات';

  @override
  String get syncNowButton => 'زامن الآن';

  @override
  String get syncEnabledTitle => 'النسخ الاحتياطي والمزامنة';

  @override
  String get syncEnabledSubtitle =>
      'احتفظ بنسخة من بياناتك في السحابة وعلى هواتفك الأخرى.';

  @override
  String get syncAccountSectionTitle => 'الحساب';

  @override
  String get syncLinkEmailTitle => 'ربط البريد الإلكتروني';

  @override
  String get syncLinkEmailSubtitle =>
      'استخدم بريدك الإلكتروني لاستعادة بياناتك على هاتف جديد.';

  @override
  String get syncSignInTitle => 'تسجيل الدخول إلى حساب موجود';

  @override
  String get syncSignInSubtitle =>
      'استخدم البيانات المحفوظة مسبقًا ببريدك الإلكتروني.';

  @override
  String syncLinkedAs(String email) {
    return 'مرتبط بـ $email';
  }

  @override
  String get syncConflictsSectionTitle => 'تحتاج إلى مراجعتك';

  @override
  String syncConflictItemSubtitle(String date) {
    return 'تم التعديل على جهازين · $date';
  }

  @override
  String get syncFailedSectionTitle => 'تعذّرت المزامنة';

  @override
  String get syncRetryButton => 'إعادة المحاولة';

  @override
  String get syncKindPerson => 'شخص';

  @override
  String get syncKindTransaction => 'معاملة';

  @override
  String get syncKindTransactionHistory => 'سجل المعاملة';

  @override
  String get syncKindFinanceCategory => 'فئة';

  @override
  String get syncKindFinanceEntry => 'دخل أو مصروف';

  @override
  String get syncKindExchangeRate => 'سعر صرف';

  @override
  String get syncKindPrimaryCurrency => 'العملة الأساسية';

  @override
  String get syncKindConflictResolution => 'اختيار تعارض';

  @override
  String get syncKindOccasion => 'مناسبة';

  @override
  String get syncKindBudget => 'ميزانية';

  @override
  String get syncKindBudgetAllocation => 'فئة في الميزانية';

  @override
  String get syncKindSavingsGoal => 'هدف توفير';

  @override
  String get syncKindSavingsContribution => 'مبلغ توفير';

  @override
  String get syncKindSavingsContributionHistory => 'سجل مبلغ التوفير';

  @override
  String get syncKindFinanceEntryHistory => 'سجل الدخل والمصروفات';

  @override
  String get syncFailedReasonPersonHasTransactions =>
      'لهذا الشخص معاملات على جهاز آخر.';

  @override
  String get syncFailedReasonCategoryTypeMismatch =>
      'نوع هذه الفئة لا يطابق قيودها.';

  @override
  String get syncFailedReasonInvalid => 'تعذّر على السحابة قبول هذا التغيير.';

  @override
  String get syncFailedReasonOther => 'تعذّر إرسال هذا التغيير.';

  @override
  String get syncEmailLinkTitle => 'ربط بريدك الإلكتروني';

  @override
  String get syncEmailSignInTitle => 'تسجيل الدخول بالبريد الإلكتروني';

  @override
  String get syncEmailLinkMessage =>
      'سنرسل رمزًا إلى بريدك الإلكتروني. تبقى بياناتك كما هي.';

  @override
  String get syncEmailSignInMessage =>
      'سنرسل رمزًا إلى بريدك الإلكتروني. ستُضاف البيانات الموجودة على هذا الهاتف إلى ذلك الحساب.';

  @override
  String get syncEmailFieldLabel => 'البريد الإلكتروني';

  @override
  String get syncEmailSendCode => 'إرسال الرمز';

  @override
  String syncEmailCodeSent(String email) {
    return 'أرسلنا رمزًا إلى $email.';
  }

  @override
  String get syncEmailCodeFieldLabel => 'الرمز';

  @override
  String get syncEmailConfirm => 'تأكيد';

  @override
  String get syncEmailLinkSuccess => 'تم ربط البريد الإلكتروني';

  @override
  String get syncEmailSignInSuccess =>
      'تم تسجيل الدخول. ستتم مزامنة بياناتك الآن.';

  @override
  String get syncEmailErrorInvalidCode => 'الرمز غير صحيح أو انتهت صلاحيته.';

  @override
  String get syncEmailErrorInvalidEmail => 'أدخل بريدًا إلكترونيًا صحيحًا.';

  @override
  String get syncEmailErrorEmailInUse =>
      'لهذا البريد حساب بالفعل. استخدم \"تسجيل الدخول إلى حساب موجود\" بدلًا من ذلك.';

  @override
  String get syncEmailErrorAccountNotFound =>
      'لا يوجد حساب بهذا البريد الإلكتروني.';

  @override
  String get syncEmailErrorRateLimited =>
      'محاولات كثيرة. انتظر دقيقة ثم حاول مرة أخرى.';

  @override
  String get syncNoticeTitle => 'تحب تحتفظ بنسخة احتياطية من دفترك؟';

  @override
  String get syncNoticeMessage =>
      'دفتري يقدر يحتفظ بنسخة خاصة من سجلاتك في السحابة، وده يشمل أسماء الناس وأرقامهم وملاحظاتك عنهم. عشان ترجّعها على موبايل جديد لازم تربط إيميلك. تقدر تغيّر اختيارك في أي وقت من الإعدادات.';

  @override
  String get syncNoticeTurnOn => 'شغّل النسخ الاحتياطي';

  @override
  String get syncNoticeKeepLocal => 'خليها على موبايلي بس';

  @override
  String get appLockLockTitle => 'دفتري مقفل';

  @override
  String get appLockLockPrompt => 'أدخل رمز PIN للمتابعة';

  @override
  String get appLockLockBiometricReason => 'افتح دفتري لعرض بياناتك المالية';

  @override
  String get appLockLockUseBiometric => 'الفتح بالبصمة';

  @override
  String get appLockLockBiometricInProgress =>
      'بانتظار التحقق بالبصمة. يمكنك أيضًا إدخال رمز PIN.';

  @override
  String get appLockLockVerifying => 'جارٍ التحقق من رمز PIN…';

  @override
  String get appLockLockIncorrectPin => 'رمز PIN غير صحيح. حاول مرة أخرى.';

  @override
  String get appLockLockBiometricFailed =>
      'لم ينجح الفتح بالبصمة. حاول مرة أخرى أو أدخل رمز PIN.';

  @override
  String get appLockLockBiometricUnavailable =>
      'الفتح بالبصمة غير متاح على هذا الجهاز حاليًا. أدخل رمز PIN بدلًا من ذلك.';

  @override
  String get appLockLockUnexpectedError => 'حدث خطأ ما. حاول مرة أخرى.';

  @override
  String get appLockLockCooldownTitle => 'محاولات خاطئة كثيرة';

  @override
  String appLockLockCooldownMessage(String time) {
    return 'تم إيقاف إدخال رمز PIN مؤقتًا. حاول مرة أخرى بعد $time.';
  }

  @override
  String get appLockLockCooldownBiometricHint =>
      'لا يزال بإمكانك الفتح بالبصمة.';

  @override
  String get appLockPinPadDelete => 'حذف آخر رقم';

  @override
  String get appLockPinPadSubmit => 'تأكيد رمز PIN';

  @override
  String appLockPinPadDigitsEntered(int count) {
    return 'عدد الأرقام المُدخلة: $count';
  }

  @override
  String get appLockPinSetupTitle => 'تعيين رمز PIN';

  @override
  String get appLockPinChangeTitle => 'تغيير رمز PIN';

  @override
  String get appLockPinResetTitle => 'تعيين رمز PIN جديد';

  @override
  String get appLockPinVerifyCurrentPrompt => 'أدخل رمز PIN الحالي';

  @override
  String get appLockPinVerifyCurrentHint => 'لتغيير رمز PIN، أكّد هويتك أولًا.';

  @override
  String get appLockPinEnterNewPrompt => 'اختر رمز PIN';

  @override
  String get appLockPinEnterNewHint =>
      'استخدم من 4 إلى 6 أرقام. لا يغادر رمز PIN هذا الجهاز أبدًا.';

  @override
  String get appLockPinConfirmNewPrompt => 'أدخل رمز PIN نفسه مرة أخرى';

  @override
  String get appLockPinConfirmNewHint => 'للتأكد من أنك كتبت الرمز الذي تقصده.';

  @override
  String get appLockPinMismatch =>
      'الرمزان غير متطابقين. أدخل رمز التأكيد مرة أخرى.';

  @override
  String get appLockPinInvalid => 'يجب أن يتكون رمز PIN من 4 إلى 6 أرقام.';

  @override
  String get appLockPinIncorrectCurrent =>
      'هذا ليس رمز PIN الحالي. حاول مرة أخرى.';

  @override
  String get appLockPinBiometricFailed =>
      'لم ينجح التحقق بالبصمة. حاول مرة أخرى أو أدخل رمز PIN الحالي.';

  @override
  String get appLockPinBiometricUnavailable =>
      'البصمة غير متاحة حاليًا. أدخل رمز PIN الحالي بدلًا من ذلك.';

  @override
  String get appLockPinUnexpectedError => 'تعذّر حفظ رمز PIN. حاول مرة أخرى.';

  @override
  String get appLockPinStartOver => 'البدء من جديد';

  @override
  String get appLockPinUseBiometric => 'استخدام البصمة بدلًا من ذلك';

  @override
  String get appLockPinBiometricReason => 'أكّد هويتك لتغيير رمز PIN';

  @override
  String get appLockPinSaving => 'جارٍ حفظ رمز PIN…';

  @override
  String get budgetMonthNavPrevious => 'الشهر السابق';

  @override
  String get budgetMonthNavNext => 'الشهر التالي';

  @override
  String budgetMonthNavCurrentLabel(String month) {
    return 'شهر الميزانية: $month';
  }

  @override
  String budgetCopyFromMonthAction(String month) {
    return 'نسخ ميزانية $month';
  }

  @override
  String budgetCopyFromMonthMessage(String month) {
    return 'ابدأ من الخطة التي وضعتها لشهر $month. يمكنك تعديلها لاحقًا دون تغيير ميزانية $month.';
  }

  @override
  String get budgetCopyInProgress => 'جارٍ النسخ…';

  @override
  String budgetCopySuccess(String month) {
    return 'تم نسخ الميزانية من $month';
  }

  @override
  String get budgetCopyFailed => 'تعذّر نسخ الميزانية. يرجى المحاولة مرة أخرى.';

  @override
  String get budgetCopyAlreadyExists => 'يوجد بالفعل ميزانية لهذا الشهر.';

  @override
  String get budgetTrendTitle => 'اتجاهات الإنفاق';

  @override
  String get budgetTrendSubtitle => 'المخطط مقابل الفعلي، آخر 6 أشهر';

  @override
  String get budgetTrendOverall => 'الإجمالي';

  @override
  String get budgetTrendCategoryLabel => 'الفئة';

  @override
  String get budgetTrendPlanned => 'المخطط';

  @override
  String get budgetTrendActual => 'الفعلي';

  @override
  String get budgetTrendOverPlan => 'تجاوز المخطط';

  @override
  String get budgetTrendNoBudget => 'لا توجد ميزانية';

  @override
  String get budgetTrendInsufficientTitle => 'لا يوجد سجل كافٍ بعد';

  @override
  String get budgetTrendInsufficientMessage =>
      'تحتاج الاتجاهات إلى ميزانية لشهرين على الأقل. استمر في وضع ميزانيتك وعُد الشهر القادم.';

  @override
  String budgetTrendMonthSummary(String month, String planned, String actual) {
    return '$month: المخطط $planned، الفعلي $actual';
  }

  @override
  String get commonRestore => 'استعادة';

  @override
  String get commonConfirm => 'تأكيد';

  @override
  String get commonSearch => 'بحث';

  @override
  String get commonOk => 'حسنًا';

  @override
  String get commonError => 'حدث خطأ ما';

  @override
  String get onboardingAiAssistantTitle => 'احصل على مساعدة لفهم كل شيء';

  @override
  String get onboardingAiAssistantDescription =>
      'يمكن لمساعد الذكاء الاصطناعي مساعدتك في مراجعة وتنظيم ما سجّلته — وهو لا يقدّم استشارات مالية ولا يضمن أي نتائج.';

  @override
  String get financeTitle => 'الدخل والمصروفات';

  @override
  String get financeUndoAction => 'تراجع';

  @override
  String get occasionsTitle => 'المناسبات';

  @override
  String get occasionsEmptyTitle => 'لا توجد مناسبات بعد';

  @override
  String get occasionsEmptyMessage =>
      'أفراح وخطوبة وأعياد ميلاد وسبوع وعزاء — أنشئ مناسبة لتسجّل النقوط اللي أخدتها أو دفعتها فيها.';

  @override
  String get occasionAddAction => 'مناسبة جديدة';

  @override
  String get occasionAddFirstAction => 'أنشئ أول مناسبة';

  @override
  String get occasionSearchHint => 'ابحث عن مناسبة';

  @override
  String get occasionFilterTypeLabel => 'النوع';

  @override
  String get occasionFilterAllTypes => 'كل الأنواع';

  @override
  String get occasionFilterDateRangeLabel => 'نطاق التاريخ';

  @override
  String get occasionFilterDateFromLabel => 'من';

  @override
  String get occasionFilterDateToLabel => 'إلى';

  @override
  String get occasionFilterAllDates => 'أي تاريخ';

  @override
  String get occasionClearFiltersAction => 'مسح عوامل التصفية';

  @override
  String get occasionNoMatchTitle => 'لا توجد مناسبات مطابقة';

  @override
  String get occasionNoMatchMessage =>
      'لا توجد مناسبات تطابق بحثك أو عوامل التصفية. جرّب اسمًا أو نوعًا أو نطاق تاريخ مختلفًا.';

  @override
  String get occasionArchivedAction => 'المناسبات المؤرشفة';

  @override
  String get occasionArchivedTitle => 'المناسبات المؤرشفة';

  @override
  String get occasionArchivedEmptyTitle => 'لا توجد مناسبات مؤرشفة';

  @override
  String get occasionArchivedEmptyMessage =>
      'المناسبات التي تقوم بأرشفتها ستظهر هنا، مع الاحتفاظ بمساهماتها كاملة.';

  @override
  String get occasionArchivedLabel => 'مؤرشفة';

  @override
  String get occasionUpcomingLabel => 'قادمة';

  @override
  String get occasionTypeWedding => 'فرح';

  @override
  String get occasionTypeEngagement => 'خطوبة';

  @override
  String get occasionTypeBirthday => 'عيد ميلاد';

  @override
  String get occasionTypeNewbornSebou => 'سبوع';

  @override
  String get occasionTypeCondolence => 'عزاء';

  @override
  String get occasionTypeCelebration => 'احتفال';

  @override
  String get occasionTypeOther => 'أخرى';

  @override
  String get occasionTypeCustomLabel => 'نوع مخصص';

  @override
  String get occasionTypeCustomHint => 'اكتب نوعًا من عندك، مثل حفل تخرج';

  @override
  String get occasionFormCreateTitle => 'مناسبة جديدة';

  @override
  String get occasionFormEditTitle => 'تعديل المناسبة';

  @override
  String get occasionNameLabel => 'اسم المناسبة';

  @override
  String get occasionNameHint => 'مثال: فرح أحمد';

  @override
  String get occasionNameRequiredError => 'اسم المناسبة مطلوب';

  @override
  String get occasionDateLabel => 'التاريخ';

  @override
  String get occasionTypeLabel => 'النوع';

  @override
  String get occasionTypeRequiredError => 'اختر نوع المناسبة';

  @override
  String get occasionNotesLabel => 'ملاحظات (اختياري)';

  @override
  String get occasionCreateAction => 'إنشاء المناسبة';

  @override
  String get occasionUpdateAction => 'حفظ التعديلات';

  @override
  String get occasionEditAction => 'تعديل المناسبة';

  @override
  String get occasionDeleteAction => 'حذف المناسبة';

  @override
  String get occasionArchiveAction => 'أرشفة المناسبة';

  @override
  String get occasionRestoreAction => 'استعادة المناسبة';

  @override
  String get occasionParticipantFormAddTitle => 'إضافة مشارك';

  @override
  String get occasionParticipantFormEditTitle => 'تعديل المساهمة';

  @override
  String get occasionParticipantPersonLabel => 'الشخص';

  @override
  String get occasionParticipantAmountLabel => 'المبلغ (جنيه مصري)';

  @override
  String get occasionParticipantAmountInvalidError =>
      'أدخل مبلغًا صحيحًا أكبر من صفر';

  @override
  String get occasionParticipantDirectionLabel => 'الاتجاه';

  @override
  String get occasionParticipantDirectionReceived => 'خدت منه';

  @override
  String get occasionParticipantDirectionGiven => 'اديته';

  @override
  String get occasionParticipantNoteLabel => 'ملاحظة (اختياري)';

  @override
  String get occasionParticipantCountsTowardBalanceLabel =>
      'بيترد في مناسبة تانية';

  @override
  String get occasionParticipantCountsTowardBalanceHint =>
      'فلوس المناسبات مبتتحسبش على حد كدين. لما الاختيار ده يبقى شغال، بتظهر في صفحته كمجاملة بينكم. في العزا بيبقى مقفول.';

  @override
  String get occasionParticipantSaveAction => 'حفظ المشارك';

  @override
  String get occasionParticipantUpdateAction => 'حفظ التعديلات';

  @override
  String get occasionDetailTotalReceived => 'اللي خدته';

  @override
  String get occasionDetailTotalGiven => 'اللي اديته';

  @override
  String get occasionDetailNet => 'الفرق';

  @override
  String get occasionSettlementSettled => 'الداخل = الخارج';

  @override
  String occasionSettlementMoreReceived(String amount) {
    return 'خدت $amount أكتر مما اديت';
  }

  @override
  String occasionSettlementMoreGiven(String amount) {
    return 'اديت $amount أكتر مما خدت';
  }

  @override
  String get occasionParticipantsHeader => 'المشاركون';

  @override
  String get occasionParticipantsEmptyTitle => 'لا يوجد مشاركون بعد';

  @override
  String get occasionParticipantsEmptyMessage =>
      'أضف أول شخص أعطى أو استلم نقوطًا في هذه المناسبة.';

  @override
  String get occasionAddParticipantAction => 'إضافة مشارك';

  @override
  String get occasionEditParticipantAction => 'تعديل المساهمة';

  @override
  String get occasionRemoveParticipantAction => 'إزالة المساهمة';

  @override
  String get occasionContributionBadge => 'مناسبة';

  @override
  String get occasionRemoveParticipantConfirmTitle => 'إزالة هذه المساهمة؟';

  @override
  String get occasionRemoveParticipantConfirmMessage =>
      'ستختفي أيضًا من سجل هذا الشخص. لا يمكن التراجع عن هذا الإجراء.';

  @override
  String get occasionDeleteConfirmTitle => 'حذف هذه المناسبة؟';

  @override
  String occasionDeleteConfirmMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'سيتم أيضًا حذف $count مساهمة من سجل أصحابها. لا يمكن التراجع عن هذا الإجراء.',
      many:
          'سيتم أيضًا حذف $count مساهمة من سجل أصحابها. لا يمكن التراجع عن هذا الإجراء.',
      few:
          'سيتم أيضًا حذف $count مساهمات من سجل أصحابها. لا يمكن التراجع عن هذا الإجراء.',
      two:
          'سيتم أيضًا حذف مساهمتين من سجل صاحبيهما. لا يمكن التراجع عن هذا الإجراء.',
      one:
          'سيتم أيضًا حذف مساهمة واحدة من سجل صاحبها. لا يمكن التراجع عن هذا الإجراء.',
      zero:
          'لا توجد مساهمات مسجلة في هذه المناسبة. لا يمكن التراجع عن هذا الإجراء.',
    );
    return '$_temp0';
  }

  @override
  String get occasionArchiveConfirmTitle => 'أرشفة هذه المناسبة؟';

  @override
  String get occasionArchiveConfirmMessage =>
      'ستنتقل إلى المناسبات المؤرشفة. تبقى مساهماتها في سجل كل شخص، ويمكنك استعادتها في أي وقت.';

  @override
  String get occasionRestoreConfirmTitle => 'استعادة هذه المناسبة؟';

  @override
  String get occasionRestoreConfirmMessage =>
      'ستظهر مرة أخرى في قائمة المناسبات.';

  @override
  String get occasionAttachmentsHeader => 'الصور';

  @override
  String get occasionAttachPhotoAction => 'إرفاق صورة';

  @override
  String get occasionAttachFromCameraAction => 'التقاط صورة';

  @override
  String get occasionAttachFromGalleryAction => 'الاختيار من المعرض';

  @override
  String get occasionAttachmentsEmptyTitle => 'لا توجد صور بعد';

  @override
  String get occasionAttachmentsEmptyMessage =>
      'أرفق صورة لكشف النقوط أو الدعوة أو المناسبة نفسها لتبقى محفوظة مع هذا السجل.';

  @override
  String get occasionRemoveAttachmentAction => 'إزالة الصورة';

  @override
  String get occasionRemoveAttachmentConfirmTitle => 'إزالة هذه الصورة؟';

  @override
  String get occasionRemoveAttachmentConfirmMessage =>
      'سيتم حذف الصورة من هذه المناسبة. لا يمكن التراجع عن هذا الإجراء.';

  @override
  String get occasionCameraPermissionDeniedTitle => 'الوصول إلى الكاميرا مغلق';

  @override
  String get occasionCameraPermissionDeniedMessage =>
      'يحتاج دفتري إلى الكاميرا لالتقاط صورة لهذه المناسبة. افتح إعدادات جهازك واسمح لدفتري باستخدام الكاميرا، أو اختر صورة من المعرض بدلًا من ذلك.';

  @override
  String get occasionPhotoLibraryPermissionDeniedTitle =>
      'الوصول إلى الصور مغلق';

  @override
  String get occasionPhotoLibraryPermissionDeniedMessage =>
      'يحتاج دفتري إلى الوصول لصورك ليتمكن من إرفاق صورة بهذه المناسبة. افتح إعدادات جهازك واسمح لدفتري بالوصول إلى الصور، أو التقط صورة جديدة بالكاميرا بدلًا من ذلك.';

  @override
  String get occasionOpenSettingsAction => 'فتح الإعدادات';

  @override
  String get ocrCaptureTitle => 'مسح ورقة';

  @override
  String get ocrCaptureHeadline => 'حوّل قائمة ورقية إلى معاملات';

  @override
  String get ocrCaptureMessage =>
      'صوّر قائمة بالأسماء والمبالغ. تتم القراءة بالكامل على هذا الجهاز، ولا يُحفظ أي شيء قبل مراجعتك له.';

  @override
  String get ocrCaptureTakePhoto => 'التقاط صورة';

  @override
  String get ocrCaptureChooseFromGallery => 'اختيار من المعرض';

  @override
  String get ocrCaptureUnsupportedTitle => 'المسح غير متاح على هذا الجهاز';

  @override
  String get ocrCaptureUnsupportedMessage =>
      'لا يستطيع هذا الجهاز تشغيل التعرّف على النصوص محليًا، لذا لن يعمل مسح الورق هنا. ما زال بإمكانك إضافة المعاملات يدويًا.';

  @override
  String get ocrCaptureEnterManually => 'إدخال يدوي';

  @override
  String get ocrPrepTitle => 'تجهيز الصورة';

  @override
  String get ocrPrepHint =>
      'اقتصّ الصورة على قائمة الأسماء والمبالغ فقط، ثم حسّن الإضاءة للحصول على أفضل قراءة.';

  @override
  String get ocrPrepCropRotate => 'اقتصاص وتدوير';

  @override
  String get ocrPrepRecrop => 'إعادة الاقتصاص';

  @override
  String get ocrPrepEnhance => 'تحسين الصورة';

  @override
  String get ocrPrepEnhanceAgain => 'تحسين مرة أخرى';

  @override
  String get ocrPrepProcess => 'اقرأ الورقة';

  @override
  String get ocrPrepProcessingTitle => 'جارٍ قراءة الورقة';

  @override
  String get ocrPrepProcessingMessage =>
      'يعمل التعرّف على النصوص على هذا الجهاز. لا يتم رفع أي شيء إلى أي مكان.';

  @override
  String get ocrPrepCancel => 'إلغاء';

  @override
  String get ocrPrepInterruptedTitle => 'لم تكتمل العملية';

  @override
  String get ocrPrepInterruptedMessage =>
      'توقفت القراءة قبل أن تنتهي، على الأرجح بسبب مقاطعة التطبيق. لم يُحفظ أي شيء، ويمكنك المحاولة من جديد.';

  @override
  String get ocrPrepRetry => 'إعادة المحاولة';

  @override
  String get ocrPrepDefaultDirectionLabel => 'الاتجاه الافتراضي لهذه القائمة';

  @override
  String get ocrPrepDefaultDirectionHint =>
      'يُطبَّق على كل معاملة لا يمكن معرفة اتجاهها من الورقة. يمكنك تعديل أي معاملة أثناء المراجعة.';

  @override
  String get ocrPrepDirectionReceived => 'مبلغ مستلم';

  @override
  String get ocrPrepDirectionGiven => 'مبلغ مدفوع';

  @override
  String get ocrFailureNoTextTitle => 'لم يُعثر على نص';

  @override
  String get ocrFailureNoTextMessage =>
      'لم يُعثر على نص مقروء في هذه الصورة. عادةً ما تحل المشكلة صورة أوضح وبإضاءة أفضل ومن زاوية مستقيمة.';

  @override
  String get ocrFailureNoCandidatesTitle => 'تعذّر استخراج أي معاملات';

  @override
  String get ocrFailureNoCandidatesMessage =>
      'تم العثور على نص، لكن لم يبدُ أي سطر كاسم ومبلغ. جرّب الاقتصاص على القائمة وحدها، أو أدخل المعاملات يدويًا.';

  @override
  String get ocrFailurePermissionTitle => 'مطلوب إذن';

  @override
  String get ocrFailurePermissionMessage =>
      'يحتاج المسح إلى إذن الوصول إلى الكاميرا أو الصور لقراءة الورقة. امنح الإذن من إعدادات التطبيق ثم أعد المحاولة.';

  @override
  String get ocrFailureUnsupportedTitle => 'المسح غير متاح على هذا الجهاز';

  @override
  String get ocrFailureUnsupportedMessage =>
      'لا يستطيع هذا الجهاز تشغيل التعرّف على النصوص محليًا. الإدخال اليدوي يعمل بالطريقة نفسها تمامًا.';

  @override
  String get ocrFailureGenericTitle => 'لم تنجح عملية المسح';

  @override
  String get ocrFailureGenericMessage =>
      'حدث خطأ أثناء قراءة الورقة. لم يُحفظ أي شيء، ويمكنك إعادة المحاولة أو إدخال المعاملات يدويًا.';

  @override
  String get ocrFailureRetakePhoto => 'التقاط صورة جديدة';

  @override
  String get ocrFailureRecrop => 'تعديل الاقتصاص وإعادة المحاولة';

  @override
  String get ocrFailureManualEntry => 'إدخال يدوي';

  @override
  String get ocrFailureOpenSettings => 'فتح الإعدادات';

  @override
  String get ocrConfidenceLow => 'ثقة منخفضة';

  @override
  String get ocrConfidenceMedium => 'ثقة متوسطة';

  @override
  String get ocrConfidenceHigh => 'ثقة عالية';

  @override
  String get ocrConfidenceInferred => 'مُستنتَج وليس مقروءًا';

  @override
  String get ocrReviewTitle => 'مراجعة القيود';

  @override
  String get ocrReviewBatchSectionTitle => 'تنطبق على الدفعة كلها';

  @override
  String get ocrReviewBatchSectionMessage =>
      'تنطبق هذه الاختيارات على كل قيد ليس له اختيار خاص به. لا يُحفَظ أي شيء قبل التأكيد.';

  @override
  String get ocrReviewBatchDirectionLabel => 'الاتجاه الافتراضي';

  @override
  String get ocrReviewDirectionLabel => 'الاتجاه';

  @override
  String get ocrReviewDirectionReceived => 'مستلَم';

  @override
  String get ocrReviewDirectionGiven => 'مدفوع';

  @override
  String get ocrReviewDirectionRequired =>
      'اختر اتجاهًا لهذا القيد، أو عيّن اتجاهًا افتراضيًا للدفعة.';

  @override
  String get ocrReviewPersonLabel => 'الشخص';

  @override
  String get ocrReviewPersonRequired => 'أدخل اسم الشخص.';

  @override
  String get ocrReviewDuplicateWarningAction => 'أسماء مشابهة محفوظة بالفعل';

  @override
  String get ocrReviewAmountLabel => 'المبلغ';

  @override
  String get ocrReviewAmountRequired => 'أدخل مبلغًا أكبر من صفر.';

  @override
  String get ocrReviewAmountInvalid => 'أدخل مبلغًا صحيحًا، مثل 150.50';

  @override
  String get ocrReviewDateLabel => 'التاريخ';

  @override
  String get ocrReviewNotesLabel => 'ملاحظات';

  @override
  String get ocrReviewRawTextAction => 'النص الأصلي';

  @override
  String get ocrReviewRawTextLabel => 'المقروء من الورقة';

  @override
  String get ocrReviewEditedBadge => 'مُعدَّل';

  @override
  String get ocrReviewDiscardAction => 'استبعاد هذا القيد';

  @override
  String get ocrReviewIncompleteTitle => 'غير جاهز للحفظ';

  @override
  String get ocrReviewIncompleteBatchMessage =>
      'ما زالت بعض القيود تنقصها بيانات مطلوبة. لم يُحفَظ أي شيء.';

  @override
  String get ocrReviewConfirmAction => 'تأكيد وحفظ';

  @override
  String get ocrReviewConfirmBlockedHint =>
      'أكمل القيود المميّزة أو استبعدها قبل الحفظ.';

  @override
  String get ocrReviewNothingToConfirm => 'لم يعد هناك ما يُحفَظ في هذا المسح.';

  @override
  String get ocrReviewCancelAction => 'إلغاء المسح';

  @override
  String get ocrReviewCancelPromptTitle => 'هل تريد التخلي عن تصحيحاتك؟';

  @override
  String get ocrReviewCancelPromptMessage =>
      'لقد صحّحت بعض القيود. إلغاء هذا المسح يتخلى عن هذا العمل ولا يحفظ شيئًا.';

  @override
  String get ocrReviewCancelPromptConfirm => 'تخلَّ وألغِ';

  @override
  String get ocrReviewCancelPromptKeep => 'متابعة المراجعة';

  @override
  String get ocrReviewEmptyTitle => 'لم تتبقَّ أي قيود';

  @override
  String get ocrReviewEmptyMessage =>
      'لقد استبعدت كل قيود هذا المسح. ألغِ المسح، أو ارجع والتقط صورة الورقة من جديد.';

  @override
  String get ocrReviewLoadErrorTitle => 'تعذّر فتح هذا المسح';

  @override
  String get ocrReviewLoadErrorMessage =>
      'تعذّر تحميل المسح وقيوده. لم يُحفَظ أي شيء.';

  @override
  String get ocrReviewRetryAction => 'أعد المحاولة';

  @override
  String get ocrReviewSaveErrorMessage =>
      'تعذّر حفظ القيود. لم يُسجَّل أي شيء، لذا يمكنك إعادة المحاولة بأمان.';

  @override
  String get ocrReviewOccasionLabel => 'المناسبة';

  @override
  String get ocrReviewOccasionNone => 'بدون مناسبة';

  @override
  String get ocrReviewOccasionClear => 'إزالة ربط المناسبة';

  @override
  String get ocrReviewOccasionPickerTitle => 'اربط هذه الدفعة بمناسبة';

  @override
  String get ocrReviewOccasionEmpty =>
      'ليس لديك مناسبات بعد. أنشئ مناسبة من شاشة المناسبات أولًا.';

  @override
  String get ocrHistoryTitle => 'سجل عمليات المسح';

  @override
  String get ocrHistoryEmptyTitle => 'لا توجد عمليات مسح بعد';

  @override
  String get ocrHistoryEmptyMessage =>
      'بعد أن تمسح ورقة بها قائمة، ستظهر هنا كل عملية مسح تحتفظ بها مع صورتها ونتيجتها.';

  @override
  String get ocrHistoryErrorTitle => 'تعذّر تحميل عمليات المسح';

  @override
  String get ocrHistoryErrorMessage =>
      'حدث خطأ أثناء قراءة سجل عمليات المسح. حاول مرة أخرى.';

  @override
  String get ocrHistoryStatusProcessing => 'قيد المعالجة';

  @override
  String get ocrHistoryStatusNeedsReview => 'في انتظار المراجعة';

  @override
  String get ocrHistoryStatusConfirmed => 'مؤكَّدة';

  @override
  String get ocrHistoryStatusDiscarded => 'لم تنتج شيئًا';

  @override
  String get ocrHistoryStatusFailed => 'تعذّرت قراءة أي نص';

  @override
  String ocrHistoryConfirmedEntries(Object count) {
    return 'تم تأكيد $count من الإدخالات';
  }

  @override
  String get ocrHistoryDeleteAction => 'حذف عملية المسح';

  @override
  String get ocrHistoryDeleteTitle => 'حذف عملية المسح هذه؟';

  @override
  String get ocrHistoryDeleteMessage =>
      'سيؤدي هذا إلى حذف عملية المسح وصورتها من جهازك. أما المعاملات التي أنشأتها فلن تُحذف وستبقى في سجلاتك.';

  @override
  String get ocrHistoryDeleteConfirm => 'حذف عملية المسح';

  @override
  String get ocrScanDetailTitle => 'تفاصيل عملية المسح';

  @override
  String get ocrScanDetailImageMissing =>
      'لم تعد صورة عملية المسح هذه موجودة على جهازك.';

  @override
  String get ocrScanDetailEntriesTitle => 'الإدخالات المقروءة من الورقة';

  @override
  String get ocrScanDetailNoEntries =>
      'لم تُقرأ أي إدخالات من عملية المسح هذه.';

  @override
  String get ocrScanDetailUnknownPerson => 'لم يُقرأ أي اسم';

  @override
  String get ocrScanDetailNoAmount => 'لم يُقرأ أي مبلغ';

  @override
  String get ocrScanDetailEntryStatusPending => 'لم تُراجع';

  @override
  String get ocrScanDetailEntryStatusConfirmed => 'مؤكَّد';

  @override
  String get ocrScanDetailEntryStatusDiscarded => 'مستبعَد';

  @override
  String get ocrScanDetailTransactionsTitle => 'المعاملات التي أُنشئت';

  @override
  String get ocrScanDetailNoTransactionsMessage =>
      'لم تُنشئ عملية المسح هذه أي معاملات.';

  @override
  String get ocrScanDetailTransactionsKeptNote =>
      'هذه معاملات فعلية في سجلاتك. حذف عملية المسح هذه لا يحذفها.';

  @override
  String get ocrScanDetailDeleteAction => 'حذف عملية المسح';

  @override
  String get ocrScanDetailDeleteTitle => 'حذف عملية المسح هذه؟';

  @override
  String ocrScanDetailDeleteMessage(Object count) {
    return 'سيؤدي هذا إلى حذف عملية المسح وصورتها من جهازك. أما المعاملات التي أنشأتها وعددها $count فلن تُحذف وستبقى في سجلاتك، وكل ما تفقده هو الرابط إلى الصورة الأصلية.';
  }

  @override
  String get ocrScanDetailDeleteConfirm => 'حذف عملية المسح';

  @override
  String get ocrScanDetailDeletedMessage =>
      'تم حذف عملية المسح مع الإبقاء على معاملاتها.';

  @override
  String get ocrScanDetailErrorTitle => 'تعذّر تحميل عملية المسح';

  @override
  String get ocrScanDetailErrorMessage =>
      'حدث خطأ أثناء قراءة عملية المسح هذه.';

  @override
  String get budgetsTitle => 'الميزانيات';

  @override
  String get budgetsOverviewEntrySubtitle =>
      'خطّط لمصروفات هذا الشهر حسب الفئة';

  @override
  String get budgetFormCreateTitle => 'ميزانية جديدة';

  @override
  String get budgetFormEditTitle => 'تعديل الميزانية';

  @override
  String get budgetFormMonthLabel => 'الشهر';

  @override
  String get budgetExpectedIncomeLabel => 'الدخل المتوقع (اختياري)';

  @override
  String get budgetExpectedIncomeHelp =>
      'للرجوع إليه فقط — لا يغيّر طريقة متابعة المصروفات.';

  @override
  String get budgetAllocationsHeader => 'المصروفات المخططة حسب الفئة';

  @override
  String get budgetAllocationsEmpty =>
      'لا توجد فئات بعد. اختر فئة مصروفات بالأسفل لتبدأ التخطيط.';

  @override
  String get budgetAddCategoryHeader => 'إضافة فئة';

  @override
  String get budgetAllCategoriesAdded =>
      'كل فئات المصروفات النشطة موجودة بالفعل في هذه الميزانية.';

  @override
  String get budgetPlannedAmountLabel => 'المبلغ المخطط';

  @override
  String get budgetRemoveAllocationAction => 'إزالة من الميزانية';

  @override
  String get budgetAmountRequiredError => 'أدخل المبلغ المخطط (يُسمح بالصفر)';

  @override
  String get budgetAmountInvalidError => 'أدخل مبلغًا صحيحًا';

  @override
  String get budgetAmountNegativeError => 'لا يمكن أن يكون المبلغ سالبًا';

  @override
  String get budgetTotalPlannedLabel => 'إجمالي المخطط';

  @override
  String budgetExceedsIncomeWarning(String amount) {
    return 'المصروفات المخططة تتجاوز الدخل المتوقع بمقدار $amount';
  }

  @override
  String get budgetExceedsIncomeSaveNote =>
      'لا يزال بإمكانك حفظ هذه الميزانية.';

  @override
  String get budgetDeleteAction => 'حذف الميزانية';

  @override
  String get budgetDeleteConfirmTitle => 'حذف هذه الميزانية؟';

  @override
  String budgetDeleteConfirmMessage(String month) {
    return 'سيتم حذف خطة $month. لن تتأثر مصروفاتك المسجلة.';
  }

  @override
  String get budgetDeletedConfirmation => 'تم حذف الميزانية';

  @override
  String get budgetAlreadyExistsError =>
      'يوجد بالفعل ميزانية لهذا الشهر. افتحها لإجراء التعديلات.';

  @override
  String get budgetDuplicateCategoryError =>
      'هذه الفئة موجودة بالفعل في الميزانية.';

  @override
  String get budgetNotFoundError => 'هذه الميزانية لم تعد موجودة.';

  @override
  String budgetEmptyTitle(String month) {
    return 'لا توجد ميزانية لشهر $month';
  }

  @override
  String get budgetEmptyMessage =>
      'خطّط لما تنوي إنفاقه في كل فئة، ثم تابعه مقابل مصروفاتك الفعلية.';

  @override
  String get budgetCreateAction => 'إنشاء ميزانية';

  @override
  String get budgetLoadErrorTitle => 'تعذّر تحميل الميزانية';

  @override
  String get budgetOverallTitle => 'الإجمالي';

  @override
  String get budgetPlannedLabel => 'المخطط';

  @override
  String get budgetActualLabel => 'المصروف';

  @override
  String get budgetRemainingLabel => 'المتبقي';

  @override
  String get budgetOverByLabel => 'تجاوز بمقدار';

  @override
  String budgetSpentOfPlanned(String actual, String planned) {
    return '$actual من $planned';
  }

  @override
  String budgetRemainingAmount(String amount) {
    return 'متبقٍ $amount';
  }

  @override
  String budgetOverByAmount(String amount) {
    return 'تجاوز بمقدار $amount';
  }

  @override
  String budgetPercentUsed(int percent) {
    return 'مُستخدم $percent٪';
  }

  @override
  String get budgetPercentNotApplicable => 'لا يوجد مبلغ مخطط';

  @override
  String get budgetStatusOnTrack => 'ضمن الخطة';

  @override
  String get budgetStatusNearFull => 'يقترب من الحد';

  @override
  String get budgetStatusOverBudget => 'تجاوز الميزانية';

  @override
  String get budgetCategoryArchivedTag => 'مؤرشفة';

  @override
  String get budgetCategoryMissingName => 'فئة محذوفة';

  @override
  String get budgetCategoriesHeader => 'الفئات';

  @override
  String get budgetNoAllocationsMessage =>
      'لا تحتوي هذه الميزانية على فئات بعد. عدّلها لإضافة المبالغ المخططة.';

  @override
  String get budgetExpectedIncomeDisplay => 'الدخل المتوقع';

  @override
  String get budgetUnbudgetedTitle => 'مصروفات خارج الميزانية';

  @override
  String get budgetUnbudgetedMessage =>
      'ما أُنفق هذا الشهر في فئات غير مدرجة في ميزانيتك.';

  @override
  String get budgetUnbudgetedTotalLabel => 'إجمالي خارج الميزانية';

  @override
  String get budgetRateNeededBadge => 'يلزم سعر صرف';

  @override
  String budgetPlannedAmount(String amount) {
    return 'المخطط $amount';
  }

  @override
  String budgetLineNeedsRate(String currencies) {
    return 'يلزم سعر صرف لـ $currencies لمعرفة الإنفاق';
  }

  @override
  String budgetOverallNeedsRate(String currencies) {
    return 'يلزم سعر صرف لـ $currencies لمعرفة المصروف والمتبقي';
  }

  @override
  String get homeTitle => 'الرئيسية';

  @override
  String get homeFinancialSnapshotTitle => 'لمحة مالية';

  @override
  String get homeFinanceThisMonthTitle => 'هذا الشهر';

  @override
  String get homeFinanceIncome => 'الدخل';

  @override
  String get homeFinanceExpenses => 'المصروفات';

  @override
  String get homeFinanceNet => 'الباقي';

  @override
  String get homeQuickActionsTitle => 'إجراءات سريعة';

  @override
  String get homeQuickAddExpense => 'إضافة مصروف';

  @override
  String get homeQuickAddIncome => 'إضافة دخل';

  @override
  String get homeQuickAddPerson => 'إضافة شخص';

  @override
  String get homeQuickMoneyReceived => 'فلوس خدتها';

  @override
  String get homeQuickMoneyGiven => 'فلوس اديتها';

  @override
  String get homeQuickAddOccasion => 'إضافة مناسبة';

  @override
  String get homeQuickScanPaper => 'مسح ورقة';

  @override
  String get homeQuickMore => 'المزيد';

  @override
  String get homeSectionsTitle => 'الأقسام';

  @override
  String get moneyTabTitle => 'فلوسي';

  @override
  String get moneyFinanceSubtitle => 'دخلك ومصروفاتك';

  @override
  String get moneyReportsSubtitle => 'فلوسك بتروح فين كل شهر';

  @override
  String get recurringTitle => 'المتكرر';

  @override
  String get recurringSubtitle => 'إيجار ومرتب واشتراكات';

  @override
  String get recurringEmptyTitle => 'مفيش حاجة متكررة لسه';

  @override
  String get recurringEmptyMessage =>
      'وإنت بتضيف دخل أو مصروف، اختار بيتكرر كل قد إيه. هيستناك هنا لحد ما تسجّله.';

  @override
  String recurringDue(String date) {
    return 'ميعاده $date';
  }

  @override
  String recurringNext(String repeats, String date) {
    return '$repeats، الجاي $date';
  }

  @override
  String get recurringRecordAction => 'سجّله';

  @override
  String get recurringSkipAction => 'عدّي المرة دي';

  @override
  String get recurringStopAction => 'وقّف التكرار';

  @override
  String get recurringCategoryDeleted => 'فئة اتمسحت';

  @override
  String get recurringSaveFailed =>
      'اتسجّل، بس التكرار ماتحفظش. جرّب تاني من حركة جديدة.';

  @override
  String recurringDueCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count حركة متكررة ميعادها جه',
      few: '$count حركات متكررة ميعادها جه',
      two: 'حركتين متكررتين ميعادهم جه',
      one: 'حركة متكررة ميعادها جه',
    );
    return '$_temp0';
  }

  @override
  String get repeatLabel => 'بيتكرر';

  @override
  String get repeatNever => 'مرة واحدة';

  @override
  String get repeatWeekly => 'كل أسبوع';

  @override
  String get repeatMonthly => 'كل شهر';

  @override
  String get gameyaTitle => 'الجمعية';

  @override
  String get gameyaSubtitle => 'الأقساط ودورك إمتى';

  @override
  String get gameyaDescription =>
      'تابع بتدفع إيه وهتقبض إمتى. مش بتتحسب في أرصدتك ولا مصروفاتك.';

  @override
  String get gameyaAddAction => 'ضيف جمعية';

  @override
  String get gameyaNameLabel => 'اسم الجمعية';

  @override
  String get gameyaInstallmentLabel => 'القسط';

  @override
  String get gameyaMembersLabel => 'عدد الناس';

  @override
  String gameyaMembersError(String max) {
    return 'اكتب رقم من 2 لـ$max.';
  }

  @override
  String get gameyaTurnLabel => 'دورك الكام';

  @override
  String gameyaTurnError(String max) {
    return 'اكتب رقم من 1 لـ$max.';
  }

  @override
  String get gameyaStartLabel => 'أول قسط';

  @override
  String gameyaPotOn(String amount, String date) {
    return 'هتقبض $amount يوم $date';
  }

  @override
  String gameyaProgress(String paid, String left) {
    return 'دفعت $paid، فاضل $left';
  }

  @override
  String gameyaDueNow(String amount) {
    return 'عليك دلوقتي: $amount';
  }

  @override
  String gameyaNextPayment(String date) {
    return 'القسط الجاي يوم $date';
  }

  @override
  String get gameyaFullyPaid => 'كل الأقساط اتدفعت';

  @override
  String gameyaInstallment(String number) {
    return 'القسط $number';
  }

  @override
  String get gameyaMyTurn => 'دورك تقبض';

  @override
  String get gameyaNotPaidYet => 'لسه ماتدفعش';

  @override
  String get gameyaDeleteAction => 'امسح الجمعية';

  @override
  String gameyaDeleteMessage(String name) {
    return 'تمسح $name وكل أقساطها؟ مش هتقدر ترجّعها.';
  }

  @override
  String get gameyaNotFound => 'الجمعية دي اتمسحت.';

  @override
  String get splitTitle => 'قسّم حساب';

  @override
  String get splitDescription =>
      'لحساب إنت دفعته. نصيب كل واحد هيتضاف على اللي عليه ليك.';

  @override
  String get splitTotalLabel => 'إجمالي الحساب';

  @override
  String get splitIncludeMe => 'أنا منهم';

  @override
  String get splitPeopleTitle => 'على مين';

  @override
  String get splitPeopleRequired => 'اختار واحد على الأقل.';

  @override
  String get splitNoPeople => 'ضيف ناس الأول من صفحة الناس.';

  @override
  String get homeUpcomingTitle => 'القادم';

  @override
  String get homeUpcomingPlaceholder =>
      'السلف اللي ليها ميعاد سداد وأهداف التوفير اللي ليها تاريخ هتظهر هنا.';

  @override
  String get homeRepaymentsTitle => 'سدادات جاية';

  @override
  String homeRepaymentTheyPay(String name) {
    return '$name هيدفعلك';
  }

  @override
  String homeRepaymentYouPay(String name) {
    return 'هتدفع لـ $name';
  }

  @override
  String homeRepaymentOverdue(String date) {
    return 'فات ميعاده من $date';
  }

  @override
  String get homeSavingsTitle => 'أهداف التوفير';

  @override
  String get homeSavingsEntrySubtitle => 'خطّط لما تدّخر من أجله وتابع تقدّمك';

  @override
  String homeSavingsUpcomingTargetDate(String date) {
    return 'التاريخ المستهدف: $date';
  }

  @override
  String homeSavingsUpcomingProgress(String current, String target) {
    return '$current من $target';
  }

  @override
  String get homeOverviewLoadError => 'تعذر تحميل الأرصدة.';

  @override
  String get homeFinanceLoadError => 'تعذر تحميل دخل ومصروفات هذا الشهر.';

  @override
  String get homeFullErrorMessage =>
      'تعذر تحميل لوحتك الرئيسية. حاول مرة أخرى.';

  @override
  String get homeEmptyTitle => 'مرحبًا بك في دفتري';

  @override
  String get homeEmptyMessage =>
      'تابع مين عليه ليك، وإنت عليك إيه لمين، وفلوسك بتروح فين كل شهر. وكله شغال من غير إنترنت.';

  @override
  String get homeEmptyAction => 'أضف أول شخص';

  @override
  String get reportsTitle => 'التقارير';

  @override
  String get reportsOpenAction => 'التقارير';

  @override
  String get reportsTrendTitle => 'الاتجاه الشهري';

  @override
  String reportsTrendSubtitle(int months) {
    return 'الدخل والمصروفات خلال آخر $months أشهر';
  }

  @override
  String get reportsBreakdownTitle => 'الإنفاق حسب الفئة';

  @override
  String get reportsIncome => 'الدخل';

  @override
  String get reportsExpenses => 'المصروفات';

  @override
  String get reportsNet => 'الباقي';

  @override
  String get reportsPeriodThisMonth => 'هذا الشهر';

  @override
  String get reportsPeriodLastMonth => 'الشهر الماضي';

  @override
  String get reportsPeriodLast3Months => 'آخر 3 أشهر';

  @override
  String get reportsPeriodLast6Months => 'آخر 6 أشهر';

  @override
  String get reportsBreakdownEmpty => 'لا توجد مصروفات مسجلة في هذه الفترة.';

  @override
  String get reportsEmptyTitle => 'لا توجد تقارير بعد';

  @override
  String get reportsEmptyMessage =>
      'سجّل أول دخل أو مصروف لتبدأ في رؤية الاتجاهات وتوزيع الفئات.';

  @override
  String get reportsEmptyAction => 'أضف قيدًا';

  @override
  String get reportsLoadError => 'تعذر تحميل تقاريرك. حاول مرة أخرى.';

  @override
  String get reportsExportAction => 'تصدير بياناتي';

  @override
  String reportsCategoryShare(String percent) {
    return '$percent٪';
  }

  @override
  String get exportTitle => 'تصدير بياناتي';

  @override
  String get exportDescription =>
      'أنشئ ملف CSV واحدًا يحتوي على نسخة كاملة من بياناتك: الأشخاص والمعاملات وقيود الدخل والمصروفات والفئات والمناسبات والميزانيات وأهداف التوفير ومساهماتها وأسعار الصرف وسجل التعديلات والإعدادات. يُنشأ الملف على جهازك وأنت من يختار أين يرسله.';

  @override
  String get exportGenerateAction => 'إنشاء ملف التصدير';

  @override
  String get exportGenerating => 'جارٍ تجهيز ملف التصدير…';

  @override
  String get exportReadyTitle => 'ملف التصدير جاهز';

  @override
  String exportReadyMessage(int count) {
    return 'تم تضمين $count سجلًا.';
  }

  @override
  String get exportShareAction => 'مشاركة الملف';

  @override
  String get exportRegenerateAction => 'إنشاء ملف تصدير جديد';

  @override
  String get exportError =>
      'تعذر إنشاء ملف التصدير. لم يُحفظ أي ملف ناقص. حاول مرة أخرى.';

  @override
  String get exportShareError => 'تعذر فتح قائمة المشاركة. حاول مرة أخرى.';

  @override
  String get retry => 'إعادة المحاولة';

  @override
  String get settingsDataSectionTitle => 'بياناتك';

  @override
  String get settingsMoneySectionTitle => 'الفلوس والتذكيرات';

  @override
  String get settingsLookSectionTitle => 'الشكل واللغة';

  @override
  String get settingsAppearanceTile => 'اللغة والمظهر والتأثيرات';

  @override
  String get settingsHelpSectionTitle => 'مساعدة';

  @override
  String get aboutTitle => 'عن دفتري والخصوصية';

  @override
  String get aboutEntrySubtitle =>
      'إيه اللي بيفضل على موبايلك وإيه اللي بيطلع منه';

  @override
  String get aboutTagline => 'مين ليك عنده، ومين له عندك، وفلوسك بتروح فين.';

  @override
  String get aboutPrivacyTitle => 'خصوصيتك';

  @override
  String get aboutPrivacyOnPhone =>
      'كل اللي بتسجله بيتحفظ على موبايلك، والتطبيق شغال من غير حساب ومن غير إنترنت.';

  @override
  String get aboutPrivacyBackup =>
      'النسخ الاحتياطي اختياري. لو شغّلته، سجلاتك بتترفع، لكن مش الصور ولا الورق الممسوح ولا نص رسايل البنك ولا رقم القفل.';

  @override
  String get aboutPrivacyBankMessages =>
      'رسايل البنك بتتقري على موبايلك بس، ولو إنت سمحت.';

  @override
  String get aboutPrivacyScans =>
      'مسح الورق بيحصل على موبايلك. مكتبة المسح بتبعت لجوجل بيانات تشخيص، مش صورك.';

  @override
  String get aboutPrivacyAssistant =>
      'المساعد اختياري. لو شغّلته، سؤالك والأسماء والأرقام اللي محتاجها بتروح للشركة اللي اخترتها.';

  @override
  String get aboutPrivacyNoAds => 'مفيش إعلانات، ومبنبيعش بياناتك.';

  @override
  String get aboutPrivacyDeletion =>
      'تقدر تمسح كل حاجة، ومعاها نسخة السحابة، من الإعدادات.';

  @override
  String get aboutLicensesTitle => 'برمجيات مفتوحة المصدر';

  @override
  String get aboutLicensesTile => 'التراخيص';

  @override
  String get problemReportTitle => 'تقرير المشاكل';

  @override
  String get problemReportTile => 'ابعت تقرير بالمشاكل';

  @override
  String get problemReportSubtitle =>
      'الأخطاء بتتسجل على موبايلك بس. هتشوف التقرير قبل ما تبعته، ومفيهوش أسماء ولا مبالغ.';

  @override
  String get problemReportEmpty => 'مفيش مشاكل متسجلة.';

  @override
  String get problemReportSend => 'ابعت';

  @override
  String get settingsExportTile => 'تصدير بياناتي';

  @override
  String get backupTitle => 'نسخة احتياطية في ملف';

  @override
  String get backupSubtitle => 'مقفولة بباسورد ومن غير حساب';

  @override
  String get backupCreateTitle => 'اعمل نسخة';

  @override
  String get backupDescription =>
      'ملف واحد فيه كل الناس والفلوس وأسعار العملات. احفظه برّه الموبايل، على الإيميل أو درايف. الصور والأوراق المتصورة مش فيه.';

  @override
  String get backupPasswordLabel => 'باسورد النسخة';

  @override
  String get backupPasswordRepeatLabel => 'اكتب الباسورد تاني';

  @override
  String get backupPasswordWarning =>
      'لو نسيته محدش هيقدر يفتح الملف، ولا حتى إحنا.';

  @override
  String get backupPasswordTooShort => 'اكتب 8 حروف أو أرقام على الأقل.';

  @override
  String get backupPasswordMismatch => 'الباسوردين مش زي بعض.';

  @override
  String get backupCreateAction => 'اعمل الملف';

  @override
  String get backupRestoreTitle => 'رجّع نسخة';

  @override
  String get backupRestoreDescription => 'على موبايل جديد، أو لو حصلت مشكلة.';

  @override
  String get backupRestoreAction => 'اختار ملف النسخة';

  @override
  String get backupRestoring => 'بيرجّع النسخة';

  @override
  String get backupRestoreConfirmTitle => 'نبدّل اللي على الموبايل ده؟';

  @override
  String get backupRestoreConfirmMessage =>
      'كل اللي متسجل على الموبايل دلوقتي هيتبدّل باللي في النسخة. أي حاجة اتضافت بعدها هتروح. والنسخ على السحابة هيقف لحد ما تشغّله تاني.';

  @override
  String get backupRestoreConfirmAction => 'بدّل';

  @override
  String backupRestored(String count) {
    return 'تمام. السجلات اللي رجعت: $count';
  }

  @override
  String get backupErrorUnreadable =>
      'ده مش ملف نسخة من دفتري، أو معمول بإصدار أحدث من التطبيق.';

  @override
  String get backupErrorPassword =>
      'الباسورد غلط، أو الملف تالف. مفيش حاجة اتغيرت.';

  @override
  String get settingsDangerZoneTitle => 'منطقة الخطر';

  @override
  String get settingsDeleteDataTile => 'حذف بياناتي';

  @override
  String get settingsDeleteDataSubtitle =>
      'امسح كل ما هو محفوظ في دفتري نهائيًا';

  @override
  String get securitySettingsTitle => 'الأمان';

  @override
  String get securitySettingsTileSubtitle =>
      'قفل التطبيق والرمز السري والحماية من لقطات الشاشة';

  @override
  String get appLockSettingsSectionTitle => 'قفل التطبيق';

  @override
  String get appLockSettingsToggleTitle => 'قفل دفتري';

  @override
  String get appLockSettingsToggleSubtitle =>
      'اطلب رمزك السري في كل مرة تفتح فيها التطبيق';

  @override
  String get appLockSettingsBiometricTitle => 'الفتح بالبصمة أو بالوجه';

  @override
  String get appLockSettingsBiometricSubtitle => 'يبقى رمزك السري متاحًا أيضًا';

  @override
  String get appLockSettingsBiometricUnavailable =>
      'غير متاح على هذا الجهاز. فعّل البصمة أو التعرّف على الوجه من إعدادات جهازك أولًا.';

  @override
  String get appLockSettingsChangePinTile => 'تغيير الرمز السري';

  @override
  String get appLockSettingsTimeoutTitle => 'القفل بعد مغادرة التطبيق';

  @override
  String get appLockSettingsTimeoutImmediately => 'فورًا';

  @override
  String get appLockSettingsTimeout30Seconds => 'بعد 30 ثانية';

  @override
  String get appLockSettingsTimeout1Minute => 'بعد دقيقة واحدة';

  @override
  String get appLockSettingsTimeout5Minutes => 'بعد 5 دقائق';

  @override
  String get appLockSettingsScreenshotProtectionTitle =>
      'الحماية من لقطات الشاشة';

  @override
  String get screenshotsAllowTitle => 'السماح بتصوير الشاشة';

  @override
  String get screenshotsAllowSubtitle =>
      'لو شغّلته، بياناتك ممكن تظهر في صور الشاشة وتسجيلها وفي قايمة التطبيقات الأخيرة.';

  @override
  String get appLockSettingsDisableTitle => 'إيقاف قفل التطبيق؟';

  @override
  String get appLockSettingsDisableMessage =>
      'سيفتح دفتري دون رمز سري. سيُحذف رمزك السري، لذا ستحتاج إلى اختيار رمز جديد عند تفعيل القفل مرة أخرى. تبقى الحماية من لقطات الشاشة مفعّلة.';

  @override
  String get appLockSettingsDisableConfirm => 'إيقاف';

  @override
  String get appLockSettingsBiometricReason => 'أكّد هويتك لإيقاف قفل التطبيق';

  @override
  String get appLockSettingsReauthTitle => 'أدخل رمزك السري';

  @override
  String get appLockSettingsReauthMessage => 'أكّد هويتك لإيقاف قفل التطبيق.';

  @override
  String get appLockSettingsReauthPinLabel => 'الرمز السري الحالي';

  @override
  String get appLockSettingsReauthConfirm => 'تأكيد';

  @override
  String get appLockSettingsReauthIncorrect =>
      'الرمز السري غير صحيح. حاول مرة أخرى.';

  @override
  String appLockSettingsReauthLockedOut(String duration) {
    return 'محاولات خاطئة كثيرة. حاول مرة أخرى بعد $duration.';
  }

  @override
  String get appLockSettingsReauthFailed =>
      'تعذّر التحقق من رمزك السري. حاول مرة أخرى.';

  @override
  String get appLockSettingsEnabledMessage => 'تم تفعيل قفل التطبيق';

  @override
  String get appLockSettingsDisabledMessage => 'تم إيقاف قفل التطبيق';

  @override
  String get appLockSettingsPinChangedMessage => 'تم تغيير الرمز السري';

  @override
  String get appLockSettingsSaveFailed =>
      'تعذّر حفظ هذا التغيير. حاول مرة أخرى.';

  @override
  String get appLockSettingsLoadFailed => 'تعذّر تحميل إعدادات الأمان.';

  @override
  String get deleteDataTitle => 'حذف بياناتي';

  @override
  String get deleteDataWarningTitle => 'هذا الإجراء نهائي';

  @override
  String get deleteDataWarningMessage =>
      'سيؤدي هذا إلى حذف جميع الأشخاص والمعاملات والمناسبات والمسوحات وقيود الدخل والمصروفات والفئات والميزانيات وأهداف التوفير وأسعار الصرف وسجل التعديلات ومحادثات المساعد والإعدادات من هذا الجهاز نهائيًا — ومن نسختك الاحتياطية السحابية أيضًا إن كنت تستخدمها. لا يمكن التراجع عن ذلك. يُنصح بتصدير بياناتك أولًا.';

  @override
  String get deleteDataExportFirstAction => 'صدّر بياناتي أولًا';

  @override
  String get deleteDataConfirmPhrase => 'حذف';

  @override
  String deleteDataConfirmLabel(String phrase) {
    return 'اكتب $phrase للتأكيد';
  }

  @override
  String deleteDataConfirmHint(String phrase) {
    return '$phrase';
  }

  @override
  String get deleteDataConfirmAction => 'احذف كل شيء';

  @override
  String get deleteDataCancelAction => 'إلغاء';

  @override
  String get deleteDataInProgress => 'جارٍ حذف بياناتك…';

  @override
  String get deleteDataError =>
      'تعذر حذف بياناتك. لم يُحذف أي شيء — جميع بياناتك ما زالت سليمة. حاول مرة أخرى.';

  @override
  String get deleteDataCloudUnreachableError =>
      'تعذر الوصول إلى نسختك الاحتياطية السحابية، لذلك لم يُحذف أي شيء — جميع بياناتك ما زالت سليمة. اتصل بالإنترنت وحاول مرة أخرى.';

  @override
  String get appLockForgotTitle => 'نسيت رمز PIN';

  @override
  String get appLockForgotBiometricTitle => 'تحقّق من هويتك';

  @override
  String get appLockForgotBiometricMessage =>
      'أكّد هويتك بالقياسات الحيوية، ثم اختر رمز PIN جديدًا. لن يُمسّ أي شيء من بياناتك.';

  @override
  String get appLockForgotBiometricAction => 'التحقق بالقياسات الحيوية';

  @override
  String get appLockForgotBiometricReason =>
      'تحقّق من هويتك لتعيين رمز PIN جديد لدفتري';

  @override
  String get appLockForgotBiometricFailed =>
      'لم ينجح التحقق بالقياسات الحيوية. يمكنك المحاولة مرة أخرى.';

  @override
  String get appLockForgotBiometricRetry => 'حاول مرة أخرى';

  @override
  String get appLockForgotChooseWipeAction => 'مسح جميع البيانات بدلًا من ذلك';

  @override
  String get appLockForgotWipeTitle => 'الطريقة الوحيدة للعودة';

  @override
  String get appLockForgotWipeMessage =>
      'لا يمكن إعادة تعيين رمز PIN. من دون رمز PIN أو القياسات الحيوية، الطريقة الوحيدة لاستخدام التطبيق مجددًا هي مسح جميع بياناته من هذا الجهاز والبدء من جديد. إذا ربطت النسخ الاحتياطي السحابي ببريدك الإلكتروني، فستبقى نسختك الاحتياطية ويمكنك استعادتها بعد ذلك بتسجيل الدخول بهذا البريد.';

  @override
  String get appLockForgotWipeContinueAction => 'متابعة لمسح البيانات';

  @override
  String get appLockForgotBackAction => 'العودة إلى شاشة القفل';

  @override
  String get appLockWipeTitle => 'مسح جميع البيانات';

  @override
  String get appLockWipeWarningTitle => 'هذا الإجراء نهائي';

  @override
  String get appLockWipeWarningMessage =>
      'سيؤدي هذا إلى مسح جميع الأشخاص والمعاملات والمناسبات والمسوحات وقيود الدخل والمصروفات والفئات والميزانيات والإعدادات ورمز PIN لقفل التطبيق من هذا الجهاز نهائيًا. لا يمكن التراجع عن ذلك، ولا يستطيع دفتري استعادتها.';

  @override
  String get appLockWipeConfirmAction => 'مسح كل شيء';

  @override
  String get appLockWipeCancelAction => 'إلغاء';

  @override
  String get appLockWipeInProgress => 'جارٍ مسح بياناتك…';

  @override
  String get appLockWipeError =>
      'تعذّر مسح بياناتك. لم يُحذف أي شيء — بياناتك ورمز PIN كما هي. حاول مرة أخرى.';

  @override
  String get aiAssistantTitle => 'المساعد الذكي';

  @override
  String get aiAssistantHomeEntrySubtitle =>
      'اسأل عن أموالك أنت. متوقف حتى تقوم بإعداده.';

  @override
  String get aiSettingsTitle => 'إعدادات المساعد الذكي';

  @override
  String get aiSettingsIntroTitle => 'المساعد متوقف';

  @override
  String get aiSettingsIntroMessage =>
      'لتشغيله، اختر مزوّد الذكاء الاصطناعي، وأدخل مفتاح API الخاص بك، وراجع بالضبط ما الذي ستتم مشاركته. لا يأتي دفتري بأي مفتاح خاص به.';

  @override
  String get aiSettingsProviderSectionTitle => 'المزوّد';

  @override
  String get aiSettingsProviderCustom => 'مزوّد مخصص';

  @override
  String get aiSettingsCustomProviderHint =>
      'أي مزوّد يوفّر واجهة محادثة متوافقة مع OpenAI وتدعم استدعاء الأدوات.';

  @override
  String get aiSettingsCustomBaseUrlLabel => 'عنوان API الأساسي (https://…)';

  @override
  String get aiSettingsCustomModelLabel => 'اسم النموذج';

  @override
  String get aiSettingsApiKeySectionTitle => 'مفتاح API';

  @override
  String get aiSettingsApiKeyLabel => 'مفتاح API الخاص بك';

  @override
  String get aiSettingsApiKeyNote =>
      'يُحفظ فقط في التخزين الآمن لهذا الجهاز ولا يُرسل إلا إلى المزوّد الذي اخترته. لن يُعرض مرة أخرى بعد حفظه.';

  @override
  String get aiSettingsProviderRequired => 'اختر مزوّدًا';

  @override
  String get aiSettingsCustomBaseUrlInvalid =>
      'أدخل عنوانًا كاملًا يبدأ بـ https://';

  @override
  String get aiSettingsCustomModelRequired => 'أدخل اسم النموذج';

  @override
  String get aiSettingsApiKeyRequired => 'أدخل مفتاح API';

  @override
  String get aiSettingsApiKeyMalformed => 'لا يبدو هذا مفتاح API كاملًا';

  @override
  String get aiSettingsContinueAction => 'متابعة';

  @override
  String get aiSettingsEnabledTitle => 'المساعد يعمل';

  @override
  String aiSettingsEnabledProvider(String provider) {
    return 'المزوّد: $provider';
  }

  @override
  String get aiSettingsApiKeySaved => 'مفتاح API: محفوظ بأمان (مخفي)';

  @override
  String aiSettingsConsentAcceptedOn(String date) {
    return 'تمت الموافقة على إفصاح مشاركة البيانات في $date';
  }

  @override
  String get aiSettingsChangeCredentialsAction => 'تغيير المزوّد أو المفتاح';

  @override
  String get aiSettingsChangeCredentialsTitle => 'تغيير المزوّد أو المفتاح';

  @override
  String get aiSettingsChangeCredentialsMessage =>
      'أدخل المفتاح الجديد. سيتم التخلص من المفتاح المحفوظ حاليًا بمجرد حفظ المفتاح الجديد.';

  @override
  String get aiSettingsSaveCredentialsAction => 'حفظ المفتاح الجديد';

  @override
  String get aiSettingsCancelAction => 'إلغاء';

  @override
  String get aiSettingsDisableAction => 'إيقاف المساعد';

  @override
  String get aiSettingsDisableConfirmTitle => 'إيقاف المساعد؟';

  @override
  String get aiSettingsDisableConfirmMessage =>
      'لن يُرسل أي شيء آخر إلى مزوّد الذكاء الاصطناعي. سيُحذف مفتاح API المحفوظ من هذا الجهاز، لذا فإن إعادة تشغيل المساعد تتطلب إدخال مفتاح والموافقة على إفصاح مشاركة البيانات من جديد. سيُحتفظ بسجل المحادثة.';

  @override
  String get aiSettingsDisableConfirmAction => 'إيقاف';

  @override
  String get aiSettingsEnabledMessage => 'تم تشغيل المساعد الذكي';

  @override
  String get aiSettingsCredentialsUpdatedMessage =>
      'تم تحديث المزوّد والمفتاح. تم التخلص من المفتاح السابق.';

  @override
  String get aiSettingsDisabledMessage =>
      'تم إيقاف المساعد الذكي. حُذف مفتاح API من هذا الجهاز.';

  @override
  String get aiSettingsSaveFailed =>
      'تعذر حفظ إعدادات المساعد الذكي. لم يتغير شيء. حاول مرة أخرى.';

  @override
  String get aiSettingsLoadFailed => 'تعذر تحميل إعدادات المساعد الذكي.';

  @override
  String aiSettingsCustomProviderName(String host) {
    return 'مزوّدك المخصص ($host)';
  }

  @override
  String get aiConsentTitle => 'قبل تشغيل المساعد';

  @override
  String get aiConsentIntro =>
      'إليك بالضبط ما يحدث عندما تطرح سؤالًا على المساعد:';

  @override
  String get aiConsentPointMinimal =>
      'تُرسل فقط المعلومة الصغيرة اللازمة للإجابة عن ذلك السؤال تحديدًا — مثل إجمالي فئة واحدة لشهر واحد. لا تُرسل أبدًا نسخة كاملة من سجلاتك.';

  @override
  String aiConsentPointProviderOnly(String provider) {
    return 'تذهب فقط إلى $provider باستخدام مفتاحك أنت. لا تذهب أبدًا إلى دفتري ولا إلى أي جهة أخرى.';
  }

  @override
  String get aiConsentPointOnDemand => 'لا يُرسل أي شيء حتى تطرح سؤالًا.';

  @override
  String get aiConsentPointReadOnly =>
      'يستطيع المساعد فقط قراءة أرقامك وشرحها. لا يمكنه أبدًا إضافة أي شيء أو تعديله أو حذفه.';

  @override
  String get aiConsentPointCost => 'قد يحاسبك المزوّد على كل سؤال.';

  @override
  String get aiConsentPointDisable =>
      'يمكنك إيقاف المساعد في أي وقت. يوقف ذلك فورًا إرسال أي شيء آخر ويحذف مفتاحك من هذا الجهاز.';

  @override
  String get aiConsentAcceptAction => 'أوافق، شغّله';

  @override
  String get aiConsentDeclineAction => 'ليس الآن';

  @override
  String get aiChatTitle => 'المساعد الذكي';

  @override
  String get aiChatInputHint => 'اسأل عن مصروفاتك أو ميزانياتك أو أرصدتك…';

  @override
  String get aiChatSendAction => 'إرسال السؤال';

  @override
  String get aiChatEmptyTitle => 'اسأل عن أموالك أنت';

  @override
  String get aiChatEmptyMessage =>
      'مثلًا: \"كم صرفت على الأكل هذا الشهر؟\" الإجابات مبنية على سجلاتك في دفتري فقط.';

  @override
  String get aiChatClearAction => 'مسح المحادثة';

  @override
  String get aiChatClearConfirmTitle => 'هل تريد مسح هذه المحادثة؟';

  @override
  String get aiChatClearConfirmMessage =>
      'ستُحذف كل الأسئلة والإجابات من هذا الجهاز. لن تتأثر سجلاتك المالية.';

  @override
  String get aiChatClearConfirmAction => 'مسح';

  @override
  String get aiChatClearedMessage => 'تم مسح المحادثة';

  @override
  String get aiChatClearFailed => 'تعذّر مسح المحادثة. حاول مرة أخرى.';

  @override
  String get aiChatLoadEarlierAction => 'عرض الرسائل الأقدم';

  @override
  String get aiChatLoadFailed => 'تعذّر تحميل المحادثة.';

  @override
  String get aiChatTypingLabel => 'المساعد يجهّز الإجابة';

  @override
  String get aiChatYouLabel => 'أنت';

  @override
  String get aiChatAssistantLabel => 'المساعد';

  @override
  String get aiChatMessageFailedLabel => 'لم تتم الإجابة';

  @override
  String get aiChatInterruptedLabel =>
      'لم تتم الإجابة: أُوقف المساعد قبل وصول الرد';

  @override
  String get aiChatDisabledTitle => 'المساعد متوقف';

  @override
  String get aiChatDisabledMessage =>
      'شغّله من إعدادات المساعد لتبدأ في طرح أسئلة عن أموالك.';

  @override
  String get aiChatOpenSettingsAction => 'فتح الإعدادات';

  @override
  String get aiChatSettingsAction => 'إعدادات المساعد';

  @override
  String get aiChatReadOnlyNotice =>
      'المساعد يستطيع فقط قراءة أرقامك وشرحها، ولا يمكنه إضافة أو تعديل أو حذف أي شيء، لذلك لم يتغيّر شيء. يمكنك فعل ذلك بنفسك من داخل التطبيق.';

  @override
  String get aiChatNothingChangedLabel => 'لم يتغيّر أي شيء في سجلاتك';

  @override
  String get aiFailureInvalidApiKeyTitle => 'المفتاح غير مقبول';

  @override
  String get aiFailureInvalidApiKeyMessage =>
      'رفض المزوّد مفتاح API الخاص بك. قد يكون خاطئًا أو منتهي الصلاحية أو ملغى. حدّثه لتواصل طرح الأسئلة.';

  @override
  String get aiFailureRateLimitedTitle => 'طلبات كثيرة جدًا';

  @override
  String get aiFailureRateLimitedMessage =>
      'المزوّد يحدّ من عدد الطلبات حاليًا. انتظر دقيقة أو اثنتين ثم حاول مرة أخرى.';

  @override
  String get aiFailureNetworkTitle => 'لا يوجد اتصال بالإنترنت';

  @override
  String get aiFailureNetworkMessage =>
      'يحتاج المساعد إلى اتصال بالإنترنت. أما باقي دفتري فيعمل كالمعتاد بدون إنترنت.';

  @override
  String get aiFailureProviderErrorTitle => 'المزوّد غير متاح';

  @override
  String get aiFailureProviderErrorMessage =>
      'يواجه مزوّد الذكاء الاصطناعي مشكلة من جهته. حاول مرة أخرى بعد قليل.';

  @override
  String get aiFailureUnrecognizedTitle => 'رد غير متوقع';

  @override
  String get aiFailureUnrecognizedMessage =>
      'تعذّر فهم رد المساعد. حاول طرح السؤال مرة أخرى.';

  @override
  String get aiFailureLocalTitle => 'تعذّر الحفظ';

  @override
  String get aiFailureLocalMessage =>
      'تعذّر حفظ سؤالك على هذا الجهاز. حاول مرة أخرى.';

  @override
  String get aiFailureRetryAction => 'حاول مرة أخرى';

  @override
  String get aiFailureUpdateKeyAction => 'تحديث مفتاح API';

  @override
  String get aiObservationLabel => 'ملاحظة';

  @override
  String get aiObservationSemanticLabel => 'ملاحظة من المساعد مبنية على سجلاتك';

  @override
  String get savingsGoalNotFoundError => 'هدف التوفير هذا لم يعد موجودًا.';

  @override
  String get savingsWithdrawalExceedsBalanceError =>
      'لا يمكنك سحب أكثر مما وفّرته لهذا الهدف.';

  @override
  String get savingsGoalHasHistoryError =>
      'هذا الهدف فيه مبالغ متوفّرة، لذلك لا يمكن حذفه. يمكنك أرشفته بدلًا من ذلك.';

  @override
  String get savingsInvalidTargetDateError =>
      'اختر تاريخًا مستهدفًا بعد اليوم.';

  @override
  String get savingsGoalArchivedError =>
      'هذا الهدف مؤرشف. استعِده لإضافة مبالغ جديدة.';

  @override
  String get savingsGoalFormCreateTitle => 'هدف توفير جديد';

  @override
  String get savingsGoalFormEditTitle => 'تعديل الهدف';

  @override
  String get savingsGoalEditAction => 'تعديل الهدف';

  @override
  String get savingsGoalNameLabel => 'اسم الهدف';

  @override
  String get savingsGoalNameRequiredError => 'اكتب اسمًا للهدف.';

  @override
  String get savingsGoalTypeLabel => 'النوع (اختياري)';

  @override
  String get savingsGoalTypeNone => 'بدون نوع';

  @override
  String get savingsGoalTypeEmergencyFund => 'صندوق طوارئ';

  @override
  String get savingsGoalTypeNewCar => 'سيارة جديدة';

  @override
  String get savingsGoalTypeWedding => 'زواج';

  @override
  String get savingsGoalTypeVacation => 'إجازة';

  @override
  String get savingsGoalTypeNewPhone => 'هاتف جديد';

  @override
  String get savingsGoalTypeHomeFurniture => 'أثاث المنزل';

  @override
  String get savingsGoalTypeEducation => 'تعليم';

  @override
  String get savingsGoalTypeOther => 'أخرى';

  @override
  String get savingsGoalCurrencyLabel => 'عملة الهدف';

  @override
  String savingsGoalCurrencyFixedHint(String currency) {
    return 'كل مبالغ هذا الهدف بعملة $currency. لا يمكن تغيير العملة بعد إنشاء الهدف.';
  }

  @override
  String get savingsGoalTargetLabel => 'المبلغ المستهدف';

  @override
  String get savingsGoalTargetInvalidError =>
      'أدخل مبلغًا مستهدفًا أكبر من صفر.';

  @override
  String get savingsGoalStartingLabel => 'اللي وفّرته لحد دلوقتي (اختياري)';

  @override
  String get savingsGoalStartingHint =>
      'المال الذي وفّرته بالفعل قبل تسجيله هنا.';

  @override
  String get savingsGoalStartingInvalidError => 'أدخل صفرًا أو مبلغًا موجبًا.';

  @override
  String get savingsGoalMonthlyLabel => 'المساهمة الشهرية (اختياري)';

  @override
  String get savingsGoalMonthlyInvalidError =>
      'أدخل مبلغًا شهريًا أكبر من صفر، أو اتركه فارغًا.';

  @override
  String get savingsGoalTargetDateLabel => 'التاريخ المستهدف (اختياري)';

  @override
  String get savingsGoalTargetDateNotSet => 'غير محدد';

  @override
  String get savingsGoalTargetDateClear => 'مسح التاريخ المستهدف';

  @override
  String get savingsGoalCreateAction => 'إنشاء الهدف';

  @override
  String get savingsGoalUpdateAction => 'حفظ التغييرات';

  @override
  String get savingsGoalPreviewTitle => 'خطتك';

  @override
  String get savingsProgressSavedLabel => 'وفّرت';

  @override
  String get savingsProgressRemainingLabel => 'المتبقي';

  @override
  String get savingsProgressTargetLabel => 'المستهدف';

  @override
  String savingsProgressPercent(String percent) {
    return 'وفّرت $percent٪';
  }

  @override
  String savingsEstimateByContribution(
    String amount,
    String duration,
    String date,
  ) {
    return 'بمعدل $amount شهريًا ستصل إليه خلال $duration، في حدود $date.';
  }

  @override
  String savingsEstimateByContributionUndated(String amount, String duration) {
    return 'بمعدل $amount شهريًا ستصل إليه خلال $duration.';
  }

  @override
  String savingsEstimateRequired(String date, String amount) {
    return 'لتصل إليه بحلول $date، وفّر $amount شهريًا.';
  }

  @override
  String savingsEstimateShortfall(String duration) {
    return 'بهذا المعدل ستصل إليه متأخرًا عن تاريخك المستهدف بـ$duration.';
  }

  @override
  String get savingsNoEstimatePrompt =>
      'حدّد مساهمة شهرية أو تاريخًا مستهدفًا لتعرف متى ستصل إلى هذا الهدف.';

  @override
  String savingsDurationMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count شهر',
      many: '$count شهرًا',
      few: '$count أشهر',
      two: 'شهرين',
      one: 'شهر واحد',
    );
    return '$_temp0';
  }

  @override
  String savingsDurationYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count سنة',
      many: '$count سنةً',
      few: '$count سنوات',
      two: 'سنتين',
      one: 'سنة واحدة',
    );
    return '$_temp0';
  }

  @override
  String savingsDurationYearsAndMonths(String years, String months) {
    return '$years و$months';
  }

  @override
  String get savingsGoalAchievedBadge => 'تحقّق الهدف!';

  @override
  String get savingsGoalAchievedMessage =>
      'وفّرت كل ما خططت له لهذا الهدف. برافو!';

  @override
  String get savingsGoalHistoryHeader => 'السجل';

  @override
  String get savingsGoalHistoryEmptyTitle => 'لم يُسجَّل شيء بعد';

  @override
  String get savingsGoalHistoryEmptyMessage =>
      'أضف ما تدّخره لهذا الهدف لتتابع تقدمك الفعلي.';

  @override
  String get savingsLogContributionAction => 'إضافة مبلغ';

  @override
  String get savingsLogWithdrawalAction => 'سحب';

  @override
  String get savingsGoalArchivedNotice =>
      'هذا الهدف مؤرشف. لا يزال بإمكانك تصحيح المبالغ السابقة، واستعِده لإضافة مبالغ جديدة.';

  @override
  String get savingsGoalLoadErrorTitle => 'تعذّر فتح هذا الهدف';

  @override
  String get savingsRetryAction => 'حاول مرة أخرى';

  @override
  String get savingsEntryContribution => 'إضافة';

  @override
  String get savingsEntryWithdrawal => 'سحب';

  @override
  String get savingsEntryStartingAmount => 'المبلغ المبدئي';

  @override
  String savingsEntryConvertedAmount(String amount) {
    return 'بعد التحويل: $amount';
  }

  @override
  String get savingsEntryEditedLabel => 'معدّل';

  @override
  String get savingsEntryEditAction => 'تعديل';

  @override
  String get savingsEntryDeleteAction => 'حذف';

  @override
  String get savingsEntryActionsTooltip => 'خيارات المبلغ';

  @override
  String get savingsEntryDeleteConfirmTitle => 'حذف هذا المبلغ؟';

  @override
  String get savingsEntryDeleteConfirmMessage =>
      'سيُعاد حساب أرقام الهدف، ويُحتفظ بسجل لقيم هذا المبلغ.';

  @override
  String get savingsContributionFormAddTitle => 'إضافة مبلغ';

  @override
  String get savingsContributionFormWithdrawTitle => 'سحب مبلغ';

  @override
  String get savingsContributionFormEditTitle => 'تعديل المبلغ';

  @override
  String get savingsContributionAmountLabel => 'المبلغ';

  @override
  String get savingsContributionAmountInvalidError =>
      'أدخل مبلغًا أكبر من صفر.';

  @override
  String get savingsContributionDateLabel => 'التاريخ';

  @override
  String get savingsContributionNoteLabel => 'ملاحظة (اختياري)';

  @override
  String get savingsContributionSaveAction => 'حفظ';

  @override
  String savingsContributionConversionHint(String currency) {
    return 'سيُحوَّل هذا المبلغ إلى $currency بالسعر الحالي عند الحفظ.';
  }

  @override
  String get savingsOverviewTitle => 'أهداف التوفير';

  @override
  String get savingsOverviewNewGoalAction => 'هدف جديد';

  @override
  String get savingsOverviewArchivedAction => 'الأهداف المؤرشفة';

  @override
  String get savingsOverviewEmptyTitle => 'ابدأ وفّر لحاجة نفسك فيها';

  @override
  String get savingsOverviewEmptyMessage =>
      'حدّد هدفًا — صندوق طوارئ أو رحلة أو هاتفًا جديدًا — وتابع كل مبلغ تدّخره حتى تصل إليه.';

  @override
  String get savingsOverviewEmptyAction => 'أنشئ هدفك الأول';

  @override
  String get savingsOverviewTotalLabel => 'إجمالي اللي وفّرته';

  @override
  String savingsOverviewGoalCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'في $count هدف',
      many: 'في $count هدفًا',
      few: 'في $count أهداف',
      two: 'في هدفين',
      one: 'في هدف واحد',
      zero: 'لا توجد أهداف',
    );
    return '$_temp0';
  }

  @override
  String get savingsOverviewIncompleteTitle => 'الإجمالي غير مكتمل';

  @override
  String savingsOverviewIncompleteMessage(String currencies) {
    return 'لا يشمل الأهداف بعملة $currencies. أضف سعر صرف $currencies لاحتسابها.';
  }

  @override
  String savingsOverviewNotInTotal(String currency) {
    return 'غير محتسب في الإجمالي — يلزم سعر $currency';
  }

  @override
  String savingsOverviewGoalProgress(String saved, String target) {
    return '$saved من $target';
  }

  @override
  String get savingsOverviewGoalsHeader => 'أهدافك';

  @override
  String get savingsOverviewLoadErrorTitle => 'تعذّر تحميل أهدافك';

  @override
  String get savingsOverviewGoalActionsTooltip => 'خيارات الهدف';

  @override
  String get savingsArchiveAction => 'أرشفة';

  @override
  String get savingsArchiveRestoreAction => 'استعادة';

  @override
  String get savingsArchiveDoneMessage => 'تمت أرشفة الهدف';

  @override
  String get savingsArchiveRestoredMessage => 'تمت استعادة الهدف';

  @override
  String get savingsArchiveUndoAction => 'تراجع';

  @override
  String get savingsArchiveTitle => 'الأهداف المؤرشفة';

  @override
  String get savingsArchiveEmptyTitle => 'لا توجد أهداف مؤرشفة';

  @override
  String get savingsArchiveEmptyMessage =>
      'تُحفظ هنا الأهداف التي تؤرشفها بسجلها الكامل، جاهزةً للاستعادة.';

  @override
  String get savingsDeleteAction => 'حذف الهدف';

  @override
  String savingsDeleteConfirmTitle(String name) {
    return 'حذف «$name»؟';
  }

  @override
  String get savingsDeleteConfirmMessage => 'سيُحذف هذا الهدف نهائيًا.';

  @override
  String get savingsDeleteBlockedTitle => 'لهذا الهدف سجل';

  @override
  String get savingsDeleteBlockedMessage =>
      'سُجّلت مبالغ لهذا الهدف، لذا لا يمكن حذفه. أرشِفه بدلًا من ذلك لإخفائه مع الاحتفاظ بسجله الكامل.';

  @override
  String get savingsDeleteBlockedArchiveAction => 'أرشفة بدلًا من ذلك';

  @override
  String get savingsDeleteDoneMessage => 'تم حذف الهدف';

  @override
  String savingsWithdrawalAvailableHint(String amount) {
    return 'المتاح للسحب: $amount';
  }

  @override
  String get savingsWhatIfAction => 'ماذا لو؟';

  @override
  String get savingsWhatIfTitle => 'ماذا لو؟';

  @override
  String get savingsWhatIfModeMonthly => 'توفير مبلغ مختلف';

  @override
  String get savingsWhatIfModeDate => 'الانتهاء بحلول تاريخ';

  @override
  String get savingsWhatIfCurrentPlanTitle => 'خطتك الحالية';

  @override
  String savingsWhatIfCurrentRemaining(String amount) {
    return 'فاضل توفّر: $amount';
  }

  @override
  String savingsWhatIfCurrentMonthly(String amount) {
    return 'تدّخر $amount شهريًا';
  }

  @override
  String get savingsWhatIfCurrentNoMonthly => 'لم تحدّد مساهمة شهرية';

  @override
  String savingsWhatIfCurrentTargetDate(String date) {
    return 'التاريخ المستهدف: $date';
  }

  @override
  String get savingsWhatIfMonthlyLabel => 'المبلغ الشهري المقترح';

  @override
  String get savingsWhatIfMonthlyInvalidError =>
      'أدخل مبلغًا شهريًا أكبر من صفر.';

  @override
  String get savingsWhatIfTargetDateLabel => 'الانتهاء بحلول';

  @override
  String get savingsWhatIfTargetDateNotSet => 'اختر تاريخًا';

  @override
  String get savingsWhatIfCalculateAction => 'احسب';

  @override
  String get savingsWhatIfResultTitle => 'لو فعلت ذلك';

  @override
  String savingsWhatIfResultByMonthly(
    String amount,
    String duration,
    String date,
  ) {
    return 'لو وفّرت $amount شهريًا، ستصل إلى هدفك خلال $duration، في حدود $date.';
  }

  @override
  String savingsWhatIfResultByMonthlyUndated(String amount, String duration) {
    return 'لو وفّرت $amount شهريًا، ستصل إلى هدفك خلال $duration.';
  }

  @override
  String savingsWhatIfResultByDate(String date, String amount) {
    return 'لتنتهي بحلول $date، ستحتاج إلى توفير $amount شهريًا.';
  }

  @override
  String savingsWhatIfCompareSooner(String duration) {
    return 'أسرع من خطتك الحالية بـ$duration';
  }

  @override
  String savingsWhatIfCompareLater(String duration) {
    return 'أبطأ من خطتك الحالية بـ$duration';
  }

  @override
  String get savingsWhatIfCompareSame => 'المدة نفسها كما في خطتك الحالية';

  @override
  String savingsWhatIfCompareMore(String amount) {
    return 'أكثر مما تدّخره الآن بـ$amount شهريًا';
  }

  @override
  String savingsWhatIfCompareLess(String amount) {
    return 'أقل مما تدّخره الآن بـ$amount شهريًا';
  }

  @override
  String get savingsWhatIfPreviewNotice =>
      'هذه معاينة فقط. يبقى هدفك كما هو ما لم تطبّقها.';

  @override
  String savingsWhatIfApplyExplainMonthly(String amount) {
    return 'عند التطبيق تصبح مساهمتك الشهرية $amount، ويبقى تاريخك المستهدف كما هو.';
  }

  @override
  String savingsWhatIfApplyExplainDate(String date, String amount) {
    return 'عند التطبيق يصبح تاريخك المستهدف $date، ومساهمتك الشهرية $amount.';
  }

  @override
  String get savingsWhatIfApplyAction => 'طبّق على هدفي';

  @override
  String get savingsWhatIfCancelAction => 'إلغاء';

  @override
  String get savingsWhatIfAppliedMessage => 'تم تحديث خطة هدفك.';

  @override
  String get savingsWhatIfAchievedTitle => 'تم تحقيق الهدف';

  @override
  String get savingsWhatIfAchievedMessage =>
      'لقد حققت هذا الهدف بالفعل، فلم يتبقَّ شيء للتخطيط له.';

  @override
  String get savingsWhatIfBackAction => 'العودة إلى الهدف';

  @override
  String get repaymentDirectionLockedHint =>
      'اتجاه السداد بيتحدد من الرصيد. لتغييره احذف السداد وسجّله تاني';

  @override
  String repaymentDirectionLockedSemantics(String direction, String hint) {
    return 'الاتجاه: $direction، مقفول. $hint';
  }

  @override
  String repaymentOutstanding(String amount) {
    return 'المتبقي: $amount';
  }

  @override
  String get repaymentFlipConfirmTitle => 'المبلغ أكتر من المتبقي';

  @override
  String repaymentFlipConfirmMessage(
    String direction,
    String name,
    String amount,
  ) {
    String _temp0 = intl.Intl.selectLogic(direction, {
      'owe': 'هتبقى مديون لـ $name بـ $amount',
      'other': '$name هيبقى مديون لك بـ $amount',
    });
    return '$_temp0';
  }

  @override
  String get repaymentPreviewUnavailable => 'مش متاح لحد ما تحدد سعر الصرف';

  @override
  String get repaymentBalanceLoadError => 'تعذّر تحميل المبلغ المتبقي.';

  @override
  String get repaymentBalanceLoading => 'جارٍ تحميل المبلغ المتبقي';

  @override
  String deleteLaterRepaymentsWarning(int count, String result) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'فيه $count سداد اتسجلوا بعد المعاملة دي',
      many: 'فيه $count سداد اتسجلوا بعد المعاملة دي',
      few: 'فيه $count سدادات اتسجلت بعد المعاملة دي',
      two: 'فيه سدادين اتسجلوا بعد المعاملة دي',
      one: 'فيه سداد واحد اتسجل بعد المعاملة دي',
    );
    return '$_temp0. لو حذفتها الرصيد هيبقى: $result';
  }

  @override
  String get changeHistoryTitle => 'سجل التعديلات';

  @override
  String get changeHistoryCreated => 'تمت الإضافة';

  @override
  String get changeHistoryEdited => 'تم التعديل';

  @override
  String get changeHistoryDeleted => 'تم الحذف';

  @override
  String get changeHistoryRestored => 'تمت الاستعادة';

  @override
  String get changeHistoryEmpty => 'لسه مفيش تعديلات متسجّلة على العملية دي.';

  @override
  String get changeHistoryNoteField => 'الملاحظة';

  @override
  String get changeHistoryDirectionField => 'النوع';

  @override
  String get changeHistoryTypeField => 'النوع';

  @override
  String get changeHistoryLoadError =>
      'مقدرناش نحمّل سجل التعديلات. جرّب تاني.';

  @override
  String changeHistoryRowSemantics(String label, String date, String details) {
    return '$label، $date. $details';
  }

  @override
  String changeHistoryChange(String field, String from, String to) {
    return '$field: ⁨$from⁩ ← ⁨$to⁩';
  }

  @override
  String changeHistoryValueAtDeletion(String field) {
    return '$field وقت الحذف';
  }

  @override
  String get changeHistoryNoValue => '(فاضي)';

  @override
  String get smsImportErrorCapabilityUnavailable =>
      'قراءة الرسائل البنكية غير متاحة على هذا الجهاز. لا يزال بإمكانك لصق رسالة بنكية.';

  @override
  String get smsImportErrorPermissionDenied =>
      'يحتاج دفتري إلى إذن قراءة الرسائل للعثور على رسائلك البنكية. لن يضيع شيء: يمكنك لصق رسالة بنكية بدلًا من ذلك.';

  @override
  String get smsImportErrorPermissionBlocked =>
      'هاتفك يمنع إذن الرسائل لتطبيق دفتري. يمكنك السماح به من إعدادات التطبيق، أو لصق رسالة بنكية بدلًا من ذلك.';

  @override
  String get smsImportErrorPermissionRevoked =>
      'الاستيراد التلقائي متوقف لأن إذن الرسائل أُوقف. العناصر المعلّقة محفوظة.';

  @override
  String get smsImportErrorInboxQuery =>
      'تعذّرت قراءة رسائلك الآن. سيحاول دفتري مرة أخرى عند فتح التطبيق في المرة القادمة.';

  @override
  String get smsImportErrorTooLongCharacters =>
      'هذا النص طويل جدًا. الصق حتى 10,000 حرف في المرة الواحدة.';

  @override
  String get smsImportErrorTooManyMessages =>
      'هذا النص يحتوي على رسائل كثيرة جدًا. الصق حتى 50 رسالة في المرة الواحدة.';

  @override
  String get smsImportErrorNotRecognized =>
      'لا يبدو هذا كرسالة بنكية مدعومة. يمكنك إضافة المعاملة يدويًا.';

  @override
  String get smsImportErrorIncomplete =>
      'بعض البيانات المطلوبة ناقصة. أكمل الحقول المحددة لإضافتها.';

  @override
  String get smsImportErrorAmountAmbiguous =>
      'الرسالة تحتوي على أكثر من مبلغ. تأكد من المبلغ الصحيح.';

  @override
  String get smsImportErrorUnsupportedCurrency =>
      'هذه العملة غير مدعومة. اختر العملة وأدخل المبلغ مرة أخرى.';

  @override
  String get smsImportErrorClipboardEmpty =>
      'لا يوجد شيء للصق. انسخ رسالة بنكية أولًا، أو اكتبها في المربع.';

  @override
  String get smsImportErrorOriginalUnavailable =>
      'لا يمكن عرض الرسالة الأصلية. يمكنك المتابعة بالتفاصيل أدناه.';

  @override
  String get smsImportErrorSaveFailed =>
      'لم يتم الحفظ، وما زال العنصر بانتظار مراجعتك. حاول مرة أخرى.';

  @override
  String smsImportErrorScanInterrupted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'توقف الفحص بعد التحقق من $count رسالة. افحص مرة أخرى للمتابعة.',
      many: 'توقف الفحص بعد التحقق من $count رسالة. افحص مرة أخرى للمتابعة.',
      few: 'توقف الفحص بعد التحقق من $count رسائل. افحص مرة أخرى للمتابعة.',
      two: 'توقف الفحص بعد التحقق من رسالتين. افحص مرة أخرى للمتابعة.',
      one: 'توقف الفحص بعد التحقق من رسالة واحدة. افحص مرة أخرى للمتابعة.',
      zero: 'توقف الفحص قبل التحقق من أي رسالة. افحص مرة أخرى للمتابعة.',
    );
    return '$_temp0';
  }

  @override
  String get smsImportErrorStorageUnavailable =>
      'تعذّر على دفتري حفظ هذا على جهازك. حاول مرة أخرى.';

  @override
  String get smsImportErrorMessageUnreadable =>
      'تعذّرت قراءة رسالة واحدة وتم تخطيها. تم التحقق من باقي الرسائل.';

  @override
  String get smsImportErrorAlreadyDecided => 'تم التعامل مع هذا العنصر بالفعل.';

  @override
  String get smsImportErrorProbableDuplicate =>
      'قد يكون هذا موجودًا بالفعل في دفتري. قارن قبل الإضافة.';

  @override
  String get smsImportErrorScanAlreadyRunning => 'هناك فحص جارٍ بالفعل.';

  @override
  String get smsImportErrorScanNotAllowed =>
      'الفحص غير ممكن الآن. تأكد من أن استيراد الرسائل البنكية مفعّل ومسموح به.';

  @override
  String get smsImportProvenanceLabel => 'مستورد من رسالة بنكية';

  @override
  String get smsImportProvenanceSemantics => 'مستورد من رسالة بنكية راجعتها';

  @override
  String get smsImportPendingTitle => 'الرسائل البنكية';

  @override
  String get smsImportPendingEmptyTitle => 'لا توجد رسائل بنكية للمراجعة';

  @override
  String get smsImportPendingEmptyMessage =>
      'تظهر هنا الرسائل البنكية التي تفحصها أو تلصقها أو تشاركها لتراجعها. لا يُحفظ شيء حتى تضغط «إضافة».';

  @override
  String get smsImportPendingLoadErrorTitle => 'تعذّر تحميل رسائلك البنكية';

  @override
  String get smsImportPendingRetry => 'حاول مرة أخرى';

  @override
  String smsImportPendingExpiredNotice(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'انتهت صلاحية $count اقتراح. يمكنك استعادتها من العناصر المتجاهلة.',
      many:
          'انتهت صلاحية $count اقتراحًا. يمكنك استعادتها من العناصر المتجاهلة.',
      few:
          'انتهت صلاحية $count اقتراحات. يمكنك استعادتها من العناصر المتجاهلة.',
      two: 'انتهت صلاحية اقتراحين. يمكنك استعادتهما من العناصر المتجاهلة.',
      one: 'انتهت صلاحية اقتراح واحد. يمكنك استعادته من العناصر المتجاهلة.',
      zero: 'لم تنتهِ صلاحية أي اقتراح.',
    );
    return '$_temp0';
  }

  @override
  String get smsImportPendingExpiredDismiss => 'إخفاء';

  @override
  String get smsImportPendingChooseType => 'اختر النوع';

  @override
  String get smsImportPendingAmountNeedsCheck => 'المبلغ يحتاج إلى مراجعة';

  @override
  String smsImportPendingDateInferred(String date) {
    return '$date، تاريخ مستنتج';
  }

  @override
  String get smsImportPendingIgnoreSuggested => 'يُقترح التجاهل';

  @override
  String get smsImportPendingPossibleDuplicate => 'تكرار محتمل';

  @override
  String get smsImportPendingUnknownBank => 'بنك غير معروف';

  @override
  String smsImportBankName(String bank) {
    String _temp0 = intl.Intl.selectLogic(bank, {
      'nbe': 'البنك الأهلي المصري',
      'banque_misr': 'بنك مصر',
      'cib': 'البنك التجاري الدولي',
      'qnb': 'بنك قطر الوطني الأهلي',
      'banque_du_caire': 'بنك القاهرة',
      'aaib': 'البنك العربي الأفريقي الدولي',
      'instapay': 'إنستاباي',
      'other': 'بنك',
    });
    return '$_temp0';
  }

  @override
  String smsImportKindLabel(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'cardPurchase': 'شراء بالبطاقة',
      'atmWithdrawal': 'سحب من ماكينة الصراف',
      'cardOrLoanSettlement': 'سداد بطاقة أو قرض',
      'billPayment': 'دفع فاتورة',
      'fee': 'رسوم بنكية',
      'salary': 'راتب',
      'otherDeposit': 'إيداع',
      'transferOut': 'تحويل صادر',
      'transferIn': 'تحويل وارد',
      'refund': 'استرداد',
      'authorizationReversal': 'إلغاء حجز مبلغ',
      'ownAccountTransfer': 'تحويل بين حساباتك',
      'other': 'معاملة بنكية',
    });
    return '$_temp0';
  }

  @override
  String smsImportReviewSourceLabel(String source) {
    String _temp0 = intl.Intl.selectLogic(source, {
      'inboxScan': 'من الرسائل القصيرة',
      'catchUpScan': 'من الرسائل القصيرة',
      'paste': 'تم لصقها',
      'share': 'تمت مشاركتها',
      'other': 'من الرسائل القصيرة',
    });
    return '$_temp0';
  }

  @override
  String smsImportWarningText(String warning) {
    String _temp0 = intl.Intl.selectLogic(warning, {
      'atmIgnoredByDefault':
          'لا تُحتسب عمليات السحب النقدي كمصروف إلا إذا فعّلت ذلك في إعدادات الرسائل البنكية.',
      'refundHint':
          'يبدو هذا استردادًا. تجاهله إذا كانت عملية الشراء الأصلية مسجلة في دفتري.',
      'ownAccountSuggestedIgnore':
          'يبدو هذا تحويلًا بين حساباتك، لذلك ليس دخلًا ولا مصروفًا.',
      'cardSettlementSuggestedIgnore':
          'هذا سداد بطاقة أو قرض. عمليات الشراء الأصلية تُحتسب وحدها.',
      'genericParser': 'دفتري لا يعرف رسائل هذا البنك جيدًا. راجع كل الحقول.',
      'unverifiedProfile': 'دعم هذا البنك جديد. راجع كل الحقول قبل الإضافة.',
      'ambiguousAmount': 'في الرسالة أكثر من مبلغ. تأكد من المبلغ الصحيح.',
      'unsupportedCurrency':
          'هذه العملة غير مدعومة. اختر عملة وأدخل المبلغ بها.',
      'dateInferred': 'لم يرد التاريخ في الرسالة. راجعه.',
      'currencyInferred': 'لم ترد العملة في الرسالة. راجعها.',
      'foreignCurrencyBilledAmount': 'المبلغ المعروض هو ما خُصم من حسابك.',
      'feeSeparateItem': 'الرسوم الواردة في هذه الرسالة مدرجة كعنصر منفصل.',
      'feeFromMessage': 'هذه الرسوم مأخوذة من رسالة بنكية أخرى.',
      'reversalHint':
          'لم يُخصم هذا المبلغ فعليًا. تجاهله أو افتح السجل المطابق للتحقق منه.',
      'maskedReference': 'أُخفي الرقم المرجعي حفاظًا على خصوصيتك.',
      'possibleDuplicate': 'قد يكون هذا مسجلًا في دفتري بالفعل.',
      'possibleOwnTransfer':
          'يبدو أن هذا مال نُقل بين حساباتك. تجاهل الاثنين إن كان كذلك.',
      'other': 'راجع هذا العنصر قبل الإضافة.',
    });
    return '$_temp0';
  }

  @override
  String get smsImportReviewTitle => 'مراجعة رسالة بنكية';

  @override
  String get smsImportReviewOverallConfidence => 'الثقة العامة';

  @override
  String get smsImportReviewTypeLabel => 'النوع';

  @override
  String get smsImportReviewChooseType => 'اختر نوعًا';

  @override
  String get smsImportReviewAmountLabel => 'المبلغ';

  @override
  String get smsImportReviewAmountInvalid =>
      'أدخل مبلغًا أكبر من صفر، حتى 12 رقمًا.';

  @override
  String get smsImportReviewWhichAmount => 'أي مبلغ؟';

  @override
  String smsImportReviewUseAmount(String amount) {
    return 'استخدم $amount';
  }

  @override
  String get smsImportReviewChooseCurrency => 'اختر عملة';

  @override
  String get smsImportReviewCurrencyNeeded => 'اختر عملة وأدخل المبلغ بها.';

  @override
  String smsImportReviewOriginalAmount(String amount) {
    return 'المبلغ الأصلي: $amount';
  }

  @override
  String get smsImportReviewDateLabel => 'التاريخ';

  @override
  String get smsImportReviewChooseDate => 'اختر تاريخًا';

  @override
  String smsImportReviewMessageTime(String time) {
    return 'وقت الرسالة $time. يُحفظ التاريخ فقط.';
  }

  @override
  String get smsImportReviewPersonLabel => 'الشخص';

  @override
  String smsImportReviewRecordAsGiven(String name) {
    return 'سجّلها كمبلغ أعطيته لـ $name';
  }

  @override
  String smsImportReviewRecordAsReceived(String name) {
    return 'سجّلها كمبلغ استلمته من $name';
  }

  @override
  String get smsImportReviewNoteLabel => 'ملاحظة (اختيارية)';

  @override
  String get smsImportReviewUseMerchant => 'استخدم اسم التاجر كملاحظة';

  @override
  String get smsImportReviewShowOriginal => 'عرض الرسالة الأصلية';

  @override
  String smsImportReviewMissing(String fields) {
    return 'بيانات ناقصة: $fields';
  }

  @override
  String get smsImportReviewFieldType => 'النوع';

  @override
  String get smsImportReviewFieldAmount => 'المبلغ';

  @override
  String get smsImportReviewFieldCurrency => 'العملة';

  @override
  String get smsImportReviewFieldDate => 'التاريخ';

  @override
  String get smsImportReviewFieldCategory => 'الفئة';

  @override
  String get smsImportReviewFieldPerson => 'الشخص';

  @override
  String get smsImportReviewFieldNote => 'الملاحظة (حتى 500 حرف)';

  @override
  String get smsImportReviewListSeparator => '، ';

  @override
  String get smsImportReviewAdd => 'إضافة';

  @override
  String get smsImportReviewAdded => 'تمت الإضافة';

  @override
  String get smsImportReviewSaving => 'جارٍ الحفظ';

  @override
  String get smsImportReviewAlreadyHandledTitle =>
      'تم التعامل مع هذا العنصر بالفعل';

  @override
  String get smsImportReviewAlreadyHandledMessage =>
      'ربما أُضيف أو تم تجاهله أو انتهت صلاحيته.';

  @override
  String get smsImportReviewBackToList => 'العودة إلى الرسائل البنكية';

  @override
  String get smsImportReviewLoadErrorTitle => 'تعذّر فتح هذه الرسالة البنكية';

  @override
  String get smsImportReviewDiscardTitle => 'هل تريد إلغاء تعديلاتك؟';

  @override
  String get smsImportReviewDiscardMessage => 'سيبقى العنصر في انتظار مراجعتك.';

  @override
  String get smsImportReviewDiscardConfirm => 'إلغاء التعديلات';

  @override
  String get smsImportReviewKeepEditing => 'متابعة التعديل';

  @override
  String get smsImportDuplicateBanner => 'قد يكون هذا مسجلًا لديك';

  @override
  String get smsImportDuplicateCompare => 'قارن';

  @override
  String get smsImportDuplicateTitle => 'قد يكون هذا مسجلًا لديك';

  @override
  String get smsImportDuplicateMessage =>
      'قارن بينهما قبل أن تقرر. لن يُضاف شيء حتى تختار.';

  @override
  String get smsImportDuplicateExisting => 'موجود في دفتري';

  @override
  String get smsImportDuplicateOtherPending => 'رسالة بنكية أخرى';

  @override
  String get smsImportDuplicateIncoming => 'هذه الرسالة';

  @override
  String get smsImportDuplicateSameAmount => 'نفس المبلغ';

  @override
  String get smsImportDuplicateSameOriginalAmount =>
      'يساوي المبلغ الأصلي المذكور في الرسالة';

  @override
  String smsImportDuplicateDaysApart(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'بفارق $count يوم',
      many: 'بفارق $count يومًا',
      few: 'بفارق $count أيام',
      two: 'بفارق يومين',
      one: 'بفارق يوم واحد',
      zero: 'نفس اليوم',
    );
    return '$_temp0';
  }

  @override
  String smsImportDuplicateNote(String note) {
    return 'ملاحظة: $note';
  }

  @override
  String get smsImportDuplicateSame => 'نفس المعاملة، لا تُضفها';

  @override
  String get smsImportDuplicateAddAnyway => 'مختلفة، أضفها على أي حال';

  @override
  String get smsImportDuplicateCancel => 'إلغاء';

  @override
  String get smsImportDuplicateFound => 'تم العثور على تكرار محتمل';

  @override
  String get smsImportDuplicateClosed =>
      'لم تتم الإضافة. هو موجود بالفعل في دفتري.';

  @override
  String get smsImportReviewMatchedRecord => 'السجل المطابق في دفتري';

  @override
  String get smsImportReviewOpenRecord => 'افتحه';

  @override
  String smsImportReviewFeeFromParent(String date) {
    return 'رسوم من الرسالة البنكية بتاريخ $date';
  }

  @override
  String get smsImportReviewFeeFromParentNoDate =>
      'رسوم من الرسالة البنكية المرتبطة';

  @override
  String get smsImportReviewNoCategories =>
      'لا توجد فئة نشطة من هذا النوع. أضف واحدة من إدارة الفئات.';

  @override
  String smsImportSemanticsCardEnding(String last4) {
    return 'بطاقة تنتهي بـ $last4';
  }

  @override
  String get smsImportSemanticsOpenReview => 'افتح للمراجعة';

  @override
  String smsImportSemanticsAddUnavailable(String fields) {
    return 'الإضافة غير متاحة. بيانات ناقصة: $fields';
  }

  @override
  String get smsImportPasteTitle => 'لصق رسالة بنكية';

  @override
  String get smsImportPasteIntro =>
      'انسخ رسالة من البنك ثم اضغط «لصق»، أو الصقها في المربع بنفسك. لا يُحفظ شيء حتى تراجعها وتضغط «إضافة».';

  @override
  String get smsImportPasteFieldLabel => 'نص الرسالة البنكية';

  @override
  String get smsImportPasteButton => 'لصق';

  @override
  String get smsImportPasteProcess => 'قراءة الرسالة';

  @override
  String get smsImportPasteLimits => 'حتى 10,000 حرف و50 رسالة.';

  @override
  String smsImportPasteCharacterCount(int count) {
    return '$count من 10,000 حرف';
  }

  @override
  String get smsImportPasteProcessing => 'جارٍ قراءة الرسالة…';

  @override
  String get smsImportPasteNothingTitle => 'لا يوجد شيء للصق';

  @override
  String get smsImportPasteNotRecognizedTitle => 'ليست رسالة بنكية مدعومة';

  @override
  String get smsImportPasteEnterManually => 'إدخال يدوي';

  @override
  String get smsImportPasteTryAgain => 'حاول مرة أخرى';

  @override
  String get smsImportPasteTooLargeTitle => 'النص طويل جدًا';

  @override
  String get smsImportPasteUnreadableTitle => 'تعذّرت قراءة هذه الرسالة';

  @override
  String get smsImportPasteUnreadableMessage =>
      'تم العثور على رسالة بنكية، لكن تعذّرت قراءة تفاصيلها. يمكنك إضافة المعاملة يدويًا.';

  @override
  String smsImportPasteRecognized(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تم التعرّف على $count معاملة',
      many: 'تم التعرّف على $count معاملة',
      few: 'تم التعرّف على $count معاملات',
      two: 'تم التعرّف على معاملتين',
      one: 'تم التعرّف على معاملة واحدة',
      zero: 'لم يتم التعرّف على أي معاملة',
    );
    return '$_temp0';
  }

  @override
  String smsImportPasteSkipped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تم تخطي $count رسالة',
      many: 'تم تخطي $count رسالة',
      few: 'تم تخطي $count رسائل',
      two: 'تم تخطي رسالتين',
      one: 'تم تخطي رسالة واحدة',
      zero: 'لم يتم تخطي أي رسالة',
    );
    return '$_temp0';
  }

  @override
  String get smsImportPasteAlreadyListed =>
      'هذه الرسائل موجودة بالفعل في قائمتك. لم تتم إضافة شيء جديد.';

  @override
  String get smsImportPasteOpenList => 'فتح الرسائل البنكية';

  @override
  String get smsImportShareProcessing =>
      'جارٍ قراءة الرسالة التي تمت مشاركتها…';

  @override
  String get smsImportShareReceived => 'تمت مشاركتها من تطبيق آخر';

  @override
  String get smsImportHomeQuickAction => 'رسالة بنكية';

  @override
  String get smsImportEnableTitle => 'قراءة الرسائل البنكية';

  @override
  String get smsImportEnableExplainTitle => 'أضف معاملاتك البنكية من رسائلك';

  @override
  String get smsImportEnableWhatIsReadTitle => 'ما يقرؤه دفتري';

  @override
  String get smsImportEnableWhatIsRead =>
      'الرسائل الواردة من البنوك المعروفة فقط، على هذا الجهاز.';

  @override
  String get smsImportEnableNeverTitle => 'ما لا يحدث أبدًا';

  @override
  String get smsImportEnableNever =>
      'لا يتم رفع أي شيء، ولا يُحفظ أي شيء حتى تراجعه وتضغط «إضافة».';

  @override
  String get smsImportEnableTurnOffTitle => 'كيف تُوقفه';

  @override
  String get smsImportEnableTurnOff =>
      'في أي وقت من «الإعدادات» ثم «الرسائل البنكية».';

  @override
  String get smsImportEnableContinue => 'متابعة';

  @override
  String get smsImportEnableNotNow => 'ليس الآن';

  @override
  String get smsImportEnablePasteInstead => 'الصق بدلًا من ذلك';

  @override
  String get smsImportEnableRequesting => 'في انتظار إجابتك على سؤال أندرويد…';

  @override
  String get smsImportEnableWindowTitle =>
      'إلى أي مدى يفحص دفتري الرسائل السابقة؟';

  @override
  String smsImportEnableWindowDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'آخر $count يوم',
      many: 'آخر $count يومًا',
      few: 'آخر $count أيام',
      two: 'آخر يومين',
      one: 'آخر يوم',
      zero: 'آخر 0 يوم',
    );
    return '$_temp0';
  }

  @override
  String get smsImportEnableScan => 'افحص';

  @override
  String get smsImportEnableDoneTitle => 'انتهى الفحص';

  @override
  String get smsImportEnableReviewNow => 'راجع الآن';

  @override
  String get smsImportEnableClose => 'إغلاق';

  @override
  String get smsImportEnableUnavailableTitle => 'قراءة الرسائل غير متاحة هنا';

  @override
  String get smsImportEnableUnavailableMessage =>
      'ما زال بإمكانك لصق رسالة بنكية أو مشاركتها.';

  @override
  String get smsImportEnableErrorTitle => 'حدث خطأ ما';

  @override
  String get smsImportEnableRetry => 'إعادة المحاولة';

  @override
  String get smsImportPermissionDeniedBanner =>
      'يحتاج استيراد الرسائل البنكية إلى إذن لقراءة رسائل بنكك.';

  @override
  String get smsImportPermissionDeniedDetail =>
      'يحتاج دفتري إلى هذا الإذن ليجد المعاملات البنكية في رسائلك. لن تفقد شيئًا إن لم تسمح به: يمكنك لصق رسالة أو مشاركتها بدلًا من ذلك.';

  @override
  String get smsImportPermissionPermanentBanner => 'الإذن متوقف لتطبيق دفتري.';

  @override
  String get smsImportPermissionPermanentDetail =>
      'للسماح به، افتح «معلومات التطبيق»، ثم «الأذونات»، ثم «الرسائل القصيرة»، واختر «السماح». ثم عد إلى دفتري.';

  @override
  String get smsImportPermissionRevokedBanner =>
      'الاستيراد التلقائي متوقف لأن الإذن أُوقف. ما زالت العناصر المعلّقة هنا.';

  @override
  String get smsImportPermissionAllow => 'سماح';

  @override
  String get smsImportPermissionTryAgain => 'حاول مرة أخرى';

  @override
  String get smsImportPermissionOpenAppInfo => 'افتح معلومات التطبيق';

  @override
  String get smsImportPermissionPasteInstead => 'الصق أو شارك بدلًا من ذلك';

  @override
  String get smsImportPermissionTurnOnAgain => 'شغّله مرة أخرى';

  @override
  String get smsImportPermissionShowMeHow => 'أرني الطريقة';

  @override
  String get smsImportRestrictedBanner =>
      'قد يمنع أندرويد هذا الإذن للتطبيقات المثبتة من خارج المتجر.';

  @override
  String get smsImportRestrictedTitle => 'قد يكون أندرويد يمنع هذا الإذن';

  @override
  String get smsImportRestrictedIntro =>
      'إن لم يظهر أي سؤال، فقد يكون أندرويد يمنعه لأن دفتري مثبت من خارج متجر التطبيقات. للسماح به:';

  @override
  String get smsImportRestrictedStep1 => '1. افتح «معلومات التطبيق».';

  @override
  String get smsImportRestrictedStep2 =>
      '2. افتح القائمة (النقاط الثلاث) في الأعلى.';

  @override
  String get smsImportRestrictedStep3 =>
      '3. اختر «السماح بالإعدادات المقيّدة».';

  @override
  String get smsImportRestrictedStep4 =>
      '4. عد إلى دفتري واضغط «حاول مرة أخرى».';

  @override
  String get smsImportRestrictedAltPath =>
      'إن لم تجد «السماح بالإعدادات المقيّدة»، فافتح «الأذونات» ثم «الرسائل القصيرة» في «معلومات التطبيق» واختر «سماح»، ثم عد واضغط «حاول مرة أخرى».';

  @override
  String get smsImportScanNow => 'افحص الآن';

  @override
  String smsImportScanProgress(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تمت معالجة $count رسالة',
      many: 'تمت معالجة $count رسالة',
      few: 'تمت معالجة $count رسائل',
      two: 'تمت معالجة رسالتين',
      one: 'تمت معالجة رسالة واحدة',
      zero: 'لم تتم معالجة أي رسالة بعد',
    );
    return '$_temp0';
  }

  @override
  String get smsImportScanCancel => 'إلغاء';

  @override
  String get smsImportScanCancelled =>
      'توقف الفحص. تم الاحتفاظ بما وُجد حتى الآن.';

  @override
  String get smsImportScanSummaryTitle => 'ملخص الفحص';

  @override
  String smsImportScanFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تم العثور على $count رسالة بنكية',
      many: 'تم العثور على $count رسالة بنكية',
      few: 'تم العثور على $count رسائل بنكية',
      two: 'تم العثور على رسالتين بنكيتين',
      one: 'تم العثور على رسالة بنكية واحدة',
      zero: 'لم يتم العثور على أي رسالة بنكية',
    );
    return '$_temp0';
  }

  @override
  String smsImportScanReady(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count جاهزة للإضافة',
      many: '$count جاهزة للإضافة',
      few: '$count جاهزة للإضافة',
      two: 'اثنتان جاهزتان للإضافة',
      one: 'واحدة جاهزة للإضافة',
      zero: 'لا شيء جاهز للإضافة',
    );
    return '$_temp0';
  }

  @override
  String smsImportScanNeedReview(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count تحتاج إلى مراجعتك',
      many: '$count تحتاج إلى مراجعتك',
      few: '$count تحتاج إلى مراجعتك',
      two: 'اثنتان تحتاجان إلى مراجعتك',
      one: 'واحدة تحتاج إلى مراجعتك',
      zero: 'لا شيء يحتاج إلى مراجعتك',
    );
    return '$_temp0';
  }

  @override
  String smsImportScanAlreadyKnown(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count كانت موجودة بالفعل',
      many: '$count كانت موجودة بالفعل',
      few: '$count كانت موجودة بالفعل',
      two: 'اثنتان كانتا موجودتين بالفعل',
      one: 'واحدة كانت موجودة بالفعل',
      zero: 'لا شيء كان موجودًا بالفعل',
    );
    return '$_temp0';
  }

  @override
  String smsImportScanSkipped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تم تخطي $count رسالة: ليست معاملات',
      many: 'تم تخطي $count رسالة: ليست معاملات',
      few: 'تم تخطي $count رسائل: ليست معاملات',
      two: 'تم تخطي رسالتين: ليستا معاملتين',
      one: 'تم تخطي رسالة واحدة: ليست معاملة',
      zero: 'لم يتم تخطي أي رسالة',
    );
    return '$_temp0';
  }

  @override
  String smsImportScanUnreadable(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تعذّرت قراءة $count رسالة',
      many: 'تعذّرت قراءة $count رسالة',
      few: 'تعذّرت قراءة $count رسائل',
      two: 'تعذّرت قراءة رسالتين',
      one: 'تعذّرت قراءة رسالة واحدة',
      zero: 'لا توجد رسائل تعذّرت قراءتها',
    );
    return '$_temp0';
  }

  @override
  String smsImportScanInterrupted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تمت معالجة $count رسالة قبل التوقف',
      many: 'تمت معالجة $count رسالة قبل التوقف',
      few: 'تمت معالجة $count رسائل قبل التوقف',
      two: 'تمت معالجة رسالتين قبل التوقف',
      one: 'تمت معالجة رسالة واحدة قبل التوقف',
      zero: 'لم تتم معالجة أي رسالة قبل التوقف',
    );
    return '$_temp0';
  }

  @override
  String get smsImportScanShowSkipped => 'عرض ما تم تخطيه';

  @override
  String get smsImportScanSkippedTitle => 'الرسائل التي تم تخطيها';

  @override
  String get smsImportScanSkippedNote => 'لا يُعرض نص الرسالة هنا أبدًا.';

  @override
  String smsImportScanSkipReason(String reason) {
    String _temp0 = intl.Intl.selectLogic(reason, {
      'notRecognized': 'ليست معاملة معروفة',
      'noAmount': 'لم يتم العثور على مبلغ',
      'amountUnreadable': 'تعذّرت قراءة المبلغ',
      'tooLong': 'أطول من أن تُقرأ',
      'empty': 'رسالة فارغة',
      'nonText': 'ليست نصًا',
      'parserError': 'تعذّرت القراءة',
      'other': 'تعذّرت القراءة',
    });
    return '$_temp0';
  }

  @override
  String get smsImportScanSkippedNoDate => 'التاريخ غير معروف';

  @override
  String get smsImportScanDismiss => 'إخفاء الملخص';

  @override
  String get smsImportScanTurnOnTitle => 'اكتشف المعاملات البنكية في رسائلك';

  @override
  String get smsImportScanTurnOn => 'تشغيل';

  @override
  String get smsImportScanFailedTitle => 'توقف الفحص';

  @override
  String get smsImportScanRetry => 'إعادة المحاولة';

  @override
  String get smsImportScanMore => 'خيارات أخرى';

  @override
  String get smsImportSettingsTitle => 'الرسائل البنكية';

  @override
  String get smsImportSettingsEntrySubtitle =>
      'أضف المعاملات من الرسائل البنكية';

  @override
  String get smsImportSettingsStatusTitle => 'الحالة';

  @override
  String smsImportSettingsStatusLabel(String status) {
    String _temp0 = intl.Intl.selectLogic(status, {
      'off': 'متوقف',
      'on': 'يعمل',
      'permissionOff': 'الإذن متوقف',
      'blocked': 'يمنعه أندرويد',
      'other': 'متوقف',
    });
    return '$_temp0';
  }

  @override
  String get smsImportSettingsTurnOn => 'تشغيل';

  @override
  String get smsImportSettingsScanTitle => 'الفحص';

  @override
  String get smsImportSettingsWindowTitle => 'مدة الفحص';

  @override
  String smsImportSettingsLastScan(String date) {
    return 'آخر فحص: $date';
  }

  @override
  String get smsImportSettingsNeverScanned => 'لم يتم الفحص بعد';

  @override
  String get smsImportSettingsCountsTitle => 'النشاط';

  @override
  String smsImportSettingsCountScanned(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'قُرئت $count رسالة',
      many: 'قُرئت $count رسالة',
      few: 'قُرئت $count رسائل',
      two: 'قُرئت رسالتان',
      one: 'قُرئت رسالة واحدة',
      zero: 'لم تُقرأ أي رسالة',
    );
    return '$_temp0';
  }

  @override
  String smsImportSettingsCountRecognized(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تم التعرّف على $count معاملة',
      many: 'تم التعرّف على $count معاملة',
      few: 'تم التعرّف على $count معاملات',
      two: 'تم التعرّف على معاملتين',
      one: 'تم التعرّف على معاملة واحدة',
      zero: 'لم يتم التعرّف على أي معاملة',
    );
    return '$_temp0';
  }

  @override
  String smsImportSettingsCountAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تمت إضافة $count معاملة',
      many: 'تمت إضافة $count معاملة',
      few: 'تمت إضافة $count معاملات',
      two: 'تمت إضافة معاملتين',
      one: 'تمت إضافة معاملة واحدة',
      zero: 'لم تتم إضافة أي معاملة',
    );
    return '$_temp0';
  }

  @override
  String smsImportSettingsCountIgnored(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تم تجاهل $count معاملة',
      many: 'تم تجاهل $count معاملة',
      few: 'تم تجاهل $count معاملات',
      two: 'تم تجاهل معاملتين',
      one: 'تم تجاهل معاملة واحدة',
      zero: 'لم يتم تجاهل أي معاملة',
    );
    return '$_temp0';
  }

  @override
  String get smsImportSettingsPreferencesTitle => 'التفضيلات';

  @override
  String get smsImportSettingsCountCash => 'احسب السحب النقدي كمصروف';

  @override
  String get smsImportSettingsCountCashHelp =>
      'عند التشغيل، يُقترح السحب من الصراف الآلي كمصروف بدلًا من تجاهله.';

  @override
  String get smsImportSettingsManageTitle => 'الإدارة';

  @override
  String get smsImportSettingsPending => 'رسائل بنكية بانتظار المراجعة';

  @override
  String get smsImportSettingsPrivacyTitle => 'الخصوصية';

  @override
  String get smsImportSettingsPrivacyText =>
      'تُقرأ الرسائل على هذا الجهاز فقط. لا يُحفظ أي شيء دون أن تضغط «إضافة».';

  @override
  String get smsImportSettingsLoadErrorTitle =>
      'تعذّر تحميل إعدادات الرسائل البنكية';

  @override
  String get smsImportSettingsRetry => 'إعادة المحاولة';

  @override
  String get smsImportSettingsSaveFailed => 'تعذّر الحفظ. حاول مرة أخرى.';

  @override
  String get smsImportHomeOnboardingTitle => 'الرسائل البنكية';

  @override
  String get smsImportHomeOnboardingText =>
      'يمكن لدفتري أن يجد المعاملات في رسائل بنكك لتراجعها.';

  @override
  String get smsImportHomeOnboardingSetUp => 'إعداد';

  @override
  String get smsImportHomeOnboardingDismiss => 'إخفاء';

  @override
  String smsImportHomeCardCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count معاملة بنكية للمراجعة',
      many: '$count معاملة بنكية للمراجعة',
      few: '$count معاملات بنكية للمراجعة',
      two: 'معاملتان بنكيتان للمراجعة',
      one: 'معاملة بنكية واحدة للمراجعة',
      zero: 'لا توجد معاملات بنكية للمراجعة',
    );
    return '$_temp0';
  }

  @override
  String get smsImportHomeCardHint => 'يفتح الرسائل البنكية';

  @override
  String get smsImportPendingSelect => 'تحديد';

  @override
  String smsImportPendingSelectedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تم تحديد $count عنصر',
      many: 'تم تحديد $count عنصرًا',
      few: 'تم تحديد $count عناصر',
      two: 'تم تحديد عنصرين',
      one: 'تم تحديد عنصر واحد',
      zero: 'لم يتم تحديد شيء',
    );
    return '$_temp0';
  }

  @override
  String get smsImportPendingCancelSelection => 'إلغاء التحديد';

  @override
  String get smsImportPendingIgnoreSelected => 'تجاهل';

  @override
  String smsImportPendingIgnoreConfirmTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تجاهل $count عنصر؟',
      many: 'تجاهل $count عنصرًا؟',
      few: 'تجاهل $count عناصر؟',
      two: 'تجاهل عنصرين؟',
      one: 'تجاهل عنصر واحد؟',
      zero: 'لا شيء للتجاهل؟',
    );
    return '$_temp0';
  }

  @override
  String get smsImportPendingIgnoreConfirmMessage =>
      'لن تتم إضافة أي شيء، ولن تُقترح هذه الرسائل مرة أخرى. يمكنك استعادتها من العناصر المتجاهلة خلال 30 يومًا.';

  @override
  String get smsImportPendingIgnoreConfirm => 'تجاهل';

  @override
  String smsImportPendingIgnoredCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تم تجاهل $count عنصر',
      many: 'تم تجاهل $count عنصرًا',
      few: 'تم تجاهل $count عناصر',
      two: 'تم تجاهل عنصرين',
      one: 'تم تجاهل عنصر واحد',
      zero: 'لم يتم تجاهل أي شيء',
    );
    return '$_temp0';
  }

  @override
  String get smsImportPendingMenuIgnored => 'العناصر المتجاهلة';

  @override
  String get smsImportReviewIgnore => 'تجاهل';

  @override
  String get smsImportReviewIgnored => 'تم التجاهل';

  @override
  String get smsImportReviewMoreActions => 'إجراءات أخرى';

  @override
  String get smsImportMuteAction => 'إيقاف الاقتراحات من هذا المرسل';

  @override
  String get smsImportMuteConfirmTitle => 'إيقاف الاقتراحات من هذا المرسل؟';

  @override
  String smsImportMuteConfirmMessage(String sender) {
    return 'سيتوقف دفتري عن اقتراح معاملات من $sender. ستتم إزالة العناصر المعلّقة منه. لن تتغير المعاملات المحفوظة. يمكنك التراجع عن ذلك من شاشة «المرسلون المكتومون».';
  }

  @override
  String get smsImportMuteConfirm => 'إيقاف الاقتراحات';

  @override
  String smsImportMuteDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تم كتم المرسل. أُزيل $count عنصر معلّق.',
      many: 'تم كتم المرسل. أُزيل $count عنصرًا معلّقًا.',
      few: 'تم كتم المرسل. أُزيلت $count عناصر معلّقة.',
      two: 'تم كتم المرسل. أُزيل عنصران معلّقان.',
      one: 'تم كتم المرسل. أُزيل عنصر معلّق واحد.',
      zero: 'تم كتم المرسل.',
    );
    return '$_temp0';
  }

  @override
  String get smsImportMuteTitle => 'المرسلون المكتومون';

  @override
  String get smsImportMuteHelp => 'لا يقترح دفتري معاملات من هؤلاء المرسلين.';

  @override
  String get smsImportMuteEmptyTitle => 'لا يوجد مرسلون مكتومون';

  @override
  String get smsImportMuteEmptyMessage =>
      'عندما توقف الاقتراحات من مرسل في شاشة المراجعة، يظهر هنا.';

  @override
  String get smsImportMuteLoadError => 'تعذّر تحميل المرسلين المكتومين';

  @override
  String get smsImportMuteUnmute => 'إلغاء الكتم';

  @override
  String smsImportMuteUnmuteSemantics(String sender) {
    return 'إلغاء كتم $sender';
  }

  @override
  String get smsImportMuteUnmuted =>
      'تم إلغاء الكتم. ستُقترح رسائله الجديدة بعد الفحص التالي.';

  @override
  String get smsImportIgnoredTitle => 'العناصر المتجاهلة';

  @override
  String get smsImportIgnoredHelp =>
      'العناصر التي تجاهلتها أو انتهت صلاحيتها خلال آخر 30 يومًا.';

  @override
  String get smsImportIgnoredEmptyTitle => 'لا توجد عناصر متجاهلة مؤخرًا';

  @override
  String get smsImportIgnoredEmptyMessage =>
      'تبقى العناصر التي تتجاهلها أو تنتهي صلاحيتها هنا لمدة 30 يومًا لتتمكن من التراجع.';

  @override
  String get smsImportIgnoredLoadError => 'تعذّر تحميل العناصر المتجاهلة';

  @override
  String get smsImportIgnoredStatusIgnored => 'متجاهل';

  @override
  String get smsImportIgnoredStatusExpired => 'منتهي الصلاحية';

  @override
  String get smsImportIgnoredNoAmount => 'بدون مبلغ';

  @override
  String smsImportIgnoredDaysLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'يتبقى $count يوم',
      many: 'يتبقى $count يومًا',
      few: 'يتبقى $count أيام',
      two: 'يتبقى يومان',
      one: 'يتبقى يوم واحد',
      zero: 'يتبقى أقل من يوم',
    );
    return '$_temp0';
  }

  @override
  String get smsImportIgnoredUndo => 'تراجع';

  @override
  String get smsImportIgnoredComesBack =>
      'سيعود عندما تضغط «افحص الآن»، أو تلصق هذه الرسالة أو تشاركها مرة أخرى.';

  @override
  String get smsImportIgnoredComesBackPasteOnly =>
      'سيعود عندما تلصق هذه الرسالة أو تشاركها مرة أخرى.';

  @override
  String get smsImportIgnoredRestored =>
      'تمت الاستعادة. اضغط «افحص الآن»، أو الصقها مرة أخرى، لتظهر.';

  @override
  String get smsImportIgnoredRestoredPasteOnly =>
      'تمت الاستعادة. الصقها أو شاركها مرة أخرى لتظهر.';

  @override
  String smsImportSuggestHint(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'ignore': 'المقترح: تجاهل. لا يُحسب شيء دخلًا ولا مصروفًا.',
      'unset': 'لم يُقترح نوع. اختر نوعًا أو تجاهل هذا العنصر.',
      'other': 'راجع النوع المقترح قبل الإضافة.',
    });
    return '$_temp0';
  }

  @override
  String smsImportSuggestCashLink(String state) {
    String _temp0 = intl.Intl.selectLogic(state, {
      'on': 'السحب النقدي يُحسب مصروفًا. غيّر ذلك من الإعدادات',
      'other': 'السحب النقدي لا يُحسب مصروفًا. غيّر ذلك من الإعدادات',
    });
    return '$_temp0';
  }

  @override
  String smsImportSuggestSeveralPeople(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count شخص في أشخاصك قد يكون أحدهم $name.',
      many: '$count شخصًا في أشخاصك قد يكون أحدهم $name.',
      few: '$count أشخاص في أشخاصك قد يكون أحدهم $name.',
      two: 'شخصان في أشخاصك قد يكون أحدهما $name.',
      one: 'شخص واحد في أشخاصك قد يكون $name.',
      zero: 'لا أحد في أشخاصك يطابق $name.',
    );
    return '$_temp0';
  }

  @override
  String smsImportSuggestChoosePerson(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'received': 'اختر من أرسلها',
      'other': 'اختر من استلمها',
    });
    return '$_temp0';
  }

  @override
  String smsImportSuggestPersonNotInList(String name) {
    return '$name ليس ضمن أشخاصك. لا يُنشأ شخص إلا إذا ضغطت «إنشاء شخص جديد».';
  }

  @override
  String get smsImportMappingsTitle => 'الفئات المتعلَّمة';

  @override
  String get smsImportMappingsHelp =>
      'عندما تغيّر فئة تاجر وتضيف المعاملة، يقترح دفتري هذه الفئة في المرة القادمة.';

  @override
  String smsImportMappingsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count فئة متعلَّمة',
      many: '$count فئة متعلَّمة',
      few: '$count فئات متعلَّمة',
      two: 'فئتان متعلَّمتان',
      one: 'فئة متعلَّمة واحدة',
      zero: 'لا توجد فئات متعلَّمة',
    );
    return '$_temp0';
  }

  @override
  String get smsImportMappingsCategoryRemoved => 'الفئة محذوفة';

  @override
  String smsImportMappingsRowSemantics(
    String merchant,
    String type,
    String category,
  ) {
    return '$merchant: $type، $category';
  }

  @override
  String get smsImportMappingsRemove => 'إزالة';

  @override
  String smsImportMappingsRemoveSemantics(String merchant) {
    return 'إزالة الفئة المتعلَّمة لـ $merchant';
  }

  @override
  String get smsImportMappingsRemoved =>
      'أُزيلت. سيعود هذا التاجر إلى الاقتراح المعتاد.';

  @override
  String get smsImportMappingsClear => 'مسح الفئات المتعلَّمة';

  @override
  String get smsImportMappingsClearConfirmTitle => 'مسح الفئات المتعلَّمة؟';

  @override
  String get smsImportMappingsClearConfirmMessage =>
      'سينسى دفتري كل الفئات المتعلَّمة. لن تتغير فئاتك ولا معاملاتك المحفوظة.';

  @override
  String get smsImportMappingsClearConfirm => 'مسح';

  @override
  String get smsImportMappingsCleared => 'تم مسح الفئات المتعلَّمة.';

  @override
  String get smsImportMappingsEmptyTitle => 'لا توجد فئات متعلَّمة';

  @override
  String get smsImportMappingsEmptyMessage =>
      'عندما تغيّر فئة معاملة مستوردة وتضيفها، يظهر اختيارك هنا.';

  @override
  String get smsImportMappingsLoadError => 'تعذّر تحميل الفئات المتعلَّمة';

  @override
  String get smsImportSettingsTurnOff => 'إيقاف';

  @override
  String get smsImportSettingsTurnOffTitle => 'هل تحذف العناصر المعلّقة أيضًا؟';

  @override
  String get smsImportSettingsTurnOffMessage =>
      'يتوقف استيراد الرسائل البنكية الآن. يمكن أن تبقى عناصرك المعلّقة لتراجعها لاحقًا، أو أن تُحذف. لن تتغير المعاملات المحفوظة ولا المرسلون المكتومون ولا الفئات المتعلَّمة.';

  @override
  String get smsImportSettingsTurnOffKeep => 'الإبقاء عليها';

  @override
  String get smsImportSettingsTurnOffDelete => 'حذفها';

  @override
  String get smsImportSettingsTurnedOffKept =>
      'تم الإيقاف. عناصرك المعلّقة ما زالت هنا.';

  @override
  String smsImportSettingsTurnedOffDeleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تم الإيقاف. حُذف $count عنصر معلّق.',
      many: 'تم الإيقاف. حُذف $count عنصرًا معلّقًا.',
      few: 'تم الإيقاف. حُذفت $count عناصر معلّقة.',
      two: 'تم الإيقاف. حُذف عنصران معلّقان.',
      one: 'تم الإيقاف. حُذف عنصر معلّق واحد.',
      zero: 'تم الإيقاف. لم تكن هناك عناصر معلّقة.',
    );
    return '$_temp0';
  }
}
