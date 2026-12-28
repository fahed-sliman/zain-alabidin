import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../core/services/auth_service.dart';
import '../core/services/storage_service.dart';
import '../core/services/admin_cache_service.dart';
import '../cubits/admin/admin_courses_cubit.dart';
import '../cubits/admin/admin_list_cubit.dart';
import '../cubits/admin/admin_navigation_cubit.dart';
import '../cubits/admin/admin_settings_cubit.dart';
import '../cubits/announcements/announcements_cubit.dart';
import '../cubits/attendance/attendance_cubit.dart';
import '../cubits/courses/courses_cubit.dart';
import '../cubits/home/home_cubit.dart';
import '../cubits/navigation/navigation_cubit.dart';
import '../cubits/notifications/notifications_cubit.dart';
import '../cubits/profile/profile_cubit.dart';
import '../cubits/recitation/recitation_cubit.dart';
import '../cubits/teacher/teacher_home_cubit.dart';
import '../cubits/teacher/teacher_navigation_cubit.dart';
import '../cubits/teacher/teacher_profile_cubit.dart';
import '../data/repositories/admin/admin_announcements_repository.dart';
import '../data/repositories/admin/admin_courses_repository.dart';
import '../data/repositories/admin/admin_students_repository.dart';
import '../data/repositories/admin/admin_supervisors_repository.dart';
import '../data/repositories/admin/admin_teachers_repository.dart';
import '../data/repositories/announcements_repository.dart';
import '../data/repositories/attendance_repository.dart';
import '../data/repositories/courses_repository.dart';
import '../data/repositories/dashboard_repository.dart';
import '../data/repositories/notifications_repository.dart';
import '../data/repositories/recitation_repository.dart';
import '../data/repositories/student_repository.dart';
import '../data/repositories/teacher/teacher_repository.dart';
import '../data/repositories/auth_repository.dart';
import '../data/repositories/users_repository.dart';
import '../models/admin/admin_announcement.dart';
import '../models/admin/admin_student.dart';
import '../models/admin/admin_supervisor.dart';
import '../models/admin/admin_teacher.dart';
import '../models/admin/admin_course.dart';
import '../views/admin/announcements/create_announcement_screen.dart';
import '../views/admin/courses/create_course_screen.dart';
import '../views/admin/notifications/admin_notifications_screen.dart';
import '../views/admin/students/register_student_screen.dart';
import '../views/admin/admin_gate.dart';
import '../views/admin/main_wrapper/admin_main_wrapper_screen.dart';
import '../views/admin/settings/admin_settings_screen.dart';
import '../views/courses/courses_screen.dart';
import '../views/login/login_screen.dart';
import '../views/main_wrapper/main_wrapper_screen.dart';
import '../views/notifications/notifications_screen.dart';
import '../views/onboarding/onboarding_screen.dart';
import '../views/otp/otp_verification_screen.dart';
import '../views/select_child/select_child_screen.dart';
import '../views/surah_saved/surah_list_screen.dart';
import '../views/teacher/main_wrapper/teacher_main_wrapper_screen.dart';
import '../views/teacher/teacher_gate.dart';
import '../views/attendance/attendance_screen.dart';
import '../views/notes/notes_screen.dart';
import 'injection.dart';

/// Route names — the single source of truth for `Navigator` calls.
abstract final class AppRoutes {
  static const String onboarding = '/onboarding';
  static const String login = '/login';
  static const String otpVerification = '/otp-verification';
  static const String selectChild = '/select_child';
  static const String home = '/home';
  static const String mainWrapper = '/home';
  static const String teacher = '/teacher';
  static const String admin = '/admin';
  static const String adminSettings = '/admin/settings';
  static const String adminNotifications = '/admin/notifications';
  static const String adminCreateCourse = '/admin/courses/create';
  static const String adminRegisterStudent = '/admin/students/register';
  static const String adminCreateAnnouncement = '/admin/announcements/create';
  static const String courses = '/courses';
  static const String surahList = '/surah-list';
  static const String notifications = '/notifications';
  static const String notes = '/notes';
  static const String attendance = '/attendance';
}

/// Global navigator key so non-UI layers (e.g. the `401` handler) can navigate.
final GlobalKey<NavigatorState> appNavigatorKey = GlobalKey<NavigatorState>();

/// The `MaterialApp.routes` table.
abstract final class AppRouter {
  static Map<String, WidgetBuilder> get routes => {
    AppRoutes.onboarding: (_) => const OnboardingScreen(),
    AppRoutes.login: (context) {
      final arguments = ModalRoute.of(context)?.settings.arguments;
      final message = arguments is String
          ? arguments
          : arguments is Map
          ? arguments['message']?.toString()
          : null;
      return LoginScreen(sessionExpiredMessage: message);
    },
    AppRoutes.otpVerification: (context) {
      final args = ModalRoute.of(context)?.settings.arguments;
      final email = args is String
          ? args
          : args is Map
          ? (args['email'] ?? '').toString()
          : '';
      final resendAfterSeconds = args is Map
          ? int.tryParse((args['resendAfterSeconds'] ?? '').toString())
          : null;
      final role = args is Map
          ? (args['role'] ?? args['userRole'] ?? '').toString()
          : '';
      return OtpVerificationScreen(
        email: email,
        resendAfterSeconds: resendAfterSeconds,
        role: role,
      );
    },
    AppRoutes.selectChild: (_) => const SelectChildScreen(),
    AppRoutes.home: (_) => _home(),
    AppRoutes.teacher: (_) => _teacher(),
    AppRoutes.admin: (_) => _admin(),
    AppRoutes.adminSettings: (_) => _adminSettings(),
    AppRoutes.adminNotifications: (_) =>
        const AdminGate(child: AdminNotificationsScreen()),
    AppRoutes.adminCreateCourse: (_) =>
        const AdminGate(child: AdminCreateCourseScreen()),
    AppRoutes.adminRegisterStudent: (_) =>
        const AdminGate(child: AdminRegisterStudentScreen()),
    AppRoutes.adminCreateAnnouncement: (_) =>
        const AdminGate(child: AdminCreateAnnouncementScreen()),
    AppRoutes.courses: (_) => BlocProvider(
      create: (_) =>
          CoursesCubit(coursesRepository: getIt<CoursesRepository>()),
      child: const CoursesScreen(),
    ),
    AppRoutes.surahList: (_) => const SurahListScreen(),
    AppRoutes.notifications: (_) => const NotificationsScreen(),
    AppRoutes.notes: (_) => const NotesScreen(),
    AppRoutes.attendance: (_) => BlocProvider(
      create: (_) => AttendanceCubit(
        attendanceRepository: getIt<AttendanceRepository>(),
        coursesRepository: getIt<CoursesRepository>(),
      )..initialize(),
      child: const AttendanceScreen(),
    ),
  };

  static Widget _home() {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => NavigationCubit()),
        BlocProvider(
          create: (_) => HomeCubit(
            dashboardRepository: getIt<DashboardRepository>(),
            storageService: getIt<StorageService>(),
            authService: getIt<AuthService>(),
          )..loadDashboard(),
        ),
        BlocProvider(
          create: (_) => RecitationCubit(
            recitationRepository: getIt<RecitationRepository>(),
            coursesRepository: getIt<CoursesRepository>(),
          ),
        ),
        BlocProvider(
          create: (_) => NotificationsCubit(
            notificationsRepository: getIt<NotificationsRepository>(),
          )..fetchNotifications(),
        ),
        BlocProvider(
          create: (_) => AttendanceCubit(
            attendanceRepository: getIt<AttendanceRepository>(),
            coursesRepository: getIt<CoursesRepository>(),
          )..initialize(),
        ),
        BlocProvider(
          create: (_) => AnnouncementsCubit(
            announcementsRepository: getIt<AnnouncementsRepository>(),
          )..fetchAnnouncements(),
        ),
        BlocProvider(
          create: (_) => ProfileCubit(
            studentRepository: getIt<StudentRepository>(),
            storageService: getIt<StorageService>(),
            authService: getIt<AuthService>(),
            authRepository: getIt<AuthRepository>(),
          ),
        ),
      ],
      child: const MainWrapperScreen(),
    );
  }

  static Widget _admin() {
    return AdminGate(
      child: MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => AdminNavigationCubit()),
          BlocProvider(
            create: (_) => AdminCoursesCubit(
              repository: getIt<AdminCoursesRepository>(),
              readCache: () async {
                final cache = getIt<AdminCacheService>();
                final cached = await cache.readMapList('admin_courses');
                if (cached == null) return null;
                return cached.map(AdminCourse.fromJson).toList();
              },
              writeCache: (items) async {
                final cache = getIt<AdminCacheService>();
                await cache.writeJson('admin_courses', items.map((e) => e.toJson()).toList());
              },
            ),
          ),
          BlocProvider(
            create: (_) => AdminListCubit<AdminStudent>(
              fetch: () => getIt<AdminStudentsRepository>().fetchStudents(),
              fetchFiltered: ({courseId, circleId}) =>
                  getIt<AdminStudentsRepository>().fetchStudents(
                courseId: courseId,
                circleId: circleId,
              ),
              readCache: ({courseId, circleId}) async {
                final cache = getIt<AdminCacheService>();
                final key = 'admin_students_${courseId ?? 'all'}_${circleId ?? 'all'}';
                final cached = await cache.readMapList(key);
                if (cached == null) return null;
                return cached.map(AdminStudent.fromJson).toList();
              },
              writeCache: (items, {courseId, circleId}) async {
                final cache = getIt<AdminCacheService>();
                final key = 'admin_students_${courseId ?? 'all'}_${circleId ?? 'all'}';
                await cache.writeJson(key, items.map((e) => e.toJson()).toList());
              },
              matches: (student, query) =>
                  student.name.toLowerCase().contains(query) ||
                  student.guardianName.toLowerCase().contains(query) ||
                  student.phone.toLowerCase().contains(query) ||
                  student.level.toLowerCase().contains(query),
            ),
          ),
          BlocProvider(
            create: (_) => AdminListCubit<AdminTeacher>(
              fetch: () => getIt<AdminTeachersRepository>().fetchTeachers(),
              readCache: ({courseId, circleId}) async {
                final cache = getIt<AdminCacheService>();
                final cached = await cache.readMapList('admin_teachers');
                if (cached == null) return null;
                return cached.map(AdminTeacher.fromJson).toList();
              },
              writeCache: (items, {courseId, circleId}) async {
                final cache = getIt<AdminCacheService>();
                await cache.writeJson('admin_teachers', items.map((e) => e.toJson()).toList());
              },
              matches: (teacher, query) =>
                  teacher.name.toLowerCase().contains(query) ||
                  teacher.email.toLowerCase().contains(query) ||
                  teacher.specialty.toLowerCase().contains(query),
            ),
          ),
          BlocProvider(
            create: (_) => AdminListCubit<AdminSupervisor>(
              fetch: () =>
                  getIt<AdminSupervisorsRepository>().fetchSupervisors(),
              readCache: ({courseId, circleId}) async {
                final cache = getIt<AdminCacheService>();
                final cached = await cache.readMapList('admin_supervisors');
                if (cached == null) return null;
                return cached.map(AdminSupervisor.fromJson).toList();
              },
              writeCache: (items, {courseId, circleId}) async {
                final cache = getIt<AdminCacheService>();
                await cache.writeJson('admin_supervisors', items.map((e) => e.toJson()).toList());
              },
              matches: (supervisor, query) =>
                  supervisor.name.toLowerCase().contains(query) ||
                  supervisor.email.toLowerCase().contains(query) ||
                  supervisor.role.toLowerCase().contains(query),
            ),
          ),
          BlocProvider(
            create: (_) => AdminListCubit<AdminAnnouncement>(
              fetch: () =>
                  getIt<AdminAnnouncementsRepository>().fetchAnnouncements(),
              readCache: ({courseId, circleId}) async {
                final cache = getIt<AdminCacheService>();
                final cached = await cache.readMapList('admin_announcements');
                if (cached == null) return null;
                return cached.map(AdminAnnouncement.fromJson).toList();
              },
              writeCache: (items, {courseId, circleId}) async {
                final cache = getIt<AdminCacheService>();
                await cache.writeJson('admin_announcements', items.map((e) => e.toJson()).toList());
              },
              matches: (announcement, query) =>
                  announcement.title.toLowerCase().contains(query) ||
                  announcement.content.toLowerCase().contains(query) ||
                  announcement.category.toLowerCase().contains(query),
            ),
          ),
        ],
        child: const AdminMainWrapperScreen(),
      ),
    );
  }

  static Widget _adminSettings() {
    return BlocProvider(
      create: (_) => AdminSettingsCubit(
        authService: getIt<AuthService>(),
        storageService: getIt<StorageService>(),
        usersRepository: getIt<UsersRepository>(),
        authRepository: getIt<AuthRepository>(),
      )..loadProfile(),
      child: const AdminSettingsScreen(),
    );
  }

  static Widget _teacher() {
    return TeacherGate(
      child: MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => TeacherNavigationCubit()),
          BlocProvider(
            create: (_) => TeacherHomeCubit(
              repository: getIt<TeacherRepository>(),
              storageService: getIt<StorageService>(),
            )..load(),
          ),
          BlocProvider(
            create: (_) => TeacherProfileCubit(
              repository: getIt<TeacherRepository>(),
              authService: getIt<AuthService>(),
              storageService: getIt<StorageService>(),
              authRepository: getIt<AuthRepository>(),
            )..load(),
          ),
        ],
        child: const TeacherMainWrapperScreen(),
      ),
    );
  }
}
