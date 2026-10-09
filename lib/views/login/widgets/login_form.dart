import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/constants/app_strings.dart';
import '../../../cubits/login/login_cubit.dart';
import '../../../cubits/login/login_state.dart';

class LoginForm extends StatelessWidget {
  const LoginForm({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return BlocBuilder<LoginCubit, LoginState>(
      builder: (context, state) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Directionality(
              textDirection: TextDirection.rtl,
              child: Text(
                AppStrings.emailLabel,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: isDark ? AppColors.textLight : AppColors.primary,
                ),
              ),
            ),
            const SizedBox(height: AppDimensions.p8),
            TextFormField(
              keyboardType: TextInputType.emailAddress,
              textAlign: TextAlign.left,
              textDirection: TextDirection.ltr,
              style: TextStyle(
                color: isDark ? AppColors.textLight : AppColors.textDark,
              ),
              onChanged: (val) => context.read<LoginCubit>().emailChanged(val),
              decoration: InputDecoration(
                hintText: AppStrings.emailHint,
                hintStyle: TextStyle(
                  color: isDark ? AppColors.textMutedDark : AppColors.textMuted,
                  fontSize: 14,
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: AppDimensions.p16,
                  vertical: 14,
                ),
                filled: true,
                fillColor: isDark
                    ? AppColors.darkCardBackground
                    : AppColors.lightCardBackground,
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppDimensions.radiusM),
                  borderSide: BorderSide(
                    color: isDark
                        ? AppColors.darkBorder
                        : AppColors.lightBorder,
                    width: 1.5,
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppDimensions.radiusM),
                  borderSide: const BorderSide(
                    color: AppColors.primary,
                    width: 1.5,
                  ),
                ),
                errorText: state.status == LoginStatus.failure
                    ? state.errorMessage
                    : null,
              ),
            ),
          ],
        );
      },
    );
  }
}
