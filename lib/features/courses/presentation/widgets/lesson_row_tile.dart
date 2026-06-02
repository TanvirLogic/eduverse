import 'package:edtech/global/core/constants/text/text_color.dart';
import 'package:flutter/material.dart';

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
        color: cs.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: cs.outlineVariant,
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
                backgroundColor: cs.outlineVariant,
                child: Icon(
                  isLocked ? Icons.lock_outline_rounded : Icons.play_arrow_rounded,
                  size: 18,
                  color: cs.onSurface.withValues(alpha: 0.5),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: activeColor ?? (isDark ? Colors.white : TextColor.primaryTextColor),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                duration,
                style: TextStyle(
                  fontSize: 13,
                  color: activeColor ?? (isDark ? Colors.white.withValues(alpha: 0.7) : cs.onSurface.withValues(alpha: 0.6)),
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
