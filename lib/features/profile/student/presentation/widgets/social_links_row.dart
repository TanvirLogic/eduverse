import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../domain/entities/user_profile_entity.dart';

/// Displays a horizontally scrollable row of tappable social link icons.
///
/// Each icon opens the corresponding [SocialLink.url] in a browser.
class SocialLinksRow extends StatelessWidget {
  final List<SocialLink> socialLinks;

  const SocialLinksRow({super.key, required this.socialLinks});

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

  Future<void> _launchUrl(String url) async {
    final uri = Uri.tryParse(url);
    if (uri != null && uri.hasScheme && uri.hasAuthority) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (socialLinks.isEmpty) return const SizedBox.shrink();

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      child: Row(
        children: socialLinks
            .map(
              (link) => GestureDetector(
                onTap: () => _launchUrl(link.url),
                child: Container(
                  margin: EdgeInsets.only(
                    right: socialLinks.last == link ? 0 : 12,
                  ),
                  padding: const EdgeInsets.all(10),
                  decoration: const BoxDecoration(
                    color: Color(0xFFF9FAFB),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    _iconFor(link.platform),
                    size: 18,
                    color: const Color(0xFF4B5563),
                  ),
                ),
              ),
            )
            .toList(),
      ),
    );
  }
}