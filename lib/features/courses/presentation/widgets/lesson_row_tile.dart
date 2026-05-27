import 'package:edtech/global/core/constants/text/text_color.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class LessonRowTile extends StatelessWidget {
  final String title;
  final String duration;
  final bool isLocked;
  final bool isActive;
  final bool isDark;
  final VoidCallback onTap;

  const LessonRowTile({
    super.key,
    required this.title,
    required this.duration,
    required this.isLocked,
    required this.isActive,
    required this.isDark,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final activeColor = isActive ? TextColor.appColor : null;

    return Container(
      decoration: BoxDecoration(
        color: isDark ? cs.surfaceContainerHighest : const Color(0xFFF5F5F5),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? const Color(0xFF374151) : const Color(0xFFF3F4F6),
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor: isDark ? const Color(0xFF374151) : const Color(0xFFF3F4F6),
                child: Icon(
                  isLocked ? Icons.lock_outline_rounded : Icons.play_arrow_rounded,
                  size: 18,
                  color: const Color(0xFF9CA3AF),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.urbanist(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: activeColor ?? (isDark ? Colors.white : TextColor.primaryTextColor),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                duration,
                style: GoogleFonts.urbanist(
                  fontSize: 13,
                  color: activeColor ?? (isDark ? Colors.white.withValues(alpha: 0.7) : const Color(0xFF6B7280)),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
