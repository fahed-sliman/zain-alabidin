/// Cross-cutting hooks for session teardown.
///
/// Kept separate from [AuthService] so platform services (e.g. FCM) can react
/// to logout/401 without creating a circular dependency between core services.
class SessionHooks {
  SessionHooks._();

  static final SessionHooks instance = SessionHooks._();

  /// Called before secure storage is cleared. Must be best-effort: a failure
  /// must never block logout or a 401 redirect.
  Future<void> Function()? beforeSessionCleared;

  Future<void> notifyBeforeSessionCleared() async {
    final callback = beforeSessionCleared;
    if (callback == null) return;
    try {
      await callback();
    } catch (_) {
      // Intentionally ignored — session teardown must always continue.
    }
  }

  void reset() => beforeSessionCleared = null;
}
