import 'package:edtech/global/core/widgets/app_back_button.dart';
import 'package:edtech/global/core/widgets/auth_button.dart';
import 'package:flutter/material.dart';
import '../widgets/upload_zone.dart';

class UploadCoursePage extends StatefulWidget {
  const UploadCoursePage({super.key});

  @override
  State<UploadCoursePage> createState() => _UploadCoursePageState();
}

class _UploadCoursePageState extends State<UploadCoursePage> {
  String _selectedLanguage = 'Bangla';
  String _selectedLevel = 'Advanced';
  String _courseType = 'Free';
  String _selectedStatus = 'Draft';

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isDark = cs.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: const Padding(
          padding: EdgeInsets.only(left: 16),
          child: AppBackButton(),
        ),
        title: Text('Create Course', style: TextStyle(fontSize: 20, color: cs.onSurface)),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildLabel('Title', cs),
                    const SizedBox(height: 8),
                    TextFormField(
                      style: TextStyle(color: cs.onSurface),
                      decoration: _inputDecoration(cs, 'Enter your course title'),
                    ),
                    const SizedBox(height: 16),
                    _buildLabel('Short Description', cs),
                    const SizedBox(height: 8),
                    TextFormField(
                      style: TextStyle(color: cs.onSurface),
                      decoration: _inputDecoration(cs, 'Enter your description'),
                    ),
                    const SizedBox(height: 16),
                    _buildLabel('Description', cs),
                    const SizedBox(height: 8),
                    TextFormField(
                      maxLines: 4,
                      style: TextStyle(color: cs.onSurface),
                      decoration: _inputDecoration(cs, 'Enter your description'),
                    ),
                    const SizedBox(height: 16),
                    _buildLabel('Requirements', cs),
                    const SizedBox(height: 8),
                    TextFormField(
                      maxLines: 4,
                      style: TextStyle(color: cs.onSurface),
                      decoration: _inputDecoration(cs, 'Enter your requirements'),
                    ),
                    const SizedBox(height: 16),
                    _buildLabel('Language', cs),
                    const SizedBox(height: 8),
                    _buildDropdownField(cs, _selectedLanguage, ['Bangla', 'English', 'Spanish'], (val) {
                      setState(() => _selectedLanguage = val!);
                    }),
                    const SizedBox(height: 16),
                    _buildLabel('Thumbnail', cs),
                    const SizedBox(height: 8),
                    InkWell(
                      onTap: () {},
                      borderRadius: BorderRadius.circular(15),
                      child: Ink(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                        decoration: BoxDecoration(
                          color: isDark ? cs.surfaceContainerHighest : Colors.white,
                          border: Border.all(color: isDark ? cs.outlineVariant : const Color(0xFFEFEFF0), width: 1),
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Upload thumbnail',
                              style: TextStyle(color: cs.onSurface.withValues(alpha: 0.5), fontSize: 14),
                            ),
                            Text(
                              'Choose',
                              style: TextStyle(color: cs.primary, fontWeight: FontWeight.w700, fontSize: 14),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildLabel('Intro Video', cs),
                    const SizedBox(height: 8),
                    UploadZone(cs: cs, isDark: isDark),
                    const SizedBox(height: 16),
                    _buildLabel('Level', cs),
                    const SizedBox(height: 8),
                    _buildDropdownField(cs, _selectedLevel, ['Beginner', 'Intermediate', 'Advanced'], (val) {
                      setState(() => _selectedLevel = val!);
                    }),
                    const SizedBox(height: 16),
                    _buildLabel('Type', cs),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(child: _buildRadioTile(cs, 'Free')),
                        const SizedBox(width: 16),
                        Expanded(child: _buildRadioTile(cs, 'Paid')),
                      ],
                    ),
                    const SizedBox(height: 16),
                    if (_courseType == 'Paid') ...[
                      _buildLabel('Price', cs),
                      const SizedBox(height: 8),
                      TextFormField(
                        keyboardType: TextInputType.number,
                        style: TextStyle(color: cs.onSurface),
                        decoration: _inputDecoration(cs, 'Enter your Price'),
                      ),
                      const SizedBox(height: 16),
                    ],
                    _buildLabel('Status', cs),
                    const SizedBox(height: 8),
                    _buildDropdownField(cs, _selectedStatus, ['Draft', 'Published'], (val) {
                      setState(() => _selectedStatus = val!);
                    }),
                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AuthButton(
                    text: 'Save Changes',
                    borderRadius: 15,
                    onPressed: () {},
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: () => Navigator.maybePop(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isDark ? cs.surfaceContainerHighest : const Color(0xFFF3F4F6),
                      foregroundColor: cs.onSurface,
                      elevation: 0,
                    ),
                    child: const Text('Cancel'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLabel(String text, ColorScheme cs) {
    return RichText(
      text: TextSpan(
        text: text,
        style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15, color: cs.onSurface),
        children: const [
          TextSpan(text: ' *', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  InputDecoration _inputDecoration(ColorScheme cs, String hint) {
    final isDark = cs.brightness == Brightness.dark;
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(color: cs.onSurface.withValues(alpha: 0.5), fontSize: 14),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: BorderSide(color: isDark ? cs.outlineVariant : const Color(0xFFEFEFF0), width: 1),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: BorderSide(color: cs.primary, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: const BorderSide(color: Color(0xFFEF4444), width: 1.5),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: const BorderSide(color: Color(0xFFEF4444), width: 1.5),
      ),
    );
  }

  Widget _buildDropdownField(ColorScheme cs, String value, List<String> items, ValueChanged<String?> onChanged) {
    final isDark = cs.brightness == Brightness.dark;
    return DropdownButtonFormField<String>(
      value: value,
      items: items.map((item) {
        return DropdownMenuItem<String>(
          value: item,
          child: Text(item, style: TextStyle(color: cs.onSurface)),
        );
      }).toList(),
      onChanged: onChanged,
      icon: Icon(Icons.keyboard_arrow_down_rounded, color: cs.onSurface.withValues(alpha: 0.5)),
      style: TextStyle(color: cs.onSurface, fontSize: 15, fontWeight: FontWeight.w500),
      decoration: InputDecoration(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide(color: isDark ? cs.outlineVariant : const Color(0xFFEFEFF0), width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide(color: cs.primary, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(color: Color(0xFFEF4444), width: 1.5),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(color: Color(0xFFEF4444), width: 1.5),
        ),
        filled: true,
        fillColor: isDark ? cs.surfaceContainerHighest : Colors.white,
      ),
      dropdownColor: isDark ? const Color(0xFF1E1E1E) : Colors.white,
    );
  }

  Widget _buildRadioTile(ColorScheme cs, String type) {
    final isSelected = _courseType == type;
    final isDark = cs.brightness == Brightness.dark;
    return InkWell(
      onTap: () => setState(() => _courseType = type),
      borderRadius: BorderRadius.circular(15),
      child: Ink(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
        decoration: BoxDecoration(
          color: isDark ? cs.surfaceContainerHighest : Colors.white,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(
            color: isDark ? cs.outlineVariant : const Color(0xFFEFEFF0),
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              isSelected ? Icons.radio_button_checked : Icons.radio_button_off,
              color: isSelected ? cs.primary : cs.onSurface.withValues(alpha: 0.5),
              size: 22,
            ),
            const SizedBox(width: 12),
            Text(
              type,
              style: TextStyle(
                color: isSelected ? cs.onSurface : cs.onSurface.withValues(alpha: 0.5),
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
