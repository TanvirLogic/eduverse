import 'package:flutter/material.dart';

class UploadVideoPage extends StatefulWidget {
  const UploadVideoPage({super.key});

  @override
  State<UploadVideoPage> createState() => _UploadVideoPageState();
}

class _UploadVideoPageState extends State<UploadVideoPage> {
  final TextEditingController _titleController = TextEditingController();
  int _characterCount = 0;

  @override
  void initState() {
    super.initState();
    _titleController.addListener(() {
      setState(() => _characterCount = _titleController.text.length);
    });
  }

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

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
        title: Text('Upload Video', style: TextStyle(fontSize: 20, color: cs.onSurface)),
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
                    _UploadZone(cs: cs, isDark: isDark),
                    const SizedBox(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Title', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: cs.onSurface)),
                        Text(
                          '$_characterCount/100',
                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: cs.onSurface.withValues(alpha: 0.6)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _titleController,
                      maxLines: 4,
                      maxLength: 100,
                      buildCounter: (_, {required currentLength, required isFocused, maxLength}) => null,
                      style: TextStyle(color: cs.onSurface),
                      decoration: InputDecoration(
                        hintText: 'Enter your video title',
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(15),
                          borderSide: BorderSide(
                            color: isDark ? cs.outlineVariant : const Color(0xFFEFEFF0),
                            width: 1,
                          ),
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
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
              child: ElevatedButton(
                onPressed: () {},
                child: const Text('Upload Video'),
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
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
      foregroundDecoration: ShapeDecoration(
        shape: DashedBorder(
          color: cs.outlineVariant,
          width: 1.5,
          radius: 16,
        ),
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
        shape: DashedBorder(
          color: cs.outlineVariant,
          width: 1.5,
          radius: 28,
        ),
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
