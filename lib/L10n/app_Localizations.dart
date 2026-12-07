class AppLocalizations {
  final bool isArabic;

  const AppLocalizations(this.isArabic);

  static AppLocalizations of(bool isArabic) =>
      AppLocalizations(isArabic);

  String _t(String ar, String en) => isArabic ? ar : en;

  // General
  String get appTitle => _t('جليس', 'Galis');
  String get tagline =>
      _t('رعاية صحية .. بمستوى أفضل', 'Better Healthcare Level');
  String get loading => _t('جاري التحميل ...', 'Loading ...');

  // Login
  String get loginWelcome =>
      _t('مرحبًا بك في جليس', 'Welcome to Galis');

  String get loginSub => _t(
    'نظام متابعة الحالة الصحية عن بعد',
    'Remote Health Monitoring System',
  );

  String get emailHint =>
      _t('البريد الإلكتروني', 'Email Address');

  String get emailError => _t(
    'يرجى إدخال البريد الإلكتروني',
    'Please enter your email',
  );

  String get passHint =>
      _t('كلمة المرور', 'Password');

  String get passError => _t(
    'يرجى إدخال كلمة مرور صحيحة (4 أحرف فأكثر)',
    'Please enter a valid password (4+ characters)',
  );

  String get rememberMe =>
      _t('تذكرني', 'Remember me');

  String get forgotPass =>
      _t('نسيت كلمة السر؟', 'Forgot Password?');

  String get loginBtn =>
      _t('تسجيل الدخول', 'Login');

  String get orText => _t('أو', 'OR');

  String get createAccount =>
      _t('إنشاء حساب جديد', 'Create New Account');

  String get comingSoon =>
      _t('قريبًا', 'Coming soon');

  // Home
  String get welcome =>
      _t('مرحبًا يا محمد', 'Welcome, Mohamed');

  String get healthNormal =>
      _t('حالتك طبيعية', 'Your Status is Normal');

  String get normalDesc => _t(
    'جميع المؤشرات ضمن المعدل الطبيعي',
    'All indicators are within normal range',
  );

  String get dailyReadings =>
      _t('قراءات اليوم', 'Daily Readings');

  // Emergency
  String get emergencyBtn =>
      _t('طلب المساعدة', 'Emergency Help');

  String get emergencyTitle =>
      _t('تنبيه طوارئ!', 'Emergency Alert!');

  String get emergencyConfirm => _t(
    'هل أنت متأكد من إرسال نداء استغاثة عاجل مع موقعك الحالي وقراءاتك الحيوية؟',
    'Are you sure you want to send an emergency SOS with your current vitals?',
  );

  String get emergencySent =>
      _t('تم إرسال نداء الاستغاثة', 'Emergency SOS sent');

  String get send => _t('إرسال', 'Send');

  String get cancel => _t('إلغاء', 'Cancel');

  // Sensors
  String get temperature =>
      _t('الحرارة', 'Temperature');

  String get oxygen =>
      _t('الأكسجين', 'Oxygen');

  String get heartRate =>
      _t('معدل النبض', 'Heart Rate');

  String get bpm =>
      _t('نبضة/د', 'bpm');

  // Navigation
  String get home =>
      _t('الرئيسية', 'Home');

  String get readings =>
      _t('القراءات', 'Readings');

  String get notifications =>
      _t('التنبيهات', 'Notifications');

  String get profile =>
      _t('الملف الشخصي', 'Profile');

  String get settings =>
      _t('الإعدادات', 'Settings');

  String get language =>
      _t('English / العربية', 'العربية / English');

  String get logout =>
      _t('تسجيل الخروج', 'Logout');
}