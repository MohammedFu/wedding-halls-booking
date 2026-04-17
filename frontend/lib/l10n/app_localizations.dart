import 'package:core/models/auth/dta_user.dart';
import 'package:core/models/marketplace/enums.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart';

class AppLocalizations {
  AppLocalizations(this.locale);

  final Locale locale;

  static const defaultLocale = Locale('ar');
  static const supportedLocales = [defaultLocale, Locale('en')];
  static const delegate = _AppLocalizationsDelegate();
  static const localizationsDelegates = <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
  ];

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static AppLocalizations current() {
    final localeName = Intl.getCurrentLocale();
    final languageCode = localeName.split(RegExp('[_-]')).first;
    return AppLocalizations(Locale(languageCode));
  }

  bool get isArabic => locale.languageCode == 'ar';

  String _t(String english, String arabic) => isArabic ? arabic : english;

  String get appName => 'مناسباتي';
  String get appTagline =>
      _t('Your own wedding companion', 'رفيقك الخاص لتخطيط زفافك');
  String get authHeroSubtitle => _t(
        'Have the wedding of your dreams without giving up on your dreams.\n\n'
            'All your wedding planning needs in one place.',
        'خططوا لزفاف أحلامكم من دون التنازل عن أحلامكم.\n\n'
            'كل ما تحتاجونه لتخطيط الزفاف في مكان واحد.',
      );
  String get signUp => _t('Sign Up', 'إنشاء حساب');
  String get login => _t('Login', 'تسجيل الدخول');
  String get logout => _t('Logout', 'تسجيل الخروج');
  String get submit => _t('Submit', 'إرسال');
  String get save => _t('Save', 'حفظ');
  String get cancel => _t('Cancel', 'إلغاء');
  String get keep => _t('Keep', 'إبقاء');
  String get booking => _t('booking', 'حجز');
  String get retry => _t('Retry', 'إعادة المحاولة');
  String get loading => _t('Loading...', 'جارٍ التحميل...');
  String get working => _t('Working...', 'جارٍ التنفيذ...');
  String get viewAll => _t('View All', 'عرض الكل');
  String get viewAllTasks => _t('View All Tasks', 'عرض كل المهام');
  String get viewCalendar => _t('View Calendar', 'عرض التقويم');

  String get emailLabel => _t('E-mail', 'البريد الإلكتروني');
  String get passwordLabel => _t('Password', 'كلمة المرور');
  String get repeatPasswordLabel => _t('Repeat Password', 'تأكيد كلمة المرور');
  String get firstNameLabel => _t('First Name', 'الاسم الأول');
  String get invalidEmail => _t(
        'Please enter a valid e-mail',
        'يرجى إدخال بريد إلكتروني صالح',
      );
  String get emailCannotBeEmpty =>
      _t('E-mail cannot be empty', 'لا يمكن أن يكون البريد الإلكتروني فارغًا');
  String get nameCannotBeEmpty =>
      _t('Name cannot be empty', 'لا يمكن أن يكون الاسم فارغًا');
  String get passwordCannotBeEmpty =>
      _t('Password cannot be empty', 'لا يمكن أن تكون كلمة المرور فارغة');
  String get passwordRequired =>
      _t('Please enter a password', 'يرجى إدخال كلمة المرور');
  String get passwordsDoNotMatch =>
      _t('Passwords do not match!', 'كلمتا المرور غير متطابقتين');
  String get passwordRequirements => _t(
        'Password must be at least 8 characters long and include uppercase, '
            'lowercase, number, and special character.',
        'يجب أن تتكون كلمة المرور من 8 أحرف على الأقل وتتضمن حرفًا كبيرًا '
            'وحرفًا صغيرًا ورقمًا ورمزًا خاصًا.',
      );
  String get unexpectedError => _t('Unexpected error!', 'حدث خطأ غير متوقع');
  String get unexpectedErrorTryLater => _t(
        'Unexpected error occurred! Please try again later.',
        'حدث خطأ غير متوقع. حاول مرة أخرى لاحقًا.',
      );
  String get registrationSuccessful => _t(
        'Registration successful! Please log in to continue.',
        'تم إنشاء الحساب بنجاح. سجّل الدخول للمتابعة.',
      );

  String get welcome => _t('Welcome', 'مرحبًا');
  String get home => _t('Home', 'الرئيسية');
  String greeting(String? firstName) {
    if (firstName == null || firstName.isEmpty) {
      return _t('Hello!', 'مرحبًا!');
    }
    return _t('Hello, $firstName!', 'مرحبًا، $firstName!');
  }

  String get addDetailedProfile => _t(
        'Add a detailed profile to get personalised suggestions',
        'أضف ملفًا شخصيًا مفصلًا للحصول على اقتراحات مخصصة',
      );
  String get setUpProfile => _t('Set up Profile', 'إعداد الملف الشخصي');
  String get setUpProfileDescription => _t(
        'Tell us more about the details of your wedding to allow us to help '
            'you better:',
        'أخبرنا بمزيد من تفاصيل الزفاف حتى نتمكن من مساعدتك بشكل أفضل:',
      );
  String get weddingBudget => _t('Wedding Budget', 'ميزانية الزفاف');
  String get weddingDate => _t('Wedding Date', 'تاريخ الزفاف');

  String get upcoming => _t('Upcoming', 'القادم');
  String get foodTasting => _t('Food Tasting', 'تذوق الطعام');
  String get upcomingTaskVendor => _t('F9 Caterers', 'F9 للضيافة');
  String get completed => _t('Completed', 'مكتمل');
  String get pending => _t('Pending', 'قيد الانتظار');
  String get featureInProgress =>
      _t('This feature is a work-in-progress', 'هذه الميزة قيد التطوير');

  String get wedding => _t('Wedding', 'الزفاف');
  String get budget => _t('Budget', 'الميزانية');
  String taskLabel(int index) => _t('Task $index', 'المهمة $index');
  String get days => _t('Days', 'يوم');
  String get spentPercent => _t('% Spent', '% مصروف');
  String get donePercent => _t('% Done', '% منجز');
  String get tasks => _t('Tasks', 'المهام');
  String get dashboard => _t('Dashboard', 'لوحة التحكم');
  String get vendors => _t('Vendors', 'المزوّدون');
  String get inspire => _t('Inspire', 'الإلهام');
  String get collab => _t('Collab', 'التعاون');
  String get foodMenu => _t('Food Menu', 'قائمة الطعام');
  String get guestList => _t('Guest List', 'قائمة الضيوف');
  String get vendor => _t('Vendor', 'مزوّد');
  String get decor => _t('Decor', 'الديكور');
  String get makeup => _t('Makeup', 'المكياج');
  String get caterer => _t('Caterer', 'الضيافة');
  String get clothing => _t('Clothing', 'الملابس');
  String get trendingToday => _t('Trending Today', 'الرائج اليوم');

  String get customPackageTitle =>
      _t('Is planning getting exhausting?', 'هل أصبح التخطيط مرهقًا؟');
  String get customPackageDescription => _t(
        'Stop searching through every vendor one by one. We will curate a '
            'tailored package that fits your style.',
        'توقف عن تصفح كل مزوّد على حدة. سننسق لك باقة مخصصة تناسب ذوقك.',
      );
  String get customPackage => _t('Custom Package', 'باقة مخصصة');

  String get privacyPolicy => _t('Privacy Policy', 'سياسة الخصوصية');
  String get termsAndConditions => _t('Terms & Conditions', 'الشروط والأحكام');

  String get eventDashboard => _t('Event dashboard', 'لوحة الحدث');
  String get depositPaid => _t('Deposit paid', 'العربون المدفوع');
  String get remaining => _t('Remaining', 'المتبقي');
  String get servicesBooked => _t('Services booked', 'الخدمات المحجوزة');
  String get confirmed => _t('Confirmed', 'مؤكد');
  String get awaitingProvider => _t('Awaiting provider', 'بانتظار المزوّد');
  String get refundReview => _t('Refund review', 'مراجعة الاسترداد');
  String get bookingTimeline =>
      _t('Booking timeline', 'الجدول الزمني للحجوزات');
  String get checkoutStillInProgress =>
      _t('Checkout still in progress', 'إتمام الحجز ما يزال قيد التنفيذ');
  String get checkoutStillInProgressMessage => _t(
        'Hold or confirm services in the marketplace and they will appear '
            'here.',
        'قم بالحجز المؤقت أو أكد الخدمات في السوق وستظهر هنا.',
      );
  String get payments => _t('Payments', 'المدفوعات');
  String get noPaymentsYet => _t('No payments yet', 'لا توجد مدفوعات بعد');
  String get noPaymentsYetMessage => _t(
        'Deposits and balance activity will appear here after checkout.',
        'ستظهر هنا مدفوعات العربون والرصيد بعد إتمام الحجز.',
      );
  String get bookMoreServices =>
      _t('Book more services', 'احجز المزيد من الخدمات');
  String get couldNotLoadEventOrder =>
      _t('Could not load your event order', 'تعذر تحميل طلب الحدث');
  String get noActiveEventOrderYet =>
      _t('No active event order yet', 'لا يوجد طلب حدث نشط بعد');
  String get noActiveEventOrderMessage => _t(
        'Once you hold or confirm services, your live booking timeline and '
            'payment summary will appear here.',
        'بمجرد إجراء حجز مؤقت أو تأكيد الخدمات، سيظهر هنا الجدول الزمني للحجوزات وملخص المدفوعات.',
      );
  String get startBooking => _t('Start booking', 'ابدأ الحجز');
  String guestsCount(int count) => _t('$count guests', '$count ضيوف');
  String paymentWithStatus(PaymentStatus status) => _t(
      'Payment ${paymentStatusLabel(status)}',
      'الدفع: ${paymentStatusLabel(status)}');
  String depositAndTotal(double deposit, double total) => _t(
        'Deposit \$${deposit.toStringAsFixed(0)} - Total \$${total.toStringAsFixed(0)}',
        'العربون \$${deposit.toStringAsFixed(0)} - الإجمالي \$${total.toStringAsFixed(0)}',
      );
  String get cancelling => _t('Cancelling...', 'جارٍ الإلغاء...');
  String get cancelReservation => _t('Cancel reservation', 'إلغاء الحجز');
  String cancelReservationPrompt(String serviceTitle) => _t(
        'Cancel $serviceTitle? The deposit will move to refund review.',
        'هل تريد إلغاء $serviceTitle؟ سينتقل العربون إلى مراجعة الاسترداد.',
      );
  String get reservationCancelledRefundReviewStarted => _t(
        'Reservation cancelled. Refund review started.',
        'تم إلغاء الحجز وبدأت مراجعة الاسترداد.',
      );

  String get bookYourFullEventTeam =>
      _t('Book your full event team', 'احجز فريق فعاليتك بالكامل');
  String get vendorsIntro => _t(
        'Compare halls, cars, photographers, and entertainers in one workflow.',
        'قارن بين القاعات والسيارات والمصورين وفناني الترفيه ضمن مسار عمل واحد.',
      );
  String get all => _t('All', 'الكل');
  String get instantOnly => _t('Instant only', 'فوري فقط');
  String get plannerSettings => _t('Planner settings', 'إعدادات التخطيط');
  String get eventDate => _t('Event date', 'تاريخ الفعالية');
  String get startHour => _t('Start hour', 'ساعة البدء');
  String get city => _t('City', 'المدينة');
  String get allCities => _t('All cities', 'كل المدن');
  String get unifiedCheckout => _t('Unified checkout', 'إتمام حجز موحد');
  String get addServicesBelow => _t(
      'Add services below to build your event order.',
      'أضف الخدمات أدناه لتجهيز طلب فعاليتك.');
  String depositNow(double amount) => _t(
      'Deposit now: \$${amount.toStringAsFixed(0)}',
      'ادفع العربون الآن: \$${amount.toStringAsFixed(0)}');
  String totalPackageValue(double amount) => _t(
        'Total package value: \$${amount.toStringAsFixed(0)}',
        'إجمالي قيمة الباقة: \$${amount.toStringAsFixed(0)}',
      );
  String paymentIntent(String provider, String status) => _t(
      'Payment intent: $provider $status', 'محاولة الدفع: $provider $status');
  String reservationStatus(EventOrderStatus status) => _t(
      'Reservation status: ${orderStatusLabel(status)}',
      'حالة الحجز: ${orderStatusLabel(status)}');
  String get holdAndQuote => _t('Hold & quote', 'حجز مؤقت وتسعير');
  String get payDemoDeposit => _t('Pay demo deposit', 'ادفع عربونًا تجريبيًا');
  String get addToEventOrder => _t('Add to event order', 'أضف إلى طلب الحدث');
  String get noServicesMatchFilters => _t(
        'No services match the current filters yet.',
        'لا توجد خدمات تطابق عوامل التصفية الحالية بعد.',
      );
  String couldNotLoadServices(Object error) =>
      _t('Could not load services.\n$error', 'تعذر تحميل الخدمات.\n$error');
  String availabilityPricing(double basePrice, int depositPercent) => _t(
        'From \$${basePrice.toStringAsFixed(0)} - deposit $depositPercent%',
        'ابتداءً من \$${basePrice.toStringAsFixed(0)} - عربون $depositPercent%',
      );
  String get instant => _t('Instant', 'فوري');
  String get approval => _t('Approval', 'بموافقة');

  String get providerConsole => _t('Provider Console', 'لوحة المزوّد');
  String get providerConsoleIntro => _t(
        'Onboard your business, publish services, and tune booking rules '
            'without leaving the app.',
        'أنشئ نشاطك التجاري، وانشر الخدمات، وعدّل قواعد الحجز من داخل التطبيق.',
      );
  String get business => _t('Business', 'النشاط');
  String get activeServices => _t('Active services', 'الخدمات النشطة');
  String get pendingApprovals => _t('Pending approvals', 'الموافقات المعلّقة');
  String get revenue => _t('Revenue', 'الإيراد');
  String get rating => _t('Rating', 'التقييم');
  String get providerStatus => _t('Provider status', 'حالة المزوّد');
  String get yourServices => _t('Your services', 'خدماتك');
  String get noServicesYet => _t('No services yet', 'لا توجد خدمات بعد');
  String get noServicesYetMessage => _t(
        'Create your first listing to start taking bookings.',
        'أنشئ أول خدمة لبدء استقبال الحجوزات.',
      );
  String get serviceManager => _t('Service manager', 'إدارة الخدمات');
  String get upcomingReservations =>
      _t('Upcoming reservations', 'الحجوزات القادمة');
  String get noReservationsYet =>
      _t('No reservations yet', 'لا توجد حجوزات بعد');
  String get noReservationsYetMessage => _t(
        'Confirmed and approval-pending reservations will appear here.',
        'ستظهر هنا الحجوزات المؤكدة والحجوزات التي تنتظر الموافقة.',
      );
  String get fillBusinessFields => _t(
        'Fill in business name, description, and city.',
        'أكمل اسم النشاط والوصف والمدينة.',
      );
  String get providerProfileCreated =>
      _t('Provider profile created.', 'تم إنشاء ملف المزوّد.');
  String get completeServiceFields => _t(
        'Complete the main service and package fields.',
        'أكمل الحقول الأساسية للخدمة والباقة.',
      );
  String get serviceCreatedPublished =>
      _t('Service created and published.', 'تم إنشاء الخدمة ونشرها.');
  String get bookingModeUpdated =>
      _t('Booking mode updated.', 'تم تحديث وضع الحجز.');
  String get pricingUpdated => _t('Pricing updated.', 'تم تحديث الأسعار.');
  String get availabilityUpdated =>
      _t('Availability updated.', 'تم تحديث التوفر.');
  String get serviceDeactivated =>
      _t('Service deactivated.', 'تم تعطيل الخدمة.');
  String get reservationApproved =>
      _t('Reservation approved.', 'تمت الموافقة على الحجز.');
  String get reservationRejectedRefundReviewStarted => _t(
        'Reservation rejected. Refund review started.',
        'تم رفض الحجز وبدأت مراجعة الاسترداد.',
      );
  String get providerOnboarding => _t('Provider onboarding', 'إعداد المزوّد');
  String get providerOnboardingDescription => _t(
        'Create the business profile customers will see before you start '
            'publishing services.',
        'أنشئ ملف النشاط التجاري الذي يراه العملاء قبل نشر خدماتك.',
      );
  String get businessName => _t('Business name', 'اسم النشاط');
  String get primaryCity => _t('Primary city', 'المدينة الأساسية');
  String get coverageAreas => _t('Coverage areas', 'مناطق التغطية');
  String get description => _t('Description', 'الوصف');
  String get coverageAreasHint => _t('Aden, Sanaa', 'عدن، صنعاء');
  String get creatingProfile =>
      _t('Creating profile...', 'جارٍ إنشاء الملف...');
  String get createProviderProfile =>
      _t('Create provider profile', 'أنشئ ملف المزوّد');
  String get createService => _t('Create service', 'أنشئ خدمة');
  String get category => _t('Category', 'الفئة');
  String get serviceTitle => _t('Service title', 'عنوان الخدمة');
  String get location => _t('Location', 'الموقع');
  String get imageUrl => _t('Image URL', 'رابط الصورة');
  String get tags => _t('Tags', 'الوسوم');
  String get tagsHint => _t('luxury, indoor, floral', 'فاخر، داخلي، وردي');
  String get themes => _t('Themes', 'الثيمات');
  String get themesHint => _t('Royal, Modern', 'ملكي، عصري');
  String get basePrice => _t('Base price', 'السعر الأساسي');
  String get depositPercentage => _t('Deposit percentage', 'نسبة العربون');
  String get weekendMultiplier =>
      _t('Weekend multiplier', 'معامل عطلة نهاية الأسبوع');
  String get overtimeHourlyRate =>
      _t('Overtime hourly rate', 'سعر الساعة الإضافية');
  String get packageName => _t('Package name', 'اسم الباقة');
  String get packageDescription => _t('Package description', 'وصف الباقة');
  String get durationHours => _t('Duration hours', 'مدة الخدمة بالساعات');
  String get guestCapacity => _t('Guest capacity', 'سعة الضيوف');
  String get inclusions => _t('Inclusions', 'المحتويات');
  String get inclusionsHint =>
      _t('Chauffeur, decor kit, lights', 'سائق، طقم ديكور، إضاءة');
  String get slotMinutes => _t('Slot minutes', 'دقائق الفترة');
  String get minLeadHours => _t('Min lead hours', 'أقل عدد ساعات مسبقة');
  String get minimumLeadHours =>
      _t('Minimum lead hours', 'أقل عدد ساعات مسبقة');
  String get maxBookingsPerSlot =>
      _t('Max bookings per slot', 'أقصى حجوزات لكل فترة');
  String get instantBooking => _t('Instant booking', 'حجز فوري');
  String get allowOvertime => _t('Allow overtime', 'السماح بالوقت الإضافي');
  String get creatingService =>
      _t('Creating service...', 'جارٍ إنشاء الخدمة...');
  String get active => _t('Active', 'نشط');
  String get inactive => _t('Inactive', 'غير نشط');
  String basePriceChip(double amount) => _t(
      'Base \$${amount.toStringAsFixed(0)}',
      'أساسي \$${amount.toStringAsFixed(0)}');
  String bookingModeLabel(BookingMode mode) => switch (mode) {
        BookingMode.instant => instantBooking,
        BookingMode.approvalRequired => _t('Approval required', 'يتطلب موافقة'),
      };
  String slotMinutesChip(int minutes) =>
      _t('Slot $minutes min', 'الفترة $minutes دقيقة');
  String leadHoursChip(int hours) =>
      _t('Lead ${hours}h', 'المهلة ${hours} ساعة');
  String maxBookingsChip(int maxBookings) =>
      _t('Max $maxBookings/slot', 'الحد الأقصى $maxBookings/فترة');
  String depositPercentChip(int percent) =>
      _t('Deposit $percent%', 'عربون $percent%');
  String get editPricing => _t('Edit pricing', 'تعديل الأسعار');
  String get editAvailability => _t('Edit availability', 'تعديل التوفر');
  String get toggleBookingMode => _t('Toggle booking mode', 'تبديل وضع الحجز');
  String get deactivate => _t('Deactivate', 'تعطيل');
  String get approve => _t('Approve', 'موافقة');
  String get reject => _t('Reject', 'رفض');
  String get rejectReservation => _t('Reject reservation', 'رفض الحجز');
  String get rejectReservationDescription => _t(
        'Rejecting this reservation will move the deposit into refund review '
            'for the customer.',
        'رفض هذا الحجز سينقل العربون إلى مراجعة الاسترداد للعميل.',
      );

  String cannotReachServer(String origin, {required bool showAndroidHint}) {
    final baseMessage = _t(
      'Cannot reach the server at $origin. Make sure the backend is running '
          'and reachable from this device.',
      'تعذر الوصول إلى الخادم على $origin. تأكد من أن الواجهة الخلفية تعمل '
          'ويمكن الوصول إليها من هذا الجهاز.',
    );
    if (!showAndroidHint) {
      return baseMessage;
    }
    return '$baseMessage ${_t(
      'On Android, localhost points to the device itself. If this is a real '
          'device, run adb reverse tcp:8080 tcp:8080 before launching the app. '
          'If this is an emulator, use http://10.0.2.2:8080 as BASE_URL instead.',
      'على أندرويد يشير localhost إلى الجهاز نفسه. إذا كان هذا جهازًا حقيقيًا '
          'فشغّل adb reverse tcp:8080 tcp:8080 قبل تشغيل التطبيق. وإذا كان '
          'محاكيًا فاستخدم http://10.0.2.2:8080 بدلًا من BASE_URL.',
    )}';
  }

  String categoryLabel(ServiceCategory category) => switch (category) {
        ServiceCategory.hall => _t('Hall', 'قاعة'),
        ServiceCategory.car => _t('Car', 'سيارة'),
        ServiceCategory.photographer => _t('Photographer', 'مصور'),
        ServiceCategory.entertainer => _t('Entertainer', 'فنان ترفيهي'),
      };

  String orderStatusLabel(EventOrderStatus status) => switch (status) {
        EventOrderStatus.draft => _t('Draft', 'مسودة'),
        EventOrderStatus.held => _t('Held', 'محجوز مؤقتًا'),
        EventOrderStatus.partiallyConfirmed =>
          _t('Partially confirmed', 'مؤكد جزئيًا'),
        EventOrderStatus.confirmed => confirmed,
        EventOrderStatus.cancelled => _t('Cancelled', 'ملغي'),
      };

  String reservationStatusLabel(ReservationStatus status) => switch (status) {
        ReservationStatus.hold => _t('On hold', 'قيد الحجز المؤقت'),
        ReservationStatus.pendingPayment =>
          _t('Pending payment', 'بانتظار الدفع'),
        ReservationStatus.confirmed => confirmed,
        ReservationStatus.pendingProvider =>
          _t('Awaiting provider', 'بانتظار المزوّد'),
        ReservationStatus.rejected => reject,
        ReservationStatus.cancelled => _t('Cancelled', 'ملغي'),
        ReservationStatus.completed => completed,
        ReservationStatus.refunded => _t('Refunded', 'مسترد'),
      };

  String providerReservationStatusLabel(ReservationStatus status) =>
      switch (status) {
        ReservationStatus.pendingProvider =>
          _t('Awaiting decision', 'بانتظار القرار'),
        _ => reservationStatusLabel(status),
      };

  String paymentStatusLabel(PaymentStatus status) => switch (status) {
        PaymentStatus.unpaid => _t('Unpaid', 'غير مدفوع'),
        PaymentStatus.depositPending =>
          _t('Deposit pending', 'العربون قيد الانتظار'),
        PaymentStatus.depositPaid => _t('Deposit paid', 'تم دفع العربون'),
        PaymentStatus.partiallyPaid => _t('Partially paid', 'مدفوع جزئيًا'),
        PaymentStatus.paid => _t('Paid', 'مدفوع'),
        PaymentStatus.refundPending => refundReview,
        PaymentStatus.refunded => _t('Refunded', 'مسترد'),
      };

  String paymentKindLabel(String kind) {
    final normalized = kind.trim().toLowerCase();
    return switch (normalized) {
      'deposit' => _t('Deposit', 'عربون'),
      'balance' => _t('Balance', 'رصيد'),
      'refund' => _t('Refund', 'استرداد'),
      _ => isArabic
          ? kind
          : toBeginningOfSentenceCase(normalized.replaceAll('_', ' ')) ?? kind,
    };
  }

  String paymentRecordTitle(String kind) =>
      _t('${paymentKindLabel(kind)} payment', 'دفعة ${paymentKindLabel(kind)}');

  String statusWithLabel(PaymentStatus status) => _t(
      'Status: ${paymentStatusLabel(status)}',
      'الحالة: ${paymentStatusLabel(status)}');

  String genderLabel(Gender gender) => switch (gender) {
        Gender.male => _t('Male', 'ذكر'),
        Gender.female => _t('Female', 'أنثى'),
        Gender.other => _t('Other', 'آخر'),
      };
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) {
    return AppLocalizations.supportedLocales
        .any((supported) => supported.languageCode == locale.languageCode);
  }

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture(AppLocalizations(locale));
  }

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}
