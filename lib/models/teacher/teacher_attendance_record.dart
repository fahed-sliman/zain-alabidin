import 'package:equatable/equatable.dart';

class TeacherAttendanceRecord extends Equatable {
  final String studentId;
  final String studentName;
  final String imageUrl;
  final bool isPresent;

  const TeacherAttendanceRecord({
    required this.studentId,
    required this.studentName,
    this.imageUrl = '',
    this.isPresent = true,
  });

  TeacherAttendanceRecord copyWith({
    String? studentId,
    String? studentName,
    String? imageUrl,
    bool? isPresent,
  }) {
    return TeacherAttendanceRecord(
      studentId: studentId ?? this.studentId,
      studentName: studentName ?? this.studentName,
      imageUrl: imageUrl ?? this.imageUrl,
      isPresent: isPresent ?? this.isPresent,
    );
  }

  @override
  List<Object?> get props => [studentId, studentName, imageUrl, isPresent];
}
