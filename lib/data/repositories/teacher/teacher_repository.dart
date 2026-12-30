import '../../../core/constants/app_assets.dart';
import '../../../models/announcement_model.dart';
import '../../../models/notification_model.dart';
import '../../../models/teacher/teacher_attendance_record.dart';
import '../../../models/teacher/teacher_halaqah.dart';
import '../../../models/teacher/teacher_profile.dart';
import '../../../models/teacher/teacher_recitation_record.dart';
import '../../../models/teacher/teacher_session.dart';
import '../../../models/teacher/teacher_student.dart';
import '../../../models/teacher/teacher_student_note.dart';

abstract class TeacherRepository {
  Future<TeacherProfile> fetchProfile();
  Future<List<TeacherHalaqah>> fetchHalaqat();
  Future<List<TeacherStudent>> fetchHalaqahStudents(String halaqahId);
  Future<List<TeacherSession>> fetchSessions(String halaqahId);
  Future<TeacherSession> createSession({
    required String halaqahId,
    required String startTime,
    required String endTime,
    required String notes,
    required bool hasRecitation,
  });
  Future<TeacherSession> updateSession(TeacherSession session);
  Future<void> deleteSession(String sessionId);
  Future<List<TeacherAttendanceRecord>> fetchSessionAttendance(
    String sessionId,
  );
  Future<void> saveSessionAttendance(
    String sessionId,
    List<TeacherAttendanceRecord> records,
  );
  Future<List<TeacherRecitationRecord>> fetchSessionRecitation({
    required String circleId,
    required String sessionId,
  });
  Future<void> saveSessionRecitation({
    required String circleId,
    required String sessionId,
    required List<TeacherRecitationRecord> records,
  });
  Future<void> deleteRecitation(String recitationId);
  Future<List<TeacherStudentNote>> fetchStudentNotes({
    required String studentId,
    required String sessionId,
  });
  Future<TeacherStudentNote> addStudentNote({
    required String studentId,
    required String sessionId,
    required String content,
  });
  Future<List<AnnouncementModel>> fetchAnnouncements();
  Future<List<NotificationModel>> fetchNotifications();
}

class MockTeacherRepository implements TeacherRepository {
  final TeacherProfile _profile = const TeacherProfile(
    id: 'teacher-1',
    name: 'أ. حسن الحموي',
    email: 'hasan.hamwi@masjid.com',
  );

  final List<TeacherHalaqah> _halaqat = const [
    TeacherHalaqah(
      id: 'hq-1',
      name: 'حلقة سيدنا عمر بن الخطاب',
      description:
          'دورة القرآن الكريم الشتوية لسنة 2026 - 2027 لطلاب الإبتدائي والإعدادي',
      studentsCount: 10,
      sessionsCount: 7,
      schedule: 'الأحد - الثلاثاء - الخميس',
      isActive: true,
      type: TeacherHalaqahType.quran,
    ),
    TeacherHalaqah(
      id: 'hq-2',
      name: 'حلقة سيدنا أبي بكر الصديق',
      description:
          'دورة القرآن الكريم الصيفية لسنة 2026 لطلاب المرحلة الإعدادية',
      studentsCount: 12,
      sessionsCount: 14,
      schedule: 'السبت - الإثنين - الأربعاء',
      isActive: false,
      type: TeacherHalaqahType.quran,
    ),
    TeacherHalaqah(
      id: 'hs-1',
      name: 'الحلقة العامة',
      description: 'دورة الفقه الإسلامي على المذهب الشافعي لصيف 2026 لطلاب الثانوي',
      studentsCount: 40,
      sessionsCount: 6,
      schedule: 'السبت - الإثنين - الأربعاء',
      isActive: true,
      type: TeacherHalaqahType.scientific,
    ),
    TeacherHalaqah(
      id: 'hs-2',
      name: 'حلقة السيرة النبوية',
      description: 'دورة السيرة النبوية الشريفة لربيع 2026 لطلاب الإعدادي والثانوي',
      studentsCount: 25,
      sessionsCount: 10,
      schedule: 'الثلاثاء - الخميس',
      isActive: false,
      type: TeacherHalaqahType.scientific,
    ),
  ];

  final List<TeacherStudent> _students = const [
    TeacherStudent(id: 'st-1', name: 'أحمد السعيد'),
    TeacherStudent(id: 'st-2', name: 'عبد الرحمن السيد'),
    TeacherStudent(id: 'st-3', name: 'كريم الحمصي'),
    TeacherStudent(id: 'st-4', name: 'محمود العلي'),
  ];

  final List<TeacherSession> _sessions = [
    const TeacherSession(
      id: 'sess-1',
      halaqahId: 'hq-1',
      date: '2026-9-15',
      startTime: '8:00',
      endTime: '10:00',
      notes: 'تم تقليل مدة الجلسة بسبب الامتحانات',
      hasRecitation: true,
    ),
    const TeacherSession(
      id: 'sess-2',
      halaqahId: 'hq-1',
      date: '2026-9-23',
      startTime: '8:00',
      endTime: '10:00',
      notes: 'تم تقليل مدة الجلسة بسبب الامتحانات',
      hasRecitation: true,
    ),
    const TeacherSession(
      id: 'sess-3',
      halaqahId: 'hs-1',
      date: '2026-9-15',
      startTime: '8:00',
      endTime: '10:00',
      notes: 'تم تقليل مدة الجلسة بسبب الامتحانات',
      hasRecitation: false,
    ),
    const TeacherSession(
      id: 'sess-4',
      halaqahId: 'hs-1',
      date: '2026-9-20',
      startTime: '8:00',
      endTime: '10:00',
      notes: '',
      hasRecitation: false,
    ),
  ];

  final Map<String, List<TeacherAttendanceRecord>> _attendanceBySession = {};
  final Map<String, List<TeacherRecitationRecord>> _recitationBySession = {};

  final Map<String, List<TeacherStudentNote>> _notesByStudent = {
    'st-1': [
      const TeacherStudentNote(
        id: 'note-1',
        teacherName: 'أ. حسن الحموي',
        date: '17/9/2026',
        content: 'شغب مستمر في حلقة القرآن',
      ),
      const TeacherStudentNote(
        id: 'note-2',
        teacherName: 'أ. محمود الحلبي',
        date: '17/9/2026',
        content: 'تم ترشيح الطالب عند أحمد السعيد لسمع الأوقاف',
      ),
    ],
  };

  final List<AnnouncementModel> _announcements = const [
    AnnouncementModel(
      id: 'ann-1',
      title: 'بدء التسجيل في مسابقة حفظ سورة البقرة',
      content:
          'تعلن إدارة الحلقات عن انطلاق التسجيل للمسابقة السنوية الكبرى لحفظ وتجويد سورة البقرة لجميع الأعمار.',
      date: '17/9/2026',
      imageUrl: AppAssets.onboarding1,
      category: 'مسابقات',
      isPinned: true,
    ),
    AnnouncementModel(
      id: 'ann-2',
      title: 'تغيير مؤقت في مواعيد حلقة الإتقان للأسبوع القادم',
      content:
          'نحيطكم علماً بأن حلقة الأربعاء القادم ستبدأ استثناءً في تمام الساعة 5:00 مساءً نظراً لأعمال الصيانة بالمسجد.',
      date: '9/9/2026',
      imageUrl: AppAssets.mosqueLogo,
      category: 'تنبيهات',
      isPinned: false,
    ),
  ];

  final List<NotificationModel> _notifications = const [
    NotificationModel(
      id: 'notif-1',
      title: 'إعلان جديد',
      body: 'إدارة المسجد نشرت إعلاناً جديداً',
      type: 'announcement',
      createdAt: '9/9/2026',
    ),
    NotificationModel(
      id: 'notif-2',
      title: 'دورة جديدة',
      body: 'قامت إدارة المسجد بافتتاح دورة جديدة',
      type: 'course',
      createdAt: '9/9/2026',
    ),
  ];

  @override
  Future<TeacherProfile> fetchProfile() async => _profile;

  @override
  Future<List<TeacherHalaqah>> fetchHalaqat() async =>
      List<TeacherHalaqah>.from(_halaqat);

  @override
  Future<List<TeacherStudent>> fetchHalaqahStudents(String halaqahId) async =>
      List<TeacherStudent>.from(_students);

  @override
  Future<List<TeacherSession>> fetchSessions(String halaqahId) async {
    final filtered = _sessions.where((s) => s.halaqahId == halaqahId).toList();
    if (filtered.isNotEmpty) return filtered;
    final isQuran = _halaqat
        .where((h) => h.id == halaqahId)
        .any((h) => h.isQuran);
    return [
      TeacherSession(
        id: 'sess-default-$halaqahId',
        halaqahId: halaqahId,
        date: '2026-9-15',
        startTime: '8:00',
        endTime: '10:00',
        notes: 'تم تقليل مدة الجلسة بسبب الامتحانات',
        hasRecitation: isQuran,
      ),
    ];
  }

  @override
  Future<TeacherSession> createSession({
    required String halaqahId,
    required String startTime,
    required String endTime,
    required String notes,
    required bool hasRecitation,
  }) async {
    final now = DateTime.now();
    final created = TeacherSession(
      id: 'sess-${now.millisecondsSinceEpoch}',
      halaqahId: halaqahId,
      date: '${now.year}-${now.month}-${now.day}',
      startTime: startTime,
      endTime: endTime,
      notes: notes,
      hasRecitation: hasRecitation,
    );
    _sessions.insert(0, created);
    return created;
  }

  @override
  Future<TeacherSession> updateSession(TeacherSession session) async {
    final index = _sessions.indexWhere((s) => s.id == session.id);
    if (index != -1) {
      _sessions[index] = session;
    }
    return session;
  }

  @override
  Future<void> deleteSession(String sessionId) async {
    _sessions.removeWhere((s) => s.id == sessionId);
  }

  @override
  Future<List<TeacherAttendanceRecord>> fetchSessionAttendance(
    String sessionId,
  ) async {
    return _attendanceBySession.putIfAbsent(
      sessionId,
      () => [
        const TeacherAttendanceRecord(
          studentId: 'st-1',
          studentName: 'أحمد السعيد',
          isPresent: false,
        ),
        const TeacherAttendanceRecord(
          studentId: 'st-2',
          studentName: 'عبد الرحمن السيد',
          isPresent: true,
        ),
        const TeacherAttendanceRecord(
          studentId: 'st-3',
          studentName: 'كريم الحمصي',
          isPresent: false,
        ),
        const TeacherAttendanceRecord(
          studentId: 'st-4',
          studentName: 'محمود العلي',
          isPresent: false,
        ),
      ],
    );
  }

  @override
  Future<void> saveSessionAttendance(
    String sessionId,
    List<TeacherAttendanceRecord> records,
  ) async {
    _attendanceBySession[sessionId] = List<TeacherAttendanceRecord>.from(
      records,
    );
  }

  @override
  Future<List<TeacherRecitationRecord>> fetchSessionRecitation({
    required String circleId,
    required String sessionId,
  }) async {
    return _recitationBySession.putIfAbsent(
      sessionId,
      () => _students
          .map(
            (student) => TeacherRecitationRecord(
              studentId: student.id,
              studentName: student.name,
              recited: true,
            ),
          )
          .toList(),
    );
  }

  @override
  Future<void> saveSessionRecitation({
    required String circleId,
    required String sessionId,
    required List<TeacherRecitationRecord> records,
  }) async {
    final existing = _recitationBySession.putIfAbsent(
      sessionId,
      () => <TeacherRecitationRecord>[],
    );
    for (final record in records) {
      final index = existing.indexWhere(
        (r) => r.studentId == record.studentId,
      );
      if (index >= 0) {
        existing[index] = record;
      } else {
        existing.add(record);
      }
    }
  }

  @override
  Future<void> deleteRecitation(String recitationId) async {
    for (final records in _recitationBySession.values) {
      final index = records.indexWhere((r) => r.recitationId == recitationId);
      if (index >= 0) {
        records.removeAt(index);
        return;
      }
    }
  }

  @override
  Future<List<TeacherStudentNote>> fetchStudentNotes({required String studentId, required String sessionId}) async {
    return List<TeacherStudentNote>.from(
      _notesByStudent[studentId] ?? const [],
    );
  }

  @override
  Future<TeacherStudentNote> addStudentNote({
    required String studentId,
    required String sessionId,
    required String content,
  }) async {
    final now = DateTime.now();
    final note = TeacherStudentNote(
      id: 'note-${now.millisecondsSinceEpoch}',
      teacherName: _profile.name,
      date: '${now.day}/${now.month}/${now.year}',
      content: content,
    );
    final existing = _notesByStudent.putIfAbsent(studentId, () => []);
    existing.insert(0, note);
    return note;
  }

  @override
  Future<List<AnnouncementModel>> fetchAnnouncements() async =>
      List<AnnouncementModel>.from(_announcements);

  @override
  Future<List<NotificationModel>> fetchNotifications() async =>
      List<NotificationModel>.from(_notifications);
}
