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
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Theme.of(context).colorScheme.onSurface,
              letterSpacing: 1,
            ),
          ),
        ],
      ),
    );
  }
}
