import 'package:equatable/equatable.dart';

enum LoginStatus { initial, loading, success, failure }

class LoginState extends Equatable {
  final String email;
  final String role;
  final LoginStatus status;
  final String? errorMessage;
  final int? resendAfterSeconds;

  const LoginState({
    this.email = '',
    this.role = '',
    this.status = LoginStatus.initial,
    this.errorMessage,
    this.resendAfterSeconds,
  });

  /// Matches the backend's address validation: accepts plus tags and
  /// arbitrary-length TLDs while rejecting spaces, missing parts or
  /// consecutive dots.
  bool get isValidEmail {
    final value = email.trim();
    if (value.isEmpty || value.length > 254) return false;
    return RegExp(
      r"^[A-Za-z0-9.!#$%&'*+/=?^_`{|}~-]+@[A-Za-z0-9](?:[A-Za-z0-9-]{0,61}[A-Za-z0-9])?(?:\.[A-Za-z0-9](?:[A-Za-z0-9-]{0,61}[A-Za-z0-9])?)+$",
    ).hasMatch(value) &&
        !value.contains('..');
  }

  LoginState copyWith({
    String? email,
    String? role,
    LoginStatus? status,
    String? errorMessage,
    int? resendAfterSeconds,
  }) {
    return LoginState(
      email: email ?? this.email,
      role: role ?? this.role,
      status: status ?? this.status,
      errorMessage: errorMessage,
      resendAfterSeconds: resendAfterSeconds ?? this.resendAfterSeconds,
    );
  }

  @override
  List<Object?> get props => [
    email,
    role,
    status,
    errorMessage,
    resendAfterSeconds,
  ];
}
