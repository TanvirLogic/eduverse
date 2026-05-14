import 'package:edtech/global/core/routes/app_routes.dart';
import 'package:edtech/global/core/services/toast_service.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/email_verification_provider.dart';

/// Page for email verification after registration.
/// Uses [EmailVerificationProvider] for verify/resend/timer logic.
class VerificationPage extends StatefulWidget {
  final String email;

  const VerificationPage({super.key, required this.email});

  @override
  State<VerificationPage> createState() => _VerificationPageState();
}

class _VerificationPageState extends State<VerificationPage> {
  final List<TextEditingController> _controllers = List.generate(
    6,
    (index) => TextEditingController(),
  );
  final List<FocusNode> _focusNodes = List.generate(6, (index) => FocusNode());

  /// Email passed directly as constructor parameter — avoids fragile
  /// [ModalRoute.of] lookups that can return null in certain lifecycle phases.
  String get _email => widget.email;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = context.read<EmailVerificationProvider>();
      provider.startResendTimer();
      // Auto-send a fresh OTP when redirected from login (unverified email)
      if (_email.isNotEmpty) {
        provider.resendEmailVerification(_email);
      }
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

  /// On successful verification, save tokens and navigate to success page.
  Future<void> _handleVerification(EmailVerificationProvider provider) async {
    if (_otpCode.length != 6) {
      ToastService.showError("Please enter the 6-digit code");
      return;
    }

    await provider.verifyEmail(_email, _otpCode);

    if (!context.mounted) return;

    if (provider.errorMessage == null) {
      // Token saving already handled in provider; navigate to success page
      Navigator.pushNamedAndRemoveUntil(
        context,
        AppRoutes.passwordSuccess,
        (route) => false,
        arguments: {
          'title': 'Email Verified!',
          'subtitle':
              'Your email has been successfully verified. You can now access all features of Eduverse.',
          'buttonText': 'Back to Home',
          'email': _email,
        },
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final emailVerificationProvider = Provider.of<EmailVerificationProvider>(
      context,
    );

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
                _HeaderSection(email: _email),
                const SizedBox(height: 40),
                _OtpSection(controllers: _controllers, focusNodes: _focusNodes),
                const SizedBox(height: 24),
                _ResendTimer(email: _email),
                const SizedBox(height: 40),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: emailVerificationProvider.isLoading
                        ? null
                        : () => _handleVerification(emailVerificationProvider),
                    child: emailVerificationProvider.isLoading
                        ? const CircularProgressIndicator(color: Colors.white)
                        : const Text("Verify & Continue"),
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

/// --- Private Components ---

class _HeaderSection extends StatelessWidget {
  final String email;
  const _HeaderSection({required this.email});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Verify Your Code",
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
  final String email;
  const _ResendTimer({required this.email});

  @override
  Widget build(BuildContext context) {
    return Consumer<EmailVerificationProvider>(
      builder: (context, provider, _) {
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              provider.canResendCode
                  ? "Didn't receive the code? "
                  : "Resend code in ",
              style: const TextStyle(color: Color(0xFF6B7280), fontSize: 14),
            ),
            GestureDetector(
              onTap: provider.canResendCode
                  ? () => provider.resendEmailVerification(email)
                  : null,
              child: Text(
                provider.canResendCode
                    ? "Resend"
                    : "${provider.resendTimerSeconds}s",
                style: TextStyle(
                  color: provider.canResendCode
                      ? const Color(0xFF2563EB)
                      : const Color(0xFF9CA3AF),
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _BackButton extends StatelessWidget {
  const _BackButton();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF9FAFB),
        shape: BoxShape.circle,
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: IconButton(
        icon: const Icon(Icons.keyboard_arrow_left, color: Color(0xFF374151)),
        onPressed: () => Navigator.pop(context),
      ),
    );
  }
}
