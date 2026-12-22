import 'package:equatable/equatable.dart';

import 'otp_cubit.dart';

enum OtpStatus { initial, loading, success, failure }

class OtpState extends Equatable {
  final String otpCode;
  final OtpStatus status;
  final String? errorMessage;
  final int resendTimer;
  final bool canResend;
  final bool isAdmin;
  final bool isTeacher;

  const OtpState({
    this.otpCode = '',
    this.status = OtpStatus.initial,
    this.errorMessage,
    this.resendTimer = 0,
    this.canResend = false,
    this.isAdmin = false,
    this.isTeacher = false,
  });

  bool get isOtpValid => otpCode.length == OtpCubit.codeLength;

  String get formattedTimer {
    final minutes = (resendTimer / 60).floor().toString().padLeft(2, '0');
    final seconds = (resendTimer % 60).toString().padLeft(2, '0');
    
    return '$minutes:$seconds';
  }

  OtpState copyWith({
    String? otpCode,
    OtpStatus? status,
    String? errorMessage,
    int? resendTimer,
    bool? canResend,
    bool? isAdmin,
    bool? isTeacher,
  }) {
    return OtpState(
      otpCode: otpCode ?? this.otpCode,
      status: status ?? this.status,
      errorMessage: errorMessage,
      resendTimer: resendTimer ?? this.resendTimer,
      canResend: canResend ?? this.canResend,
      isAdmin: isAdmin ?? this.isAdmin,
      isTeacher: isTeacher ?? this.isTeacher,
    );
  }

  @override
  List<Object?> get props => [
    otpCode,
    status,
    errorMessage,
    resendTimer,
    canResend,
    isAdmin,
    isTeacher,
  ];
}
