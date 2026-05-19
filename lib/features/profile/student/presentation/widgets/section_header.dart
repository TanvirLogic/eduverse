import 'package:flutter/material.dart';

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
              color: Color(0xFF1F2937),
              letterSpacing: -0.2,
            ),
          ),
          if (showSeeAll)
            const Text(
              'See All',
              style: TextStyle(
                color: Color(0xFF2563EB),
                fontSize: 13,
                fontWeight: FontWeight.bold,
              ),
            ),
        ],
      ),
    );
  }
}
