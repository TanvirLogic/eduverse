import 'package:flutter/material.dart';
import '../../../../../global/core/constants/text/text_color.dart';

/// Displays the mentor's name, username, and role.
class MentorIdentityHeader extends StatelessWidget {
  final String name;
  final String username;
  final String role;

  const MentorIdentityHeader({
    super.key,
    required this.name,
    required this.username,
    required this.role,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      spacing: 2,
      children: [
        Text(
          name,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: TextColor.primaryTextColor,
            // letterSpacing: 1,
          ),
        ),
        Text(
          "@$username",
          style: const TextStyle(
            color: TextColor.appColor,
            fontWeight: FontWeight.w500,
            fontSize: 14,
            // letterSpacing: 0.7,
          ),
        ),
        Text(
          role,
          style: const TextStyle(
            color: TextColor.primaryTextColor,
            fontSize: 12,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}
