import 'package:flutter/material.dart';

class SocialPage extends StatelessWidget {
  const SocialPage({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      body: Center(
        child: Text(
          'Social',
          style: TextStyle(fontSize: 18, color: cs.onSurface),
        ),
      ),
    );
  }
}
