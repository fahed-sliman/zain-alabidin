import 'package:equatable/equatable.dart';

import '../core/utils/json_reader.dart';
import '../core/utils/surah_names.dart';

/// `GET /recitations/surahs/progress` →
/// `{name, totalAyahs, recitedAyahsCount, percentage, isCompleted}`.
class SurahProgress extends Equatable {
  final String name;
  final int totalAyahs;
  final int recitedAyahsCount;
  final double percentage;
  final bool isCompleted;

  const SurahProgress({
    required this.name,
    this.totalAyahs = 0,
    this.recitedAyahsCount = 0,
    this.percentage = 0,
    this.isCompleted = false,
  });

  factory SurahProgress.fromJson(Map<String, dynamic> json) {
    return SurahProgress(
      name: jsonString(json, ['name', 'surahName', 'surah_name']),
      totalAyahs: jsonInt(json, ['totalAyahs', 'total_ayahs']),
      recitedAyahsCount: jsonInt(json, [
        'recitedAyahsCount',
        'recited_ayahs_count',
        'recitedAyahs',
      ]),
      percentage: jsonDouble(json, ['percentage']),
      isCompleted: jsonBool(json, ['isCompleted', 'is_completed']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'totalAyahs': totalAyahs,
      'recitedAyahsCount': recitedAyahsCount,
      'percentage': percentage,
      'isCompleted': isCompleted,
    };
  }

  /// Arabic display name (D7).
  String get arabicName => SurahNames.toArabic(name);

  int get index => SurahNames.indexOfArabic(arabicName);

  /// 0..1 — falls back to the completion flag when the API omits counts.
  double get progress {
    if (totalAyahs > 0) {
      return (recitedAyahsCount / totalAyahs).clamp(0, 1).toDouble();
    }
    if (percentage > 0) return (percentage / 100).clamp(0, 1).toDouble();
    return isCompleted ? 1 : 0;
  }

  @override
  List<Object?> get props => [
    name,
    totalAyahs,
    recitedAyahsCount,
    percentage,
    isCompleted,
  ];
}
