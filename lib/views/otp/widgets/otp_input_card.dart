import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/utils/digits.dart';
import '../../../app/app_router.dart';
import '../../../cubits/otp/otp_cubit.dart';
import '../../../cubits/otp/otp_state.dart';
import '../../shared/widgets/app_button.dart';
import '../../shared/widgets/app_card.dart';

class OtpInputCard extends StatefulWidget {
  final String email;

  const OtpInputCard({super.key, required this.email});

  @override
  State<OtpInputCard> createState() => _OtpInputCardState();
}

class _OtpInputCardState extends State<OtpInputCard> {
  final List<TextEditingController> _controllers = List.generate(
    OtpCubit.codeLength,
    (_) => TextEditingController(),
  );
  final List<FocusNode> _focusNodes = List.generate(
    OtpCubit.codeLength,
    (_) => FocusNode(),
  );
  final List<FocusNode> _listenerNodes = List.generate(
    OtpCubit.codeLength,
    (_) => FocusNode(skipTraversal: true),
  );

  void _onCodeChanged() {
    final code = _controllers.map((e) => e.text).join();
    context.read<OtpCubit>().otpChanged(code);
  }

  void _handleChanged(int index, String value) {
    final digits = normalizeDigitsOnly(value);

    // Paste / autofill: distribute up to 6 digits across boxes.
    if (digits.length > 1) {
      for (var i = 0; i < OtpCubit.codeLength; i++) {
        final next = i < digits.length ? digits[i] : '';
        _controllers[i].value = TextEditingValue(
          text: next,
          selection: TextSelection.collapsed(offset: next.length),
        );
      }
      final last = (digits.length.clamp(1, OtpCubit.codeLength) - 1);
      _focusNodes[last].requestFocus();
      _onCodeChanged();
      _submitIfComplete();
      return;
    }

    final char = digits.isEmpty ? '' : digits.characters.last;
    if (_controllers[index].text != char) {
      _controllers[index].value = TextEditingValue(
        text: char,
        selection: TextSelection.collapsed(offset: char.length),
      );
    }

    if (char.isNotEmpty && index < OtpCubit.codeLength - 1) {
      _focusNodes[index + 1].requestFocus();
    }
    _onCodeChanged();
    _submitIfComplete();
  }

  void _handleKeyEvent(int index, KeyEvent event) {
    if (event is! KeyDownEvent) return;
    if (event.logicalKey != LogicalKeyboardKey.backspace) return;

    // Only move back when the current box is already empty; otherwise let
    // the TextFormField clear the current box normally (no double-delete).
    if (_controllers[index].text.isEmpty && index > 0) {
      final prevIndex = index - 1;
      _focusNodes[prevIndex].requestFocus();
      _controllers[prevIndex].value = TextEditingValue(
        text: _controllers[prevIndex].text,
        selection: TextSelection.collapsed(
          offset: _controllers[prevIndex].text.length,
        ),
      );
    }
  }

  void _submitIfComplete() {
    final code = _controllers.map((e) => e.text).join();
    if (code.length == OtpCubit.codeLength &&
        !_controllers.any((c) => c.text.isEmpty)) {
      FocusScope.of(context).unfocus();
      context.read<OtpCubit>().verifyOtp();
    }
  }

  @override
  void dispose() {
    for (final controller in _controllers) {
      controller.dispose();
    }
    for (final node in _focusNodes) {
      node.dispose();
    }
    for (final node in _listenerNodes) {
      node.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final inputFillColor = isDark ? AppColors.darkCardBackground : Colors.white;
    final inputBorderColor = isDark
        ? AppColors.darkBorder
        : AppColors.lightBorder;

    return AppCard(
      padding: const EdgeInsets.all(AppDimensions.p20),
      borderRadius: AppDimensions.radius2XL,
      child: Column(
        children: [
          Text(
            AppStrings.otpTitle,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: isDark ? Colors.white : AppColors.primary,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '${AppStrings.enterOtpPrompt} ',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              color: isDark ? AppColors.textMutedDark : AppColors.textMuted,
            ),
          ),
          const SizedBox(height: 2),
          Directionality(
            textDirection: TextDirection.ltr,
            child: Text(
              widget.email.isEmpty ? AppStrings.emailHint : widget.email,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.primary,
              ),
            ),
          ),
          const SizedBox(height: AppDimensions.p20),

          // OTP Fields (LTR Layout)
          Directionality(
            textDirection: TextDirection.ltr,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: List.generate(
                OtpCubit.codeLength,
                (index) => SizedBox(
                  width: 44,
                  height: 52,
                  child: KeyboardListener(
                    focusNode: _listenerNodes[index],
                    onKeyEvent: (event) => _handleKeyEvent(index, event),
                    child: TextFormField(
                      controller: _controllers[index],
                      focusNode: _focusNodes[index],
                      keyboardType: TextInputType.number,
                      textAlign: TextAlign.center,
                      textDirection: TextDirection.ltr,
                      autofillHints:
                          index == 0 ? const [AutofillHints.oneTimeCode] : null,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white : AppColors.textDark,
                      ),
                      inputFormatters: [
                        LengthLimitingTextInputFormatter(6),
                        DigitsOnlyInputFormatter(),
                      ],
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: inputFillColor,
                        contentPadding: EdgeInsets.zero,
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(
                            AppDimensions.radiusM,
                          ),
                          borderSide: BorderSide(
                            color: inputBorderColor,
                            width: 1.5,
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(
                            AppDimensions.radiusM,
                          ),
                          borderSide: const BorderSide(
                            color: AppColors.primary,
                            width: 2,
                          ),
                        ),
                      ),
                      onChanged: (value) => _handleChanged(index, value),
                    ),
                  ),
                ),
              ),
            ),
          ),

          const SizedBox(height: AppDimensions.p16),

          // Resend Code & Timer Row
          BlocBuilder<OtpCubit, OtpState>(
            builder: (context, state) {
              return Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          '${AppStrings.otpNotReceived} ',
                          style: TextStyle(
                            fontSize: 12,
                            color: isDark
                                ? AppColors.textMutedDark
                                : AppColors.textMuted,
                          ),
                        ),
                        GestureDetector(
                          onTap: state.canResend
                              ? () => context.read<OtpCubit>().resendCode()
                              : null,
                          child: Text(
                            AppStrings.resendCode,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: state.canResend
                                  ? AppColors.primary
                                  : Colors.grey,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (state.resendTimer > 0) ...[
                    const SizedBox(width: 8),
                    Text(
                      state.formattedTimer,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: isDark
                            ? AppColors.textMutedDark
                            : AppColors.textMuted,
                      ),
                    ),
                  ],
                ],
              );
            },
          ),

          const SizedBox(height: AppDimensions.p20),

          // Action Button
          BlocBuilder<OtpCubit, OtpState>(
            builder: (context, state) {
              final isLoading = state.status == OtpStatus.loading;

              return AppButton(
                label: AppStrings.verifyButton,
                isLoading: isLoading,
                onPressed: () => context.read<OtpCubit>().verifyOtp(),
              );
            },
          ),

          const SizedBox(height: AppDimensions.p12),

          TextButton.icon(
            key: const ValueKey('otp-change-email'),
            onPressed: () {
              Navigator.of(context).pushReplacementNamed(
                AppRoutes.login,
                arguments: {'email': widget.email},
              );
            },
            icon: const Icon(Icons.edit_outlined, size: 16),
            label: const Text(AppStrings.otpChangeEmail),
          ),
        ],
      ),
    );
  }
}
