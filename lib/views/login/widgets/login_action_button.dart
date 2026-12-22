import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/constants/app_strings.dart';
import '../../../cubits/login/login_cubit.dart';
import '../../../cubits/login/login_state.dart';
import '../../shared/widgets/app_button.dart';

class LoginActionButton extends StatelessWidget {
  const LoginActionButton({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<LoginCubit, LoginState>(
      builder: (context, state) {
        final isLoading = state.status == LoginStatus.loading;

        return Column(
          children: [
            AppButton(
              label: AppStrings.sendOtp,
              isLoading: isLoading,
              onPressed: () =>
                  context.read<LoginCubit>().sendVerificationCode(),
            ),
            const SizedBox(height: AppDimensions.p12),
            const Text(
              AppStrings.otpInfoNote,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, color: AppColors.secondary),
            ),
          ],
        );
      },
    );
  }
}
