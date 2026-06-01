import 'package:flutter/material.dart';
import '../../../../../global/core/constants/text/text_color.dart';
import '../../../../../global/core/routes/app_routes.dart';
import '../../../../../global/core/widgets/auth_button.dart';

class CourseAccordion extends StatelessWidget {
  final String id;
  final String title;
  final int videosCount;
  final int resourcesCount;
  final int studentsCount;
  final bool isExpanded;
  final ValueChanged<bool> onExpansionChanged;
  final String? grossAmount;
  final String? platformFee;
  final String? netEarnings;

  CourseAccordion({
    required this.id,
    required this.title,
    required this.videosCount,
    required this.resourcesCount,
    required this.studentsCount,
    required this.isExpanded,
    required this.onExpansionChanged,
    this.grossAmount,
    this.platformFee,
    this.netEarnings,
  }) : super(key: ValueKey(id));

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isDark = cs.brightness == Brightness.dark;
    final hasContent = grossAmount != null;

    final header = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: isDark ? Colors.white : const Color(0xFF1F2937),
          ),
        ),
        const SizedBox(height: 6),
        MetaBadgeRow(
          videosCount: videosCount,
          resourcesCount: resourcesCount,
          studentsCount: studentsCount,
        ),
      ],
    );

    if (!hasContent) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isDark ? cs.surfaceContainerLow : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isDark ? const Color(0xFF374151) : const Color(0xFFF3F4F6),
          ),
        ),
        child: header,
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: isDark ? cs.surfaceContainerLow : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? const Color(0xFF374151) : const Color(0xFFF3F4F6),
        ),
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          key: ValueKey('${id}_$isExpanded'),
          initiallyExpanded: isExpanded,
          onExpansionChanged: onExpansionChanged,
          tilePadding: const EdgeInsets.all(16),
          childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          collapsedShape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          collapsedIconColor: cs.onSurface.withValues(alpha: 0.6),
          iconColor: cs.onSurface.withValues(alpha: 0.6),
          title: header,
          children: [
            ExpandedCourseContent(
              grossAmount: grossAmount!,
              platformFee: platformFee,
              netEarnings: netEarnings,
              isDark: isDark,
              cs: cs,
            ),
          ],
        ),
      ),
    );
  }
}

class MetaBadgeRow extends StatelessWidget {
  final int videosCount;
  final int resourcesCount;
  final int studentsCount;

  const MetaBadgeRow({
    super.key,
    required this.videosCount,
    required this.resourcesCount,
    required this.studentsCount,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 12,
      runSpacing: 6,
      children: [
        MetaBadge(icon: Icons.videocam_outlined, label: '$videosCount Video'),
        MetaBadge(
          icon: Icons.assignment_outlined,
          label: '${resourcesCount.toString().padLeft(2, '0')} Resource',
        ),
        MetaBadge(
          icon: Icons.people_outline_rounded,
          label: '$studentsCount Students',
        ),
      ],
    );
  }
}

class MetaBadge extends StatelessWidget {
  final IconData icon;
  final String label;

  const MetaBadge({super.key, required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: TextColor.appColor),
        const SizedBox(width: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            color: cs.onSurface.withValues(alpha: 0.6),
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class ExpandedCourseContent extends StatelessWidget {
  final String grossAmount;
  final String? platformFee;
  final String? netEarnings;
  final bool isDark;
  final ColorScheme cs;

  const ExpandedCourseContent({
    super.key,
    required this.grossAmount,
    required this.platformFee,
    required this.netEarnings,
    required this.isDark,
    required this.cs,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF1F2937) : const Color(0xFFF9FAFB),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            children: [
              FinancialRow(
                label: 'Gross Amount',
                value: grossAmount,
                valueColor: isDark ? Colors.white : const Color(0xFF1F2937),
                cs: cs,
              ),
              if (platformFee != null) ...[
                const SizedBox(height: 10),
                FinancialRow(
                  label: 'Platform Fee (25%)',
                  value: platformFee!,
                  valueColor: const Color(0xFFEF4444),
                  cs: cs,
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10.0),
                  child: Divider(
                    height: 1,
                    thickness: 0.5,
                    color: cs.onSurface.withValues(alpha: 0.2),
                  ),
                ),
              ],
              if (netEarnings != null) ...[
                FinancialRow(
                  label: 'Net Earnings',
                  value: netEarnings!,
                  valueColor: TextColor.appColor,
                  cs: cs,
                  isBold: true,
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 14),
        AuthButton(
          text: 'Manage Module',
          onPressed: () => Navigator.pushNamed(context, AppRoutes.manageModule),
          height: 44,
          borderRadius: 22,
        ),
      ],
    );
  }
}

class FinancialRow extends StatelessWidget {
  final String label;
  final String value;
  final Color valueColor;
  final ColorScheme cs;
  final bool isBold;

  const FinancialRow({
    super.key,
    required this.label,
    required this.value,
    required this.valueColor,
    required this.cs,
    this.isBold = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 13,
            color: cs.onSurface.withValues(alpha: 0.6),
            fontWeight: isBold ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 13,
            color: valueColor,
            fontWeight: isBold ? FontWeight.w800 : FontWeight.w700,
          ),
        ),
      ],
    );
  }
}
