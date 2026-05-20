import 'package:flutter/material.dart';

/// Displays a horizontally scrollable row of social link icon buttons from the profile's [socialPlatforms].
class SocialLinksRow extends StatelessWidget {
  final List<String> platforms;

  const SocialLinksRow({super.key, required this.platforms});

  /// Maps a platform name to an icon.
  static IconData _iconFor(String platform) {
    switch (platform.toLowerCase()) {
      case 'github':
        return Icons.code;
      case 'linkedin':
        return Icons.work;
      case 'twitter':
      case 'x':
        return Icons.alternate_email;
      case 'youtube':
        return Icons.play_circle_outline;
      case 'facebook':
        return Icons.facebook;
      case 'instagram':
        return Icons.camera_alt_outlined;
      case 'website':
        return Icons.language;
      default:
        return Icons.link;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (platforms.isEmpty) return const SizedBox.shrink();

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      child: Row(
        children: platforms
            .map(
              (platform) => Container(
                margin: EdgeInsets.only(
                  right: platforms.last == platform ? 0 : 12,
                ),
                padding: const EdgeInsets.all(10),
                decoration: const BoxDecoration(
                  color: Color(0xFFF9FAFB),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  _iconFor(platform),
                  size: 18,
                  color: const Color(0xFF4B5563),
                ),
              ),
            )
            .toList(),
      ),
    );
  }
}
