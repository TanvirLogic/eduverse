import 'package:flutter/material.dart';
import '../../../../../../global/core/constants/text/text_color.dart';

/// Reusable section header with optional "See All" link.
class SectionHeader extends StatelessWidget {
  final String title;
  final bool showSeeAll;

  const SectionHeader({
    super.key,
    required this.title,
    this.showSeeAll = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: TextColor.primaryTextColor,
              letterSpacing: -0.2,
            ),
          ),
        ],
      ),
    );
  }
}
