import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../../global/core/constants/images/images.dart';

/// Hero banner with cover image, back/edit buttons, and overlapping avatar.
///
/// Pass [onAvatarTap] to allow the user to change their profile photo.
/// Pass [onCoverTap] to allow the user to change their cover photo.
class MentorHeroBanner extends StatelessWidget {
  final String? coverUrl;
  final String? avatarUrl;
  final VoidCallback? onBack;
  final VoidCallback? onEdit;
  final VoidCallback? onAvatarTap;
  final VoidCallback? onCoverTap;

  const MentorHeroBanner({
    super.key,
    this.coverUrl,
    this.avatarUrl,
    this.onBack,
    this.onEdit,
    this.onAvatarTap,
    this.onCoverTap,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.center,
      children: [
        // Background banner image with gradient overlay — tappable for cover photo upload
        GestureDetector(
          onTap: onCoverTap,
          child: Container(
            height: 195,
            width: double.infinity,
            decoration: BoxDecoration(
              image: (coverUrl != null && coverUrl!.isNotEmpty)
                  ? DecorationImage(
                      image: NetworkImage(coverUrl!),
                      fit: BoxFit.cover,
                    )
                  : null,
              color: const Color(0xFFE5E7EB),
            ),
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withValues(alpha: 0.15),
                    Colors.white.withValues(alpha: 0.8),
                    Colors.white,
                  ],
                  stops: const [0.0, 0.85, 1.0],
                ),
              ),
            ),
          ),
        ),

        // Back button
        Positioned(
          top: 48,
          left: 24,
          child: CircleAvatar(
            backgroundColor: Colors.white,
            radius: 22,
            child: IconButton(
              icon: const Icon(
                Icons.arrow_back_ios_new,
                size: 16,
                color: Color(0xFF1F2937),
              ),
              onPressed: onBack ?? () => Navigator.maybePop(context),
            ),
          ),
        ),

        // Edit button
        Positioned(
          top: 48,
          right: 24,
          child: CircleAvatar(
            backgroundColor: Colors.white,
            radius: 22,
            child: IconButton(
              icon: Padding(
                padding: const EdgeInsets.all(3),
                child: SvgPicture.asset(
                  Images.edit_profile,
                  width: 20,
                  height: 20,
                  colorFilter: const ColorFilter.mode(
                    Color(0xFF1F2937),
                    BlendMode.srcIn,
                  ),
                ),
              ),
              onPressed: onEdit,
            ),
          ),
        ),

        // Overlapping avatar — entire area is tappable for photo upload
        Positioned(
          bottom: -45,
          child: GestureDetector(
            onTap: onAvatarTap,
            child: Stack(
              children: [
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                  child: CircleAvatar(
                    radius: 48,
                    backgroundColor: const Color(0xFFF3F4F6),
                    backgroundImage:
                        (avatarUrl != null && avatarUrl!.isNotEmpty)
                        ? NetworkImage(avatarUrl!)
                        : null,
                  ),
                ),
                Positioned(
                  bottom: 2,
                  right: 2,
                  child: Container(
                    padding: const EdgeInsets.all(3),
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                    child: Container(
                      padding: const EdgeInsets.all(7),
                      decoration: const BoxDecoration(
                        color: Color(0xFF2563EB),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.camera_alt_rounded,
                        color: Colors.white,
                        size: 15,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
