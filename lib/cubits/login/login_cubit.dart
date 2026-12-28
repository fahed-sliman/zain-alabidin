import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/constants/app_strings.dart';
import '../../core/errors/app_exception.dart';
import '../../data/repositories/auth_repository.dart';
import 'login_state.dart';

class LoginCubit extends Cubit<LoginState> {
  final AuthRepository _authRepository;

  LoginCubit({required AuthRepository authRepository})
    : _authRepository = authRepository,
      super(const LoginState());

  void emailChanged(String value) {
    emit(
      state.copyWith(
        email: value.trim(),
        status: LoginStatus.initial,
        errorMessage: null,
      ),
    );
  }

  Future<void> sendVerificationCode() async {
    if (state.status == LoginStatus.loading) return;
    if (!state.isValidEmail) {
      emit(
        state.copyWith(
          status: LoginStatus.failure,
          errorMessage: AppStrings.emailInvalidError,
        ),
      );
      return;
    }

    emit(state.copyWith(status: LoginStatus.loading, errorMessage: null));

    try {
      final result = await _authRepository.requestOtp(email: state.email);
      emit(
        state.copyWith(
          status: LoginStatus.success,
          resendAfterSeconds: result.resendAfterSeconds,
          role: result.role,
          errorMessage: null,
        ),
      );
    } on AppException catch (error) {
      emit(
        state.copyWith(
          status: LoginStatus.failure,
          errorMessage: error.failure.message,
        ),
      );
    } catch (_) {
      emit(
        state.copyWith(
          status: LoginStatus.failure,
          errorMessage: AppStrings.sendOtpError,
        ),
      );
    }
  }
}
