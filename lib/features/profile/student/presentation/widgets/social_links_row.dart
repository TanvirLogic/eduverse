import 'package:flutter/material.dart';

/// Displays a row of social link icon buttons.
class SocialLinksRow extends StatelessWidget {
  const SocialLinksRow({super.key});

  @override
  Widget build(BuildContext context) {
    final icons = <IconData>[
      Icons.link,
      Icons.alternate_email,
      Icons.blur_circular_sharp,
      Icons.code,
      Icons.terminal,
    ];
    return Row(
      children: icons
          .map(
            (icon) => Container(
              margin: const EdgeInsets.only(right: 12),
              padding: const EdgeInsets.all(10),
              decoration: const BoxDecoration(
                color: Color(0xFFF9FAFB),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 18, color: const Color(0xFF4B5563)),
            ),
          )
          .toList(),
    );
  }
}
