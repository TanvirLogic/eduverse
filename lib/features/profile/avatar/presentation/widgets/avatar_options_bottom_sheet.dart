import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../../../global/core/constants/images/images.dart';

/// Options returned when the user selects an action from the bottom sheet.
enum AvatarOption { facebook, view, upload }

/// Shows a modal bottom sheet with Facebook, View, and Upload options.
///
/// [currentImageUrl] controls whether the "View" option appears (only shown
/// when a non-null, non-empty URL is provided).
///
/// [isAvatar] controls whether the Facebook option is shown (Facebook linking
/// is only relevant for avatars, not cover photos).
Future<AvatarOption?> showAvatarOptionsBottomSheet({
  required BuildContext context,
  required String? currentImageUrl,
  required bool isAvatar,
}) {
  final hasImage = currentImageUrl != null && currentImageUrl.isNotEmpty;

  return showModalBottomSheet<AvatarOption>(
    context: context,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (context) {
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Drag handle
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 24),

              // ── View option (only if image exists) ──
              if (hasImage) ...[
                _OptionTile(
                  icon: const Icon(Icons.image_outlined, size: 24),
                  title: isAvatar ? 'View Profile Photo' : 'View Cover Photo',
                  subtitle: 'See the full-size image',
                  onTap: () => Navigator.pop(context, AvatarOption.view),
                ),
                const SizedBox(height: 8),
              ],

              // ── Upload option ──
              _OptionTile(
                icon: const Icon(Icons.upload_outlined, size: 24),
                title: isAvatar ? 'Upload Photo' : 'Upload Cover',
                subtitle: 'Pick and crop a new image from your gallery',
                onTap: () => Navigator.pop(context, AvatarOption.upload),
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      );
    },
  );
}

/// A single option tile inside the bottom sheet.
class _OptionTile extends StatelessWidget {
  final Widget icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _OptionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 10),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: const Color(0xFF2563EB).withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Center(child: icon),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF1F2937),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade500,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: Colors.grey.shade400, size: 20),
            ],
          ),
        ),
      ),
    );
  }
}
