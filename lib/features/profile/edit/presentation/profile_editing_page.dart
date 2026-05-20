import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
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
  String? _selectedGender; // "1" = Male, "0" = Female

  // 4. Pre-fill flag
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
    final profile = context.read<StudentProfileProvider>().profile;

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
      _selectedGender = profile!.gender.toString();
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
      gender: _selectedGender,
      socialLinks: _socialLinks
          .map((entry) {
            return SocialLinkParam(
              platform: entry.platformController.text.trim(),
              url: entry.urlController.text.trim(),
            );
          })
          .where((link) => link.platform.isNotEmpty || link.url.isNotEmpty)
          .toList(),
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
      backgroundColor: Colors.white,
      appBar: const EditAppBarModule(),
      body: Consumer<EditProfileProvider>(
        builder: (context, provider, _) {
          return SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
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
                InputFieldModule(
                  label: "Date of birth",
                  controller: _dobController,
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
                BioFieldModule(label: "Bio", controller: _bioController),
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
                      context
                          .read<StudentProfileProvider>()
                          .profile
                          ?.socialPlatforms ??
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
                      style: const TextStyle(
                        color: Color(0xFFEF4444),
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
// EXTRACTED MODULAR WIDGETS
// =========================================================================

class EditAppBarModule extends StatelessWidget implements PreferredSizeWidget {
  const EditAppBarModule({super.key});

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: true,
      title: const Text(
        "Edit Profile",
        style: TextStyle(
          color: Color(0xFF1F2937),
          fontSize: 18,
          fontWeight: FontWeight.bold,
          letterSpacing: -0.3,
        ),
      ),
      leading: Padding(
        padding: const EdgeInsets.all(8.0),
        child: CircleAvatar(
          backgroundColor: const Color(0xFFF9FAFB),
          child: IconButton(
            icon: const Icon(
              Icons.arrow_back_ios_new,
              size: 14,
              color: Color(0xFF4B5563),
            ),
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

  const InputFieldModule({
    super.key,
    required this.label,
    required this.controller,
    this.keyboardType = TextInputType.text,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FieldLabelLabelAtom(label: label),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          style: const TextStyle(
            fontSize: 14,
            color: Color(0xFF1F2937),
            fontWeight: FontWeight.w500,
          ),
          decoration: InputDecoration(
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 20,
              vertical: 16,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(24),
              borderSide: const BorderSide(color: Color(0xFFE5E7EB), width: 1),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(24),
              borderSide: const BorderSide(color: Color(0xFF2563EB), width: 2),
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const FieldLabelLabelAtom(label: "Gender"),
        const SizedBox(height: 8),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: const Color(0xFFE5E7EB), width: 1),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: selectedGender,
              isExpanded: true,
              hint: const Text(
                "Select gender",
                style: TextStyle(
                  fontSize: 14,
                  color: Color(0xFF9CA3AF),
                  fontWeight: FontWeight.w400,
                ),
              ),
              items: const [
                DropdownMenuItem(value: "1", child: Text("Male")),
                DropdownMenuItem(value: "0", child: Text("Female")),
              ],
              onChanged: onChanged,
              style: const TextStyle(
                fontSize: 14,
                color: Color(0xFF1F2937),
                fontWeight: FontWeight.w500,
              ),
              icon: const Icon(
                Icons.keyboard_arrow_down_rounded,
                color: Color(0xFF4B5563),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class BioFieldModule extends StatelessWidget {
  final String label;
  final TextEditingController controller;

  const BioFieldModule({
    super.key,
    required this.label,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            FieldLabelLabelAtom(label: label),
            Text(
              "${controller.text.length}/300",
              style: const TextStyle(
                color: Color(0xFF9CA3AF),
                fontSize: 11,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          maxLines: 4,
          maxLength: 300,
          style: const TextStyle(fontSize: 14, color: Color(0xFF1F2937)),
          decoration: InputDecoration(
            hintText: "Tell us about yourself...",
            hintStyle: const TextStyle(
              color: Color(0xFF9CA3AF),
              fontSize: 14,
              fontWeight: FontWeight.w400,
            ),
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.all(20),
            counterText: "",
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(color: Color(0xFFE5E7EB), width: 1),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(
                color: Color(0xFF2563EB),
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
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          height: 52,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF2563EB),
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
            ),
            onPressed: isLoading ? null : onSavePressed,
            child: isLoading
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  )
                : const Text(
                    "Save Changes",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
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
              backgroundColor: const Color(0xFFF3F4F6),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
            ),
            onPressed: isLoading ? null : () => Navigator.maybePop(context),
            child: const Text(
              "Cancel",
              style: TextStyle(
                color: Color(0xFF4B5563),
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
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: Color(0xFF1F2937),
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
