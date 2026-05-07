import 'package:edtech/global/core/routes/app_routes.dart';
import 'package:flutter/material.dart';

class ForgotPasswordPage extends StatelessWidget {
  const ForgotPasswordPage({super.key});

  @override
  Widget build(BuildContext context) {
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
                const _HeaderSection(),
                const SizedBox(height: 32),
                const _ForgotForm(),
                const SizedBox(height: 32),
                const _RecoveryDivider(),
                const SizedBox(height: 24),
                const _RecoveryOptions(),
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
  const _HeaderSection();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Forgot Password?",
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: Theme.of(context).brightness == Brightness.light
                ? const Color(0xFF1F2937)
                : Colors.white,
          ),
        ),
        const SizedBox(height: 12),
        const Text(
          "Don't worry! It happens. Please enter your details.",
          style: TextStyle(color: Color(0xFF6B7280), fontSize: 14, height: 1.5),
        ),
      ],
    );
  }
}

class _ForgotForm extends StatelessWidget {
  const _ForgotForm();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Email or Number",
          style: TextStyle(
            color: Color(0xFF374151),
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
        const SizedBox(height: 8),
        const TextField(
          decoration: InputDecoration(hintText: "joy411935@gmail.com"),
        ),
        const SizedBox(height: 20),
        const Text(
          "We'll send you a verification code to reset your password.",
          style: TextStyle(
            color: Color(0xFF2563EB),
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 32),
        // This button automatically takes full width due to our ThemeData
        ElevatedButton(
          onPressed: () {
            // Navigate to verification page
            Navigator.pushNamed(context, AppRoutes.verification);
          },
          child: const Text("Send Verification Code"),
        ),
      ],
    );
  }
}

class _RecoveryDivider extends StatelessWidget {
  const _RecoveryDivider();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: const [
        Expanded(child: Divider(color: Color(0xFFE5E7EB))),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            "or recover using",
            style: TextStyle(color: Color(0xFF9CA3AF), fontSize: 12),
          ),
        ),
        Expanded(child: Divider(color: Color(0xFFE5E7EB))),
      ],
    );
  }
}

class _RecoveryOptions extends StatelessWidget {
  const _RecoveryOptions();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _SmallSocialButton(
            icon: Icons.email_outlined,
            label: "Email",
            onPressed: () {},
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _SmallSocialButton(
            icon: Icons.phone_outlined,
            label: "Sms",
            onPressed: () {},
          ),
        ),
      ],
    );
  }
}

class _SmallSocialButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  const _SmallSocialButton({
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 56,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          backgroundColor: const Color(0xFFF9FAFB),
          side: BorderSide.none,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: const Color(0xFF2563EB), size: 20),
            const SizedBox(width: 8),
            Text(
              label,
              style: const TextStyle(
                color: Color(0xFF374151),
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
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
