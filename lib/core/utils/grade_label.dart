// Grade rendering helpers (decision D11, assumption A4).
// The API reports `grade` on a 0–100 scale; the UI shows `9.5/10`.

/// Raw API grade (0–100) → display grade (0–10).
double normalizeGrade(num? raw) {
  if (raw == null) return 0;
  final scaled = raw.toDouble() / 10.0;
  if (scaled <= 0) return 0;
  if (scaled >= 10) return 10;
  return scaled;
}

/// `9.5/10` — a zero grade is shown explicitly as `0/10`.
String gradeLabel(double grade) {
  final normalized = grade < 0 ? 0.0 : grade > 10 ? 10.0 : grade;
  final label = normalized == normalized.roundToDouble()
      ? normalized.toStringAsFixed(0)
      : normalized.toStringAsFixed(1);
  return '$label/10';
}

/// Display grade (0–10) → raw API grade (0–100).
///
/// Teacher inputs are decimal values out of 10; the backend stores the grade
/// on a 0–100 scale, so the value is multiplied by 10 before it is sent.
int apiGradeFromDisplay(double grade) {
  final clamped = grade < 0 ? 0.0 : grade > 10 ? 10.0 : grade;
  return (clamped * 10).round();
}

/// Raw API grade (0–100) → display grade (0–10) for editable inputs.
double displayGradeFromApi(num? raw) => normalizeGrade(raw);
