import '../../models/user_summary.dart';

export '../../models/user_summary.dart';

/// Parses any user-like response shape into the shared [UserSummary].
UserSummary parseUser(dynamic data) {
  if (data is UserSummary) return data;
  if (data is Map) return UserSummary.fromJson(data.cast<String, dynamic>());
  return const UserSummary.empty();
}

/// Parses a bare array or a `{data/items/users}` envelope into summaries.
List<UserSummary> parseUsers(
  dynamic data, {
  List<String> keys = const ['data', 'items', 'users', 'students', 'teachers'],
}) {
  if (data is List) {
    return data.whereType<Map>().map(parseUser).toList(growable: false);
  }
  if (data is Map) {
    final map = data.cast<String, dynamic>();
    for (final key in keys) {
      final value = map[key];
      if (value is List) {
        return value.whereType<Map>().map(parseUser).toList(growable: false);
      }
    }
  }
  return const <UserSummary>[];
}
