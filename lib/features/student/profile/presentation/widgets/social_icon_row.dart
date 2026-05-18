import 'package:flutter/material.dart';

class SocialIconRow extends StatelessWidget {
  const SocialIconRow({super.key});

  @override
  Widget build(BuildContext context) {
    final icons = [
      Icons.link,
      Icons.business,
      Icons.language,
      Icons.alternate_email,
      Icons.terminal,
    ];
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: icons
          .map(
            (icon) => Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFF3F4F6),
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0xFFE5E7EB), width: 0.5),
              ),
              child: Icon(icon, size: 22, color: const Color(0xFF374151)),
            ),
          )
          .toList(),
    );
  }
}
