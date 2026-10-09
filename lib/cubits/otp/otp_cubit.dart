import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/constants/app_strings.dart';
import '../../core/errors/app_exception.dart';
import '../../core/services/auth_service.dart';
import '../../core/services/storage_service.dart';
import '../../data/repositories/auth_repository.dart';
import 'otp_state.dart';

class OtpCubit extends Cubit<OtpState> {
  /// Number of digits the verification code must contain.
  static const int codeLength = 6;

  final AuthRepository _authRepository;
  final AuthService? _authService;
  final StorageService? _storageService;
  final String? _email;
  Timer? _timer;

  OtpCubit({
    required AuthRepository authRepository,
    AuthService? authService,
    StorageService? storageService,
    String? email,
  }) : _authRepository = authRepository,
       _authService = authService,
       _storageService = storageService,
       _email = email,
       super(const OtpState()) {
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

  /// Resend re-uses `POST /users/login` — there is no dedicated endpoint (A1).
  Future<void> resendCode() async {
    if (!state.canResend) return;
    _startResendTimer();
    await _requestOtp();
  }

  Future<void> verifyOtp() async {
    if (!state.isOtpValid) {
      emit(
        state.copyWith(
          status: OtpStatus.failure,
          errorMessage: AppStrings.otpInvalidError,
        ),
      );
      return;
    }

    final email = _email;
    if (email == null || email.isEmpty) {
      emit(
        state.copyWith(
          status: OtpStatus.failure,
          errorMessage: AppStrings.errorOccurred,
        ),
      );
      return;
    }

    emit(state.copyWith(status: OtpStatus.loading));

    try {
      final token = await _authRepository.verifyOtp(
        email: email,
        otp: state.otpCode,
      );

      await _authService?.writeToken(token);
      await _storageService?.setLoggedIn(true);

      emit(state.copyWith(status: OtpStatus.success));
    } on AppException catch (error) {
      emit(
        state.copyWith(
          status: OtpStatus.failure,
          errorMessage: error.failure.message,
        ),
      );
    } catch (_) {
      emit(
        state.copyWith(
          status: OtpStatus.failure,
          errorMessage: AppStrings.errorOccurred,
        ),
      );
    }
  }

  Future<void> _requestOtp() async {
    final email = _email;
    if (email == null || email.isEmpty) return;
    try {
      await _authRepository.requestOtp(email: email);
    } catch (_) {
      emit(
        state.copyWith(
          status: OtpStatus.failure,
          errorMessage: AppStrings.sendOtpError,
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
