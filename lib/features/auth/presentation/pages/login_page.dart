import 'package:edtech/global/core/constants/images/images.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../global/core/routes/app_routes.dart';
import '../providers/auth_provider.dart';
import '../widgets/auth_button.dart';
import '../widgets/custom_text_field.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _checkAutoFillEmail();
  }

  void _checkAutoFillEmail() async {
    final authProvider = context.read<AuthProvider>();

    // 1. Check for persisted email (from registration or previous login attempt)
    final cachedEmail = await authProvider.getPersistedEmail();
    if (cachedEmail != null && mounted) {
      _emailController.text = cachedEmail;
      return;
    }

    // 2. Fallback to route arguments (Unverified login/Password Reset flow)
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final args =
          ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
      if (args != null && args.containsKey('email')) {
        _emailController.text = args['email'];
      }
    });
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _handleLogin() async {
    if (_formKey.currentState!.validate()) {
      final authProvider = context.read<AuthProvider>();
      await authProvider.login(
        _emailController.text.trim(),
        _passwordController.text,
      );

      if (mounted) {
        if (authProvider.user?.token != null) {
          // Success toast handled by AuthProvider
          // Route based on user role
          final role = await authProvider.getUserRole();
          if (role == 'MENTOR') {
            Navigator.pushReplacementNamed(
              context,
              AppRoutes.mentorProfilePage,
            );
          } else {
            Navigator.pushReplacementNamed(context, AppRoutes.profilePage);
          }
        } else if (authProvider.errorMessage == 'EMAIL_NOT_VERIFIED') {
          // Info toast handled by VerificationPage/AuthProvider
          Navigator.pushNamed(
            context,
            AppRoutes.verification,
            arguments: {
              'type': 'registration',
              'email': _emailController.text
                  .trim(), // Ensure email is passed for verification
            },
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: PopScope(
        canPop: false,
        child: SafeArea(
          child: GestureDetector(
            onTap: () => FocusScope.of(context).unfocus(),
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const _AppLogo(),
                    const SizedBox(height: 32),
                    const _WelcomeText(),
                    const SizedBox(height: 40),
                    _LoginForm(
                      emailController: _emailController,
                      passwordController: _passwordController,
                      onLoginPressed: _handleLogin,
                    ),
                    const SizedBox(height: 24),
                    const _SocialDivider(),
                    const SizedBox(height: 24),
                    const _GoogleButton(),
                    const SizedBox(height: 40),
                    const _Footer(),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _AppLogo extends StatelessWidget {
  const _AppLogo();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        height: 80,
        width: 80,
        child: Image.asset(Images.appIcon),
      ),
    );
  }
}

class _WelcomeText extends StatelessWidget {
  const _WelcomeText();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text("Welcome back!", style: const TextStyle(fontSize: 32)),
            const SizedBox(width: 8),
            Text("👋", style: const TextStyle(fontSize: 24)),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          "Sign in to continue to your account",
          style: const TextStyle(color: Color(0xFF6B7280), fontSize: 14),
        ),
      ],
    );
  }
}

class _LoginForm extends StatelessWidget {
  final TextEditingController emailController;
  final TextEditingController passwordController;
  final VoidCallback onLoginPressed;

  const _LoginForm({
    required this.emailController,
    required this.passwordController,
    required this.onLoginPressed,
  });

  @override
  Widget build(BuildContext context) {
    // Email field does NOT depend on provider state → no rebuild needed
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CustomTextField(
          label: "Email",
          hint: "e.g. name@example.com",
          isRequired: true,
          controller: emailController,
          keyboardType: TextInputType.emailAddress,
          prefixIcon: const Icon(Icons.email_outlined, size: 20),
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Email address cannot be empty';
            }
            final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
            if (!emailRegex.hasMatch(value)) {
              return 'Please enter a valid email (e.g., name@example.com)';
            }
            return null;
          },
        ),
        const SizedBox(height: 20),
        // Password field depends on isPasswordObscure → wrap in Consumer
        Consumer<AuthProvider>(
          builder: (context, authProvider, _) => CustomTextField(
            label: "Password",
            hint: "••••••••",
            isRequired: true,
            isObscure: authProvider.isPasswordObscure,
            controller: passwordController,
            prefixIcon: const Icon(Icons.lock_outline, size: 20),
            suffixIcon: IconButton(
              onPressed: () => authProvider.togglePasswordVisibility(),
              icon: Icon(
                authProvider.isPasswordObscure
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
                size: 20,
                color: const Color(0xFF9CA3AF),
              ),
            ),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Password is required to sign in';
              }
              if (value.length < 6) {
                return 'Password must be at least 6 characters long';
              }
              // Adding a check for spaces which is a common source of error
              if (value.contains(' ')) {
                return 'Password cannot contain spaces';
              }
              return null;
            },
          ),
        ),
        Align(
          alignment: Alignment.centerRight,
          child: TextButton(
            onPressed: () {
              // Navigate to forgot password page
              Navigator.pushNamed(context, AppRoutes.forgotPassword);
            },
            child: const Text(
              "Forgot Password?",
              style: TextStyle(
                color: Color(0xFF4B5563),
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        // Login button depends on isLoginLoading → wrap in Consumer
        Consumer<AuthProvider>(
          builder: (context, authProvider, _) => AuthButton(
            text: "Login",
            isLoading: authProvider.isLoginLoading,
            onPressed: authProvider.isGoogleLoading ? () {} : onLoginPressed,
          ),
        ),
      ],
    );
  }
}

class _SocialDivider extends StatelessWidget {
  const _SocialDivider();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Expanded(child: Divider(color: Color(0xFFE5E7EB))),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            "or continue with",
            style: const TextStyle(color: Color(0xFF9CA3AF), fontSize: 12),
          ),
        ),
        const Expanded(child: Divider(color: Color(0xFFE5E7EB))),
      ],
    );
  }
}

class _GoogleButton extends StatelessWidget {
  const _GoogleButton();

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, authProvider, _) => SizedBox(
        width: double.infinity,
        height: 56,
        child: OutlinedButton(
          onPressed: authProvider.isGoogleLoading || authProvider.isLoginLoading
              ? null
              : () async {
                  await authProvider.signInWithGoogle();
                  if (context.mounted && authProvider.user?.token != null) {
                    // Route based on user role — same logic as email login
                    final role = await authProvider.getUserRole();
                    if (role == 'MENTOR') {
                      Navigator.pushReplacementNamed(
                        context,
                        AppRoutes.mentorProfilePage,
                      );
                    } else {
                      Navigator.pushReplacementNamed(
                        context,
                        AppRoutes.profilePage,
                      );
                    }
                  }
                },
          style: OutlinedButton.styleFrom(
            backgroundColor: Theme.of(context).brightness == Brightness.light
                ? const Color(0xFFF9FAFB)
                : const Color(0xFF1F2937),
            side: BorderSide.none,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(30),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (authProvider.isGoogleLoading)
                const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      Color(0xFF374151),
                    ),
                  ),
                )
              else ...[
                Image.asset(Images.googleIcon, height: 20),
                const SizedBox(width: 8),
                const Text(
                  "Login with Google",
                  style: TextStyle(
                    color: Color(0xFF374151),
                    fontWeight: FontWeight.w500,
                    fontSize: 15,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _Footer extends StatelessWidget {
  const _Footer();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Text(
          "Didn't have an account? ",
          style: TextStyle(color: Color(0xFF6B7280), fontSize: 14),
        ),
        GestureDetector(
          onTap: () {
            Navigator.pushNamed(context, AppRoutes.register);
          },
          child: const Text(
            "Create Account",
            style: TextStyle(
              color: Color(0xFF2563EB),
              fontWeight: FontWeight.bold,
              fontSize: 14,
              decoration: TextDecoration.underline,
            ),
          ),
        ),
      ],
    );
  }
}
