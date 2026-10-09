// Grade rendering helpers (decision D11, assumption A4).
// The API reports `grade` on a 0–100 scale; the UI shows `9/10` inside the
// existing `بتقدير:` pill.

/// Raw API grade (0–100) → display grade (1–10).
int normalizeGrade(num? raw) {
  if (raw == null) return 0;
  final scaled = (raw.toDouble() / 10).round();
  if (scaled <= 0) return 0;
  return scaled.clamp(1, 10);
}

/// `9/10` — returns `''` when there is no grade to show.
String gradeLabel(int grade) => grade <= 0 ? '' : '$grade/10';
