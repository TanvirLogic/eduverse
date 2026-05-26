import 'package:flutter/material.dart';

class CoursesPage extends StatelessWidget {
  const CoursesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      body: Center(
        child: Text(
          'Courses',
          style: TextStyle(fontSize: 18, color: cs.onSurface),
        ),
      ),
    );
  }
}
