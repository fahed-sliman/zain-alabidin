class AppStrings {
  AppStrings._();

  // App General
  static const String appName = 'مسجدي';
  static const String salam = 'السلام عليكم';
  static const String retry = 'إعادة المحاولة';
  static const String errorOccurred = 'حدث خطأ ما، يرجى المحاولة لاحقاً';
  static const String errorNetwork =
      'تعذّر الاتصال بالخادم، يرجى التحقق من الإنترنت';
  static const String errorTimeout = 'انتهت مهلة الاتصال بالخادم';
  static const String errorServer = 'حدث خطأ في الخادم، يرجى المحاولة لاحقاً';
  static const String errorUnauthorized =
      'انتهت الجلسة، يرجى تسجيل الدخول من جديد';
  static const String errorBadRequest = 'البيانات المُرسلة غير صحيحة';
  static const String errorNotFound = 'العنصر المطلوب غير موجود';
  static const String errorNoAccessToken = 'لم يتم استلام رمز الوصول';
  static const String loading = 'جارٍ التحميل...';
  static const String viewAll = 'عرض الكل';
  static const String back = 'رجوع';

  // Onboarding
  static const String skip = 'تخطي';
  static const String next = 'التالي';
  static const String startNow = 'ابدأ الآن';

  // Login
  static const String loginScreenSubtitle =
      'سجّل الدخول لمتابعة رحلتك في دورات القرآن';
  static const String emailLabel = 'البريد الإلكتروني';
  static const String emailHint = 'example@email.com';
  static const String sendOtp = 'إرسال رمز التحقق';
  static const String emailInvalidError = 'يرجى إدخال بريد إلكتروني صحيح';
  static const String sendOtpError = 'حدث خطأ أثناء إرسال رمز التحقق';

  // OTP
  static const String otpTitle = 'تأكيد الحساب';
  static const String otpSubtitle =
      'أدخل رمز التحقق المرسل إلى بريدك الإلكتروني';
  static const String enterOtpPrompt =
      'أدخل الرمز المكون من 6 أرقام المرسل إلى';
  static const String verifyButton = 'تأكيد الرمز';
  static const String resendCode = 'إعادة إرسال الرمز';
  static const String otpNotReceived = 'لم يصلك الرمز؟';
  static const String otpInvalidError =
      'رمز التحقق غير صحيح، يرجى المحاولة مجدداً';

  // Select Child
  static const String selectChildTitle = 'اختر الابن';
  static const String selectChildSubtitle =
      'حدد الابن الذي ترغب في متابعة نشاطاته اليوم';

  // Home Screen
  static const String progress = 'التقدم';
  static const String latestAnnouncements = 'آخر الإعلانات';
  static const String noData = 'لا توجد بيانات حالياً';
  static const String surah = 'سورة';
  static const String fromAyah = 'من آية';
  static const String toAyah = 'إلى آية';

  // Recitation Screen
  static const String allStatuses = 'جميع التقييمات';

  // Courses Screen
  static const String coursesScreenTitle = 'الدورات';
  static const String activeCoursesTab = 'دوراتي الحالية';

  // Attendance Screen
  static const String attendanceScreenTitle = 'الحضور';
  static const String filterResults = 'تصفية النتائج';
  static const String attendanceAchievement = 'ملخص الحضور';
  static const String attendanceRate = 'نسبة الحضور';
  static const String attendanceLog = 'سجل الحضور';
  static const String present = 'حاضر';
  static const String absent = 'غائب';
  static const String late = 'متأخر';
  static const String noAttendanceData = 'لا يوجد سجل حضور حالياً';

  // Announcements Screen
  static const String announcementsScreenTitle = 'إعلانات المسجد';
  static const String announcementDetailsTitle = 'تفاصيل الإعلان';
  static const String pinnedAnnouncements = 'إعلانات مثبتة';
  static const String allAnnouncements = 'كل الإعلانات';
  static const String allCategories = 'جميع التصنيفات';
  static const String noAnnouncements = 'لا توجد إعلانات حالياً';

  // Profile Screen
  static const String profileScreenTitle = 'الملف الشخصي';
  static const String childrenSection = 'أبنائي';
  static const String registrationDate = 'تاريخ التسجيل';

  static const String settingsSection = 'الإعدادات';
  static const String darkMode = 'الوضع الليلي';
  static const String darkModeSubtitle = 'تفعيل المظهر الداكن للتطبيق';
  static const String logout = 'تسجيل الخروج';
  static const String logoutConfirmTitle = 'تسجيل الخروج';
  static const String logoutConfirmMessage = 'هل تريد تسجيل الخروج من الحساب؟';
  static const String cancel = 'إلغاء';
  static const String confirm = 'تأكيد';

  // Shared UI
  static const String filterCourses = 'الدورة';
  static const String filterDate = 'التاريخ';
  static const String filterStatus = 'الحالة';
  static const String allCourses = 'الكل';
  static const String statusActive = 'نشط';
  static const String statusInactive = 'غير نشط';

  // Account info card
  static const String accountInfo = 'معلومات الحساب';
  static const String parentNameLabel = 'اسم ولي الأمر';

  // Home
  static const String reciteAyahs = 'تسميع الآيات:';
  static const String latestRecitationTitle = 'التسميع الأخير';
  static const String homeworkTitle = 'الوظيفة';
  static const String ayahFromPrefix = 'من الآية';
  static const String ayahToPrefix = 'إلى الآية';
  static const String noCourses = 'لا توجد دورات حالياً';
  static const String homeFailed = 'تعذر تحميل الصفحة الرئيسية';

  // Login
  static const String otpInfoNote = 'سيصلك رمز تحقق على بريدك الإلكتروني';

  // Recitation
  static const String recitationLog = 'سجل التسميع';
  static const String chooseSurah = 'اختر السورة';
  static const String chooseDate = 'اختر التاريخ';
  static const String allOption = 'الكل';
  static const String today = 'اليوم';
  static const String gradePrefix = 'بتقدير:';
  static const String teacherNoteLabel = 'ملاحظة المعلم:';
  static const String achievementTitle = 'الإنجاز في الحفظ';
  static const String totalAyahsLabel = 'عدد الآيات';
  static const String totalPagesLabel = 'عدد الصفحات';
  static const String totalSurahsLabel = 'عدد السور';
  static const String viewSurahs = 'عرض السور';
  static const String ayahUnit = 'آية';
  static const String surahCompleted = 'مكتملة';
  static const String noSurahProgress = 'لا يوجد تقدم في السور حالياً';

  // Courses
  static const String schedulePrefix = 'التوقيت:';
  static const String enrolledLabel = 'تم التسجيل';
  static const String notEnrolledLabel = 'غير مسجل';
  static const String quranCoursesTab = 'دورات القرآن';
  static const String scientificCoursesTab = 'الدورات العلمية';

  // Attendance
  static const String presentDays = 'الحضور';
  static const String absenceDays = 'الغياب';
  static const String lateDays = 'التأخير';

  // Notes
  static const String notesTitle = 'الملاحظات';
  static const String noteFromPrefix = 'ملاحظة من:';
  static const String noNotes = 'لا توجد ملاحظات حالياً';

  // Notifications
  static const String notificationsTitle = 'الإشعارات';
  static const String noNotifications = 'لا توجد إشعارات حالياً';

  // Surah progress
  static const String savedSurahsTitle = 'السور المحفوظة';

  // Navigation
  static const String navHome = 'الرئيسية';
  static const String navRecitation = 'التسميع';
  static const String navAttendance = 'الحضور';
  static const String navAnnouncements = 'الإعلانات';
  static const String navProfile = 'الملف الشخصي';
}
