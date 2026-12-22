import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../app/app_router.dart';
import '../../app/injection.dart';
import '../../core/constants/app_dimensions.dart';
import '../../core/constants/app_strings.dart';
import '../../core/services/auth_service.dart';
import '../../core/services/push_notification_service.dart';
import '../../core/services/storage_service.dart';
import '../../data/repositories/auth_repository.dart';
import '../../cubits/otp/otp_cubit.dart';
import '../../cubits/otp/otp_state.dart';
import '../shared/widgets/background_scaffold.dart';
import '../shared/widgets/gold_bottom_bar.dart';
import '../shared/widgets/logo_header.dart';
import 'widgets/otp_input_card.dart';

class OtpVerificationScreen extends StatelessWidget {
  final String email;
  final int? resendAfterSeconds;

  /// Role returned by `/users/login`; used when `/users/verify-otp` omits it.
  final String role;

  const OtpVerificationScreen({
    super.key,
    this.email = AppStrings.emailHint,
    this.resendAfterSeconds,
    this.role = '',
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => OtpCubit(
        authRepository: getIt<AuthRepository>(),
        authService: getIt<AuthService>(),
        storageService: context.read<StorageService>(),
        email: email,
        resendAfterSeconds: resendAfterSeconds,
        loginRole: role,
      ),
      child: BackgroundScaffold(
        showBackground: true,
        resizeToAvoidBottomInset: true,
        child: BlocListener<OtpCubit, OtpState>(
          listener: (context, state) {
            if (state.status == OtpStatus.success) {
              final targetRoute = state.isAdmin
                  ? AppRoutes.admin
                  : state.isTeacher
                  ? AppRoutes.teacher
                  : AppRoutes.selectChild;
              Navigator.of(context).pushReplacementNamed(targetRoute).then((_) {
                // Ask for Android 13+ notification permission on the new route.
                PushNotificationService.instance
                    .requestPermissionAfterNavigation();
              });
            } else if (state.status == OtpStatus.failure &&
                state.errorMessage != null) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(state.errorMessage!),
                  backgroundColor: Colors.red,
                ),
              );
            }
          },
          child: LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: IntrinsicHeight(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppDimensions.p24,
                      ),
                      child: Column(
                        children: [
                          const LogoHeader(
                            title: AppStrings.otpTitle,
                            subtitle: AppStrings.otpSubtitle,
                          ),
                          const Spacer(),
                          OtpInputCard(email: email),
                          const Spacer(),
                          const GoldBottomBar(),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
