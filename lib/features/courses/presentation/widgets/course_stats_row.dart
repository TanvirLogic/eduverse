import 'package:flutter/material.dart';

class CourseStatsRow extends StatelessWidget {
  final String videosCount;
  final String resourcesCount;
  final bool isDark;
  final ColorScheme cs;

  const CourseStatsRow({
    super.key,
    required this.videosCount,
    required this.resourcesCount,
    required this.isDark,
    required this.cs,
  });

  @override
  Widget build(BuildContext context) {
    final Color brandBlue = cs.primary;
    return Row(
      children: [
        Row(
          children: [
            Icon(Icons.videocam_outlined, size: 18, color: brandBlue),
            const SizedBox(width: 6),
            Text(
              videosCount,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: isDark ? cs.onSurface.withValues(alpha: 0.8) : const Color(0xFF4B5563),
              ),
            ),
          ],
        ),
        const SizedBox(width: 24),
        Row(
          children: [
            Icon(Icons.assignment_outlined, size: 18, color: brandBlue),
            const SizedBox(width: 6),
            Text(
              resourcesCount,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: isDark ? cs.onSurface.withValues(alpha: 0.8) : const Color(0xFF4B5563),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
