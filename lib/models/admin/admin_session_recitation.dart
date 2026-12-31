import 'package:equatable/equatable.dart';

import '../../core/utils/json_reader.dart';

class AdminSessionRecitationRecord extends Equatable {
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

  /// Whether a recitation record actually exists for this student. Attendance
  /// rows without a recitation are rendered as "not recited" instead of a
  /// fabricated 1:1 recitation.
  final bool hasRecitation;

  const AdminSessionRecitationRecord({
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
    this.homeworkSurah = '',
    this.notes = '',
    this.hasRecitation = true,
  });

  factory AdminSessionRecitationRecord.fromJson(Map<String, dynamic> json) {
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

    return AdminSessionRecitationRecord(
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
      surahId: jsonInt(source, ['surahId', 'surah_id'], fallback: 1),
      fromAyah: jsonInt(source, ['fromAyah', 'from_ayah', 'from'], fallback: 1),
      toAyah: jsonInt(source, ['toAyah', 'to_ayah', 'to'], fallback: 1),
      grade: jsonInt(source, ['grade', 'score'], fallback: 0),
      maxGrade: jsonInt(source, ['maxGrade', 'max_grade'], fallback: 100),
      requiredSurahId: jsonInt(
        source,
        ['requiredSurahId', 'required_surah_id'],
        fallback: 1,
      ),
      homeworkFromAyah: jsonInt(
        source,
        ['requiredFrom', 'homeworkFromAyah', 'homework_from_ayah', 'hw_from'],
        fallback: 1,
      ),
      homeworkToAyah: jsonInt(
        source,
        ['requiredTo', 'homeworkToAyah', 'homework_to_ayah', 'hw_to'],
        fallback: 1,
      ),
      homeworkSurah: jsonString(source, [
        'requiredSurahName',
        'homeworkSurah',
        'homework_surah',
        'hw_surah',
        'surah',
        'surahName',
      ]),
      notes: jsonString(source, ['notes', 'comment', 'description']),
      hasRecitation: true,
    );
  }

  AdminSessionRecitationRecord copyWith({
    String? imageUrl,
    int? surahId,
    int? fromAyah,
    int? toAyah,
    int? grade,
    int? requiredSurahId,
    int? homeworkFromAyah,
    int? homeworkToAyah,
    String? homeworkSurah,
    String? notes,
    bool? hasRecitation,
  }) {
    return AdminSessionRecitationRecord(
      studentId: studentId,
      studentName: studentName,
      imageUrl: imageUrl ?? this.imageUrl,
      surahId: surahId ?? this.surahId,
      fromAyah: fromAyah ?? this.fromAyah,
      toAyah: toAyah ?? this.toAyah,
      grade: grade ?? this.grade,
      maxGrade: maxGrade,
      requiredSurahId: requiredSurahId ?? this.requiredSurahId,
      homeworkFromAyah: homeworkFromAyah ?? this.homeworkFromAyah,
      homeworkToAyah: homeworkToAyah ?? this.homeworkToAyah,
      homeworkSurah: homeworkSurah ?? this.homeworkSurah,
      notes: notes ?? this.notes,
      hasRecitation: hasRecitation ?? this.hasRecitation,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'studentId': studentId,
      'studentName': studentName,
      'imageUrl': imageUrl,
      'surahId': surahId,
      'fromAyah': fromAyah,
      'toAyah': toAyah,
      'grade': grade,
      'maxGrade': maxGrade,
      'requiredSurahId': requiredSurahId,
      'homeworkFromAyah': homeworkFromAyah,
      'homeworkToAyah': homeworkToAyah,
      'homeworkSurah': homeworkSurah,
      'notes': notes,
      'hasRecitation': hasRecitation,
    };
  }

  @override
  List<Object?> get props => [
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
        hasRecitation,
      ];
}
