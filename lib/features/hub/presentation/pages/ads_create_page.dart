import 'package:flutter/material.dart';
import '../../../../global/core/constants/text/text_color.dart';
import '../../../../global/core/widgets/app_back_button.dart';
import '../../../../global/core/widgets/auth_button.dart';
import '../../../courses/presentation/widgets/upload_zone.dart';

enum AdsType { poster, video }

class AdsCreatePage extends StatefulWidget {
  const AdsCreatePage({super.key});

  @override
  State<AdsCreatePage> createState() => _AdsCreatePageState();
}

class _AdsCreatePageState extends State<AdsCreatePage> {
  final _titleController = TextEditingController();
  final _ctaController = TextEditingController();
  AdsType _selectedAdsType = AdsType.poster;
  double _budgetAmount = 6900.0;

  @override
  void dispose() {
    _titleController.dispose();
    _ctaController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isDark = cs.brightness == Brightness.dark;
    final int estimatedImpressions = (_budgetAmount * 3).toInt();

    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        scrolledUnderElevation: 0,
        leading: const Padding(
          padding: EdgeInsets.only(left: 16),
          child: AppBackButton(),
        ),
        title: Text(
          'Ads Create',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: cs.onSurface,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: GestureDetector(
          onTap: () => FocusScope.of(context).unfocus(),
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 24.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SizedBox(height: 16),
                      _buildLabel('Title', cs),
                      _AdsTextField(
                        controller: _titleController,
                        hintText: 'Enter your ad title',
                      ),
                      const SizedBox(height: 20),
                      _buildLabel('Ads Type', cs),
                      Row(
                        children: [
                          _buildTypeChip('Poster', AdsType.poster, cs, isDark),
                          const SizedBox(width: 12),
                          _buildTypeChip('Video', AdsType.video, cs, isDark),
                        ],
                      ),
                      const SizedBox(height: 20),
                      if (_selectedAdsType == AdsType.poster) ...[
                        _buildLabel('Poster', cs),
                        _buildPosterPicker(isDark, cs),
                      ] else ...[
                        _buildLabel('Upload Video', cs),
                        Padding(
                          padding: const EdgeInsets.only(bottom: 12.0),
                          child: Text(
                            'Video length can be upto 30 seconds',
                            style: TextStyle(
                              fontSize: 13,
                              color: TextColor.appColor,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                        UploadZone(cs: cs, isDark: isDark),
                      ],
                      const SizedBox(height: 20),
                      _buildLabel('Call to Action', cs),
                      _AdsTextField(
                        controller: _ctaController,
                        hintText: 'Your target link',
                      ),
                      const SizedBox(height: 24),
                      _buildBudgetCalculatorCard(isDark, cs, estimatedImpressions),
                      const SizedBox(height: 32),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24.0, 12.0, 24.0, 16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AuthButton(
                      text: 'Pay & Publish',
                      onPressed: () {},
                      height: 50,
                      borderRadius: 25,
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      height: 50,
                      child: TextButton(
                        onPressed: () => Navigator.maybePop(context),
                        style: TextButton.styleFrom(
                          backgroundColor:
                              isDark ? cs.surfaceContainerHighest : const Color(0xFFF9FAFB),
                          foregroundColor:
                              isDark ? Colors.white70 : const Color(0xFF4B5563),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(25),
                          ),
                        ),
                        child: const Text(
                          'Cancel',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLabel(String text, ColorScheme cs) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: RichText(
        text: TextSpan(
          text: text,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: cs.onSurface.withValues(alpha: 0.6),
          ),
          children: const [
            TextSpan(
              text: ' *',
              style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTypeChip(String label, AdsType type, ColorScheme cs, bool isDark) {
    final isSelected = _selectedAdsType == type;
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (selected) {
        if (selected) setState(() => _selectedAdsType = type);
      },
      labelStyle: TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w700,
        color: isSelected ? Colors.white : cs.onSurface.withValues(alpha: 0.7),
      ),
      selectedColor: TextColor.appColor,
      backgroundColor: Colors.transparent,
      elevation: 0,
      pressElevation: 0,
      side: BorderSide(
        color: isSelected
            ? TextColor.appColor
            : (isDark ? const Color(0xFF374151) : const Color(0xFFE5E7EB)),
        width: 1,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      showCheckmark: false,
    );
  }

  Widget _buildPosterPicker(bool isDark, ColorScheme cs) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: isDark ? cs.surfaceContainerHighest : const Color(0xFFF9FAFB),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'Upload poster',
            style: TextStyle(
              fontSize: 14,
              color: cs.onSurface.withValues(alpha: 0.6),
              fontWeight: FontWeight.w500,
            ),
          ),
          GestureDetector(
            onTap: () {},
            child: Text(
              'Choose',
              style: TextStyle(
                fontSize: 14,
                color: TextColor.appColor,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBudgetCalculatorCard(
      bool isDark, ColorScheme cs, int estimatedImpressions) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? cs.surfaceContainerLow : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? const Color(0xFF374151) : const Color(0xFFF3F4F6),
        ),
      ),
      child: Column(
        children: [
          Text(
            'Estimated Impression: $estimatedImpressions times',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: cs.onSurface.withValues(alpha: 0.6),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            '৳${_budgetAmount.toInt()}',
            style: TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.w800,
              color: TextColor.appColor,
            ),
          ),
          const SizedBox(height: 16),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              activeTrackColor: TextColor.appColor,
              inactiveTrackColor: const Color(0xFFE5E7EB),
              thumbColor: Colors.white,
              overlayColor: TextColor.appColor.withValues(alpha: 0.12),
              trackHeight: 6,
              thumbShape:
                  const RoundSliderThumbShape(enabledThumbRadius: 10, elevation: 3),
            ),
            child: Slider(
              value: _budgetAmount,
              min: 100.0,
              max: 10000.0,
              onChanged: (value) => setState(() => _budgetAmount = value),
            ),
          ),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '৳100',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: cs.onSurface.withValues(alpha: 0.5),
                ),
              ),
              Text(
                '৳10000',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: cs.onSurface.withValues(alpha: 0.5),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _AdsTextField extends StatelessWidget {
  final TextEditingController controller;
  final String hintText;

  const _AdsTextField({
    required this.controller,
    required this.hintText,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isDark = cs.brightness == Brightness.dark;

    return TextField(
      controller: controller,
      style: TextStyle(
        fontSize: 14,
        color: isDark ? Colors.white : const Color(0xFF1F2937),
      ),
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: TextStyle(
          color: cs.onSurface.withValues(alpha: 0.5),
          fontSize: 14,
          fontWeight: FontWeight.w400,
        ),
        fillColor: isDark ? const Color(0xFF1F2937) : Colors.white,
        filled: true,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(color: Color(0xFFEFEFF0)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(color: Color(0xFFEFEFF0)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(color: TextColor.appColor, width: 1),
        ),
      ),
    );
  }
}
