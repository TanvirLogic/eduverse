import 'package:flutter/material.dart';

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
    final cs = Theme.of(context).colorScheme;
    return Column(
      spacing: 2,
      children: [
        Text(
          name,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: cs.onSurface,
          ),
        ),
        Text(
          "@$username",
          style: TextStyle(
            color: cs.primary,
            fontWeight: FontWeight.w500,
            fontSize: 14,
          ),
        ),
        Text(
          role,
          style: TextStyle(
            color: cs.onSurface,
            fontSize: 12,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}
