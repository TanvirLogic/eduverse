import 'package:flutter/material.dart';
import '../../../../../../global/core/constants/images/images.dart';

/// Displays a horizontally scrollable row of skill badges.
class SkillBadgesRow extends StatelessWidget {
  const SkillBadgesRow({super.key});

  @override
  Widget build(BuildContext context) {
    final badges = ['UI/UX Design', 'Figma', 'Adobe XD'];
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      child: Row(
        children: badges
            .map(
              (label) => Padding(
                padding: EdgeInsets.only(right: badges.last == label ? 0 : 8),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: const Color(0xFFE5E7EB),
                      width: 1,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        label,
                        style: const TextStyle(
                          color: Color(0xFF4B5563),
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Image.asset(Images.verified_icon, width: 16, height: 16),
                    ],
                  ),
                ),
              ),
            )
            .toList(),
      ),
    );
  }
}
