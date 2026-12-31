import 'package:flutter_test/flutter_test.dart';

import 'package:my_masjid/cubits/admin/admin_courses_cubit.dart';
import 'package:my_masjid/cubits/admin/admin_list_cubit.dart';
import 'package:my_masjid/cubits/announcements/announcements_cubit.dart';
import 'package:my_masjid/cubits/courses/courses_cubit.dart';
import 'package:my_masjid/cubits/notes/notes_cubit.dart';
import 'package:my_masjid/cubits/notifications/notifications_cubit.dart';
import 'package:my_masjid/models/admin/admin_course.dart';
import 'package:my_masjid/models/admin/admin_student.dart';
import 'package:my_masjid/models/announcement_model.dart';
import 'package:my_masjid/models/course_model.dart';
import 'package:my_masjid/models/notification_model.dart';
import 'package:my_masjid/models/teacher_note.dart';

import '../support/fakes.dart';

void main() {
  group('AdminListCubit paging and server search', () {
    List<AdminStudent> students(int count) => List.generate(
      count,
      (i) => AdminStudent(id: 's$i', name: 'طالب ${i + 1}'),
    );

    AdminListCubit<AdminStudent> buildCubit(
      FakeAdminStudentsRepository repository,
    ) {
      return AdminListCubit<AdminStudent>(
        fetch: () => repository.fetchStudents(),
        fetchPaged: ({
          page,
          limit,
          search,
          courseId,
          circleId,
        }) => repository.fetchStudents(
          courseId: courseId,
          circleId: circleId,
          page: page,
          limit: limit,
          search: search,
        ),
        matches: (item, query) => item.name.contains(query),
      );
    }

    test('loads >100 records across pages without losing items', () async {
      final repository = FakeAdminStudentsRepository(students: students(120));
      final cubit = buildCubit(repository);
      addTearDown(cubit.close);

      await cubit.fetchItems();
      expect(cubit.state.items.length, AdminListCubit.pageSize);
      expect(cubit.state.page, 1);
      expect(cubit.state.hasMore, isTrue);
      expect(repository.lastPage, 1);
      expect(repository.lastLimit, AdminListCubit.pageSize);

      await cubit.loadMore();
      expect(cubit.state.items.length, AdminListCubit.pageSize * 2);
      expect(cubit.state.page, 2);
      expect(cubit.state.hasMore, isTrue);

      await cubit.loadMore();
      expect(cubit.state.items.length, 120);
      expect(cubit.state.page, 3);
      expect(cubit.state.hasMore, isFalse);
      expect(cubit.state.items.map((s) => s.id).toSet().length, 120);
      expect(repository.lastPage, 3);
    });

    test('debounced search is sent to the server and resets paging', () async {
      final repository = FakeAdminStudentsRepository(students: students(120))
        ..searchMatcher = (student, query) => student.name.contains(query);
      final cubit = buildCubit(repository);
      addTearDown(cubit.close);

      await cubit.fetchItems();
      await cubit.loadMore();
      expect(cubit.state.items.length, 100);

      cubit.search('طالب 119');
      await Future<void>.delayed(const Duration(milliseconds: 450));

      expect(repository.lastSearch, 'طالب 119');
      expect(repository.lastPage, 1);
      expect(cubit.state.page, 1);
      expect(cubit.state.items.map((s) => s.name), ['طالب 119']);
      expect(cubit.state.hasMore, isFalse);
    });
  });

  test('AdminCoursesCubit pages through >100 courses', () async {
    final courses = List.generate(
      120,
      (i) => AdminCourse(id: 'c$i', name: 'دورة $i', type: 'دورة قرآن'),
    );
    final repository = FakeAdminCoursesRepository(courses: courses);
    final cubit = AdminCoursesCubit(repository: repository);
    addTearDown(cubit.close);

    await cubit.fetchCourses();
    expect(cubit.state.allCourses.length, AdminCoursesCubit.pageSize);
    expect(cubit.state.hasMore, isTrue);

    await cubit.loadMore();
    expect(cubit.state.allCourses.length, AdminCoursesCubit.pageSize * 2);

    await cubit.loadMore();
    expect(cubit.state.allCourses.length, 120);
    expect(cubit.state.hasMore, isFalse);
  });

  test('parent announcements/courses/notes/notifications page >100 rows',
      () async {
    final announcements = List.generate(
      120,
      (i) => AnnouncementModel(id: 'a$i', title: 'إعلان $i', content: 'نص'),
    );
    final announcementsCubit = AnnouncementsCubit(
      announcementsRepository:
          FakeAnnouncementsRepository(announcements: announcements),
    );
    addTearDown(announcementsCubit.close);
    await announcementsCubit.fetchAnnouncements();
    expect(announcementsCubit.state.announcements.length, 50);
    expect(announcementsCubit.state.hasMore, isTrue);
    await announcementsCubit.loadMore();
    await announcementsCubit.loadMore();
    expect(announcementsCubit.state.announcements.length, 120);
    expect(announcementsCubit.state.hasMore, isFalse);

    final courses = List.generate(
      120,
      (i) => CourseModel(id: 'c$i', name: 'دورة $i', type: 'دورة قرآن'),
    );
    final coursesCubit = CoursesCubit(
      coursesRepository: FakeCoursesRepository(courses: courses),
    );
    addTearDown(coursesCubit.close);
    await coursesCubit.fetchCourses();
    expect(coursesCubit.state.allCourses.length, 50);
    await coursesCubit.loadMore();
    await coursesCubit.loadMore();
    expect(coursesCubit.state.allCourses.length, 120);
    expect(coursesCubit.state.hasMore, isFalse);

    final notes = List.generate(
      120,
      (i) => TeacherNote(teacherName: 'أستاذ', date: '$i', content: 'ملاحظة $i'),
    );
    final notesCubit = NotesCubit(
      notesRepository: FakeNotesRepository(notes: notes),
    );
    addTearDown(notesCubit.close);
    await notesCubit.fetchNotes();
    expect(notesCubit.state.notes.length, 50);
    await notesCubit.loadMore();
    await notesCubit.loadMore();
    expect(notesCubit.state.notes.length, 120);
    expect(notesCubit.state.hasMore, isFalse);

    final notifications = List.generate(
      120,
      (i) => NotificationModel(id: 'n$i', title: 'تنبيه $i'),
    );
    final notificationsCubit = NotificationsCubit(
      notificationsRepository:
          FakeNotificationsRepository(notifications: notifications),
    );
    addTearDown(notificationsCubit.close);
    await notificationsCubit.fetchNotifications();
    expect(notificationsCubit.state.notifications.length, 50);
    await notificationsCubit.loadMore();
    await notificationsCubit.loadMore();
    expect(notificationsCubit.state.notifications.length, 120);
    expect(notificationsCubit.state.hasMore, isFalse);
  });
}
