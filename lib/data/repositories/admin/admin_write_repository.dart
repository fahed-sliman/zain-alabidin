import 'package:dio/dio.dart';

import '../../../core/constants/app_endpoints.dart';
import '../../../core/network/api_client.dart';
import '../../../core/utils/json_reader.dart';
import '../../../models/admin/admin_announcement.dart';
import '../../../models/admin/admin_course.dart';
import '../../../models/admin/admin_halaqah.dart';

/// All admin write operations, kept in one place so forms never talk to Dio.
///
/// IDs always come from the calling screen's trusted context (list row id,
/// route argument, or create response) — never from a name lookup.
abstract class AdminWriteRepository {
  Future<AdminCourse> createCourse({
    required String name,
    String description = '',
    required String type,
    required String scheduleType,
  });
  Future<AdminCourse> updateCourse(
    String id, {
    String? name,
    String? description,
    String? type,
    String? scheduleType,
    bool? isActive,
  });
  Future<void> deleteCourse(String id);

  Future<AdminAnnouncement> createAnnouncement({
    required String title,
    required String content,
    required String audience,
    List<String> attachmentPaths = const <String>[],
  });
  Future<AdminAnnouncement> updateAnnouncement(
    String id, {
    String? title,
    String? content,
    String? audience,
    List<String> attachmentPaths = const <String>[],
    bool clearAttachments = false,
  });
  Future<void> deleteAnnouncement(String id);

  Future<AdminHalaqah> createCircle({
    required String courseId,
    required String name,
    required String teacherName,
  });
  Future<AdminHalaqah> updateCircle(
    String id, {
    String? name,
    String? teacherName,
  });
  Future<void> deleteCircle(String id);

  Future<Map<String, dynamic>> createSupervisor({
    required String name,
    required String email,
  });
  Future<Map<String, dynamic>> updateSupervisor(
    String id, {
    String? name,
    String? email,
    bool? isActive,
  });

  Future<Map<String, dynamic>> createTeacher({
    required String name,
    required String email,
  });
  Future<Map<String, dynamic>> updateTeacher(
    String id, {
    String? name,
    String? email,
    bool? isActive,
    List<int>? circleIds,
  });

  Future<Map<String, dynamic>> createStudent({
    required String name,
    String? dateOfBirth,
    required String parentName,
    required String email,
    String? imagePath,
  });
  Future<Map<String, dynamic>> updateStudent(
    String id, {
    String? firstName,
    String? lastName,
    String? dateOfBirth,
    String? parentName,
    String? email,
    bool? isActive,
    List<int>? quranCircleIds,
    List<int>? scientificCircleIds,
    String? imagePath,
  });

  Future<void> createSession({
    required String circleId,
    required String startTime,
    required String endTime,
    String? notes,
  });
  Future<void> deleteSession(String id);
  Future<void> updateSession(
    String id, {
    String? notes,
    String? startTime,
    String? endTime,
  });

  Future<void> updateSessionAttendance(
    String sessionId, {
    required List<Map<String, dynamic>> students,
  });
}

class ApiAdminWriteRepository implements AdminWriteRepository {
  const ApiAdminWriteRepository({required this.api});

  final ApiClient api;

  static Map<String, dynamic> _trim(Map<String, dynamic> data) {
    return data..removeWhere((key, value) => value == null);
  }

  static Map<String, dynamic> _asMap(dynamic data) {
    if (data is! Map) return const <String, dynamic>{};
    final map = data.cast<String, dynamic>();
    final nested = jsonObject(map, ['data', 'result']);
    return nested.isEmpty ? map : <String, dynamic>{...nested, ...map};
  }

  static AdminCourse _course(dynamic data) =>
      AdminCourse.fromJson(_asMap(data));

  static AdminAnnouncement _announcement(dynamic data) =>
      AdminAnnouncement.fromJson(_asMap(data));

  static AdminHalaqah _circle(dynamic data) =>
      AdminHalaqah.fromJson(_asMap(data));

  @override
  Future<AdminCourse> createCourse({
    required String name,
    String description = '',
    required String type,
    required String scheduleType,
  }) async {
    final data = await api.post(
      AppEndpoints.createCourse,
      data: _trim(<String, dynamic>{
        'name': name,
        'description': description,
        'type': type,
        'scheduleType': scheduleType,
      }),
    );
    return _course(data);
  }

  @override
  Future<AdminCourse> updateCourse(
    String id, {
    String? name,
    String? description,
    String? type,
    String? scheduleType,
    bool? isActive,
  }) async {
    final data = await api.patch(
      AppEndpoints.course(id),
      data: _trim(<String, dynamic>{
        'name': name,
        'description': description,
        'type': type,
        'scheduleType': scheduleType,
        'isActive': isActive,
      }),
    );
    return _course(data);
  }

  @override
  Future<void> deleteCourse(String id) => api.delete(AppEndpoints.course(id));

  @override
  Future<AdminAnnouncement> createAnnouncement({
    required String title,
    required String content,
    required String audience,
    List<String> attachmentPaths = const <String>[],
  }) async {
    final form = FormData();
    form.fields.addAll([
      MapEntry('title', title),
      MapEntry('content', content),
      MapEntry('audience', audience),
    ]);
    for (final path in attachmentPaths) {
      if (path.trim().isEmpty) continue;
      form.files.add(
        MapEntry('attachments', await MultipartFile.fromFile(path)),
      );
    }
    final response = await api.dio.post<dynamic>(
      AppEndpoints.announcements,
      data: form,
    );
    return _announcement(response.data);
  }

  @override
  Future<AdminAnnouncement> updateAnnouncement(
    String id, {
    String? title,
    String? content,
    String? audience,
    List<String> attachmentPaths = const <String>[],
    bool clearAttachments = false,
  }) async {
    final trimmed = _trim(<String, dynamic>{
      'title': title,
      'content': content,
      'audience': audience,
    });
    final form = FormData();
    trimmed.forEach((key, value) {
      if (value != null) form.fields.add(MapEntry(key, '$value'));
    });
    for (final path in attachmentPaths) {
      if (path.trim().isEmpty) continue;
      form.files.add(
        MapEntry('attachments', await MultipartFile.fromFile(path)),
      );
    }
    if (form.files.isEmpty && clearAttachments) {
      trimmed['clearAttachments'] = true;
    }
    final data = form.files.isEmpty
        ? await api.patch(AppEndpoints.announcement(id), data: trimmed)
        : await api.patch(AppEndpoints.announcement(id), data: form);
    return _announcement(data);
  }

  @override
  Future<void> deleteAnnouncement(String id) =>
      api.delete(AppEndpoints.announcement(id));

  @override
  Future<AdminHalaqah> createCircle({
    required String courseId,
    required String name,
    required String teacherName,
  }) async {
    final data = await api.post(
      AppEndpoints.adminCreateCircle(courseId),
      data: <String, dynamic>{'name': name, 'teacherName': teacherName},
    );
    return _circle(data);
  }

  @override
  Future<AdminHalaqah> updateCircle(
    String id, {
    String? name,
    String? teacherName,
  }) async {
    final data = await api.patch(
      AppEndpoints.adminUpdateCircle(id),
      data: _trim(<String, dynamic>{'name': name, 'teacherName': teacherName}),
    );
    return _circle(data);
  }

  @override
  Future<void> deleteCircle(String id) =>
      api.delete(AppEndpoints.deleteCircle(id));

  @override
  Future<Map<String, dynamic>> createSupervisor({
    required String name,
    required String email,
  }) async {
    final data = await api.post(
      AppEndpoints.adminSupervisors,
      data: <String, dynamic>{'name': name, 'email': email},
    );
    return data is Map ? data.cast<String, dynamic>() : <String, dynamic>{};
  }

  @override
  Future<Map<String, dynamic>> updateSupervisor(
    String id, {
    String? name,
    String? email,
    bool? isActive,
  }) async {
    final data = await api.patch(
      AppEndpoints.adminSupervisor(id),
      data: _trim(<String, dynamic>{
        'name': name,
        'email': email,
        'isActive': isActive,
      }),
    );
    return data is Map ? data.cast<String, dynamic>() : <String, dynamic>{};
  }

  @override
  Future<Map<String, dynamic>> createTeacher({
    required String name,
    required String email,
  }) async {
    final data = await api.post(
      AppEndpoints.adminTeachers,
      data: <String, dynamic>{'name': name, 'email': email},
    );
    return data is Map ? data.cast<String, dynamic>() : <String, dynamic>{};
  }

  @override
  Future<Map<String, dynamic>> updateTeacher(
    String id, {
    String? name,
    String? email,
    bool? isActive,
    List<int>? circleIds,
  }) async {
    final data = await api.patch(
      AppEndpoints.adminTeacher(id),
      data: _trim(<String, dynamic>{
        'name': name,
        'email': email,
        'isActive': isActive,
        if (circleIds != null) 'circleIds': circleIds,
      }),
    );
    return data is Map ? data.cast<String, dynamic>() : <String, dynamic>{};
  }

  @override
  Future<Map<String, dynamic>> createStudent({
    required String name,
    String? dateOfBirth,
    required String parentName,
    required String email,
    String? imagePath,
  }) async {
    final fields = _trim(<String, dynamic>{
      'name': name,
      'dateOfBirth': dateOfBirth,
      'parentName': parentName,
      'email': email,
    });
    final files = imagePath == null || imagePath.isEmpty
        ? <String, dynamic>{}
        : <String, dynamic>{'image': MultipartFile.fromFileSync(imagePath)};
    final data = await api.postMultipart(
      AppEndpoints.adminStudents,
      fields: fields,
      files: files.isEmpty ? null : files,
    );
    return data is Map ? data.cast<String, dynamic>() : <String, dynamic>{};
  }

  @override
  Future<Map<String, dynamic>> updateStudent(
    String id, {
    String? firstName,
    String? lastName,
    String? dateOfBirth,
    String? parentName,
    String? email,
    bool? isActive,
    List<int>? quranCircleIds,
    List<int>? scientificCircleIds,
    String? imagePath,
  }) async {
    final fields = _trim(<String, dynamic>{
      'firstName': firstName,
      'lastName': lastName,
      'dateOfBirth': dateOfBirth,
      'parentName': parentName,
      'email': email,
      'isActive': isActive,
      if (quranCircleIds != null) 'quranCircleIds': quranCircleIds,
      if (scientificCircleIds != null)
        'scientificCircleIds': scientificCircleIds,
    });
    final files = imagePath == null || imagePath.isEmpty
        ? <String, dynamic>{}
        : <String, dynamic>{'image': MultipartFile.fromFileSync(imagePath)};
    final data = await api.patchMultipart(
      AppEndpoints.adminStudent(id),
      fields: fields,
      files: files.isEmpty ? null : files,
    );
    return data is Map ? data.cast<String, dynamic>() : <String, dynamic>{};
  }

  @override
  Future<void> createSession({
    required String circleId,
    required String startTime,
    required String endTime,
    String? notes,
  }) async {
    await api.post(
      AppEndpoints.adminHalaqatSessions(circleId),
      data: _trim(<String, dynamic>{
        'startTime': startTime,
        'endTime': endTime,
        'notes': notes,
      }),
    );
  }

  @override
  Future<void> deleteSession(String id) => api.delete(AppEndpoints.session(id));

  @override
  Future<void> updateSession(
    String id, {
    String? notes,
    String? startTime,
    String? endTime,
  }) => api.patch(
    AppEndpoints.session(id),
    data: _trim(<String, dynamic>{
      'notes': notes,
      'startTime': startTime,
      'endTime': endTime,
    }),
  );

  @override
  Future<void> updateSessionAttendance(
    String sessionId, {
    required List<Map<String, dynamic>> students,
  }) async {
    await api.patch(
      AppEndpoints.adminSessionAttendance(sessionId),
      data: <String, dynamic>{'students': students},
    );
  }
}
