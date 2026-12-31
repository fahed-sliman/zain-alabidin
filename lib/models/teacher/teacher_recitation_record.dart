import 'package:equatable/equatable.dart';

class TeacherRecitationRecord extends Equatable {
  final String recitationId;
  final String studentId;
  final String studentName;
  final String imageUrl;
  final int surahId;
  final int fromAyah;
  final int toAyah;
  final int grade;
  final int maxGrade;
  final int requiredSurahId;
  final int homeworkFromAyah;
  final int homeworkToAyah;
  final String homeworkSurah;
  final String notes;
  final bool recited;

  const TeacherRecitationRecord({
    this.recitationId = '',
    required this.studentId,
    required this.studentName,
    this.imageUrl = '',
    this.surahId = 1,
    this.fromAyah = 1,
    this.toAyah = 1,
    this.grade = 0,
    this.maxGrade = 100,
    this.requiredSurahId = 1,
    this.homeworkFromAyah = 1,
    this.homeworkToAyah = 1,
    this.homeworkSurah = 'الفاتحة',
    this.notes = '',
    this.recited = false,
  });

  TeacherRecitationRecord copyWith({
    String? recitationId,
    bool clearRecitationId = false,
    String? studentId,
    String? studentName,
    String? imageUrl,
    int? surahId,
    int? fromAyah,
    int? toAyah,
    int? grade,
    int? maxGrade,
    int? requiredSurahId,
    int? homeworkFromAyah,
    int? homeworkToAyah,
    String? homeworkSurah,
    String? notes,
    bool? recited,
  }) {
    return TeacherRecitationRecord(
      recitationId: clearRecitationId
          ? ''
          : (recitationId ?? this.recitationId),
      studentId: studentId ?? this.studentId,
      studentName: studentName ?? this.studentName,
      imageUrl: imageUrl ?? this.imageUrl,
      surahId: surahId ?? this.surahId,
      fromAyah: fromAyah ?? this.fromAyah,
      toAyah: toAyah ?? this.toAyah,
      grade: grade ?? this.grade,
      maxGrade: maxGrade ?? this.maxGrade,
      requiredSurahId: requiredSurahId ?? this.requiredSurahId,
      homeworkFromAyah: homeworkFromAyah ?? this.homeworkFromAyah,
      homeworkToAyah: homeworkToAyah ?? this.homeworkToAyah,
      homeworkSurah: homeworkSurah ?? this.homeworkSurah,
      notes: notes ?? this.notes,
      recited: recited ?? this.recited,
    );
  }

  @override
  List<Object?> get props => [
    recitationId,
    studentId,
    studentName,
    imageUrl,
    surahId,
    fromAyah,
    toAyah,
    grade,
    maxGrade,
    requiredSurahId,
    homeworkFromAyah,
    homeworkToAyah,
    homeworkSurah,
    notes,
    recited,
  ];
}
