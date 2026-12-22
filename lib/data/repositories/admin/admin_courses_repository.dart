import '../../../core/constants/app_endpoints.dart';
import '../../../core/network/api_client.dart';
import '../../../core/utils/json_reader.dart';
import '../../../models/admin/admin_course.dart';

abstract class AdminCoursesRepository {
  Future<List<AdminCourse>> fetchCourses();
}

/// Reads admin courses from a single endpoint; frontend filters by type.
class ApiAdminCoursesRepository implements AdminCoursesRepository {
  final ApiClient api;

  const ApiAdminCoursesRepository({required this.api});

  @override
  Future<List<AdminCourse>> fetchCourses() async {
    final data = await api.get(AppEndpoints.adminCourses);
    return jsonObjectList(data).map(AdminCourse.fromJson).toList();
  }
}

/// Temporary implementation until the admin API is available.
class StubAdminCoursesRepository implements AdminCoursesRepository {
  const StubAdminCoursesRepository();

  @override
  Future<List<AdminCourse>> fetchCourses() async {
    await Future<void>.delayed(const Duration(milliseconds: 350));

    return const [
      AdminCourse(
        id: 'c1',
        name: 'حلقة تحفيظ جزء عم',
        description: 'حفظ وتلاوة جزء عم مع تصحيح التلاوة.',
        type: 'quran',
        teacherName: 'أ. أحمد سالم',
        schedule: 'السبت والاثنين 5:00 م',
        studentsCount: 24,
      ),
      AdminCourse(
        id: 'c2',
        name: 'حلقة القرآن الكريم - المستوى المتقدم',
        description: 'حفظ خمسة أجزاء مع مراجعة أسبوعية.',
        type: 'quran',
        teacherName: 'أ. محمود العلي',
        schedule: 'الأحد والثلاثاء 6:30 م',
        studentsCount: 18,
      ),
      AdminCourse(
        id: 'c3',
        name: 'دورة التجويد للصغار',
        description: 'أحكام التجويد الأساسية بأسلوب مبسط.',
        type: 'quran',
        teacherName: 'أ. يوسف حسن',
        schedule: 'الجمعة 4:00 م',
        studentsCount: 31,
      ),
      AdminCourse(
        id: 'c4',
        name: 'دورة الرياضيات - الصف السادس',
        description: 'مراجعة المنهج وحل التمارين المكثفة.',
        type: 'scientific',
        teacherName: 'أ. سارة خالد',
        schedule: 'السبت 10:00 ص',
        studentsCount: 22,
      ),
      AdminCourse(
        id: 'c5',
        name: 'دورة العلوم - الصف الخامس',
        description: 'تجارب عملية ومفاهيم أساسية في العلوم.',
        type: 'scientific',
        teacherName: 'أ. رنا يوسف',
        schedule: 'الأحد 9:00 ص',
        studentsCount: 16,
      ),
      AdminCourse(
        id: 'c6',
        name: 'دورة اللغة الإنجليزية',
        description: 'مهارات القراءة والمحادثة للمرحلة الابتدائية.',
        type: 'scientific',
        teacherName: 'أ. ليلى منصور',
        schedule: 'الثلاثاء 5:30 م',
        studentsCount: 27,
        isActive: false,
      ),
    ];
  }
}
