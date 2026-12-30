import 'package:equatable/equatable.dart';

import '../core/constants/app_assets.dart';
import '../core/constants/app_strings.dart';
import '../core/utils/initials.dart';
import '../core/utils/json_reader.dart';
import '../core/utils/surah_names.dart';
import 'announcement_model.dart';
import 'course_model.dart';

/// `GET /users/student-dashboard` → `{studentName, image, latestRecitation,
/// courses, announcements}`.
class StudentDashboard extends Equatable {
  final String studentName;
  final String imageUrl;
  final RecitationBrief latestRecitation;
  final List<CourseModel> courses;
  final List<AnnouncementModel> announcements;

  const StudentDashboard({
    this.studentName = '',
    this.imageUrl = '',
    this.latestRecitation = const RecitationBrief.empty(),
    this.courses = const [],
    this.announcements = const [],
  });

  const StudentDashboard.empty()
    : studentName = '',
      imageUrl = '',
      latestRecitation = const RecitationBrief.empty(),
      courses = const [],
      announcements = const [];

  factory StudentDashboard.fromJson(Map<String, dynamic> json) {
    return StudentDashboard(
      studentName: jsonString(json, ['studentName', 'student_name', 'name']),
      imageUrl: jsonString(json, [
        'image',
        'imageUrl',
        'image_url',
        'avatar',
        'photo',
        'imagePath',
      ]),
      latestRecitation: RecitationBrief.fromJson(
        jsonObject(json, [
          'latestRecitation',
          'latest_recitation',
          'lastRecitation',
        ]),
      ),
      courses: jsonList(json, [
        'courses',
        'activeCourses',
        'active_courses',
      ]).map(CourseModel.fromJson).toList(),
      announcements: jsonList(json, [
        'announcements',
        'recentAnnouncements',
        'recent_announcements',
      ]).map(AnnouncementModel.fromJson).toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'studentName': studentName,
      'imageUrl': imageUrl,
      'latestRecitation': latestRecitation.toJson(),
      'courses': courses.map((c) => c.toJson()).toList(),
      'announcements': announcements.map((a) => a.toJson()).toList(),
    };
  }

  String get initials => nameInitials(studentName);

  String get avatarPath => AppAssets.childAvatar;

  bool get hasRecitation => latestRecitation.hasRecitation;

  /// Homework exists only if the backend sent `required*` fields.
  bool get hasHomework => latestRecitation.hasHomework;

  RecitationBrief get homeworkRecitation {
    final brief = latestRecitation;
    if (brief.requiredSurah.isEmpty) return brief;
    return brief.copyWith(
      surahName: brief.requiredSurah,
      fromAyah: brief.requiredFrom,
      toAyah: brief.requiredTo,
    );
  }

  @override
  List<Object?> get props => [
    studentName,
    imageUrl,
    latestRecitation,
    courses,
    announcements,
  ];
}

/// A recitation block on the dashboard: what was recited plus what is
/// required next.
class RecitationBrief extends Equatable {
  final String surahName;
  final int fromAyah;
  final int toAyah;
  final String requiredSurah;
  final int requiredFrom;
  final int requiredTo;

  const RecitationBrief({
    this.surahName = '',
    this.fromAyah = 0,
    this.toAyah = 0,
    this.requiredSurah = '',
    this.requiredFrom = 0,
    this.requiredTo = 0,
  });

  const RecitationBrief.empty()
    : surahName = '',
      fromAyah = 0,
      toAyah = 0,
      requiredSurah = '',
      requiredFrom = 0,
      requiredTo = 0;

  factory RecitationBrief.fromJson(Map<String, dynamic> json) {
    if (json.isEmpty) return const RecitationBrief.empty();
    return RecitationBrief(
      surahName: SurahNames.toArabic(
        jsonString(json, ['surahName', 'surah_name', 'name', 'surah']),
      ),
      fromAyah: jsonInt(json, ['fromAyah', 'from_ayah', 'from']),
      toAyah: jsonInt(json, ['toAyah', 'to_ayah', 'to']),
      requiredSurah: SurahNames.toArabic(
        jsonString(json, ['requiredSurah', 'required_surah']),
      ),
      requiredFrom: jsonInt(json, ['requiredFrom', 'required_from']),
      requiredTo: jsonInt(json, ['requiredTo', 'required_to']),
    );
  }

  bool get hasRecitation => surahName.isNotEmpty;
  bool get hasHomework => requiredSurah.isNotEmpty;

  RecitationBrief copyWith({
    String? surahName,
    int? fromAyah,
    int? toAyah,
    String? requiredSurah,
    int? requiredFrom,
    int? requiredTo,
  }) {
    return RecitationBrief(
      surahName: surahName ?? this.surahName,
      fromAyah: fromAyah ?? this.fromAyah,
      toAyah: toAyah ?? this.toAyah,
      requiredSurah: requiredSurah ?? this.requiredSurah,
      requiredFrom: requiredFrom ?? this.requiredFrom,
      requiredTo: requiredTo ?? this.requiredTo,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'surahName': surahName,
      'fromAyah': fromAyah,
      'toAyah': toAyah,
      'requiredSurah': requiredSurah,
      'requiredFrom': requiredFrom,
      'requiredTo': requiredTo,
    };
  }

  bool get isEmpty => surahName.isEmpty && requiredSurah.isEmpty;

  /// `من الآية 21 إلى الآية 45`
  String get ayatsRange {
    if (fromAyah <= 0 && toAyah <= 0) return '';
    return '${AppStrings.ayahFromPrefix} $fromAyah '
        '${AppStrings.ayahToPrefix} $toAyah';
  }

  @override
  List<Object?> get props => [
    surahName,
    fromAyah,
    toAyah,
    requiredSurah,
    requiredFrom,
    requiredTo,
  ];
}
