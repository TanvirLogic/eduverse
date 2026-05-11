import 'package:edtech/global/core/constants/images/images.dart';
import 'package:edtech/global/core/routes/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';

class PasswordSuccessPage extends StatelessWidget {
  const PasswordSuccessPage({super.key});

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    final title = args?['title'] as String? ?? "Congrats!";
    final subtitle = args?['subtitle'] as String? ?? "Your operation was completed successfully.";
    final buttonText = args?['buttonText'] as String? ?? "Continue";
    final email = args?['email'] as String?;

    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: constraints.maxHeight,
                ),
                child: IntrinsicHeight(
                  child: Column(
                    children: [
                      const Expanded(flex: 2, child: SizedBox.shrink()),
                      const _SuccessIllustration(),
                      const SizedBox(height: 60),
                      _SuccessMessage(title: title, subtitle: subtitle),
                      const Expanded(flex: 3, child: SizedBox.shrink()),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () async {
                            final authProvider = context.read<AuthProvider>();
                            // Try to get email from provider first, then arguments
                            final userEmail = authProvider.user?.email ?? email;
                            
                            Navigator.pushNamedAndRemoveUntil(
                              context,
                              AppRoutes.login,
                              (route) => false,
                              arguments: userEmail != null ? {'email': userEmail} : null,
                            );
                          },
                          child: Text(buttonText),
                        ),
                      ),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

/// --- Private Components ---

class _SuccessIllustration extends StatelessWidget {
  const _SuccessIllustration();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        height: 280,
        width: 280,
        child: Image.asset(Images.passwordSuccess),
      ),
    );
  }
}

class _SuccessMessage extends StatelessWidget {
  final String title;
  final String subtitle;

  const _SuccessMessage({required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    final isLight = Theme.of(context).brightness == Brightness.light;
    
    return Column(
      children: [
        Text(
          title,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.bold,
            height: 1.2,
            color: isLight ? const Color(0xFF1F2937) : Colors.white,
          ),
        ),
        const SizedBox(height: 16),
        Text(
          subtitle,
          textAlign: TextAlign.center,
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
