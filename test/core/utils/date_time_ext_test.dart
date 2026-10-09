import 'package:flutter_test/flutter_test.dart';
import 'package:my_masjid/core/utils/date_time_ext.dart';

void main() {
  group('displayDate (A6)', () {
    test('date-only input is reformatted without timezone shift', () {
      expect(displayDate('2026-09-04'), '04/09/2026');
    });

    test('ISO timestamp is formatted', () {
      // Timezone-agnostic: assert the d/M/yyyy shape and the year.
      final rendered = displayDate('2026-08-31T21:00:00.000Z');
      expect(rendered, matches(RegExp(r'^\d{1,2}/\d{1,2}/2026$')));
    });

    test('empty/null returns empty', () {
      expect(displayDate(null), '');
      expect(displayDate('  '), '');
    });

    test('already human-readable input is returned as-is', () {
      expect(displayDate('9/9/2026'), '9/9/2026');
    });
  });

  test('isoDate renders yyyy-MM-dd', () {
    expect(isoDate(DateTime(2026, 1, 5)), '2026-01-05');
  });

  test('todayIso matches today', () {
    expect(todayIso(), isoDate(DateTime.now()));
  });
}
