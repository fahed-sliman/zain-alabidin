import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/constants/app_strings.dart';
import 'login_state.dart';

class LoginCubit extends Cubit<LoginState> {
  LoginCubit() : super(const LoginState());

  void emailChanged(String value) {
    emit(state.copyWith(email: value.trim(), status: LoginStatus.initial));
  }

  Future<void> sendVerificationCode() async {
    if (!state.isValidEmail) {
      emit(
        state.copyWith(
          status: LoginStatus.failure,
          errorMessage: AppStrings.emailInvalidError,
        ),
      );
      return;
    }

    emit(state.copyWith(status: LoginStatus.loading));

    try {
      // Simulate API verification request
      await Future.delayed(const Duration(seconds: 2));
      emit(state.copyWith(status: LoginStatus.success));

    } catch (e) {
      emit(
        state.copyWith(
          status: LoginStatus.failure,
          errorMessage: AppStrings.sendOtpError,
        ),
      );
    }
  }
}
