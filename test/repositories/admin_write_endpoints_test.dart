import 'package:flutter_test/flutter_test.dart';
import 'package:my_masjid/core/network/api_client.dart';
import 'package:my_masjid/data/repositories/admin/admin_write_repository.dart';

import '../support/fakes.dart';

class WriteCall {
  const WriteCall(this.method, this.path, {this.data, this.fields, this.files});

  final String method;
  final String path;
  final Object? data;
  final Map<String, dynamic>? fields;
  final Map<String, dynamic>? files;
}

class RecordingWriteApiClient extends ApiClient {
  RecordingWriteApiClient() : super(authService: FakeAuthService());

  final List<WriteCall> calls = <WriteCall>[];
  dynamic response = <String, dynamic>{'id': 'created'};

  WriteCall get last => calls.last;

  @override
  Future<dynamic> post(
    String path, {
    Object? data,
    Duration? receiveTimeout,
  }) async {
    calls.add(WriteCall('POST', path, data: data));
    return response;
  }

  @override
  Future<dynamic> patch(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
  }) async {
    calls.add(WriteCall('PATCH', path, data: data));
    return response;
  }

  @override
  Future<dynamic> delete(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
  }) async {
    calls.add(WriteCall('DELETE', path, data: data));
    return response;
  }

  @override
  Future<dynamic> postMultipart(
    String path, {
    Map<String, dynamic>? fields,
    Map<String, dynamic>? files,
    Duration? receiveTimeout,
  }) async {
    calls.add(WriteCall('POST_MULTIPART', path, fields: fields, files: files));
    return response;
  }

  @override
  Future<dynamic> patchMultipart(
    String path, {
    Map<String, dynamic>? fields,
    Map<String, dynamic>? files,
  }) async {
    calls.add(WriteCall('PATCH_MULTIPART', path, fields: fields, files: files));
    return response;
  }
}

void main() {
  late RecordingWriteApiClient api;
  late ApiAdminWriteRepository repo;

  setUp(() {
    api = RecordingWriteApiClient();
    repo = ApiAdminWriteRepository(api: api);
  });

  test(
    'teacher create/update use the admin endpoints and id from context',
    () async {
      await repo.createTeacher(name: 'الشيخ سعيد', email: 'saeed@masjid.com');
      expect(api.last.method, 'POST');
      expect(api.last.path, '/users/admin/teachers');
      expect(api.last.data, <String, dynamic>{
        'name': 'الشيخ سعيد',
        'email': 'saeed@masjid.com',
      });

      await repo.updateTeacher(
        't1',
        name: 'الشيخ سعيد',
        email: 'saeed@masjid.com',
        circleIds: const <int>[1, 2],
      );
      expect(api.last.method, 'PATCH');
      expect(api.last.path, '/users/admin/teachers/t1');
      expect(api.last.data, <String, dynamic>{
        'name': 'الشيخ سعيد',
        'email': 'saeed@masjid.com',
        'circleIds': <int>[1, 2],
      });
      expect((api.last.data! as Map<String, dynamic>)['circleIds'], <int>[
        1,
        2,
      ]);
    },
  );

  test(
    'student update omits untouched circle lists and sends explicit empty lists',
    () async {
      await repo.updateStudent('s1', firstName: 'أحمد');

      expect(api.last.path, '/users/admin/students/s1');
      expect(api.last.fields!.containsKey('quranCircleIds'), isFalse);
      expect(api.last.fields!.containsKey('scientificCircleIds'), isFalse);

      await repo.updateStudent(
        's1',
        quranCircleIds: const <int>[],
        scientificCircleIds: const <int>[],
      );
      expect(api.last.fields!['quranCircleIds'], const <int>[]);
      expect(api.last.fields!['scientificCircleIds'], const <int>[]);
    },
  );

  test(
    'student create/update use multipart endpoints with array fields',
    () async {
      await repo.createStudent(
        name: 'أحمد السعيد',
        dateOfBirth: '2010-09-17T00:00:00.000Z',
        parentName: 'السعيد',
        email: 'parent@example.com',
      );

      expect(api.last.method, 'POST_MULTIPART');
      expect(api.last.path, '/users/admin/students');
      expect(api.last.fields, <String, dynamic>{
        'name': 'أحمد السعيد',
        'dateOfBirth': '2010-09-17T00:00:00.000Z',
        'parentName': 'السعيد',
        'email': 'parent@example.com',
      });
      expect(api.last.files, isNull);

      await repo.updateStudent(
        's1',
        parentName: 'السعيد',
        quranCircleIds: const <int>[1, 2],
        scientificCircleIds: const <int>[3],
      );

      expect(api.last.method, 'PATCH_MULTIPART');
      expect(api.last.path, '/users/admin/students/s1');
      expect(api.last.fields!['quranCircleIds'], <int>[1, 2]);
      expect(api.last.fields!['scientificCircleIds'], <int>[3]);
    },
  );

  test('multipart body JSON-encodes integer arrays for backend DTOs', () {
    final form = ApiClient.multipartBody(
      fields: <String, dynamic>{
        'quranCircleIds': <int>[1, 2],
      },
    );

    expect(
      form.fields.any((e) => e.key == 'quranCircleIds' && e.value == '[1,2]'),
      isTrue,
    );
    expect(form.files, isEmpty);
  });

  test(
    'circle create uses the route course id and unwraps returned id',
    () async {
      api.response = <String, dynamic>{
        'data': <String, dynamic>{
          'id': 'circle-1',
          'name': 'حلقة الفجر',
          'teacher': {'id': 7, 'name': 'الشيخ سعيد'},
        },
      };

      final circle = await repo.createCircle(
        courseId: 'c1',
        name: 'حلقة الفجر',
        teacherId: 7,
      );

      expect(api.last.method, 'POST');
      expect(api.last.path, '/courses/admin/c1/circles');
      expect(api.last.data, <String, dynamic>{
        'name': 'حلقة الفجر',
        'teacherId': 7,
      });
      expect(circle.id, 'circle-1');
      expect(circle.hasId, isTrue);
      expect(circle.teacherId, '7');
      expect(circle.teacherName, 'الشيخ سعيد');
    },
  );

  test('announcement audience is sent as an internal enum value', () async {
    await repo.updateAnnouncement('a1', title: 'عنوان', audience: 'parent');

    expect(api.last.method, 'PATCH');
    expect(api.last.path, '/announcements/a1');
    expect(api.last.data, <String, dynamic>{
      'title': 'عنوان',
      'audience': 'parent',
    });
  });
}
