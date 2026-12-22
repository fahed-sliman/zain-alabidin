import 'package:flutter_test/flutter_test.dart';

import 'package:my_masjid/models/recitation_model.dart';

void main() {
  group('RecitationSummary.fromJson', () {
    test('parses camelCase and snake_case counters', () {
      final camel = RecitationSummary.fromJson(<String, dynamic>{
        'totalAyahs': 5,
        'totalPages': 2,
        'totalSurahs': 1,
      });
      expect(camel.totalAyahs, 5);
      expect(camel.totalPages, 2);
      expect(camel.totalSurahs, 1);

      final snake = RecitationSummary.fromJson(<String, dynamic>{
        'total_ayahs': 7,
        'total_pages': 3,
        'total_surahs': 2,
      });
      expect(snake.totalAyahs, 7);
      expect(snake.totalPages, 3);
      expect(snake.totalSurahs, 2);
    });

    test('defaults to zero on a missing payload', () {
      expect(
        RecitationSummary.fromJson(const <String, dynamic>{}),
        const RecitationSummary.empty(),
      );
    });
  });

  group('RecitationRecord.fromJson', () {
    test('parses a record and normalises the 0-100 grade (D11)', () {
      final record = RecitationRecord.fromJson(<String, dynamic>{
        'surahName': 'البقرة',
        'fromAyah': 1,
        'toAyah': 10,
        'ayahsCount': 10,
        'notes': 'أحسنت',
        'grade': 88,
        'sessionDate': '2026-09-04',
      });

      expect(record.surahName, 'البقرة');
      expect(record.fromAyah, 1);
      expect(record.toAyah, 10);
      expect(record.ayahsCount, 10);
      expect(record.grade, 8.8);
      expect(record.rating, '8.8/10');
      expect(record.sessionDate, '04/09/2026');
      expect(record.date, '04/09/2026');
      expect(record.teacherNote, 'أحسنت');
    });

    test('parses alternate keys', () {
      final record = RecitationRecord.fromJson(<String, dynamic>{
        'surah_name': 'يس',
        'from': 2,
        'to': 4,
        'count': 3,
        'teacher_note': 'راجع',
        'grade': 60,
        'date': '2026-08-31T21:00:00.000Z',
      });

      expect(record.surahName, 'يس');
      expect(record.fromAyah, 2);
      expect(record.toAyah, 4);
      expect(record.ayahsCount, 3);
      expect(record.notes, 'راجع');
      expect(record.grade, 6);
      expect(record.rating, '6/10');
    });

    test('accepts string grades from the backend', () {
      final record = RecitationRecord.fromJson(<String, dynamic>{
        'surahName': 'البقرة',
        'grade': '88',
        'rating': '9',
      });

      expect(record.grade, 8.8);
      expect(record.rating, '8.8/10');
    });

    test('handles a missing grade and notes', () {
      final record = RecitationRecord.fromJson(<String, dynamic>{
        'surahName': 'x',
      });

      expect(record.grade, 0);
      expect(record.rating, '0/10');
      expect(record.teacherNote, isNull);
      expect(record.ayatsRange, '');
    });
  });

  group('ayatsRange', () {
    test('renders the Arabic range with the ayah count', () {
      const record = RecitationRecord(
        surahName: 'x',
        fromAyah: 1,
        toAyah: 10,
        ayahsCount: 10,
        grade: 0,
      );
      expect(record.ayatsRange, 'من الآية 1 إلى الآية 10 (10 آية)');
    });

    test('omits the count when unknown', () {
      const record = RecitationRecord(
        surahName: 'x',
        fromAyah: 1,
        toAyah: 10,
        grade: 0,
      );
      expect(record.ayatsRange, 'من الآية 1 إلى الآية 10');
    });
  });

  group('RecitationPageData.fromJson', () {
    test('parses the summary and records', () {
      final page = RecitationPageData.fromJson(<String, dynamic>{
        'totalAyahs': 11,
        'totalPages': 2,
        'totalSurahs': 2,
        'recitations': <dynamic>[
          <String, dynamic>{'surahName': 'البقرة'},
          <String, dynamic>{'surahName': 'يس'},
        ],
      });

      expect(page.summary.totalAyahs, 11);
      expect(page.records.length, 2);
      expect(page.records.first.surahName, 'البقرة');
    });

    test('accepts the records alias', () {
      final page = RecitationPageData.fromJson(<String, dynamic>{
        'records': <dynamic>[
          <String, dynamic>{'surahName': 'الفاتحة'},
        ],
      });

      expect(page.records.single.surahName, 'الفاتحة');
    });

    test('surahNames returns distinct names in order', () {
      final page = RecitationPageData.fromJson(<String, dynamic>{
        'recitations': <dynamic>[
          <String, dynamic>{'surahName': 'البقرة'},
          <String, dynamic>{'surahName': 'يس'},
          <String, dynamic>{'surahName': 'البقرة'},
          <String, dynamic>{'surahName': ''},
        ],
      });

      expect(page.surahNames, <String>['البقرة', 'يس']);
    });

    test('defaults to an empty page', () {
      expect(
        RecitationPageData.fromJson(const <String, dynamic>{}),
        const RecitationPageData.empty(),
      );
    });
  });
}
