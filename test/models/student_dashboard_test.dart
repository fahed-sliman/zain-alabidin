import 'package:flutter_test/flutter_test.dart';

import 'package:my_masjid/core/constants/app_assets.dart';
import 'package:my_masjid/models/announcement_model.dart';
import 'package:my_masjid/models/course_model.dart';
import 'package:my_masjid/models/student_dashboard.dart';

void main() {
  group('StudentDashboard.fromJson', () {
    test('parses the dashboard payload', () {
      final dashboard = StudentDashboard.fromJson(<String, dynamic>{
        'student_name': 'أحمد',
        'latest_recitation': <String, dynamic>{
          'surah_name': 'البقرة',
          'from_ayah': 1,
          'to_ayah': 10,
          'requiredSurah': 'آل عمران',
          'requiredFrom': 11,
          'requiredTo': 20,
        },
        'courses': <dynamic>[
          <String, dynamic>{'id': 'c1', 'name': 'حفظ'},
        ],
        'recentAnnouncements': <dynamic>[
          <String, dynamic>{'id': 'a1', 'title': 'إعلان'},
        ],
      });

      expect(dashboard.studentName, 'أحمد');
      expect(dashboard.latestRecitation.surahName, 'البقرة');
      expect(dashboard.latestRecitation.fromAyah, 1);
      expect(dashboard.latestRecitation.toAyah, 10);
      expect(dashboard.courses.single.name, 'حفظ');
      expect(dashboard.announcements.single.title, 'إعلان');
    });

    test('applies tolerant defaults', () {
      expect(
        StudentDashboard.fromJson(const <String, dynamic>{}),
        const StudentDashboard.empty(),
      );
    });
  });

  group('RecitationBrief', () {
    test('fromJson on an empty map yields the empty brief', () {
      expect(
        RecitationBrief.fromJson(const <String, dynamic>{}),
        const RecitationBrief.empty(),
      );
    });

    test('isEmpty reflects a missing surah and requirement', () {
      expect(const RecitationBrief().isEmpty, isTrue);
      expect(const RecitationBrief(surahName: 'البقرة').isEmpty, isFalse);
      expect(const RecitationBrief(requiredSurah: 'آل عمران').isEmpty, isFalse);
    });

    test('ayatsRange renders the Arabic range', () {
      const brief = RecitationBrief(surahName: 'x', fromAyah: 21, toAyah: 45);
      expect(brief.ayatsRange, 'من الآية 21 إلى الآية 45');
      expect(const RecitationBrief().ayatsRange, '');
    });

    test('copyWith overrides only the given fields', () {
      const brief = RecitationBrief(
        surahName: 'البقرة',
        fromAyah: 1,
        toAyah: 10,
      );
      final updated = brief.copyWith(toAyah: 20);

      expect(updated.surahName, 'البقرة');
      expect(updated.fromAyah, 1);
      expect(updated.toAyah, 20);
    });
  });

  group('homeworkRecitation', () {
    test('falls back to the latest recitation when nothing is required', () {
      final dashboard = StudentDashboard.fromJson(<String, dynamic>{
        'latestRecitation': <String, dynamic>{'surahName': 'البقرة'},
      });

      expect(dashboard.homeworkRecitation, dashboard.latestRecitation);
    });

    test('shows the required range when the backend sends one', () {
      final dashboard = StudentDashboard.fromJson(<String, dynamic>{
        'latestRecitation': <String, dynamic>{
          'surahName': 'البقرة',
          'fromAyah': 1,
          'toAyah': 10,
          'requiredSurah': 'آل عمران',
          'requiredFrom': 11,
          'requiredTo': 20,
        },
      });

      final homework = dashboard.homeworkRecitation;
      expect(homework.surahName, 'آل عمران');
      expect(homework.fromAyah, 11);
      expect(homework.toAyah, 20);
      expect(homework.ayatsRange, 'من الآية 11 إلى الآية 20');
    });
  });

  group('derived getters', () {
    test('avatarPath is the bundled child avatar', () {
      expect(const StudentDashboard().avatarPath, AppAssets.childAvatar);
    });

    test('empty dashboard exposes empty collections', () {
      expect(const StudentDashboard.empty().courses, isEmpty);
      expect(const StudentDashboard.empty().announcements, isEmpty);
      expect(const StudentDashboard.empty().latestRecitation.isEmpty, isTrue);
    });
  });

  group('toJson', () {
    test('round-trips through fromJson', () {
      final dashboard = StudentDashboard.fromJson(<String, dynamic>{
        'studentName': 'سارة',
        'latestRecitation': <String, dynamic>{
          'surahName': 'النصر',
          'fromAyah': 1,
          'toAyah': 3,
        },
        'courses': <dynamic>[
          <String, dynamic>{'id': 'c1', 'name': 'م', 'type': 'quran'},
        ],
        'announcements': <dynamic>[
          <String, dynamic>{'id': 'a1', 'title': 'ت', 'content': 'م'},
        ],
      });

      final roundTripped = StudentDashboard.fromJson(dashboard.toJson());

      expect(roundTripped, dashboard);
      expect(roundTripped.courses, isA<List<CourseModel>>());
      expect(roundTripped.announcements, isA<List<AnnouncementModel>>());
    });
  });
}
