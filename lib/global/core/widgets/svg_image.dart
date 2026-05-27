import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;

class SvgImage extends StatelessWidget {
  final String assetPath;
  final double? width;
  final double? height;
  final BoxFit fit;

  const SvgImage(
    this.assetPath, {
    super.key,
    this.width,
    this.height,
    this.fit = BoxFit.contain,
  });

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<String>(
      future: rootBundle.loadString(assetPath),
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return SizedBox(width: width, height: height);
        }
        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return SizedBox(width: width, height: height);
        }
        final svg = snapshot.data!;
        final uri = 'data:image/svg+xml;charset=utf-8,${Uri.encodeComponent(svg)}';
        return Image.network(uri, width: width, height: height, fit: fit);
      },
    );
  }
}
