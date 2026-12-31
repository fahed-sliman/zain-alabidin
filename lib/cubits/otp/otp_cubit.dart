import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/constants/app_strings.dart';
import '../../core/errors/app_exception.dart';
import '../../core/services/auth_service.dart';
import '../../core/services/storage_service.dart';
import '../../data/repositories/auth_repository.dart';
import '../../models/auth_session.dart';
import 'otp_state.dart';

class OtpCubit extends Cubit<OtpState> {
  /// Number of digits the verification code must contain.
  static const int codeLength = 6;

  final AuthRepository _authRepository;
  final AuthService? _authService;
  final StorageService? _storageService;
  final String? _email;
  final String _loginRole;
  Timer? _timer;

  static const int _fallbackResendSeconds = 60;

  OtpCubit({
    required AuthRepository authRepository,
    AuthService? authService,
    StorageService? storageService,
    String? email,
    int? resendAfterSeconds,
    String loginRole = '',
  }) : _authRepository = authRepository,
       _authService = authService,
       _storageService = storageService,
       _email = email,
       _loginRole = loginRole,
       super(const OtpState()) {
    _startResendTimer(resendAfterSeconds ?? _fallbackResendSeconds);
  }

  void otpChanged(String code) {
    emit(state.copyWith(otpCode: code, status: OtpStatus.initial));
  }

  void _startResendTimer([int seconds = _fallbackResendSeconds]) {
    _timer?.cancel();
    final safeSeconds = seconds > 0 ? seconds : _fallbackResendSeconds;
    emit(state.copyWith(resendTimer: safeSeconds, canResend: safeSeconds <= 0));

    if (safeSeconds <= 0) return;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (isClosed) {
        timer.cancel();
        return;
      }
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
    await _requestOtp(restartTimer: true);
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
      final verified = await _authRepository.verifyOtp(
        email: email,
        otp: state.otpCode,
      );
      if (isClosed) return;

      // Canonical `/users/verify-otp` returns the role. The legacy login-role
      // fallback is retained for older backends/tests; startup re-reads the
      // authoritative role from `/users/get_current_user`.
      final session = verified.role.isEmpty
          ? AuthSession(token: verified.token, role: _loginRole)
          : verified;

      await _authService?.writeToken(session.token);
      await _authService?.writeRole(session.normalizedRole.isEmpty ? session.role : session.normalizedRole);
      if (isClosed) return;
      if (session.isAdmin || session.isTeacher) {
        await _authService?.clearStudentSelection();
        await _storageService?.setSelectedChildId('');
        if (isClosed) return;
      }
      await _storageService?.setLoggedIn(true);
      if (isClosed) return;

      emit(
        state.copyWith(
          status: OtpStatus.success,
          isAdmin: session.isAdmin,
          isTeacher: session.isTeacher,
        ),
      );
    } on AppException catch (error) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: OtpStatus.failure,
          errorMessage: error.failure.message,
        ),
      );
    } catch (_) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: OtpStatus.failure,
          errorMessage: AppStrings.errorOccurred,
        ),
      );
    }
  }

  Future<void> _requestOtp({bool restartTimer = false}) async {
    final email = _email;
    if (email == null || email.isEmpty) return;
    try {
      final result = await _authRepository.requestOtp(email: email);
      if (isClosed) return;
      final resendAfterSeconds = result.resendAfterSeconds;
      if (restartTimer) {
        _startResendTimer(resendAfterSeconds ?? _fallbackResendSeconds);
      }
    } catch (_) {
      if (isClosed) return;
      if (restartTimer) {
        _startResendTimer(_fallbackResendSeconds);
      }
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
