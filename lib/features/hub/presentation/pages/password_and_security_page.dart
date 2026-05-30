import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../global/core/widgets/app_back_button.dart';
import '../../../../global/core/widgets/auth_button.dart';
import '../../../auth/presentation/widgets/custom_text_field.dart';
import '../../../../global/core/services/toast_service.dart';
import '../providers/change_password_provider.dart';

class PasswordAndSecurityPage extends StatefulWidget {
  const PasswordAndSecurityPage({super.key});

  @override
  State<PasswordAndSecurityPage> createState() => _PasswordAndSecurityPageState();
}

class _PasswordAndSecurityPageState extends State<PasswordAndSecurityPage> {
  final _formKey = GlobalKey<FormState>();
  final _currentPasswordController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _isCurrentObscure = true;
  bool _isNewObscure = true;
  bool _isConfirmObscure = true;

  @override
  void dispose() {
    _currentPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate()) return;

    final provider = context.read<ChangePasswordProvider>();
    await provider.changePassword(
      _currentPasswordController.text,
      _newPasswordController.text,
    );

    if (mounted && provider.errorMessage == null) {
      ToastService.showSuccess('Password changed successfully!');
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      body: SafeArea(
        child: GestureDetector(
          onTap: () => FocusScope.of(context).unfocus(),
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 20),
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: AppBackButton(),
                  ),
                  const SizedBox(height: 40),
                  Text(
                    'Change password',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                      color: cs.onSurface,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Use at least 8 characters with a mix of letters, numbers, and symbols.',
                    style: TextStyle(
                      fontSize: 14,
                      color: cs.onSurface.withValues(alpha: 0.6),
                      fontWeight: FontWeight.w500,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 24),
                  CustomTextField(
                    label: 'Current Password',
                    hint: '••••••••••••••',
                    isRequired: true,
                    isObscure: _isCurrentObscure,
                    controller: _currentPasswordController,
                    suffixIcon: IconButton(
                      icon: Icon(
                        _isCurrentObscure
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                        size: 20,
                      ),
                      onPressed: () =>
                          setState(() => _isCurrentObscure = !_isCurrentObscure),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) return 'Current password is required';
                      return null;
                    },
                  ),
                  const SizedBox(height: 20),
                  CustomTextField(
                    label: 'New Password',
                    hint: '••••••••••••••',
                    isRequired: true,
                    isObscure: _isNewObscure,
                    controller: _newPasswordController,
                    suffixIcon: IconButton(
                      icon: Icon(
                        _isNewObscure
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                        size: 20,
                      ),
                      onPressed: () =>
                          setState(() => _isNewObscure = !_isNewObscure),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) return 'New password is required';
                      if (value.length < 8) return 'Must be at least 8 characters';
                      return null;
                    },
                  ),
                  const SizedBox(height: 20),
                  CustomTextField(
                    label: 'Confirm Password',
                    hint: '••••••••••••••',
                    isRequired: true,
                    isObscure: _isConfirmObscure,
                    controller: _confirmPasswordController,
                    suffixIcon: IconButton(
                      icon: Icon(
                        _isConfirmObscure
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                        size: 20,
                      ),
                      onPressed: () =>
                          setState(() => _isConfirmObscure = !_isConfirmObscure),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) return 'Please confirm your password';
                      if (value != _newPasswordController.text) return 'Passwords do not match';
                      return null;
                    },
                  ),
                  const SizedBox(height: 32),
                  Consumer<ChangePasswordProvider>(
                    builder: (context, provider, _) => AuthButton(
                      text: 'Submit',
                      isLoading: provider.isLoading,
                      onPressed: _handleSubmit,
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
