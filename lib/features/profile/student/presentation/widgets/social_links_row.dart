import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../domain/entities/user_profile_entity.dart';
import '../../../../../../global/core/constants/images/images.dart';

/// Displays a horizontally scrollable row of tappable social link icons.
///
/// Each icon opens the corresponding [SocialLink.url] in a browser.
class SocialLinksRow extends StatelessWidget {
  final List<SocialLink> socialLinks;

  const SocialLinksRow({super.key, required this.socialLinks});

  /// Maps a platform name to its SVG asset path from [Images].
  static String _assetFor(String platform) {
    switch (platform.toLowerCase()) {
      case 'github':
        return Images.github_icon;
      case 'linkedin':
        return Images.linkedin_icon;
      case 'twitter':
      case 'x':
        return Images.twiter_icon;
      case 'youtube':
        return Images.youtube_icon;
      case 'facebook':
        return Images.facebook_icon;
      case 'instagram':
        return Images.instagram_icon;
      case 'website':
        return Images.website_icon;
      default:
        return Images.website_icon;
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
                child: SvgPicture.asset(
                  _assetFor(link.platform),
                  width: 40,
                  height: 40,
                ),
              ),
            )
            .toList(),
      ),
    );
  }
}
