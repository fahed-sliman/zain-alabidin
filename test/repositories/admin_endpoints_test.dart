import 'package:flutter_test/flutter_test.dart';
import 'package:my_masjid/core/network/api_client.dart';
import 'package:my_masjid/data/repositories/admin/admin_announcements_repository.dart';
import 'package:my_masjid/data/repositories/admin/admin_read_repository.dart';
import 'package:my_masjid/data/repositories/admin/admin_sessions_repository.dart';
import 'package:my_masjid/data/repositories/admin/admin_students_repository.dart';
import 'package:my_masjid/data/repositories/admin/admin_supervisors_repository.dart';
import 'package:my_masjid/data/repositories/announcements_repository.dart';

import '../support/fakes.dart';

class ApiCall {
  const ApiCall(this.method, this.path, {this.query, this.data});

  final String method;
  final String path;
  final Map<String, dynamic>? query;
  final Object? data;
}

class RecordingApiClient extends ApiClient {
  RecordingApiClient() : super(authService: FakeAuthService());

  final List<ApiCall> calls = <ApiCall>[];
  dynamic response = const <dynamic>[];

  ApiCall get last => calls.last;

  @override
  Future<dynamic> get(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) async {
    calls.add(ApiCall('GET', path, query: queryParameters));
    return response;
  }

  @override
  Future<dynamic> post(
    String path, {
    Object? data,
    Duration? receiveTimeout,
  }) async {
    calls.add(ApiCall('POST', path, data: data));
    return response;
  }
}

void main() {
  late RecordingApiClient api;

  setUp(() => api = RecordingApiClient());

  test(
    'admin students uses /users/admin/students with optional filters',
    () async {
      final repo = ApiAdminStudentsRepository(api: api);

      await repo.fetchStudents();
      expect(api.last.path, '/users/admin/students');
      expect(api.last.query, isNull);

      await repo.fetchStudents(courseId: 'c1', circleId: 'h1');
      expect(api.last.path, '/users/admin/students');
      expect(api.last.query, {'courseId': 'c1', 'circleId': 'h1'});
    },
  );

  test('supervisors use the super-admin admins endpoint', () async {
    await ApiAdminSupervisorsRepository(api: api).fetchSupervisors();
    expect(api.last.path, '/users/super-admin/admins');
  });

  test('admin and parent announcements share /announcements', () async {
    await ApiAdminAnnouncementsRepository(
      announcements: ApiAnnouncementsRepository(api: api),
    ).fetchAnnouncements();
    expect(api.last.path, '/announcements');

    await ApiAnnouncementsRepository(api: api).fetchAnnouncements();
    expect(api.last.path, '/announcements');
  });

  test('admin notifications use /users/admin/notifications', () async {
    final repo = ApiAdminReadRepository(api: api);
    await repo.fetchNotifications();
    expect(api.last.path, '/users/admin/notifications');
  });

  test(
    'circles, management detail and circle students use OpenAPI paths',
    () async {
      final repo = ApiAdminReadRepository(api: api);

      api.response = <Map<String, dynamic>>[
        {'id': 'h1', 'name': 'حلقة الفجر', 'courseId': 'c1'},
      ];
      await repo.fetchHalaqat('c1');
      expect(api.last.path, '/courses/admin/c1/circles');

      api.response = <String, dynamic>{'id': 'h1', 'name': 'حلقة الفجر'};
      final detail = await repo.fetchHalaqahManagement('h1');
      expect(api.last.path, '/quran-circles/management/h1');
      expect(detail.name, 'حلقة الفجر');
      api.response = const <dynamic>[];

      await repo.fetchHalaqatStudents('h1');
      expect(api.last.path, '/users/admin/students');
      expect(api.last.query, {'circleId': 'h1'});
    },
  );

  test(
    'student attendance, recitation and surah progress use OpenAPI paths',
    () async {
      final repo = ApiAdminReadRepository(api: api);

      await repo.fetchStudentAttendance('s1');
      expect(api.last.path, '/attendance/admin/students/s1');

      await repo.fetchStudentRecitation('s1');
      expect(api.last.path, '/recitations/admin/students/s1/page');

      await repo.fetchStudentSurahProgress('s1');
      expect(api.last.path, '/recitations/admin/students/s1/surahs/progress');
    },
  );

  test('sessions, attendance and recitation use OpenAPI paths', () async {
    final repo = ApiAdminSessionsRepository(api: api);

    await repo.fetchSessions('h1');
    expect(api.last.path, '/sessions/circle/h1');

    await repo.fetchSessionAttendance('sess1');
    expect(api.last.path, '/sessions/sess1/attendance');

    await repo.fetchSessionRecitation('sess1');
    expect(api.last.path, '/recitations/session/sess1/admin');
  });

  test('notes are session scoped for both GET and POST', () async {
    final repo = ApiAdminSessionsRepository(api: api);

    await repo.fetchStudentNotes('s1', 'sess1');
    expect(api.last.method, 'GET');
    expect(api.last.path, '/parent-notes/student/s1/session/sess1');

    await repo.addStudentNote(
      studentId: 's1',
      sessionId: 'sess1',
      content: 'ملاحظة',
    );
    expect(api.last.method, 'POST');
    expect(api.last.path, '/parent-notes/student/s1/session/sess1');
    expect(api.last.data, {'note': 'ملاحظة'});
  });
}
