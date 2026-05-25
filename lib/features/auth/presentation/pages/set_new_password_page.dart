import 'package:edtech/global/core/routes/app_routes.dart';
import 'package:edtech/global/core/services/toast_service.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/password_reset_provider.dart';
import '../widgets/app_back_button.dart';
import '../widgets/auth_button.dart';

/// Page for setting a new password after OTP verification.
/// Uses [PasswordResetProvider] which stores [resetEmail] and [resetCode]
/// from the previous step (instead of misusing UserEntity fields).
class SetNewPasswordPage extends StatefulWidget {
  const SetNewPasswordPage({super.key});

  @override
  State<SetNewPasswordPage> createState() => _SetNewPasswordPageState();
}

class _SetNewPasswordPageState extends State<SetNewPasswordPage> {
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _handleSubmit() async {
    if (_formKey.currentState!.validate()) {
      final passwordResetProvider = context.read<PasswordResetProvider>();

      // Retrieve email and code from PasswordResetProvider's dedicated fields
      final email = passwordResetProvider.resetEmail ?? "";
      final code = passwordResetProvider.resetCode ?? "";

      if (email.isEmpty || code.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Session expired. Please restart the forgot password process.',
            ),
            backgroundColor: Colors.redAccent,
          ),
        );
        Navigator.pushNamedAndRemoveUntil(
          context,
          AppRoutes.login,
          (route) => false,
        );
        return;
      }

      final success = await passwordResetProvider.resetPassword(
        email,
        code,
        _passwordController.text,
      );

      if (mounted) {
        if (success) {
          ToastService.showSuccess('Password reset successful! Please login.');
          Navigator.pushNamedAndRemoveUntil(
            context,
            AppRoutes.passwordSuccess,
            (route) => false,
            arguments: {
              'title': 'Password Changed!',
              'subtitle':
                  'Your password has been successfully reset. You can now use your new password to log in.',
              'buttonText': 'Back to Login',
            },
          );
        } else {
          ToastService.showError(
            passwordResetProvider.errorMessage ?? 'Password reset failed',
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final passwordResetProvider = Provider.of<PasswordResetProvider>(context);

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
                  _PasswordForm(
                    passwordController: _passwordController,
                    confirmPasswordController: _confirmPasswordController,
                  ),
                  const SizedBox(height: 24),
                  AuthButton(
                    text: "Submit",
                    isLoading: passwordResetProvider.isLoading,
                    onPressed: _handleSubmit,
                  ),
                  const SizedBox(height: 20),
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
          "Set new password",
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: Theme.of(context).colorScheme.onSurface,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          "Use at least 8 characters with a mix of letters, numbers, and symbols.",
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

class _PasswordForm extends StatelessWidget {
  final TextEditingController passwordController;
  final TextEditingController confirmPasswordController;

  const _PasswordForm({
    required this.passwordController,
    required this.confirmPasswordController,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _LabeledInput(
          label: "New Password",
          hint: "••••••••",
          isRequired: true,
          isObscure: true,
          controller: passwordController,
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'New password is required';
            }
            if (value.length < 8) {
              return 'Password must be at least 8 characters';
            }
            return null;
          },
        ),
        const SizedBox(height: 24),
        _LabeledInput(
          label: "Confirm Password",
          hint: "••••••••",
          isRequired: true,
          isObscure: true,
          controller: confirmPasswordController,
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Confirm password is required';
            }
            if (value != passwordController.text) {
              return 'Passwords do not match';
            }
            return null;
          },
        ),
      ],
    );
  }
}

class _LabeledInput extends StatelessWidget {
  final String label;
  final String hint;
  final bool isRequired;
  final bool isObscure;
  final TextEditingController controller;
  final String? Function(String?)? validator;

  const _LabeledInput({
    required this.label,
    required this.hint,
    required this.controller,
    this.isRequired = false,
    this.isObscure = false,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _InputLabel(label: label, isRequired: isRequired),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          obscureText: isObscure,
          validator: validator,
          decoration: InputDecoration(hintText: hint),
        ),
      ],
    );
  }
}

class _InputLabel extends StatelessWidget {
  final String label;
  final bool isRequired;

  const _InputLabel({required this.label, this.isRequired = false});

  @override
  Widget build(BuildContext context) {
    return RichText(
      text: TextSpan(
        text: label,
        style: TextStyle(
          color: Theme.of(context).colorScheme.onSurface,
          fontWeight: FontWeight.w600,
          fontSize: 14,
        ),
        children: isRequired
            ? [
                const TextSpan(
                  text: ' *',
                  style: TextStyle(color: Colors.red),
                ),
              ]
            : [],
      ),
    );
  }
}


