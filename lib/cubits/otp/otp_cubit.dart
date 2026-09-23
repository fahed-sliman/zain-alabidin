import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'otp_state.dart';

class OtpCubit extends Cubit<OtpState> {
  Timer? _timer;

  OtpCubit() : super(const OtpState()) {
    _startResendTimer();
  }

  void otpChanged(String code) {
    emit(state.copyWith(otpCode: code, status: OtpStatus.initial));
  }

  void _startResendTimer() {
    _timer?.cancel();
    emit(state.copyWith(resendTimer: 105, canResend: false));

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (state.resendTimer > 1) {
        emit(state.copyWith(resendTimer: state.resendTimer - 1));
      } else {
        _timer?.cancel();
        emit(state.copyWith(resendTimer: 0, canResend: true));
      }
    });
  }

  Future<void> resendCode() async {
    if (!state.canResend) return;

    _startResendTimer();
  }

  Future<void> verifyOtp() async {
    if (!state.isOtpValid) {
      emit(
        state.copyWith(
          status: OtpStatus.failure,
          errorMessage: 'يرجى إدخال رمز التحقق المكون من 6 أرقام',
        ),
      );
      return;
    }

    emit(state.copyWith(status: OtpStatus.loading));

    try {
      await Future.delayed(const Duration(seconds: 2));
      emit(state.copyWith(status: OtpStatus.success));
    } catch (e) {
      emit(
        state.copyWith(
          status: OtpStatus.failure,
          errorMessage: 'رمز التحقق غير صحيح',
        ),
      );
    }
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }
}