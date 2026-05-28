import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../mentor/presentation/providers/mentor_profile_provider.dart';
import '../../student/domain/usecases/update_profile_usecase.dart';
import '../../student/presentation/providers/edit_profile_provider.dart';
import '../../student/presentation/providers/student_profile_provider.dart';
import '../widgets/social_link_form_block_ui.dart';

// -------------------------------------------------------------------------
// MAIN PAGE STATEFUL ENTRY (No heavy UI layouts inside the build method)
// -------------------------------------------------------------------------
class EditProfilePage extends StatefulWidget {
  const EditProfilePage({super.key});

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  // Date picker helper — matches register page CalendarDatePicker
  Future<void> _showDatePicker() async {
    final cs = Theme.of(context).colorScheme;
    showModalBottomSheet(
      context: context,
      backgroundColor: cs.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (BuildContext context) {
        return Container(
          height: 450,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: cs.surface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: cs.onSurface.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                "Select Date of Birth",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: cs.onSurface,
                ),
              ),
              const SizedBox(height: 10),
              Expanded(
                child: Theme(
                  data: Theme.of(context).copyWith(
                    colorScheme: ColorScheme(
                      brightness: cs.brightness,
                      primary: cs.primary,
                      onPrimary: cs.onPrimary,
                      secondary: cs.secondary,
                      onSecondary: cs.onSecondary,
                      error: cs.error,
                      onError: cs.onError,
                      surface: cs.surface,
                      onSurface: cs.onSurface,
                    ),
                  ),
                  child: CalendarDatePicker(
                    initialDate: _dobController.text.isNotEmpty
                        ? DateTime.parse(_dobController.text)
                        : DateTime.now().subtract(
                            const Duration(days: 365 * 18),
                          ),
                    firstDate: DateTime(1900),
                    lastDate: DateTime.now(),
                    onDateChanged: (DateTime picked) {
                      final formattedDate =
                          "${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}";
                      _dobController.text = formattedDate;
                      Navigator.pop(context);
                    },
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // 1. TextEditingControllers for all editable fields
  late final TextEditingController _nameController;
  late final TextEditingController _usernameController;
  late final TextEditingController _phoneController;
  late final TextEditingController _dobController;
  late final TextEditingController _professionController;
  late final TextEditingController _bioController;
  late final TextEditingController _countryController;

  // 2. Social links state – list of (platform, url) controller pairs
  final List<_SocialLinkEntry> _socialLinks = [];

  // 3. Gender state
  String? _selectedGender; // "Male" or "Female" — stored as label for dropdown

  // 4. Username validation error (red sms)
  String? _usernameError;

  // 5. Pre-fill flag
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _initialized = true;
      _initControllers();
    }
  }

  void _initControllers() {
    final profile =
        context.read<StudentProfileProvider>().profile ??
        context.read<MentorProfileProvider>().profile;

    _nameController = TextEditingController(text: profile?.name ?? '');
    _usernameController = TextEditingController(text: profile?.username ?? '');
    _phoneController = TextEditingController(text: profile?.phone ?? '');
    _dobController = TextEditingController(
      text: profile?.dob != null ? _formatDate(profile!.dob!) : '',
    );
    _professionController = TextEditingController(
      text: profile?.profession ?? '',
    );
    _bioController = TextEditingController(text: profile?.bio ?? '');
    _countryController = TextEditingController(text: profile?.country ?? '');

    if (profile?.gender != null) {
      _selectedGender = profile!.gender == 1 ? 'Male' : 'Female';
    }

    // Pre-fill existing social links — now uses SocialLink objects directly
    if (profile != null) {
      for (final link in profile.socialLinks) {
        _socialLinks.add(
          _SocialLinkEntry(
            platformController: TextEditingController(text: link.platform),
            urlController: TextEditingController(text: link.url),
          ),
        );
      }
    }
  }

  /// Returns 80 for STUDENT role, 300 for MENTOR (or default).
  int _resolveBioMaxLength() {
    final studentProfile = context.read<StudentProfileProvider>().profile;
    if (studentProfile?.role == 'STUDENT') return 80;
    final mentorProfile = context.read<MentorProfileProvider>().profile;
    if (mentorProfile?.role == 'MENTOR') return 300;
    // Fallback — if somehow neither is available, check role string
    return studentProfile?.role == 'STUDENT' ? 80 : 300;
  }

  /// Formats a [DateTime] as 'yyyy-MM-dd' for the text field.
  String _formatDate(DateTime date) {
    return '${date.year.toString().padLeft(4, '0')}-'
        '${date.month.toString().padLeft(2, '0')}-'
        '${date.day.toString().padLeft(2, '0')}';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _usernameController.dispose();
    _phoneController.dispose();
    _dobController.dispose();
    _professionController.dispose();
    _bioController.dispose();
    _countryController.dispose();
    for (final entry in _socialLinks) {
      entry.platformController.dispose();
      entry.urlController.dispose();
    }
    super.dispose();
  }

  Future<void> _saveProfileData() async {
    final provider = context.read<EditProfileProvider>();

    final params = UpdateProfileParams(
      name: _nameController.text.trim().isNotEmpty
          ? _nameController.text.trim()
          : null,
      username: _usernameController.text.trim().isNotEmpty
          ? _usernameController.text.trim()
          : null,
      phone: _phoneController.text.trim().isNotEmpty
          ? _phoneController.text.trim()
          : null,
      dob: _dobController.text.trim().isNotEmpty
          ? _dobController.text.trim()
          : null,
      profession: _professionController.text.trim().isNotEmpty
          ? _professionController.text.trim()
          : null,
      bio: _bioController.text.trim().isNotEmpty
          ? _bioController.text.trim()
          : null,
      country: _countryController.text.trim().isNotEmpty
          ? _countryController.text.trim()
          : null,
      gender: _selectedGender != null
          ? (_selectedGender == 'Male' ? '1' : '0')
          : null,
      socialLinks: () {
        final links = _socialLinks
            .map((entry) {
              return SocialLinkParam(
                platform: entry.platformController.text.trim(),
                url: entry.urlController.text.trim(),
              );
            })
            .where((link) => link.platform.isNotEmpty || link.url.isNotEmpty)
            .toList();
        return links.isEmpty ? null : links;
      }(),
    );

    await provider.updateProfile(params);

    if (provider.isSuccess && mounted) {
      // Sync the updated profile back to StudentProfileProvider so the next
      // time this edit page is opened it pre-fills from fresh data (including
      // any removed social links).
      if (provider.updatedProfile != null) {
        context.read<StudentProfileProvider>().refreshProfile(
          provider.updatedProfile!,
        );
      }
      Navigator.maybePop(context);
    }
  }

  void _addSocialLink() {
    setState(() {
      _socialLinks.add(
        _SocialLinkEntry(
          platformController: TextEditingController(),
          urlController: TextEditingController(),
        ),
      );
    });
  }

  void _removeSocialLink(int index) {
    setState(() {
      _socialLinks[index].platformController.dispose();
      _socialLinks[index].urlController.dispose();
      _socialLinks.removeAt(index);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const EditAppBarModule(),
      body: Consumer<EditProfileProvider>(
        builder: (context, provider, _) {
          return SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                InputFieldModule(
                  label: "Full name",
                  controller: _nameController,
                ),
                const SizedBox(height: 20),
                InputFieldModule(
                  label: "Username",
                  controller: _usernameController,
                  errorText: _usernameError,
                  onChanged: (value) {
                    setState(() {
                      if (value.isEmpty) {
                        _usernameError = null;
                      } else if (!RegExp(r'^[a-zA-Z0-9]*$').hasMatch(value)) {
                        _usernameError =
                            "Special characters like @, -, etc. are not allowed";
                      } else {
                        _usernameError = null;
                      }
                    });
                  },
                ),
                const SizedBox(height: 20),
                InputFieldModule(
                  label: "Country",
                  controller: _countryController,
                ),
                const SizedBox(height: 20),
                InputFieldModule(
                  label: "Phone Number",
                  controller: _phoneController,
                  keyboardType: TextInputType.phone,
                ),
                const SizedBox(height: 20),
                _DateOfBirthField(
                  controller: _dobController,
                  onTap: _showDatePicker,
                ),
                const SizedBox(height: 20),
                InputFieldModule(
                  label: "Profession",
                  controller: _professionController,
                ),
                const SizedBox(height: 20),
                GenderSelectModule(
                  selectedGender: _selectedGender,
                  onChanged: (value) {
                    setState(() => _selectedGender = value);
                  },
                ),
                const SizedBox(height: 20),
                BioFieldModule(
                  label: "Bio",
                  controller: _bioController,
                  maxLength: _resolveBioMaxLength(),
                ),
                const SizedBox(height: 20),
                // ── Dynamic Social Links (via SocialLinksFormBlockUi) ──
                SocialLinksFormBlockUi(
                  key: ValueKey(_socialLinks.length),
                  platformControllers: _socialLinks
                      .map((e) => e.platformController)
                      .toList(),
                  urlControllers: _socialLinks
                      .map((e) => e.urlController)
                      .toList(),
                  socialPlatforms:
                      (context
                              .read<StudentProfileProvider>()
                              .profile
                              ?.socialPlatforms ??
                          context
                              .read<MentorProfileProvider>()
                              .profile
                              ?.socialPlatforms) ??
                      <String>[],
                  onAdd: _addSocialLink,
                  onRemove: _removeSocialLink,
                ),
                const SizedBox(height: 40),
                // Error message
                if (provider.errorMessage != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: Text(
                      provider.errorMessage!,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ActionButtonsModule(
                  onSavePressed: _saveProfileData,
                  isLoading: provider.isLoading,
                ),
                const SizedBox(height: 24),
              ],
            ),
          );
        },
      ),
    );
  }
}

// =========================================================================
// DATA CLASS FOR SOCIAL LINK ENTRIES
// =========================================================================
class _SocialLinkEntry {
  final TextEditingController platformController;
  final TextEditingController urlController;

  _SocialLinkEntry({
    required this.platformController,
    required this.urlController,
  });
}

// =========================================================================
// DATE OF BIRTH FIELD WITH CALENDAR PICKER
// =========================================================================

/// Tappable date-of-birth field that opens a [CalendarDatePicker] in a bottom
/// sheet — matching the register page UX.
class _DateOfBirthField extends StatelessWidget {
  final TextEditingController controller;
  final VoidCallback onTap;

  const _DateOfBirthField({required this.controller, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const FieldLabelLabelAtom(label: "Date of birth"),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          readOnly: true,
          onTap: onTap,
          style: TextStyle(
            fontSize: 14,
            color: cs.onSurface,
            fontWeight: FontWeight.w500,
          ),
          decoration: InputDecoration(
            hintText: "Select your Date of Birth",
            hintStyle: TextStyle(
              color: cs.onSurface.withValues(alpha: 0.5),
              fontSize: 14,
              fontWeight: FontWeight.w400,
            ),
            filled: true,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 20,
              vertical: 16,
            ),
            suffixIcon: Padding(
              padding: const EdgeInsets.only(right: 12),
              child: Icon(
                Icons.calendar_today_outlined,
                size: 20,
                color: cs.onSurface.withValues(alpha: 0.5),
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(24),
              borderSide: const BorderSide(color: Color(0xFFEFEFF0), width: 1),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(24),
              borderSide: BorderSide(color: cs.primary, width: 2),
            ),
          ),
        ),
      ],
    );
  }
}

// =========================================================================
// EXTRACTED MODULAR WIDGETS
// =========================================================================

class EditAppBarModule extends StatelessWidget implements PreferredSizeWidget {
  const EditAppBarModule({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final scBg = Theme.of(context).scaffoldBackgroundColor;
    final iconBg = Theme.of(context).brightness == Brightness.light
        ? const Color(0xFFF5F5F5)
        : cs.surfaceContainerHighest;
    return AppBar(
      backgroundColor: scBg,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: true,
      title: Text(
        "Edit Profile",
        style: TextStyle(
          color: cs.onSurface,
          fontSize: 18,
          fontWeight: FontWeight.bold,
          letterSpacing: -0.3,
        ),
      ),
      leading: Padding(
        padding: const EdgeInsets.all(8.0),
        child: CircleAvatar(
          backgroundColor: iconBg,
          child: IconButton(
            icon: Icon(Icons.arrow_back_ios_new, size: 14, color: cs.onSurface),
            onPressed: () => Navigator.maybePop(context),
          ),
        ),
      ),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}

class InputFieldModule extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final TextInputType keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final String? helperText;
  final String? errorText;
  final ValueChanged<String>? onChanged;

  const InputFieldModule({
    super.key,
    required this.label,
    required this.controller,
    this.keyboardType = TextInputType.text,
    this.inputFormatters,
    this.helperText,
    this.errorText,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FieldLabelLabelAtom(label: label),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          inputFormatters: inputFormatters,
          onChanged: onChanged,
          style: TextStyle(
            fontSize: 14,
            color: cs.onSurface,
            fontWeight: FontWeight.w500,
          ),
          decoration: InputDecoration(
            filled: true,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 20,
              vertical: 16,
            ),
            errorText: errorText,
            errorMaxLines: 2,
            errorStyle: const TextStyle(
              fontSize: 11,
              color: Color(0xFFDC2626),
              fontWeight: FontWeight.w400,
            ),
            helperText: errorText == null ? helperText : null,
            helperMaxLines: 1,
            helperStyle: TextStyle(
              fontSize: 11,
              color: cs.onSurface.withValues(alpha: 0.5),
              fontWeight: FontWeight.w400,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(24),
              borderSide: const BorderSide(color: Color(0xFFEFEFF0), width: 1),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(24),
              borderSide: BorderSide(color: cs.primary, width: 2),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(24),
              borderSide: const BorderSide(color: Color(0xFFDC2626), width: 1),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(24),
              borderSide: const BorderSide(color: Color(0xFFDC2626), width: 2),
            ),
          ),
        ),
      ],
    );
  }
}

class GenderSelectModule extends StatelessWidget {
  final String? selectedGender;
  final ValueChanged<String?> onChanged;

  const GenderSelectModule({
    super.key,
    required this.selectedGender,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final inputFill = Theme.of(context).inputDecorationTheme.fillColor;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const FieldLabelLabelAtom(label: "Gender"),
        const SizedBox(height: 8),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
          decoration: BoxDecoration(
            color: inputFill,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: const Color(0xFFEFEFF0), width: 1),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: selectedGender,
              isExpanded: true,
              hint: Text(
                "Select gender",
                style: TextStyle(
                  fontSize: 14,
                  color: cs.onSurface.withValues(alpha: 0.5),
                  fontWeight: FontWeight.w400,
                ),
              ),
              items: const [
                DropdownMenuItem(value: "Male", child: Text("Male")),
                DropdownMenuItem(value: "Female", child: Text("Female")),
              ],
              onChanged: onChanged,
              style: TextStyle(
                fontSize: 14,
                color: cs.onSurface,
                fontWeight: FontWeight.w500,
              ),
              icon: Icon(
                Icons.keyboard_arrow_down_rounded,
                color: cs.onSurface.withValues(alpha: 0.6),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class BioFieldModule extends StatefulWidget {
  final String label;
  final TextEditingController controller;
  final int maxLength;

  const BioFieldModule({
    super.key,
    required this.label,
    required this.controller,
    this.maxLength = 300,
  });

  @override
  State<BioFieldModule> createState() => _BioFieldModuleState();
}

class _BioFieldModuleState extends State<BioFieldModule> {
  int _charCount = 0;

  @override
  void initState() {
    super.initState();
    _charCount = widget.controller.text.length;
    widget.controller.addListener(_onTextChanged);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onTextChanged);
    super.dispose();
  }

  void _onTextChanged() {
    final newCount = widget.controller.text.length;
    if (newCount != _charCount) {
      setState(() => _charCount = newCount);
    }
  }

  /// Returns a color based on how close the user is to the limit.
  Color _counterColor(int count, int max) {
    if (count >= max) return const Color(0xFFEF4444); // red
    if (count >= max * 0.8) return const Color(0xFFF59E0B); // amber
    return const Color(0xFF9CA3AF); // default gray
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final count = _charCount;
    final max = widget.maxLength;
    final counterColor = _counterColor(count, max);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            FieldLabelLabelAtom(label: widget.label),
            Text(
              "$count/$max",
              style: TextStyle(
                color: counterColor,
                fontSize: 11,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        TextField(
          textInputAction: TextInputAction.done,
          controller: widget.controller,
          maxLines: 4,
          maxLength: max,
          style: TextStyle(fontSize: 14, color: cs.onSurface),
          decoration: InputDecoration(
            hintText: "Tell us about yourself...",
            hintStyle: TextStyle(
              color: cs.onSurface.withValues(alpha: 0.5),
              fontSize: 14,
              fontWeight: FontWeight.w400,
            ),
            filled: true,
            contentPadding: const EdgeInsets.all(20),
            counterText: "",
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(color: Color(0xFFEFEFF0), width: 1),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(
                color: count >= max
                    ? const Color(0xFFEF4444)
                    : cs.primary,
                width: 1.5,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class ActionButtonsModule extends StatelessWidget {
  final VoidCallback onSavePressed;
  final bool isLoading;

  const ActionButtonsModule({
    super.key,
    required this.onSavePressed,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          height: 52,
          child: Material(
            borderRadius: BorderRadius.circular(24),
            child: Ink(
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF2564EA), Color(0xFF134BBF)],
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                ),
                borderRadius: BorderRadius.circular(24),
              ),
              child: InkWell(
                borderRadius: BorderRadius.circular(24),
                onTap: isLoading ? null : onSavePressed,
                child: Center(
                  child: isLoading
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: Colors.white,
                          ),
                        )
                      : const Text(
                          "Save Changes",
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          height: 52,
          child: TextButton(
            style: TextButton.styleFrom(
              backgroundColor: cs.surfaceContainerHighest,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
            ),
            onPressed: isLoading ? null : () => Navigator.maybePop(context),
            child: Text(
              "Cancel",
              style: TextStyle(
                color: cs.onSurface,
                fontSize: 15,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// -------------------------------------------------------------------------
// LOW-LEVEL REUSABLE UI ATOMS
// -------------------------------------------------------------------------
class FieldLabelLabelAtom extends StatelessWidget {
  final String label;
  const FieldLabelLabelAtom({super.key, required this.label});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: cs.onSurface,
            letterSpacing: -0.1,
          ),
        ),
        const Text(
          "*",
          style: TextStyle(
            color: Color(0xFFEF4444),
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}
