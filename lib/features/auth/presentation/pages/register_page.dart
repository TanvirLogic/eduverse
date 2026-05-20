import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../global/core/routes/app_routes.dart';
import '../providers/auth_provider.dart';
import '../widgets/custom_text_field.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _usernameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _phoneController = TextEditingController();
  final _ageController = TextEditingController();
  String? _selectedGender;
  String _selectedRole = 'Student';

  @override
  void dispose() {
    _nameController.dispose();
    _usernameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _phoneController.dispose();
    _ageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: GestureDetector(
          onTap: () => FocusScope.of(context).unfocus(),
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 20),
                  const _BackButton(),
                  const SizedBox(height: 20),
                  const _HeaderSection(),
                  const SizedBox(height: 32),
                  _RegistrationForm(
                    formKey: _formKey,
                    nameController: _nameController,
                    usernameController: _usernameController,
                    emailController: _emailController,
                    passwordController: _passwordController,
                    phoneController: _phoneController,
                    ageController: _ageController,
                    selectedGender: _selectedGender,
                    selectedRole: _selectedRole,
                    onGenderChanged: (val) =>
                        setState(() => _selectedGender = val),
                    onRoleChanged: (val) => setState(() => _selectedRole = val),
                  ),
                  const SizedBox(height: 40),
                  const _FooterSection(),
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

class _HeaderSection extends StatelessWidget {
  const _HeaderSection();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Create your account",
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: Theme.of(context).brightness == Brightness.light
                ? const Color(0xFF1F2937)
                : Colors.white,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          "Join our community and get started",
          style: TextStyle(color: Color(0xFF6B7280), fontSize: 14),
        ),
      ],
    );
  }
}

class _RegistrationForm extends StatefulWidget {
  final GlobalKey<FormState> formKey;
  final TextEditingController nameController;
  final TextEditingController usernameController;
  final TextEditingController emailController;
  final TextEditingController passwordController;
  final TextEditingController phoneController;
  final TextEditingController ageController;
  final String? selectedGender;
  final String selectedRole;
  final ValueChanged<String?> onGenderChanged;
  final ValueChanged<String> onRoleChanged;

  const _RegistrationForm({
    required this.formKey,
    required this.nameController,
    required this.usernameController,
    required this.emailController,
    required this.passwordController,
    required this.phoneController,
    required this.ageController,
    this.selectedGender,
    required this.selectedRole,
    required this.onGenderChanged,
    required this.onRoleChanged,
  });

  @override
  State<_RegistrationForm> createState() => _RegistrationFormState();
}

class _RegistrationFormState extends State<_RegistrationForm> {
  String? _emailError;
  final FocusNode _emailFocusNode = FocusNode();

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CustomTextField(
          label: "Full name",
          hint: "Enter your name",
          isRequired: true,
          controller: widget.nameController,
          prefixIcon: const Icon(Icons.person_outline, size: 20),
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Please enter your full name';
            }
            if (value.trim().split(' ').length < 2) {
              return 'Please enter at least two names';
            }
            return null;
          },
          onChanged: (value) {
            if (value.isNotEmpty) {
              // Split the name into words, capitalize only first letter of each word
              final words = value.trim().split(' ');
              final capitalizedWords = words.map((word) {
                if (word.isEmpty) return word;
                if (word.length == 1) return word.toUpperCase();
                return word[0].toUpperCase() + word.substring(1);
              }).toList();

              final formattedName = capitalizedWords.join(' ');

              // Only update if the text has actually changed to avoid cursor issues
              if (widget.nameController.text != formattedName) {
                widget.nameController.value = TextEditingValue(
                  text: formattedName,
                  selection: widget.nameController.selection,
                );
              }
            }
          },
        ),
        const SizedBox(height: 20),
        CustomTextField(
          label: "Username",
          hint: "Enter your Username",
          isRequired: true,
          controller: widget.usernameController,
          prefixIcon: const Icon(Icons.alternate_email, size: 20),
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Username is required';
            }
            if (value.length < 3) {
              return 'Username must be at least 3 characters';
            }
            return null;
          },
        ),
        const SizedBox(height: 20),
        const _InputLabel(label: "Phone Number", isRequired: false),
        const SizedBox(height: 8),
        TextFormField(
          controller: widget.phoneController,
          keyboardType: TextInputType.phone,
          validator: (value) {
            if (value != null && value.isNotEmpty && value.length < 10) {
              return 'Please enter a valid phone number';
            }
            return null;
          },
          decoration: InputDecoration(
            hintText: "01XXXXXXXXX",
            prefixIcon: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text("+88", style: const TextStyle(fontSize: 14)),
                  const SizedBox(width: 8),
                  const SizedBox(
                    height: 24,
                    child: VerticalDivider(thickness: 1),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 20),
        CustomTextField(
          label: "Email",
          hint: "Enter your Email",
          isRequired: true,
          controller: widget.emailController,
          keyboardType: TextInputType.emailAddress,
          prefixIcon: const Icon(Icons.email_outlined, size: 20),
          focusNode: _emailFocusNode,
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Email address is required';
            }
            final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
            if (!emailRegex.hasMatch(value)) {
              return 'Enter a valid email';
            }
            if (_emailError != null) {
              return _emailError;
            }
            return null;
          },
        ),
        const SizedBox(height: 8),
        if (_emailError != null)
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () async {
                Navigator.pushNamed(
                  context,
                  AppRoutes.login,
                  arguments: {'email': widget.emailController.text.trim()},
                );
              },
              child: const Text(
                "Already have an account? Log in",
                style: TextStyle(
                  color: Color(0xFF2563EB),
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
        const SizedBox(height: 20),
        CustomTextField(
          label: "Password",
          hint: "Enter your Password",
          isRequired: true,
          isObscure: authProvider.isPasswordObscure,
          controller: widget.passwordController,
          prefixIcon: const Icon(Icons.lock_outline, size: 20),
          suffixIcon: IconButton(
            onPressed: () => authProvider.togglePasswordVisibility(),
            icon: Icon(
              authProvider.isPasswordObscure
                  ? Icons.visibility_off_outlined
                  : Icons.visibility_outlined,
              size: 20,
            ),
          ),
        ),
      ],
    );
  }
}

class _BackButton extends StatelessWidget {
  const _BackButton();

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: () => Navigator.pop(context),
      icon: const Icon(Icons.arrow_back_ios_new, size: 20),
      style: IconButton.styleFrom(
        padding: const EdgeInsets.all(8),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: Theme.of(context).dividerColor),
        ),
      ),
    );
  }
}

class _FooterSection extends StatelessWidget {
  const _FooterSection();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          "Already have an account? ",
          style: TextStyle(
            color: Theme.of(context).brightness == Brightness.light
                ? const Color(0xFF6B7280)
                : Colors.grey.shade400,
            fontSize: 14,
          ),
        ),
        TextButton(
          onPressed: () => Navigator.pushNamed(context, AppRoutes.login),
          child: const Text(
            "Log in",
            style: TextStyle(
              color: Color(0xFF2563EB),
              fontWeight: FontWeight.w600,
              fontSize: 14,
            ),
          ),
        ),
      ],
    );
  }
}

class _InputLabel extends StatelessWidget {
  final String label;
  final bool isRequired;

  const _InputLabel({required this.label, this.isRequired = true});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: Theme.of(context).brightness == Brightness.light
                  ? const Color(0xFF374151)
                  : Colors.grey.shade300,
            ),
          ),
          if (isRequired)
            const Text(' *', style: TextStyle(color: Colors.red, fontSize: 14)),
        ],
      ),
    );
  }
}
