import 'package:equatable/equatable.dart';

import '../attendance_model.dart';

class TeacherAttendanceRecord extends Equatable {
  final String studentId;
  final String studentName;
  final String imageUrl;
  final AttendanceKind status;

  const TeacherAttendanceRecord({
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

  TeacherAttendanceRecord copyWith({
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
    return TeacherAttendanceRecord(
      studentId: studentId ?? this.studentId,
      studentName: studentName ?? this.studentName,
      imageUrl: imageUrl ?? this.imageUrl,
      status: nextStatus,
    );
  }

  @override
  List<Object?> get props => [studentId, studentName, imageUrl, status];
}
