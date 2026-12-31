import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../app/app_router.dart';
import '../../app/injection.dart';
import '../../data/repositories/auth_repository.dart';
import '../../core/constants/app_dimensions.dart';
import '../../core/constants/app_strings.dart';
import '../../cubits/login/login_cubit.dart';
import '../../cubits/login/login_state.dart';
import '../shared/widgets/app_close_app_dialog.dart';
import '../shared/widgets/app_snackbar.dart';
import '../shared/widgets/background_scaffold.dart';
import '../shared/widgets/gold_bottom_bar.dart';
import '../shared/widgets/logo_header.dart';
import 'widgets/login_action_button.dart';
import 'widgets/login_form.dart';

class LoginScreen extends StatefulWidget {
  /// Optional message passed by the global 401 handler.
  final String? sessionExpiredMessage;

  /// Email preserved when returning from the OTP screen.
  final String initialEmail;

  const LoginScreen({
    super.key,
    this.sessionExpiredMessage,
    this.initialEmail = '',
  });

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}
class _LoginScreenState extends State<LoginScreen> {
  @override
  void initState() {
    super.initState();
    final message = widget.sessionExpiredMessage;
    if (message != null && message.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        AppSnackbar.showError(context, message);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        await showCloseAppConfirmDialog(context);
      },
      child: BlocProvider(
      create: (_) => LoginCubit(
        authRepository: getIt<AuthRepository>(),
        initialEmail: widget.initialEmail,
      ),
      child: BackgroundScaffold(
        showBackground: true,
        resizeToAvoidBottomInset: true,
        child: BlocListener<LoginCubit, LoginState>(
          listener: (context, state) {
            if (state.status == LoginStatus.success) {
              Navigator.of(context).pushReplacementNamed(
                AppRoutes.otpVerification,
                arguments: {
                  'email': state.email,
                  'resendAfterSeconds': state.resendAfterSeconds,
                  'role': state.role,
                },
              );
            } else if (state.status == LoginStatus.failure &&
                state.errorMessage != null) {
              AppSnackbar.showError(context, state.errorMessage!);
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
                            title: AppStrings.salam,
                            subtitle: AppStrings.loginScreenSubtitle,
                          ),
                          const Spacer(),
                          const LoginForm(),
                          const SizedBox(height: AppDimensions.p20),
                          const LoginActionButton(),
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
      ),
    );
  }
}

