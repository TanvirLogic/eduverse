import 'package:edtech/global/core/constants/images/images.dart';
import 'package:edtech/global/core/routes/app_routes.dart';
import 'package:flutter/material.dart';

class PasswordSuccessPage extends StatelessWidget {
  const PasswordSuccessPage({super.key});

  @override
  Widget build(BuildContext context) {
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
                      const _SuccessMessage(),
                      const Expanded(flex: 3, child: SizedBox.shrink()),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.pushNamedAndRemoveUntil(
                              context,
                              AppRoutes.login,
                              (route) => false,
                            );
                          },
                          child: const Text("Continue"),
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
  const _SuccessMessage();

  @override
  Widget build(BuildContext context) {
    final isLight = Theme.of(context).brightness == Brightness.light;
    
    return Column(
      children: [
        Text(
          "Congrats! Your\nPassword Change",
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.bold,
            height: 1.2,
            color: isLight ? const Color(0xFF1F2937) : Colors.white,
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          "Use at least 8 characters with a mix of\nletters, numbers, and symbols.",
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Color(0xFF6B7280),
            fontSize: 14,
            height: 1.5,
          ),
        ),
      ],
    );
  }
}