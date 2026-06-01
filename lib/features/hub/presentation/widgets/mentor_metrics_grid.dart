import 'package:flutter/material.dart';
import '../../../../../global/core/constants/text/text_color.dart';

class MetricsGrid extends StatelessWidget {
  const MetricsGrid({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isDark = cs.brightness == Brightness.dark;

    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: MetricCard(
                icon: Icons.book_outlined,
                valueText: '12',
                labelText: 'Total Courses',
                cs: cs,
                isDark: isDark,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: MetricCard(
                icon: Icons.account_balance_wallet_outlined,
                valueText: '৳9640',
                labelText: 'Total Earning',
                cs: cs,
                isDark: isDark,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: MetricCard(
                icon: Icons.people_outline_rounded,
                valueText: '1234',
                labelText: 'Total Student',
                cs: cs,
                isDark: isDark,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: MetricCard(
                icon: Icons.star_border_rounded,
                valueText: '4.8',
                trailingText: '(342)',
                labelText: 'Reviews',
                cs: cs,
                isDark: isDark,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class MetricCard extends StatelessWidget {
  final IconData icon;
  final String valueText;
  final String? trailingText;
  final String labelText;
  final ColorScheme cs;
  final bool isDark;

  const MetricCard({
    super.key,
    required this.icon,
    required this.valueText,
    this.trailingText,
    required this.labelText,
    required this.cs,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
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
            radius: 20,
            backgroundColor: TextColor.appColor.withValues(alpha: 0.08),
            child: Icon(icon, color: TextColor.appColor, size: 20),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  textBaseline: TextBaseline.alphabetic,
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  children: [
                    Flexible(
                      child: Text(
                        valueText,
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                          color: isDark ? Colors.white : const Color(0xFF1F2937),
                        ),
                      ),
                    ),
                    if (trailingText != null) ...[
                      const SizedBox(width: 4),
                      Text(
                        trailingText!,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: cs.onSurface.withValues(alpha: 0.5),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  labelText,
                  style: TextStyle(
                    fontSize: 12,
                    color: cs.onSurface.withValues(alpha: 0.6),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
