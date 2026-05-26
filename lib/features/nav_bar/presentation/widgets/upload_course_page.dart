import 'package:flutter/material.dart';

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
        leading: Padding(
          padding: const EdgeInsets.only(left: 16),
          child: CircleAvatar(
            radius: 20,
            backgroundColor: cs.surfaceContainerHighest,
            child: IconButton(
              padding: EdgeInsets.zero,
              icon: Icon(Icons.arrow_back_ios_new, size: 16, color: cs.onSurface),
              onPressed: () => Navigator.maybePop(context),
            ),
          ),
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
                    _UploadZone(cs: cs, isDark: isDark),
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
                  ElevatedButton(
                    onPressed: () {},
                    child: const Text('Save Changes'),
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
      dropdownColor: cs.surface,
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

class _UploadZone extends StatelessWidget {
  final ColorScheme cs;
  final bool isDark;

  const _UploadZone({required this.cs, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 180,
      decoration: ShapeDecoration(
        color: isDark ? cs.surfaceContainerLow.withValues(alpha: 0.6) : const Color(0x99F5F5F5),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      foregroundDecoration: ShapeDecoration(
        shape: DashedBorder(color: cs.outlineVariant, width: 1.5, radius: 16),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _UploadIcon(cs: cs),
          const SizedBox(height: 12),
          Text(
            'Upload Video File',
            style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16, color: cs.onSurface),
          ),
          const SizedBox(height: 4),
          RichText(
            textAlign: TextAlign.center,
            text: TextSpan(
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: cs.onSurface.withValues(alpha: 0.6), height: 1.4),
              children: [
                const TextSpan(text: 'Drag & drop your video here or tap to\n'),
                TextSpan(
                  text: 'browse',
                  style: TextStyle(color: cs.primary, fontWeight: FontWeight.w700, decoration: TextDecoration.underline),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _UploadIcon extends StatelessWidget {
  final ColorScheme cs;

  const _UploadIcon({required this.cs});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 56,
      height: 56,
      decoration: ShapeDecoration(
        color: cs.outlineVariant.withValues(alpha: 0.3),
        shape: const CircleBorder(),
      ),
      foregroundDecoration: ShapeDecoration(
        shape: DashedBorder(color: cs.outlineVariant, width: 1.5, radius: 28),
      ),
      child: Icon(Icons.cloud_upload_outlined, color: cs.onSurface, size: 28),
    );
  }
}

class DashedBorder extends ShapeBorder {
  final Color color;
  final double width;
  final double radius;

  const DashedBorder({
    required this.color,
    this.width = 1.5,
    this.radius = 0,
  });

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.all(width);

  @override
  ShapeBorder scale(double t) => DashedBorder(color: color, width: width * t, radius: radius * t);

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) {
    return Path()..addRRect(RRect.fromRectAndRadius(rect, Radius.circular(radius)));
  }

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) {
    return Path()..addRRect(RRect.fromRectAndRadius(rect, Radius.circular(radius)));
  }

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = width;

    final rrect = RRect.fromRectAndRadius(rect, Radius.circular(radius));
    final path = Path()..addRRect(rrect);

    const dashWidth = 8.0;
    const dashSpace = 5.0;
    final metric = path.computeMetrics().first;

    var distance = 0.0;
    while (distance < metric.length) {
      final end = (distance + dashWidth).clamp(0, metric.length).toDouble();
      final segment = metric.extractPath(distance, end);
      canvas.drawPath(segment, paint);
      distance += dashWidth + dashSpace;
    }
  }
}
