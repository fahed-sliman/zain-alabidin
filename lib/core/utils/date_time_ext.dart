import 'package:intl/intl.dart';

/// Date helpers shared by models and views (assumption A6).
///
/// The API sends both `2026-09-04` and `2026-08-31T21:00:00.000Z`; the app
/// always renders `d/M/yyyy`.
String displayDate(String? raw) {
  final value = raw?.trim() ?? '';
  if (value.isEmpty) return '';

  // Date-only strings must not be shifted by the device timezone.
  final dateOnly = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$').firstMatch(value);
  if (dateOnly != null) {
    final year = dateOnly.group(1)!;
    final month = dateOnly.group(2)!;
    final day = dateOnly.group(3)!;
    return '$day/$month/$year';
  }

  final parsed = DateTime.tryParse(value);
  if (parsed != null) {
    return DateFormat('d/M/yyyy').format(parsed.toLocal());
  }

  // Already human-readable (e.g. `9/9/2026`).
  return value;
}

/// `d/M/yyyy` display for a concrete [DateTime] without timezone shifting.
String formatDisplayDate(DateTime date) =>
    '${date.day}/${date.month}/${date.year}';

/// `yyyy-MM-dd` — the format `/recitations/page?date=` expects.
String isoDate(DateTime date) => DateFormat('yyyy-MM-dd').format(date);

/// Today in the same `yyyy-MM-dd` shape.
String todayIso() => isoDate(DateTime.now());
