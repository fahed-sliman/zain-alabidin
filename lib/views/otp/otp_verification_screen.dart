import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../cubits/otp/otp_cubit.dart';
import '../../cubits/otp/otp_state.dart';
import 'widgets/otp_header.dart';
import 'widgets/otp_input_card.dart';

class OtpVerificationScreen extends StatelessWidget {
  final String email;

  const OtpVerificationScreen({
    super.key,
    this.email = 'example@email.com',
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return BlocProvider(
      create: (_) => OtpCubit(),
      child: Scaffold(
        resizeToAvoidBottomInset: true,
        body: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: BoxDecoration(
            image: DecorationImage(
              image: AssetImage(
                isDark
                    ? 'assets/images/login_background_dark.png'
                    : 'assets/images/login_background.png',
              ),
              fit: BoxFit.cover,
              colorFilter: isDark
                  ? ColorFilter.mode(
                Colors.black.withOpacity(0.45),
                BlendMode.darken,
              )
                  : null,
            ),
          ),
          child: SafeArea(
            child: BlocListener<OtpCubit, OtpState>(
              listener: (context, state) {
                if (state.status == OtpStatus.success) {
                  // الانتقال إلى الشاشة التالية
                  Navigator.of(context).pushReplacementNamed('/select_child');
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
                      constraints: BoxConstraints(
                        minHeight: constraints.maxHeight,
                      ),
                      child: IntrinsicHeight(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 24.0),
                          child: Column(
                            children: [
                              const OtpHeader(),
                              const Spacer(),
                              OtpInputCard(email: email),
                              const Spacer(),


                              Container(
                                width: 134,
                                height: 4,
                                margin: const EdgeInsets.symmetric(
                                  vertical: 16,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFC59B27),
                                  borderRadius: BorderRadius.circular(2),
                                ),
                              ),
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
      ),
    );
  }
}