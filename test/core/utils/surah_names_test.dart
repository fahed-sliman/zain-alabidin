import 'package:flutter_test/flutter_test.dart';
import 'package:my_masjid/core/utils/surah_names.dart';

void main() {
  test('exposes all 114 surahs', () {
    expect(SurahNames.arabic.length, 114);
    expect(SurahNames.arabic.first, 'الفاتحة');
    expect(SurahNames.arabic.last, 'الناس');
  });

  test('at() returns the name and guards out of range', () {
    expect(SurahNames.at(0), 'الفاتحة');
    expect(SurahNames.at(113), 'الناس');
    expect(SurahNames.at(-1), contains('سورة'));
    expect(SurahNames.at(200), contains('سورة'));
  });

  test('indexOfArabic round-trips', () {
    for (var i = 0; i < SurahNames.arabic.length; i++) {
      expect(SurahNames.indexOfArabic(SurahNames.at(i)), i);
    }
    expect(SurahNames.indexOfArabic('غير موجود'), -1);
  });

  test('toArabic translates latin names and leaves Arabic untouched', () {
    expect(SurahNames.toArabic('Al-Ikhlas'), 'الإخلاص');
    expect(SurahNames.toArabic('An-Nas'), 'الناس');
    expect(SurahNames.toArabic('الفاتحة'), 'الفاتحة');
    expect(SurahNames.toArabic(''), '');
    expect(SurahNames.toArabic('Unknown'), 'Unknown');
  });
}
