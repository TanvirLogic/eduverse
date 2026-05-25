import 'package:edtech/global/core/constants/images/images.dart';
import 'package:edtech/global/core/routes/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../auth/presentation/providers/auth_provider.dart';

/// Initial loading screen: tries auto-login via token refresh, then routes to
/// the correct profile page (STUDENT/MENTOR) or login on failure.
class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  @override
  void initState() {
    super.initState();
    _handleStartUp();
  }

  void _handleStartUp() async {
    final authProvider = context.read<AuthProvider>();

    // Wait for the splash duration
    await Future.delayed(const Duration(seconds: 3));

    // Try to refresh token
    final bool isLoggedIn = await authProvider.tryRefreshToken();

    if (mounted) {
      if (isLoggedIn) {
        final role = await authProvider.getUserRole();
        if (!mounted) return;
        if (role == 'MENTOR') {
          Navigator.pushReplacementNamed(context, AppRoutes.mentorProfilePage);
        } else {
          Navigator.pushReplacementNamed(context, AppRoutes.profilePage);
        }
      } else {
        Navigator.pushReplacementNamed(context, AppRoutes.login);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(Images.splash, width: 200, height: 200),
            const SizedBox(height: 24),

          ],
        ),
      ),
    );
  }
}
