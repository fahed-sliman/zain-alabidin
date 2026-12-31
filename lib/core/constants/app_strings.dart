class AppStrings {
  AppStrings._();

  // App General
  static const String appName = 'مسجدي';
  static const String salam = 'السلام عليكم';
  static const String retry = 'إعادة المحاولة';
  static const String loading = 'جارٍ التحميل...';
  static const String errorOccurred = 'حدث خطأ ما، يرجى المحاولة لاحقاً';
  static const String errorNetwork =
      'تعذّر الاتصال بالخادم، يرجى التحقق من الإنترنت';
  static const String errorTimeout = 'انتهت مهلة الاتصال بالخادم';
  static const String noInternetTitle = 'لا يوجد اتصال بالإنترنت';
  static const String noInternetMessage =
      'تحقق من اتصالك بالشبكة ثم أعد المحاولة.';
  static const String offlineBanner = 'لا يوجد اتصال بالإنترنت';
  static const String closeApp = 'إغلاق التطبيق';
  static const String closeAppConfirmTitle = 'إغلاق التطبيق';
  static const String closeAppConfirmMessage =
      'هل تريد إغلاق التطبيق؟';
  static const String errorServer = 'حدث خطأ في الخادم، يرجى المحاولة لاحقاً';
  static const String errorUnauthorized =
      'انتهت الجلسة، يرجى تسجيل الدخول من جديد';
  static const String sessionExpired =
      'انتهت صلاحية المصادقة يرجى اعادة تسجيل الدخول';
  static const String errorBadRequest = 'البيانات المُرسلة غير صحيحة';
  static const String errorNotFound = 'العنصر المطلوب غير موجود';
  static const String errorNoAccessToken = 'لم يتم استلام رمز الوصول';
  static const String viewAll = 'عرض الكل';

  // Admin
  static const String adminAppBarTitle = 'لوحة الإدارة';
  static const String adminSectionTitle = 'لوحة التحكم';
  static const String adminHalaqat = 'الحلقات';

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
  static const String otpChangeEmail = 'تغيير البريد الإلكتروني';
  static const String otpInvalidError =
      'رمز التحقق غير صحيح، يرجى المحاولة مجدداً';
  static const String teacherAppUnavailable =
      'تطبيق المعلم غير متاح حالياً، يرجى المحاولة لاحقاً';

  // Select Child
  static const String selectChildTitle = 'اختر الابن';
  static const String selectChildSubtitle =
      'حدد الابن الذي ترغب في متابعة نشاطاته اليوم';
  static const String noChildrenTitle = 'لم يتم ايجاد ابناء';
  static const String noChildrenMessage =
      'لا توجد طلاب مرتبطين بحسابك بعد. يرجى مراجعة إدارة المسجد ثم المحاولة مجدداً';

  // Home Screen
  static const String progress = 'التقدم';
  static const String latestAnnouncements = 'آخر الإعلانات';
  static const String noData = 'لا توجد بيانات حالياً';
  static const String unknownStudent = 'طالب';
  static const String surah = 'سورة';
  static const String noRecitation = 'لا يوجد تسميع';
  static const String noHomework = 'لا يوجد وظيفة';

  // Recitation Screen
  static const String allStatuses = 'جميع التقييمات';

  // Courses Screen
  static const String coursesScreenTitle = 'الدورات';
  static const String activeCoursesTab = 'دوراتي الحالية';

  // Attendance Screen
  static const String attendanceScreenTitle = 'الحضور';
  static const String filterResults = 'تصفية النتائج';
  static const String statusLabel = 'الحالة';
  static const String dateLabel = 'التاريخ';
  static const String courseLabel = 'الدورة';
  static const String fromAyah = 'من الآية';
  static const String toAyah = 'إلى الآية';
  static const String grade = 'بتقدير';
  static const String attendanceAchievement = 'ملخص الحضور';
  static const String attendancePercentageLabel = 'نسبة الحضور';
  static const String attendanceRate = 'نسبة الحضور';
  static const String attendanceLog = 'سجل الحضور';
  static const String present = 'حاضر';
  static const String absent = 'غائب';
  static const String late = 'متأخر';
  static const String noAttendanceData = 'لا يوجد سجل حضور حالياً';

  // Announcements Screen
  static const String announcementsScreenTitle = 'إعلانات المسجد';
  static const String announcementDetailsTitle = 'تفاصيل الإعلان';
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

  // Date picker
  static const String datePickerPrevMonth = 'الشهر السابق';
  static const String datePickerNextMonth = 'الشهر التالي';
  static const String datePickerPrevYear = 'السنة السابقة';
  static const String datePickerNextYear = 'السنة التالية';
  static const List<String> monthNames = <String>[
    'يناير',
    'فبراير',
    'مارس',
    'أبريل',
    'مايو',
    'يونيو',
    'يوليو',
    'أغسطس',
    'سبتمبر',
    'أكتوبر',
    'نوفمبر',
    'ديسمبر',
  ];
  static const List<String> weekdayNames = <String>[
    'أحد',
    'إثنين',
    'ثلاثاء',
    'أربعاء',
    'خميس',
    'جمعة',
    'سبت',
  ];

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
  static const String presentStatus = 'حاضر';
  static const String absentStatus = 'غائب';
  static const String lateStatus = 'متأخر';

  // Notes
  static const String notesTitle = 'الملاحظات';
  static const String noteFromPrefix = 'ملاحظة من:';
  static const String noNotes = 'لا توجد ملاحظات حالياً';

  // Notifications
  static const String notificationsTitle = 'الإشعارات';
  static const String noNotifications = 'لا توجد إشعارات حالياً';

  // Notifications / FCM
  static const String notificationPermissionTitle = 'السماح بالإشعارات';
  static const String notificationPermissionBody =
      'نستخدم الإشعارات لإبلاغك بإعلانات المسجد والتحديثات المهمة. يمكنك تفعيلها الآن لتصلك الرسائل في وقتها.';
  static const String notificationPermissionAllow = 'السماح';
  static const String notificationPermissionLater = 'لاحقاً';
  static const String notificationOpenSettings = 'فتح الإعدادات';

  // Media picker
  static const String imagePickerRationaleTitle = 'اختيار صورة';
  static const String imagePickerRationaleBody =
      'سيتم فتح معرض الصور لاختيار صورة. لا نطلب صلاحية الوصول للصور، وسيتم استخدام الصورة التي تختارها فقط.';
  static const String imagePickerChoose = 'اختيار من المعرض';
  static const String imagePickerChange = 'تغيير الصورة';
  static const String imagePickerRemove = 'إزالة';
  static const String imageTooLarge =
      'حجم الصورة كبير جداً (الحد الأقصى 5 ميجابايت).';
  static const String attachmentTooLarge =
      'حجم المرفق كبير جداً (الحد الأقصى 5 ميجابايت).';
  static const String pickImageError = 'تعذر اختيار الصورة، حاول مرة أخرى.';

  // Surah progress
  static const String savedSurahsTitle = 'السور المحفوظة';

  // Navigation
  static const String navHome = 'الرئيسية';
  static const String navRecitation = 'التسميع';
  static const String navAttendance = 'الحضور';
  static const String navAnnouncements = 'الإعلانات';
  static const String navProfile = 'الملف الشخصي';

  // Admin
  static const String adminTitle = 'مسجدي - الإدارة';
  static const String adminCoursesTitle = 'إدارة الدورات';
  static const String adminStudentsTitle = 'إدارة الطلاب';
  static const String adminTeachersTitle = 'إدارة الأساتذة';
  static const String adminSupervisorsTitle = 'إدارة المشرفين';
  static const String adminAnnouncementsTitle = 'الإعلانات';
  static const String adminSettingsTitle = 'إعدادات الإدارة';
  static const String adminAbout = 'عن التطبيق';
  static const String adminAboutSubtitle = 'لوحة إدارة المسجد';
  static const String adminAdd = 'إضافة';
  static const String adminComingSoon =
      'ستتوفر الإضافة بعد ربط الواجهة البرمجية';
  static const String adminPinned = 'مثبت';
  static const String adminSearchCourses = 'ابحث عن دورة...';
  static const String adminSearchStudents = 'ابحث عن طالب...';
  static const String adminSearchTeachers = 'ابحث عن أستاذ...';
  static const String adminSearchSupervisors = 'ابحث عن مشرف...';
  static const String adminSearchAnnouncements = 'ابحث في الإعلانات...';
  static const String adminNoCourses = 'لا توجد دورات حالياً';
  static const String adminNoStudents = 'لا يوجد طلاب حالياً';
  static const String adminNoTeachers = 'لا يوجد أساتذة حالياً';
  static const String adminNoSupervisors = 'لا يوجد مشرفون حالياً';
  static const String adminNoAnnouncements = 'لا توجد إعلانات حالياً';
  static const String adminNoResults = 'لا توجد نتائج مطابقة';
  static const String adminTeacherLabel = 'المعلم:';
  static const String adminScheduleLabel = 'التوقيت:';
  static const String adminGuardianLabel = 'ولي الأمر:';
  static const String adminPhoneLabel = 'الهاتف:';
  static const String adminLevelLabel = 'المستوى:';
  static const String adminSpecialtyLabel = 'التخصص:';
  static const String adminEmailLabel = 'البريد:';
  static const String adminRoleLabel = 'الدور:';
  static const String adminNameLabel = 'المدير';
  static const String adminJoinedLabel = 'تاريخ الانضمام:';
  static const String adminStudentsSuffix = 'طالب';
  static const String adminCoursesSuffix = 'دورة';
  static const String adminCourseQuranTab = 'دورات القرآن';
  static const String adminCourseScientificTab = 'الدورات العلمية';

  // Admin Actions
  static const String adminActionView = 'عرض';
  static const String adminActionEdit = 'تعديل';
  static const String adminActionDelete = 'حذف';
  static const String adminConfirmDelete = 'هل أنت متأكد من الحذف؟';
  static const String adminActionCancel = 'إلغاء';

  static const String adminActionSave = 'حفظ';
  static const String adminActionPublish = 'نشر';
  static const String adminDeleteConfirmTitle = 'تأكيد الحذف';
  static const String adminDeleteConfirmMessage =
      'هل أنت متأكد من رغبتك في الحذف؟ لا يمكن التراجع عن هذا الإجراء.';

  // Admin Courses & Halaqat
  static const String adminCreateCourse = 'إنشاء دورة';
  static const String adminEditCourse = 'تعديل دورة';
  static const String adminCourseInfo = 'معلومات الدورة';
  static const String adminCourseType = 'نوع الدورة';
  static const String adminCourseQuran = 'دورة قرآن';
  static const String adminCourseScientific = 'دورة علمية';
  static const String adminCourseName = 'اسم الدورة';
  static const String adminCourseNameRequired = 'يرجى إدخال اسم الدورة';
  static const String adminMissingId =
      'لا يمكن إتمام هذا الإجراء لغياب المعرّف';
  static const String adminCourseDesc = 'وصف الدورة';
  static const String adminCourseDays = 'أيام الدورة';
  static const String adminHalaqatTitle = 'الحلقات';
  static const String adminCreateHalaqah = 'إنشاء حلقة';
  static const String adminEditHalaqah = 'تعديل حلقة';
  static const String adminHalaqahInfo = 'معلومات الحلقة';
  static const String adminHalaqahName = 'اسم الحلقة';
  static const String adminHalaqahNameHint = 'أدخل اسم الحلقة';
  static const String adminHalaqahNameRequired = 'يرجى إدخال اسم الحلقة';
  static const String adminHalaqahTeacherRequired = 'يرجى اختيار الأستاذ';
  static const String adminMissingCourseId = 'معرّف الدورة غير متاح';
  static const String adminHalaqahTeacher = 'الأستاذ:';
  static const String adminHalaqahStudentsCount = 'عدد الطلاب:';
  static const String adminHalaqahManage = 'إدارة الحلقة';
  static const String adminHalaqatLoadError = 'تعذر تحميل الحلقات';
  static const String adminHalaqatEmpty = 'لا توجد حلقات مسجلة في هذه الدورة';
  static const String adminSavedSuccess = 'تم الحفظ بنجاح';
  static const String adminDeletedSuccess = 'تم الحذف بنجاح';

  // Admin Students
  static const String adminRegisterStudent = 'تسجيل طالب';
  static const String adminEditStudent = 'تعديل طالب';
  static const String adminStudentInfo = 'معلومات الطالب';
  static const String adminStudentFullName = 'الاسم الكامل';
  static const String adminStudentBirthDate = 'تاريخ الميلاد';
  static const String adminStudentPhoto = 'صورة الطالب';
  static const String adminUploadPhotoPrompt = 'اضغط لتحميل صورة';
  static const String adminGuardianInfo = 'معلومات ولي الأمر';
  static const String adminGuardianName = 'اسم ولي الأمر';
  static const String adminStudentDetails = 'بيانات الطالب';
  static const String adminStudentCoursesAndHalaqat = 'الحلقات والدورات';
  static const String adminCoursesAndHalaqatTitle = 'الدورات والحلقات';
  static const String adminCoursesAndHalaqatSubtitle =
      'تسجيل الطالب في الحلقات القرآنية والعلمية';
  static const String adminQuranCirclesLabel = 'حلقات القرآن';
  static const String adminScientificCirclesLabel = 'الحلقات العلمية';
  static const String adminAddAnotherQuranCircle = 'إضافة حلقة قرآنية أخرى';
  static const String adminAddAnotherScientificCircle = 'إضافة حلقة علمية أخرى';
  static const String adminNoQuranCircles = 'لا توجد حلقات قرآنية مسجلة';
  static const String adminNoScientificCircles = 'لا توجد حلقات علمية مسجلة';
  static const String adminSelectQuranCircle = 'اختر حلقة قرآنية';
  static const String adminSelectScientificCircle = 'اختر حلقة علمية';
  static const String adminNoAvailableCircles = 'لا توجد حلقات متاحة حالياً';
  static const String adminNoHalaqat = 'لا توجد حلقات';
  static const String adminCourseFilterLabel = 'الدورة';
  static const String adminCirclesLoadError = 'تعذر تحميل الحلقات';
  static const String adminRemoveCircle = 'إزالة الحلقة';
  static const String adminSelectedCirclesCount = 'عدد الحلقات المختارة';
  static const String adminStudentAttendanceLog = 'سجل الحضور والغياب';
  static const String adminStudentRecitationLog = 'سجل الحفظ والتسميع';
  static const String adminStudentSavedSurahs = 'السورة المحفوظة';

  // Admin Teachers & Supervisors
  static const String adminTeacherDetails = 'بيانات الأستاذ';
  static const String adminEditTeacher = 'تعديل بيانات الأستاذ';
  static const String adminAddTeacherTitle = 'إضافة أستاذ';
  static const String adminTeacherInfo = 'معلومات الأستاذ';
  static const String adminTeacherRoleSubtitle = 'أستاذ • جامع زين العابدين';
  static const String adminTeacherAccountInfo = 'معلومات الحساب';
  static const String adminRegistrationDate = 'تاريخ التسجيل';
  static const String adminAssignedHalaqat = 'الحلقات المسندة';
  static const String adminNoAssignedHalaqat =
      'لا توجد حلقات مسندة لهذا الأستاذ';
  static const String adminAssignHalaqat = 'إسناد الحلقات';
  static const String adminAssignHalaqatSubtitle =
      'إدارة الحلقات القرآنية والعلمية المخصصة للأستاذ';
  static const String adminSaveEdits = 'حفظ التعديلات';
  static const String adminTeacherNameRequired = 'يرجى إدخال اسم الأستاذ';
  static const String adminTeacherEmailRequired =
      'يرجى إدخال البريد الإلكتروني';
  static const String adminTeacherNameLabel = 'اسم الأستاذ';
  static const String adminCircleIdsLabel = 'معرفات الحلقات';
  static const String adminCircleIdsHint = 'أرقام الحلقات مفصولة بفاصلة';
  static const String adminInvalidCircleIds = 'معرفات الحلقات غير صالحة';
  static const String adminAccountContactInfo = 'معلومات الحساب والتواصل';
  static const String adminAddTeacher = 'إضافة أستاذ';
  static const String adminAllTeachers = 'جميع الأساتذة';
  static const String adminSupervisorDetails = 'بيانات المشرف';
  static const String adminEditSupervisor = 'تعديل بيانات المشرف';
  static const String adminSupervisorNameLabel = 'اسم المشرف';
  static const String adminSupervisorNameRequired = 'يرجى إدخال اسم المشرف';
  static const String adminAddSupervisor = 'إضافة مشرف';
  static const String adminAllSupervisors = 'جميع المشرفين';
  static const String adminStudentNameRequired = 'يرجى إدخال اسم الطالب';
  static const String adminInvalidDate = 'تاريخ الميلاد غير صالح';
  static const String adminSelectBirthDate = 'اختر تاريخ الميلاد';
  static const String adminNoChanges = 'لم يتم إجراء أي تغييرات';

  // Admin Announcements
  static const String adminCreateAnnouncement = 'إضافة إعلان';
  static const String adminEditAnnouncement = 'تعديل الإعلان';
  static const String adminAnnouncementDetails = 'تفاصيل الإعلان';
  static const String adminAnnouncementTitleRequired =
      'يرجى إدخال عنوان الإعلان';
  static const String adminAnnouncementPublished = 'تم نشر الإعلان بنجاح';
  static const String adminAnnouncementTitle = 'العنوان';
  static const String adminAnnouncementContent = 'المحتوى';
  static const String adminAnnouncementAudience = 'الجمهور';
  static const String adminAnnouncementAudienceAll = 'الكل';
  static const String adminAnnouncementAudienceStudents = 'الطلاب فقط';
  static const String adminAnnouncementAudienceParents = 'أولياء الأمور';
  static const String adminAnnouncementAudienceTeachers = 'المعلمون';
  static const String adminAnnouncementAudienceAdmins = 'الإدارة';
  static const String adminAnnouncementImage = 'صورة للإعلان';

  // Admin Sessions
  static const String adminSessionsTitle = 'إدارة الجلسات';
  static const String adminPreviousSessions = 'الجلسات السابقة';
  static const String adminSessionDate = 'جلسة بتاريخ';
  static const String adminSessionStartTime = 'وقت البدء';
  static const String adminSessionEndTime = 'وقت الانتهاء';
  static const String adminSessionDefaultStartTime = '16:00';
  static const String adminSessionDefaultEndTime = '17:00';
  static const String adminSessionNotes = 'ملاحظات :';
  static const String adminSessionCircleInfo = 'معلومات الحلقة';
  static const String adminSessionDetails = 'بيانات الجلسة';
  static const String adminSessionStartTimeRequired = 'يرجى إدخال وقت البدء';
  static const String adminSessionEndTimeRequired = 'يرجى إدخال وقت الانتهاء';
  static const String adminSessionInvalidTimeOrder =
      'وقت الانتهاء يجب أن يكون بعد وقت البدء';
  static const String adminSessionRecitation = 'التسميع';
  static const String adminSessionAttendance = 'الحضور';
  static const String adminNoSessions = 'لا توجد جلسات مسجلة';
  static const String adminViewSessions = 'عرض الجلسات';
  static const String adminSessionsCount = 'عدد الجلسات';

  // Admin View Attendance (per session)
  static const String adminViewAttendance = 'عرض الحضور';

  // Admin View Recitation (per session)
  static const String adminViewRecitation = 'عرض التسميع';
  static const String adminFromAyah = 'من الآية';
  static const String adminToAyah = 'إلى الآية';
  static const String adminGrade = 'الدرجة';
  static const String adminHomework = 'الوظيفة :';
  static const String adminFromSurah = 'من سورة';
  static const String adminNoRecitationData = 'لا توجد بيانات تسميع';

  // Admin Record Note
  static const String adminRecordNote = 'تسجيل ملاحظة';
  static const String adminNoteGuardianLabel = 'ولي أمر الطالب :';
  static const String adminNoteAuthorLabel = 'أضيف من : :';
  static const String adminNoteUnknownAuthor = 'غير معروف';
  static const String adminNoteHint = 'أضف ملاحظة لولي الأمر هنا . . .';
  static const String adminNotePlaceholder = 'اكتب ملاحظة لولي الأمر...';
  static const String adminSaveNote = 'حفظ الملاحظة';
  static const String adminPreviousNotes = 'الملاحظات السابقة';
  static const String adminNoteCharCount = '/500';
  static const String adminNoNotes = 'لا توجد ملاحظات سابقة';

  // Admin Halaqah manage (Figma)
  static const String adminStudentsLabel = 'الطلاب';

  // Teacher App (Figma second row)
  static const String teacherQuranHalaqat = 'حلقات القرآن';
  static const String teacherScientificHalaqat = 'الحلقات العلمية';
  static const String teacherActiveStatus = 'نشط';
  static const String adminTeacherCircleRemovalBlocked =
      'لا يمكن إزالة حلقة مسندة للمعلم دون تعيين معلم بديل. يرجى تغيير معلم الحلقة من شاشة الحلقة.';
  static const String teacherPreviousCourseStatus = 'دورة سابقة';
  static const String teacherStudentsCountLabel = 'عدد الطلاب  :';
  static const String teacherTimingLabel = 'التوقيت :';
  static const String teacherViewAction = 'عرض';
  static const String teacherNoHalaqat = 'لا توجد حلقات مسندة حالياً';
  static const String teacherCreateSession = 'إنشاء جلسة';
  static const String teacherEditSession = 'تعديل الجلسة';
  static const String teacherSaveSession = 'حفظ الجلسة';
  static const String teacherSaveEdits = 'حفظ التعديلات';
  static const String teacherExtraNotesHint = 'أضف أي ملاحظات إضافية هنا ...';
  static const String teacherNotesLabel = 'ملاحظات';
  static const String teacherInvalidTimeRange =
      'وقت نهاية الجلسة يجب أن يكون بعد وقت البداية';
  static const String teacherRecitedLabel = 'تم التسميع';
  static const String teacherRecordAttendance = 'تسجيل الحضور';
  static const String teacherSaveAttendance = 'حفظ الحضور';
  static const String teacherPresent = 'حاضر';
  static const String teacherAbsent = 'غائب';
  static const String teacherLate = 'متأخر';
  static const String teacherRecordRecitation = 'تسجيل التسميع';
  static const String teacherSaveRecitation = 'حفظ التسميع';
  static const String teacherGradeRangeLabel = '$adminGrade (0-10)';
  static const String stepDecreaseLabel = 'إنقاص';
  static const String stepIncreaseLabel = 'زيادة';
  static const String teacherRoleLabel = 'الأستاذ';
  static const String teacherSavedSuccess = 'تم الحفظ بنجاح';
  static const String teacherRecitationSaveError =
      'تعذر حفظ التسميع، يرجى المحاولة لاحقاً';
  static const String teacherDeleteSessionConfirm =
      'هل أنت متأكد من حذف هذه الجلسة؟';
  static const String teacherGoToAnnouncements = 'الانتقال إلى الإعلانات';
  static const String teacherViewCourse = 'عرض الدورة';
  static const String enterAsTeacher = 'الدخول كأستاذ';
  static const String loadMore = 'عرض المزيد';
}
