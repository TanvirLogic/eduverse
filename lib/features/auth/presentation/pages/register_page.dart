import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../global/core/routes/app_routes.dart';
import '../providers/auth_provider.dart';
import '../widgets/auth_button.dart';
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
                  onGenderChanged: (val) => setState(() => _selectedGender = val),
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

class _RegistrationForm extends StatelessWidget {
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
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CustomTextField(
          label: "Full name",
          hint: "Enter your name",
          isRequired: true,
          controller: nameController,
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
        ),
        const SizedBox(height: 20),
        CustomTextField(
          label: "Username",
          hint: "Enter your Username",
          isRequired: true,
          controller: usernameController,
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
        const _InputLabel(label: "Phone Number", isRequired: true),
        const SizedBox(height: 8),
        TextFormField(
          controller: phoneController,
          keyboardType: TextInputType.phone,
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Phone number is required';
            }
            if (value.length < 10) {
              return 'Please enter a valid phone number';
            }
            return null;
          },
          decoration: const InputDecoration(
            hintText: "Enter your Number",
            prefixIcon: Padding(
              padding: EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text("+088", style: TextStyle(fontSize: 14)),
                  Icon(Icons.keyboard_arrow_down, size: 18),
                  SizedBox(width: 8),
                  SizedBox(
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
          controller: emailController,
          keyboardType: TextInputType.emailAddress,
          prefixIcon: const Icon(Icons.email_outlined, size: 20),
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Email address is required';
            }
            final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
            if (!emailRegex.hasMatch(value)) {
              return 'Enter a valid email (e.g., name@example.com)';
            }
            return null;
          },
        ),
        const SizedBox(height: 20),
        CustomTextField(
          label: "Password",
          hint: "Enter your Password",
          isRequired: true,
          isObscure: true,
          controller: passwordController,
          prefixIcon: const Icon(Icons.lock_outline, size: 20),
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Password is required';
            }
            if (value.length < 8) {
              return 'Password must be at least 8 characters for security';
            }
            if (!value.contains(RegExp(r'[A-Z]'))) {
              return 'Add at least one uppercase letter';
            }
            if (!value.contains(RegExp(r'[0-9]'))) {
              return 'Add at least one number';
            }
            return null;
          },
        ),
        const SizedBox(height: 20),
        const _InputLabel(label: "Gender", isRequired: true),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          value: selectedGender,
          validator: (value) => value == null ? 'Please select your gender' : null,
          decoration: const InputDecoration(hintText: "Select your gender"),
          items: ['Male', 'Female']
              .map((e) => DropdownMenuItem(value: e, child: Text(e)))
              .toList(),
          onChanged: onGenderChanged,
          icon: const Icon(Icons.keyboard_arrow_down),
        ),
        const SizedBox(height: 20),
        CustomTextField(
          label: "Age",
          hint: "Enter your Age",
          isRequired: true,
          controller: ageController,
          keyboardType: TextInputType.number,
          prefixIcon: const Icon(Icons.calendar_today_outlined, size: 20),
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Age is required';
            }
            final age = int.tryParse(value);
            if (age == null || age < 5 || age > 100) {
              return 'Please enter a valid age (5-100)';
            }
            return null;
          },
        ),
        const SizedBox(height: 20),
        const _InputLabel(label: "Role Select", isRequired: true),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _RoleCard(
                label: "Student",
                isSelected: selectedRole == 'Student',
                onTap: () => onRoleChanged('Student'),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _RoleCard(
                label: "Mentor",
                isSelected: selectedRole == 'Mentor',
                onTap: () => onRoleChanged('Mentor'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 32),
        AuthButton(
          text: "Register",
          isLoading: authProvider.isLoading,
          onPressed: () async {
            if (formKey.currentState!.validate()) {
              // Explicit mapping for clarity
              final genderInt = (selectedGender == 'Female') ? 1 : 0;
              
              // Role is already in the correct format (STUDENT, MENTOR)
              final roleEnum = selectedRole.toUpperCase();

              await authProvider.register(
                name: nameController.text.trim(),
                username: usernameController.text.trim(),
                email: emailController.text.trim(),
                dob: "2000-01-01", // API expects YYYY-MM-DD
                password: passwordController.text,
                phone: phoneController.text.trim(),
                gender: genderInt,
                role: roleEnum,
              );

              if (context.mounted) {
                if (authProvider.errorMessage != null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(authProvider.errorMessage!),
                      backgroundColor: Colors.redAccent,
                    ),
                  );
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Registration successful! Please verify your email.'),
                      backgroundColor: Colors.green,
                    ),
                  );
                  Navigator.pushNamed(
                    context,
                    AppRoutes.verification,
                    arguments: {'type': 'registration'},
                  );
                }
              }
            }
          },
        ),
      ],
    );
  }
}

class _RoleCard extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _RoleCard({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isLight = Theme.of(context).brightness == Brightness.light;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
        decoration: BoxDecoration(
          color: isLight ? const Color(0xFFF9FAFB) : const Color(0xFF1F2937),
          borderRadius: BorderRadius.circular(15),
          border: Border.all(
            color: isSelected ? const Color(0xFF2563EB) : Colors.transparent,
            width: 2,
          ),
        ),
        child: Row(
          children: [
            Icon(
              isSelected ? Icons.radio_button_checked : Icons.radio_button_off,
              color: isSelected ? const Color(0xFF2563EB) : const Color(0xFF9CA3AF),
            ),
            const SizedBox(width: 12),
            Text(
              label,
              style: TextStyle(
                color: isSelected
                    ? (isLight ? const Color(0xFF374151) : Colors.white)
                    : const Color(0xFF9CA3AF),
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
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
          color: Theme.of(context).brightness == Brightness.light
              ? const Color(0xFF374151)
              : const Color(0xFFE5E7EB),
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

class _BackButton extends StatelessWidget {
  const _BackButton();

  @override
  Widget build(BuildContext context) {
    final isLight = Theme.of(context).brightness == Brightness.light;
    return Container(
      decoration: BoxDecoration(
        color: isLight ? const Color(0xFFF9FAFB) : const Color(0xFF1F2937),
        shape: BoxShape.circle,
        border: Border.all(
          color: isLight ? const Color(0xFFE5E7EB) : const Color(0xFF374151),
        ),
      ),
      child: IconButton(
        icon: Icon(
          Icons.keyboard_arrow_left,
          color: isLight ? const Color(0xFF374151) : Colors.white,
        ),
        onPressed: () => Navigator.pop(context),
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
        const Text(
          "Already have an account? ",
          style: TextStyle(color: Color(0xFF6B7280)),
        ),
        GestureDetector(
          onTap: () => Navigator.pop(context),
          child: const Text(
            "Log in",
            style: TextStyle(
              color: Color(0xFF2563EB),
              fontWeight: FontWeight.bold,
              decoration: TextDecoration.underline,
            ),
          ),
        ),
      ],
    );
  }
}
