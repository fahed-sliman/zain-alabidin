/// Returns 2-letter initials from the first letter of the first name and the
/// first letter of the second name (e.g. `Fahed Sliman` -> `FS`).
///
/// Uses uppercase for Latin characters so English initials look consistent,
/// returns a single letter for one-word names, and `?` when [fullName] is empty.
String nameInitials(String? fullName) {
  final trimmed = (fullName ?? '').trim();
  if (trimmed.isEmpty) return '?';
  final parts = trimmed.split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
  if (parts.isEmpty) return '?';
  if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
  return '${parts.first.substring(0, 1)}${parts[1].substring(0, 1)}'.toUpperCase();
}
