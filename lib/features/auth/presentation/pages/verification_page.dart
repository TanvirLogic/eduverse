import 'package:edtech/global/core/routes/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';

class VerificationPage extends StatefulWidget {
  const VerificationPage({super.key});

  @override
  State<VerificationPage> createState() => _VerificationPageState();
}

class _VerificationPageState extends State<VerificationPage> {
  final List<TextEditingController> _controllers = List.generate(6, (index) => TextEditingController());
  final List<FocusNode> _focusNodes = List.generate(6, (index) => FocusNode());

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AuthProvider>().startResendTimer();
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
    final authProvider = Provider.of<AuthProvider>(context);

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
                _HeaderSection(email: authProvider.user?.email ?? ""),
                const SizedBox(height: 40),
                _OtpSection(controllers: _controllers, focusNodes: _focusNodes),
                const SizedBox(height: 24),
                const _ResendTimer(),
                const SizedBox(height: 40),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: authProvider.isLoading
                        ? null
                        : () async {
                            if (_otpCode.length == 6) {
                            final authProvider = context.read<AuthProvider>();
                            // If we come from forgot password, use reset otp flow
                            if (ModalRoute.of(context)?.settings.name == AppRoutes.forgotPassword || 
                                authProvider.user?.token == null) {
                              // Likely forgot password flow if token is null or navigated from forgot password
                              final bool success = await authProvider.verifyResetOtp(
                                authProvider.user?.email ?? "",
                                _otpCode,
                              );
                              
                              if (context.mounted) {
                                if (success) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('OTP verified successfully!'),
                                      backgroundColor: Colors.green,
                                    ),
                                  );
                                  Navigator.pushNamed(context, AppRoutes.resetPassword);
                                } else {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(authProvider.errorMessage ?? 'Verification failed'),
                                      backgroundColor: Colors.red,
                                    ),
                                  );
                                }
                              }
                            } else {
                              // Registration verification flow
                              await authProvider.verifyEmail(
                                authProvider.user?.email ?? "",
                                _otpCode,
                              );

                              if (context.mounted) {
                                if (authProvider.errorMessage != null) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(authProvider.errorMessage!),
                                      backgroundColor: Colors.red,
                                    ),
                                  );
                                } else if (authProvider.user?.token != null) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('Email verified successfully!'),
                                      backgroundColor: Colors.green,
                                    ),
                                  );
                                  // Navigate to success page or home
                                  Navigator.pushNamedAndRemoveUntil(
                                    context,
                                    AppRoutes.passwordSuccess,
                                    (route) => false,
                                  );
                                }
                              }
                            }
                          } else {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text("Please enter the 6-digit code")),
                              );
                            }
                          },
                    child: authProvider.isLoading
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
                    child: Text("-", style: TextStyle(color: Color(0xFFE5E7EB), fontSize: 24)),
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
    return Consumer<AuthProvider>(
      builder: (context, authProvider, _) {
        return Center(
          child: GestureDetector(
            onTap: authProvider.canResendCode
                ? () {
                    authProvider.startResendTimer();
                    // Call resend API here in future
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Verification code resent!")),
                    );
                  }
                : null,
            child: Text(
              authProvider.canResendCode
                  ? "Resend Code"
                  : "Resend in ${authProvider.resendTimerSeconds}s",
              style: TextStyle(
                color: authProvider.canResendCode ? const Color(0xFF2563EB) : Colors.grey,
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