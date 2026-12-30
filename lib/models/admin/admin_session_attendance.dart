import 'package:equatable/equatable.dart';

import '../../core/utils/json_reader.dart';
import '../attendance_model.dart';

class AdminSessionAttendanceRecord extends Equatable {
  final String studentId;
  final String studentName;
  final String imageUrl;
  final AttendanceKind status;

  const AdminSessionAttendanceRecord({
    required this.studentId,
    required this.studentName,
    this.imageUrl = '',
    AttendanceKind? status,
    bool? isPresent,
  }) : status = status ??
            (isPresent == false
                ? AttendanceKind.absent
                : AttendanceKind.present);

  bool get isPresent => status != AttendanceKind.absent;

  factory AdminSessionAttendanceRecord.fromJson(Map<String, dynamic> json) {
    final student = jsonObject(json, ['student', 'user']);
    final source = student.isEmpty ? json : <String, dynamic>{...student, ...json};

    final firstName = jsonString(source, ['firstName', 'first_name']);
    final lastName = jsonString(source, ['lastName', 'last_name']);
    final composed = '$firstName $lastName'.trim();
    final name = composed.isNotEmpty
        ? composed
        : jsonString(source, [
            'studentName',
            'student_name',
            'name',
            'fullName',
            'full_name',
          ]);

    final status = jsonString(source, ['status', 'attendanceStatus', 'attendance_status'])
        .toLowerCase()
        .trim();
    final AttendanceKind kind;
    if (status.isNotEmpty) {
      kind = attendanceKindFrom(status);
    } else {
      kind = jsonBool(
        source,
        ['isPresent', 'is_present', 'present'],
        fallback: true,
      )
          ? AttendanceKind.present
          : AttendanceKind.absent;
    }

    return AdminSessionAttendanceRecord(
      studentId: jsonString(source, ['studentId', 'student_id', 'id']),
      studentName: name,
      imageUrl: jsonString(source, [
        'image',
        'imageUrl',
        'image_url',
        'photo',
        'avatar',
        'imagePath',
        'image_path',
      ]),
      status: kind,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'studentId': studentId,
      'studentName': studentName,
      'imageUrl': imageUrl,
      'status': status.name,
    };
  }

  AdminSessionAttendanceRecord copyWith({
    String? studentId,
    String? studentName,
    String? imageUrl,
    AttendanceKind? status,
    bool? isPresent,
  }) {
    final nextStatus = status ??
        (isPresent == null
            ? this.status
            : (isPresent ? AttendanceKind.present : AttendanceKind.absent));
    return AdminSessionAttendanceRecord(
      studentId: studentId ?? this.studentId,
      studentName: studentName ?? this.studentName,
      imageUrl: imageUrl ?? this.imageUrl,
      status: nextStatus,
    );
  }

  @override
  List<Object?> get props => [studentId, studentName, imageUrl, status];
}
