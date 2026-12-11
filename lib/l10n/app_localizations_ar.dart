// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get navHome => 'الرئيسية';

  @override
  String get navExplore => 'استكشاف';

  @override
  String get navRequests => 'الطلبات';

  @override
  String get navProfile => 'الملف الشخصي';

  @override
  String get loginTitle => 'مرحباً بعودتك!';

  @override
  String get loginSubtitle => 'سجّل الدخول للعثور على الحرفيين القريبين منك.';

  @override
  String get language => 'اللغة';

  @override
  String get signUpTitle => 'أهلاً بك في بيتك.';

  @override
  String get signUpSubtitle => 'أنشئ حسابك وحقّق مشاريعك.';

  @override
  String get fullNameLabel => 'الاسم الكامل';

  @override
  String get fullNameHint => 'اسمك';

  @override
  String get nameRequired => 'الرجاء إدخال اسمك';

  @override
  String get emailLabel => 'عنوان بريدك الإلكتروني';

  @override
  String get emailHint => 'you@example.com';

  @override
  String get passwordLabel => 'كلمة المرور';

  @override
  String get confirmPasswordLabel => 'تأكيد كلمة المرور';

  @override
  String get passwordsMismatch => 'كلمتا المرور غير متطابقتين';

  @override
  String get createAccount => 'إنشاء حسابي';

  @override
  String get termsNotice =>
      'بمتابعتك، فإنك توافق على شروط الاستخدام\nوسياسة الخصوصية.';

  @override
  String get alreadyHaveAccount => 'لديك حساب؟ تسجيل الدخول';

  @override
  String get today => 'اليوم';

  @override
  String get nearby => 'بالقرب منك';

  @override
  String get discoverProviders => 'اكتشف مقدمي الخدمات';

  @override
  String get noResults => 'لم يتم العثور على نتائج';

  @override
  String resultsCount(int count) {
    return '$count نتائج';
  }

  @override
  String loadError(String error) {
    return 'خطأ في التحميل: $error';
  }

  @override
  String chatQuoteService(String providerName, String service) {
    return 'مرحباً $providerName، أود الحصول على عرض سعر لخدمة: $service.';
  }

  @override
  String chatQuoteRequest(String providerName, String service, String details) {
    return 'مرحباً $providerName، طلب عرض سعر لـ $service: $details';
  }

  @override
  String valueLabel(String value) {
    return '$value';
  }

  @override
  String get editProfileTitle => 'تعديل الملف الشخصي';

  @override
  String get cityWilayaLabel => 'المدينة / الولاية';

  @override
  String get primaryAddressLabel => 'العنوان الرئيسي';

  @override
  String get cancel => 'إلغاء';

  @override
  String get save => 'حفظ';

  @override
  String get mySpace => 'مساحتي';

  @override
  String get ongoingActivities => 'الأنشطة الجارية';

  @override
  String get aboutAndLegal => 'حول التطبيق والشؤون القانونية';

  @override
  String get logoutFromApp => 'تسجيل الخروج من MoulèTask';

  @override
  String get appVersionFooter =>
      'MoulèTask الجزائر v2.4.0 (Build 2024.1) • صُنع بفخر في\nالجزائر';

  @override
  String get memberSpace => 'فضاء الأعضاء';

  @override
  String get appCountryTitle => 'MoulèTask الجزائر';

  @override
  String get edit => 'تعديل';

  @override
  String get individualClient => 'عميل فردي';

  @override
  String ratingSummary(String rating, int count) {
    return '$rating ($count تقييم)';
  }

  @override
  String get myReviewsReputation => 'تقييماتي وسمعتي';

  @override
  String get certifiedTrustScore => 'درجة ثقة معتمدة';

  @override
  String get sampleReviewQuote =>
      '« تواصل ممتاز ودفع في الوقت المحدد. تم إنجاز أعمال الطلاء بكل ثقة. »';

  @override
  String get savedAddresses => 'العناوين المحفوظة';

  @override
  String get changeAppLanguage => 'اختر لغة التطبيق';

  @override
  String get dataProtection => 'حماية البيانات';

  @override
  String get dataProtectionSubtitle => 'الامتثال للقانون 18-07 وشروط الاستخدام';

  @override
  String get helpCenterSupport => 'مركز المساعدة والدعم';

  @override
  String get helpCenterSubtitle => 'دعم على مدار الأسبوع في الجزائر';

  @override
  String get leaveReviewTitle => 'اترك تقييماً';

  @override
  String get missionCompleted => 'مكتملة';

  @override
  String servicePrefix(String service) {
    return 'الخدمة: $service';
  }

  @override
  String get amountPrefix => 'المبلغ: ';

  @override
  String get yourAppreciationUpper => 'تقييمك';

  @override
  String get howWasMission => 'كيف كانت تجربتك مع المهمة؟';

  @override
  String get tapStarToRate => 'المس نجمة للتقييم';

  @override
  String get ratingVeryDisappointing => 'مخيّب جداً للآمال';

  @override
  String get ratingDisappointing => 'مخيّب للآمال';

  @override
  String get ratingFair => 'مقبول';

  @override
  String get ratingVeryGood => 'جيد جداً';

  @override
  String get ratingExcellent => 'خدمة ممتازة!';

  @override
  String get selectRatingError => 'يرجى اختيار تقييم عبر لمس النجوم.';

  @override
  String get reviewPublishedSuccess => 'شكراً لك! تم نشر تقييمك ✓';

  @override
  String get yourExperienceReview => 'رأيك حول التجربة';

  @override
  String reviewCommentHint(String providerFirstName) {
    return 'شارك تجربتك مع $providerFirstName لمساعدة مجتمع MoulèTask...';
  }

  @override
  String get resultPhotosTitle => 'صور النتيجة';

  @override
  String optionalMaxPhotos(int max) {
    return '(اختياري، بحد أقصى $max)';
  }

  @override
  String photosAddedCount(int count, int max) {
    return 'تمت إضافة $count/$max';
  }

  @override
  String get addPhoto => 'إضافة';

  @override
  String get reviewPrivacyNotice =>
      'سيكون تقييمك مرئياً للجميع في ملف مقدم الخدمة ولا يمكن إرساله إلا مرة واحدة.';

  @override
  String get publishReviewButton => 'نشر تقييمي';

  @override
  String get publishTitle => 'نشر';

  @override
  String get draftSaved => 'تم حفظ المسودة';

  @override
  String get demandPublished => 'تم نشر الطلب ✓';

  @override
  String get servicePublished => 'تم نشر الخدمة ✓';

  @override
  String get whichTradeLookingFor => 'ما الحرفة التي تبحث عنها؟ *';

  @override
  String get demandTitleLabel => 'عنوان الطلب *';

  @override
  String get demandTitleHint => 'مثال: كسكس لـ 30 شخصاً';

  @override
  String get demandTitleError => 'أدخل عنواناً (5 أحرف على الأقل)';

  @override
  String get needDescriptionLabel => 'وصف احتياجك *';

  @override
  String get min50Chars => '50 حرفاً على الأقل';

  @override
  String get needDescriptionHint => 'اشرح ما تحتاج إليه…';

  @override
  String get needDescriptionHelper =>
      'حدد الأبعاد والكميات والآجال أو أي شروط مفيدة.';

  @override
  String get photosOptionalLabel => 'صور (اختياري)';

  @override
  String photosCountMaxFive(int count) {
    return 'تمت إضافة $count / 5';
  }

  @override
  String get photosDemandHelper => 'تساعد الصور الحرفيين على تقديم تقدير أدق.';

  @override
  String get budgetAndDeadlineLabel => 'الميزانية والمهلة';

  @override
  String get currencyDa => 'دج';

  @override
  String get maxBudgetHint => 'الميزانية القصوى';

  @override
  String get datePlaceholder => 'يوم/شهر/سنة';

  @override
  String get wantedDateHint => 'التاريخ المطلوب';

  @override
  String get serviceLocationLabel => 'مكان تقديم الخدمة';

  @override
  String get urgentDemandTitle => 'طلب مستعجل';

  @override
  String get urgentDemandSubtitle => 'سيتم إشعار الحرفيين في منطقتك كأولوية.';

  @override
  String get publishDemandButton => 'نشر الطلب';

  @override
  String get tradeCategoryLabel => 'فئة الحرفة *';

  @override
  String get detailedDescriptionLabel => 'وصف مفصل *';

  @override
  String get describeServiceHint => 'صف خدمتك…';

  @override
  String get serviceDescriptionHelper =>
      'اذكر شروطك وما هو مشمول وأي إضافات محتملة.';

  @override
  String get workPhotosLabel => 'صور أعمالك السابقة';

  @override
  String get acceptedFormatsHelper =>
      'الصيغ المقبولة: JPG, PNG. يُنصح بدقة 800×800 بكسل كحد أدنى.';

  @override
  String get indicativePricingLabel => 'التسعير التقديري *';

  @override
  String get priceRequired => 'السعر مطلوب';

  @override
  String get startingPriceHint => 'السعر الابتدائي';

  @override
  String get unitHint => 'الوحدة';

  @override
  String get interventionZoneLabel => 'منطقة التدخل';

  @override
  String get nearbyWilayasTitle => 'التنقل إلى الولايات المجاورة';

  @override
  String get nearbyWilayasSubtitle =>
      'مثال: شرق تيبازة، شمال البليدة وغرب بومرداس';

  @override
  String get activeListingTitle => 'إعلان نشط';

  @override
  String get activeListingSubtitle => 'مرئي فوراً للأفراد في منطقتك.';

  @override
  String get publishServiceButton => 'نشر الخدمة';

  @override
  String get addServiceTab => 'إضافة خدمة';

  @override
  String get addDemandTab => 'إضافة طلب';

  @override
  String get wilayaLabel => 'الولاية';

  @override
  String get communeLabel => 'البلدية';

  @override
  String get requiredField => 'مطلوب';

  @override
  String get retryButton => 'إعادة المحاولة';

  @override
  String get wilayasUnavailable => 'لا توجد ولايات متاحة';

  @override
  String get saveAsDraftButton => 'حفظ كمسودة';

  @override
  String get catCookingCatering => 'الطبخ والتموين';

  @override
  String get catPainting => 'الطلاء';

  @override
  String get catPlumbing => 'السباكة';

  @override
  String get catCarpentry => 'النجارة';

  @override
  String get catElectricity => 'الكهرباء';

  @override
  String get catOtherTrades => 'حرف أخرى';

  @override
  String get subTraditionalCatering => 'الطبخ التقليدي والتموين';

  @override
  String get subPastryCakes => 'الحلويات والمعجنات';

  @override
  String get subHomeCooking => 'الطبخ المنزلي';

  @override
  String get subInteriorPainting => 'الطلاء الداخلي';

  @override
  String get subExteriorPainting => 'الطلاء الخارجي';

  @override
  String get subWallDecoration => 'تزيين الجدران';

  @override
  String get subLeakRepair => 'إصلاح التسربات';

  @override
  String get subSanitaryInstall => 'التركيبات الصحية';

  @override
  String get subWaterHeater => 'سخان المياه';

  @override
  String get subCustomFurniture => 'أثاث حسب الطلب';

  @override
  String get subDoorsWindows => 'الأبواب والنوافذ';

  @override
  String get subWoodRepair => 'إصلاح الخشب';

  @override
  String get subElectricalInstall => 'التركيبات الكهربائية';

  @override
  String get subTroubleshooting => 'إصلاح الأعطال';

  @override
  String get subAirConditioning => 'التكييف';

  @override
  String get subMasonry => 'البناء';

  @override
  String get subTiling => 'التبليط';

  @override
  String get subGardening => 'البستنة';

  @override
  String get subOther => 'أخرى';

  @override
  String get unitPerPerson => '/ للشخص';

  @override
  String get unitPerHour => '/ للساعة';

  @override
  String get unitPerDay => '/ لليوم';

  @override
  String get unitPerTray => '/ للصينية';

  @override
  String get unitPerSqm => '/ للمتر المربع';

  @override
  String get unitPerProject => '/ للمشروع';

  @override
  String get closureScreenTitle => '10. الإغلاق والمبلغ النهائي';

  @override
  String get reportDisagreementTitle => 'الإبلاغ عن خلاف';

  @override
  String get reportDisagreementBody =>
      'ستتوفر هذه الميزة قريباً. يرجى التواصل مع دعم MoulèTask في الوقت الحالي.';

  @override
  String get close => 'إغلاق';

  @override
  String get missionCompletedByProvider => 'تم إنجاز المهمة من طرف مقدم الخدمة';

  @override
  String get closureIntroPrefix => 'تأكيد الأشغال وتسجيل المبلغ النهائي لـ ';

  @override
  String get stepArtisanDeclaration => 'تصريح\nالحرفي';

  @override
  String get stepClientConfirmation => 'تأكيد\nالعميل';

  @override
  String get stepReviewReceipt => 'التقييم\nوالوصل';

  @override
  String get wilayaAlgiers => 'ولاية الجزائر';

  @override
  String initialQuoteSummary(String date, String price) {
    return '$date • العرض الأولي: $price';
  }

  @override
  String get endOfWorkPhotosTitle => 'صور نهاية الأشغال المرسلة';

  @override
  String photosCountLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count صورة',
      few: '$count صور',
      two: 'صورتان',
      one: 'صورة واحدة',
      zero: '0 صورة',
    );
    return '$_temp0';
  }

  @override
  String get noPhotosSubmitted => 'لم يتم إرسال أي صور لهذه المهمة.';

  @override
  String get financialBreakdownTitle => 'التفصيل المالي';

  @override
  String get matchesEstimateBadge => 'مطابق للتقدير';

  @override
  String get mainServiceLine => 'الخدمة الرئيسية';

  @override
  String get materialsSuppliesLine => 'المواد والمستلزمات';

  @override
  String get materialsAgreedViaChat => 'المواد المتفق عليها عبر المحادثة';

  @override
  String get finalTotalToPayUpper => 'المبلغ الإجمالي النهائي للدفع';

  @override
  String get validatedByArtisan => 'تم تأكيده من طرف الحرفي';

  @override
  String get handToHandPaymentTitle => 'الدفع يداً بيد';

  @override
  String cashDirectlyToProvider(String firstName) {
    return 'نقداً (بالدينار الجزائري) مباشرة إلى $firstName.';
  }

  @override
  String get mutualValidationTitle => 'التأكيد المتبادل';

  @override
  String get workExecutedProperlyTitle => 'تم تنفيذ الأشغال وفق المطلوب';

  @override
  String get workExecutedProperlySubtitle =>
      'تم التحقق من نظافة مكان العمل وجودة الإنجاز.';

  @override
  String get cashPaymentDoneTitle => 'تم الدفع نقداً';

  @override
  String cashPaymentDoneSubtitle(String amount) {
    return 'تم تسليم مبلغ $amount يداً بيد للحرفي.';
  }

  @override
  String get guaranteeClosureTitle => 'ضمان وإغلاق MoulèTask';

  @override
  String guaranteeClosureBody(String firstName) {
    return 'يُنشئ هذا التأكيد وصلك الرقمي الرسمي ويتيـح لك ترك تقييم موثق على ملف $firstName.';
  }

  @override
  String get confirmWorkUnlockReviewButton =>
      'تأكيد نهاية الأشغال وتفعيل التقييم';

  @override
  String get reportDisagreementButton => 'الإبلاغ عن خلاف حول المبلغ';

  @override
  String get dishRoyalCouscous => 'كسكس ملكي عاصمي';

  @override
  String get dishChickenRechta => 'رشتة عاصمية بالدجاج';

  @override
  String get dishSweetsTeaTray => 'صينية حلويات وشاي';

  @override
  String get pleaseEnterAddress => 'يرجى إدخال العنوان.';

  @override
  String requestSentSummary(String dish, String date, String time) {
    return 'تم إرسال الطلب: $dish، $date على الساعة $time';
  }

  @override
  String get sendFailedRetry => 'فشل الإرسال. يرجى المحاولة مرة أخرى.';

  @override
  String get dishLabel => 'الطبق';

  @override
  String get dateLabel => 'التاريخ';

  @override
  String get timeLabel => 'الساعة';

  @override
  String get addressLabel => 'العنوان';

  @override
  String get editLowercase => 'تعديل';

  @override
  String get indicativeEstimate => 'التقدير الأولي';

  @override
  String get sendingInProgress => 'جارٍ الإرسال...';

  @override
  String get sendRequestButton => 'إرسال الطلب';

  @override
  String get statusInProgress => 'قيد التنفيذ';

  @override
  String get statusPending => 'قيد الانتظار';

  @override
  String get statusArchived => 'المؤرشفة';

  @override
  String get noRequestsHereYet => 'لا توجد أي طلبات هنا حالياً.';

  @override
  String get offlineRequestsSavedLocally =>
      'أنت غير متصل. يتم حفظ الطلبات وتغييرات الحالة محلياً ومزامنتها تلقائياً عند عودة الاتصال.';

  @override
  String get problemWithRequest => 'هل لديك مشكلة مع أحد الطلبات؟';

  @override
  String get assistanceLink => 'المساعدة';

  @override
  String get demandTab => 'طلب';

  @override
  String get serviceTab => 'خدمة';

  @override
  String get acceptButton => 'قبول';

  @override
  String get declineButton => 'رفض';

  @override
  String get requestAcceptedSnack => 'تم قبول الطلب';

  @override
  String get requestDeclinedSnack => 'تم رفض الطلب';

  @override
  String get chatWithClientButton => 'مراسلة العميل';

  @override
  String get chatWithProviderButton => 'مراسلة مقدم الخدمة';

  @override
  String get seeDetailsButton => 'عرض التفاصيل';
}
