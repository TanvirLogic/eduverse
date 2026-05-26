import 'package:flutter/material.dart';

class HubPage extends StatelessWidget {
  const HubPage({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      body: Center(
        child: Text(
          'Hub',
          style: TextStyle(fontSize: 18, color: cs.onSurface),
        ),
      ),
    );
  }
}
