import 'package:edtech/global/core/routes/app_routes.dart';
import 'package:edtech/global/core/services/toast_service.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/password_reset_provider.dart';

/// Page for verifying the OTP sent during password reset.
/// Uses [PasswordResetProvider] for verify/resend/timer logic.
class ResetVerificationPage extends StatefulWidget {
  const ResetVerificationPage({super.key});

  @override
  State<ResetVerificationPage> createState() => _ResetVerificationPageState();
}

class _ResetVerificationPageState extends State<ResetVerificationPage> {
  final List<TextEditingController> _controllers = List.generate(
    6,
    (index) => TextEditingController(),
  );
  final List<FocusNode> _focusNodes = List.generate(6, (index) => FocusNode());

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<PasswordResetProvider>().startResendTimer();
    });
  }

  @override
  void dispose() {
    for (var controller in _controllers) {
      controller.dispose();
    }
    for (var node in _focusNodes) {
      node.dispose();
    }
    super.dispose();
  }

  String get _otpCode => _controllers.map((c) => c.text).join();

  @override
  Widget build(BuildContext context) {
    final passwordResetProvider = Provider.of<PasswordResetProvider>(context);

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 20),
                const _BackButton(),
                const SizedBox(height: 40),
                _HeaderSection(email: passwordResetProvider.resetEmail ?? ""),
                const SizedBox(height: 40),
                _OtpSection(controllers: _controllers, focusNodes: _focusNodes),
                const SizedBox(height: 24),
                const _ResendTimer(),
                const SizedBox(height: 40),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: passwordResetProvider.isLoading
                        ? null
                        : () async {
                            if (_otpCode.length == 6) {
                              final email =
                                  passwordResetProvider.resetEmail ?? "";
                              final success = await passwordResetProvider
                                  .verifyResetOtp(email, _otpCode);

                              if (context.mounted && success) {
                                Navigator.pushNamed(
                                  context,
                                  AppRoutes.resetPassword,
                                );
                              }
                            } else {
                              ToastService.showError(
                                "Please enter the 6-digit code",
                              );
                            }
                          },
                    child: passwordResetProvider.isLoading
                        ? const CircularProgressIndicator(color: Colors.white)
                        : const Text("Verify OTP"),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _HeaderSection extends StatelessWidget {
  final String email;
  const _HeaderSection({required this.email});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Verify Reset Code",
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: Theme.of(context).brightness == Brightness.light
                ? const Color(0xFF1F2937)
                : Colors.white,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          "Enter the six digit security code we sent to\n$email",
          style: const TextStyle(
            color: Color(0xFF6B7280),
            fontSize: 14,
            height: 1.5,
          ),
        ),
      ],
    );
  }
}

class _OtpSection extends StatelessWidget {
  final List<TextEditingController> controllers;
  final List<FocusNode> focusNodes;

  const _OtpSection({required this.controllers, required this.focusNodes});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Enter verification code",
          style: TextStyle(
            color: Color(0xFF374151),
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: List.generate(6, (index) {
            return Row(
              children: [
                _OtpBox(
                  controller: controllers[index],
                  focusNode: focusNodes[index],
                  onChanged: (value) {
                    if (value.isNotEmpty && index < 5) {
                      focusNodes[index + 1].requestFocus();
                    } else if (value.isEmpty && index > 0) {
                      focusNodes[index - 1].requestFocus();
                    }
                  },
                ),
                if (index == 2)
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 4),
                    child: Text(
                      "-",
                      style: TextStyle(color: Color(0xFFE5E7EB), fontSize: 24),
                    ),
                  ),
              ],
            );
          }),
        ),
      ],
    );
  }
}

class _OtpBox extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final ValueChanged<String> onChanged;

  const _OtpBox({
    required this.controller,
    required this.focusNode,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 44,
      height: 56,
      child: TextField(
        controller: controller,
        focusNode: focusNode,
        textAlign: TextAlign.center,
        keyboardType: TextInputType.number,
        maxLength: 1,
        onChanged: onChanged,
        decoration: const InputDecoration(
          counterText: "",
          contentPadding: EdgeInsets.zero,
        ),
      ),
    );
  }
}

class _ResendTimer extends StatelessWidget {
  const _ResendTimer();

  @override
  Widget build(BuildContext context) {
    return Consumer<PasswordResetProvider>(
      builder: (context, provider, _) {
        return Center(
          child: GestureDetector(
            onTap: provider.canResendCode
                ? () async {
                    // Start timer locally
                    provider.startResendTimer();

                    // Trigger the resend API call (forgotPassword acts as resend)
                    await provider.forgotPassword(provider.resetEmail ?? "");

                    if (context.mounted) {
                      if (provider.errorMessage != null) {
                        ToastService.showError(provider.errorMessage!);
                      } else {
                        ToastService.showSuccess("Reset code resent!");
                      }
                    }
                  }
                : null,
            child: Text(
              provider.canResendCode
                  ? "Resend Code"
                  : "Resend in ${provider.resendTimerSeconds}s",
              style: TextStyle(
                color: provider.canResendCode
                    ? const Color(0xFF2563EB)
                    : Colors.grey,
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
            ),
          ),
        );
      },
    );
  }
}

class _BackButton extends StatelessWidget {
  const _BackButton();

  @override
  Widget build(BuildContext context) {
    final isLight = Theme.of(context).brightness == Brightness.light;
    return Container(
      decoration: BoxDecoration(
        color: isLight ? const Color(0xFFF9FAFB) : const Color(0xFF1F2937),
        shape: BoxShape.circle,
        border: Border.all(
          color: isLight ? const Color(0xFFE5E7EB) : const Color(0xFF374151),
        ),
      ),
      child: IconButton(
        icon: Icon(
          Icons.keyboard_arrow_left,
          color: isLight ? const Color(0xFF374151) : Colors.white,
        ),
        onPressed: () => Navigator.pop(context),
      ),
    );
  }
}
