import 'package:flutter/material.dart';

/// Consistent back button (CircleAvatar + arrow_back_ios_new icon).
/// Light: #F5F5F5 bg. Dark: surfaceContainerHighest.
class AppBackButton extends StatelessWidget {
  final VoidCallback? onPressed;

  const AppBackButton({super.key, this.onPressed});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final bg = Theme.of(context).brightness == Brightness.light
        ? const Color(0xFFF5F5F5)
        : cs.surfaceContainerHighest;
    return Container(
      decoration: BoxDecoration(
        color: bg,
        shape: BoxShape.circle,
        border: Border.all(color: cs.outlineVariant),
      ),
      child: IconButton(
        icon: Icon(Icons.keyboard_arrow_left, color: cs.onSurface),
        onPressed: onPressed ?? () => Navigator.pop(context),
      ),
    );
  }
}
