import 'package:flutter/material.dart';

class PostPage extends StatelessWidget {
  const PostPage({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      body: Center(
        child: Text(
          'Post',
          style: TextStyle(fontSize: 18, color: cs.onSurface),
        ),
      ),
    );
  }
}
