import 'package:flutter_test/flutter_test.dart';

import 'package:my_masjid/models/surah_progress.dart';

void main() {
  group('SurahProgress.fromJson', () {
    test('parses camelCase and snake_case fields', () {
      final camel = SurahProgress.fromJson(<String, dynamic>{
        'name': 'Al-Baqarah',
        'totalAyahs': 286,
        'recitedAyahsCount': 100,
        'percentage': 34.9,
        'isCompleted': false,
      });

      expect(camel.name, 'Al-Baqarah');
      expect(camel.totalAyahs, 286);
      expect(camel.recitedAyahsCount, 100);
      expect(camel.percentage, 34.9);
      expect(camel.isCompleted, isFalse);

      final snake = SurahProgress.fromJson(<String, dynamic>{
        'surah_name': 'يس',
        'total_ayahs': 83,
        'recited_ayahs_count': 83,
        'is_completed': true,
      });

      expect(snake.name, 'يس');
      expect(snake.totalAyahs, 83);
      expect(snake.recitedAyahsCount, 83);
      expect(snake.isCompleted, isTrue);
    });

    test('defaults to zero / false', () {
      const expected = SurahProgress(name: '');
      expect(SurahProgress.fromJson(const <String, dynamic>{}), expected);
    });
  });

  group('progress getter', () {
    test('prefers recited / total counts', () {
      const progress = SurahProgress(
        name: 'x',
        totalAyahs: 100,
        recitedAyahsCount: 25,
      );
      expect(progress.progress, 0.25);
    });

    test('clamps counts to 0..1', () {
      const over = SurahProgress(
        name: 'x',
        totalAyahs: 10,
        recitedAyahsCount: 15,
      );
      expect(over.progress, 1.0);

      const under = SurahProgress(
        name: 'x',
        totalAyahs: 10,
        recitedAyahsCount: -5,
      );
      expect(under.progress, 0.0);
    });

    test('falls back to percentage when counts are missing', () {
      const progress = SurahProgress(name: 'x', percentage: 50);
      expect(progress.progress, 0.5);
    });

    test('falls back to the completion flag last', () {
      expect(const SurahProgress(name: 'x', isCompleted: true).progress, 1.0);
      expect(const SurahProgress(name: 'x').progress, 0.0);
    });
  });

  group('Arabic name mapping (D7)', () {
    test('translates latin API names', () {
      expect(const SurahProgress(name: 'Al-Baqarah').arabicName, 'البقرة');
      expect(const SurahProgress(name: 'Al-Baqarah').index, 1);
    });

    test('passes Arabic names through', () {
      expect(const SurahProgress(name: 'يس').arabicName, 'يس');
      expect(const SurahProgress(name: 'يس').index, 35);
    });

    test('returns -1 for unknown names', () {
      expect(const SurahProgress(name: 'Unknown').index, -1);
    });
  });

  group('toJson', () {
    test('round-trips through fromJson', () {
      const surah = SurahProgress(
        name: 'Al-Baqarah',
        totalAyahs: 286,
        recitedAyahsCount: 100,
        percentage: 34.9,
        isCompleted: false,
      );

      expect(SurahProgress.fromJson(surah.toJson()), surah);
    });
  });
}
