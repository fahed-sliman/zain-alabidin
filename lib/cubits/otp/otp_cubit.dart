import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/constants/app_strings.dart';
import '../../core/services/storage_service.dart';
import '../../models/parent_model.dart';
import 'otp_state.dart';

class OtpCubit extends Cubit<OtpState> {
  /// Number of digits the verification code must contain.
  static const int codeLength = 6;

  final StorageService? _storageService;
  final String? _email;
  Timer? _timer;

  OtpCubit({StorageService? storageService, String? email})
      : _storageService = storageService,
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

  Future<void> resendCode() async {
    if (!state.canResend) return;
    _startResendTimer();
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

    emit(state.copyWith(status: OtpStatus.loading));

    try {
      await Future.delayed(const Duration(seconds: 1));
      final storage = _storageService;
      if (storage != null) {
        // The parent name is supplied by the API later; until then a
        // placeholder is stored so the profile always has a value.
        if (storage.parentName.isEmpty) {
          await storage.setParentName(ParentModel.defaultName);
        }
        final email = _email;
        if (email != null && email.isNotEmpty) {
          await storage.setParentEmail(email);
        }
        if (storage.registrationDate.isEmpty) {
          await storage.setRegistrationDate(_today());
        }
        await storage.setLoggedIn(true);
      }
      emit(state.copyWith(status: OtpStatus.success));
    } catch (e) {
      emit(
        state.copyWith(
          status: OtpStatus.failure,
          errorMessage: AppStrings.errorOccurred,
        ),
      );
    }
  }

  String _today() {
    final now = DateTime.now();
    return '${now.day}/${now.month}/${now.year}';
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }
}