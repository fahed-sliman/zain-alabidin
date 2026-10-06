import 'package:equatable/equatable.dart';

class RecitationSummary extends Equatable {
  final int totalAyahs;
  final int totalPages;
  final int totalSurahs;

  const RecitationSummary({
    required this.totalAyahs,
    required this.totalPages,
    required this.totalSurahs,
  });

  factory RecitationSummary.fromJson(Map<String, dynamic> json) {
    return RecitationSummary(
      totalAyahs: json['total_ayahs'] as int? ?? 0,
      totalPages: json['total_pages'] as int? ?? 0,
      totalSurahs: json['total_surahs'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'total_ayahs': totalAyahs,
      'total_pages': totalPages,
      'total_surahs': totalSurahs,
    };
  }

  @override
  List<Object?> get props => [totalAyahs, totalPages, totalSurahs];
}

class RecitationRecord extends Equatable {
  final String id;
  final String surahName;
  final String date;
  final String ayatsRange;
  final String rating; // e.g., "10/9"
  final String? teacherNote;

  const RecitationRecord({
    required this.id,
    required this.surahName,
    required this.date,
    required this.ayatsRange,
    required this.rating,
    this.teacherNote,
  });

  factory RecitationRecord.fromJson(Map<String, dynamic> json) {
    return RecitationRecord(
      id: json['id'] as String? ?? '',
      surahName: json['surah_name'] as String? ?? '',
      date: json['date'] as String? ?? '',
      ayatsRange: json['ayats_range'] as String? ?? '',
      rating: json['rating'] as String? ?? '',
      teacherNote: json['teacher_note'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'surah_name': surahName,
      'date': date,
      'ayats_range': ayatsRange,
      'rating': rating,
      'teacher_note': teacherNote,
    };
  }

  @override
  List<Object?> get props => [id, surahName, date, ayatsRange, rating, teacherNote];
}

class RecitationPageData extends Equatable {
  final RecitationSummary summary;
  final List<RecitationRecord> records;

  const RecitationPageData({
    required this.summary,
    required this.records,
  });

  factory RecitationPageData.fromJson(Map<String, dynamic> json) {
    return RecitationPageData(
      summary: RecitationSummary.fromJson(json['summary'] as Map<String, dynamic>? ?? {}),
      records: (json['records'] as List<dynamic>? ?? [])
          .map((e) => RecitationRecord.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'summary': summary.toJson(),
      'records': records.map((e) => e.toJson()).toList(),
    };
  }

  @override
  List<Object?> get props => [summary, records];
}