import 'package:edtech/global/core/routes/app_routes.dart';
import 'package:edtech/global/core/services/toast_service.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/password_reset_provider.dart';
import '../../../../global/core/widgets/app_back_button.dart';
import '../../../../global/core/widgets/auth_button.dart';

/// Page for initiating the forgot-password flow.
/// Uses [PasswordResetProvider] to send OTP to the user's email.
class ForgotPasswordPage extends StatefulWidget {
  const ForgotPasswordPage({super.key});

  @override
  State<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage> {
  final _emailController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  void _handleForgotPassword() async {
    if (_formKey.currentState!.validate()) {
      final passwordResetProvider = context.read<PasswordResetProvider>();
      await passwordResetProvider.forgotPassword(_emailController.text.trim());

      if (mounted) {
        if (passwordResetProvider.errorMessage != null) {
          ToastService.showError(passwordResetProvider.errorMessage!);
        } else {
          ToastService.showSuccess('Verification code sent successfully!');
          // NAVIGATE TO RESET VERIFICATION PAGE
          Navigator.pushNamed(context, AppRoutes.resetVerification);
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: SingleChildScrollView(
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 20),
                  const AppBackButton(),
                  const SizedBox(height: 40),
                  const _HeaderSection(),
                  const SizedBox(height: 32),
                  _ForgotForm(
                    emailController: _emailController,
                    onSendPressed: _handleForgotPassword,
                  ),
                ],
              ),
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
            color: Theme.of(context).colorScheme.onSurface,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          "Don't worry! It happens. Please enter your details.",
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
            fontSize: 14,
            height: 1.5,
          ),
        ),
      ],
    );
  }
}

class _ForgotForm extends StatelessWidget {
  final TextEditingController emailController;
  final VoidCallback onSendPressed;

  const _ForgotForm({
    required this.emailController,
    required this.onSendPressed,
  });

  @override
  Widget build(BuildContext context) {
    final passwordResetProvider = Provider.of<PasswordResetProvider>(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Email Address",
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurface,
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: emailController,
          decoration: InputDecoration(hintText: "joy411935@gmail.com"),
          keyboardType: TextInputType.emailAddress,
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Email address is required';
            }
            final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
            if (!emailRegex.hasMatch(value)) {
              return 'Please enter a valid email address';
            }
            return null;
          },
        ),
        const SizedBox(height: 20),
        Text(
          "We'll send you a verification code to reset your password.",
          style: TextStyle(
            color: Theme.of(context).colorScheme.primary,
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 32),
        AuthButton(
          text: "Send Verification Code",
          isLoading: passwordResetProvider.isLoading,
          onPressed: onSendPressed,
        ),
      ],
    );
  }
}


