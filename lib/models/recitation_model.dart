import 'package:equatable/equatable.dart';

import '../core/constants/app_strings.dart';
import '../core/utils/date_time_ext.dart';
import '../core/utils/grade_label.dart';
import '../core/utils/json_reader.dart';
import '../core/utils/surah_names.dart';

class RecitationSummary extends Equatable {
  final int totalAyahs;
  final int totalPages;
  final int totalSurahs;

  const RecitationSummary({
    this.totalAyahs = 0,
    this.totalPages = 0,
    this.totalSurahs = 0,
  });

  const RecitationSummary.empty()
    : totalAyahs = 0,
      totalPages = 0,
      totalSurahs = 0;

  factory RecitationSummary.fromJson(Map<String, dynamic> json) {
    return RecitationSummary(
      totalAyahs: jsonInt(json, ['totalAyahs', 'total_ayahs']),
      totalPages: jsonInt(json, ['totalPages', 'total_pages']),
      totalSurahs: jsonInt(json, ['totalSurahs', 'total_surahs']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'totalAyahs': totalAyahs,
      'totalPages': totalPages,
      'totalSurahs': totalSurahs,
    };
  }

  @override
  List<Object?> get props => [totalAyahs, totalPages, totalSurahs];
}

/// One row from `GET /recitations/page`:
/// `{surahName, fromAyah, toAyah, ayahsCount, notes, grade, sessionDate}`.
class RecitationRecord extends Equatable {
  final String courseName;
  final String surahName;
  final int fromAyah;
  final int toAyah;
  final int ayahsCount;
  final String notes;
  final double grade;
  final String sessionDate;

  const RecitationRecord({
    this.courseName = '',
    required this.surahName,
    this.fromAyah = 0,
    this.toAyah = 0,
    this.ayahsCount = 0,
    this.notes = '',
    this.grade = 0.0,
    this.sessionDate = '',
  });

  factory RecitationRecord.fromJson(Map<String, dynamic> json) {
    return RecitationRecord(
      courseName: jsonString(json, ['courseName', 'course_name']),
      surahName: SurahNames.toArabic(
        jsonString(json, ['surahName', 'surah_name', 'name']),
      ),
      fromAyah: jsonInt(json, ['fromAyah', 'from_ayah', 'from']),
      toAyah: jsonInt(json, ['toAyah', 'to_ayah', 'to']),
      ayahsCount: jsonInt(json, ['ayahsCount', 'ayahs_count', 'count']),
      notes: jsonString(json, ['notes', 'note', 'teacherNote', 'teacher_note']),
      grade: normalizeGrade(
        jsonNum(json, ['grade', 'rating', 'score']),
      ),
      sessionDate: displayDate(
        jsonString(json, ['sessionDate', 'session_date', 'date']),
      ),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'courseName': courseName,
      'surahName': surahName,
      'fromAyah': fromAyah,
      'toAyah': toAyah,
      'ayahsCount': ayahsCount,
      'notes': notes,
      'grade': grade,
      'sessionDate': sessionDate,
    };
  }

  /// `من الآية 1 إلى الآية 10 (10 آيات)`
  String get ayatsRange {
    if (fromAyah <= 0 && toAyah <= 0) return '';
    final range =
        '${AppStrings.ayahFromPrefix} $fromAyah '
        '${AppStrings.ayahToPrefix} $toAyah';
    if (ayahsCount <= 0) return range;
    return '$range ($ayahsCount ${AppStrings.ayahUnit})';
  }

  /// `9/10` — D11.
  String get rating => gradeLabel(grade);

  String? get teacherNote => notes.trim().isEmpty ? null : notes;

  String get date => sessionDate;

  @override
  List<Object?> get props => [
    courseName,
    surahName,
    fromAyah,
    toAyah,
    ayahsCount,
    notes,
    grade,
    sessionDate,
  ];
}

/// `GET /recitations/page?date=` → summary counters plus the day's records.
class RecitationPageData extends Equatable {
  final RecitationSummary summary;
  final List<RecitationRecord> records;

  const RecitationPageData({
    this.summary = const RecitationSummary.empty(),
    this.records = const [],
  });

  const RecitationPageData.empty()
    : summary = const RecitationSummary.empty(),
      records = const [];

  factory RecitationPageData.fromJson(Map<String, dynamic> json) {
    return RecitationPageData(
      summary: RecitationSummary.fromJson(json),
      records: jsonList(json, [
        'recitations',
        'records',
      ]).map(RecitationRecord.fromJson).toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      ...summary.toJson(),
      'recitations': records.map((e) => e.toJson()).toList(),
    };
  }

  /// Distinct course names for the client-side course filter.
  List<String> get courseNames {
    final names = <String>[];
    for (final record in records) {
      final n = record.courseName.trim();
      if (n.isNotEmpty && !names.contains(n)) {
        names.add(n);
      }
    }
    return names;
  }

  /// Distinct surah names for the client-side name filter (D14).
  List<String> get surahNames {
    final names = <String>[];
    for (final record in records) {
      final n = record.surahName.trim();
      if (n.isNotEmpty && !names.contains(n)) {
        names.add(n);
      }
    }
    return names;
  }

  @override
  List<Object?> get props => [summary, records];
}
