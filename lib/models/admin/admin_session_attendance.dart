import 'package:equatable/equatable.dart';

import '../../core/utils/json_reader.dart';

class AdminSessionAttendanceRecord extends Equatable {
  final String studentId;
  final String studentName;
  final String imageUrl;
  final bool isPresent;

  const AdminSessionAttendanceRecord({
    required this.studentId,
    required this.studentName,
    this.imageUrl = '',
    this.isPresent = true,
  });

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
    final bool present;
    if (status.isNotEmpty) {
      present = status == 'present' || status == 'late';
    } else {
      present = jsonBool(
        source,
        ['isPresent', 'is_present', 'present'],
        fallback: true,
      );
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
      isPresent: present,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'studentId': studentId,
      'studentName': studentName,
      'imageUrl': imageUrl,
      'isPresent': isPresent,
    };
  }

  AdminSessionAttendanceRecord copyWith({
    String? studentId,
    String? studentName,
    String? imageUrl,
    bool? isPresent,
  }) {
    return AdminSessionAttendanceRecord(
      studentId: studentId ?? this.studentId,
      studentName: studentName ?? this.studentName,
      imageUrl: imageUrl ?? this.imageUrl,
      isPresent: isPresent ?? this.isPresent,
    );
  }

  @override
  List<Object?> get props => [studentId, studentName, imageUrl, isPresent];
}
