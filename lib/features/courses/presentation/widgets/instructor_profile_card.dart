import 'package:flutter/material.dart';
import '../../../../global/core/widgets/auth_button.dart';

class InstructorProfileCard extends StatelessWidget {
  final bool isDark;
  final ColorScheme cs;

  const InstructorProfileCard({super.key, required this.isDark, required this.cs});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDark ? cs.surfaceContainerLow : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? const Color(0xFF374151) : const Color(0xFFF3F4F6),
        ),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 33,
            backgroundColor: isDark ? const Color(0xFF374151) : const Color(0xFFE5E7EB),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Michael Chen',
                  style: theme.textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w500,
                    color: cs.onSurface,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Senior Full-Stack Developer',
                  style: TextStyle(
                    color: isDark ? cs.onSurface.withValues(alpha: 0.7) : const Color(0xFF6B7280),
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(
            width: 83,
            height: 22,
            child: AuthButton(
              text: 'View Profile',
              onPressed: () {},
              height: 22,
              borderRadius: 11,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}
