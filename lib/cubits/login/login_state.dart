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

  bool get isValidEmail =>
      RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email);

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
