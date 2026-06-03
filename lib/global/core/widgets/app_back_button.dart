import 'package:flutter/material.dart';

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
        border: Border.all(color: const Color(0xFFEFEFF0)),
      ),
      child: IconButton(
        icon: Icon(Icons.keyboard_arrow_left, color: cs.onSurface),
        onPressed: onPressed ?? () => Navigator.pop(context),
      ),
    );
  }
}
