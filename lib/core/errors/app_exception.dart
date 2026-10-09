import 'failure.dart';

/// Thrown by repositories when a request cannot produce a usable result.
///
/// Cubits catch it and copy [failure] into their state; views then render
/// `AppErrorState` (plan D15).
class AppException implements Exception {
  final Failure failure;

  const AppException(this.failure);

  @override
  String toString() => 'AppException(${failure.message})';
}
