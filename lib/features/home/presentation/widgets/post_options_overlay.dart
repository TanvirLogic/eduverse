import 'dart:ui' as ui;

import 'package:edtech/global/core/routes/app_routes.dart';
import 'package:flutter/material.dart';

class PostOptionsOverlay extends StatelessWidget {
  const PostOptionsOverlay({super.key});

  static void show(BuildContext context) {
    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Post options',
      transitionDuration: const Duration(milliseconds: 300),
      pageBuilder: (context, animation, secondaryAnimation) =>
          const PostOptionsOverlay(),
      transitionBuilder: (context, animation, secondaryAnimation, child) {
        return FadeTransition(
          opacity: CurvedAnimation(
            parent: animation,
            curve: Curves.easeInOut,
          ),
          child: child,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isDark = cs.brightness == Brightness.dark;

    return Material(
      type: MaterialType.transparency,
      child: Stack(
        children: [
          BlurEffect(onTap: () => Navigator.of(context).pop()),
          Center(
            child: Container(
              width: 343,
              height: 482,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 24),
              child: Column(
                children: [
                  GestureDetector(
                    onTap: () {
                      Navigator.pushNamed(context, AppRoutes.uploadCoursePage);
                    },
                    child: _PostOptionCard(
                      icon: 'assets/images/profile_icons/upload_course.png',
                      title: 'Upload Course',
                      subtitle: 'Upload your courses and help\nlearners grow their skills.',
                      cs: cs,
                      isDark: isDark,
                    ),
                  ),
                  const SizedBox(height: 4),
                  _OrDivider(cs: cs, isDark: isDark),
                  const SizedBox(height: 4),
                  GestureDetector(
                    onTap: () {
                      Navigator.pushNamed(context, AppRoutes.uploadVideoPage);
                    },
                    child: _PostOptionCard(
                      icon: 'assets/images/profile_icons/upload_video.png',
                      title: 'Upload Video',
                      subtitle: 'Grow audience & turn your\nthoughts into video stories',
                      cs: cs,
                      isDark: isDark,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PostOptionCard extends StatelessWidget {
  final String icon;
  final String title;
  final String subtitle;
  final ColorScheme cs;
  final bool isDark;

  const _PostOptionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.cs,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 319,
      height: 203,
      decoration: BoxDecoration(
        color: const Color(0xFFF5F5F5),
        borderRadius: BorderRadius.circular(16),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 20),
      child: SizedBox(
        width: 269,
        height: 163,
        child: Column(
          children: [
            Expanded(
              flex: 1,
              child: Center(
                child: Image.asset(icon, width: 89, height: 81),
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              flex: 1,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    title,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: isDark ? Colors.white : cs.onSurface,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w400,
                      color: cs.onSurface.withValues(alpha: 0.6),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OrDivider extends StatelessWidget {
  final ColorScheme cs;
  final bool isDark;

  const _OrDivider({required this.cs, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 20,
      child: Row(
        children: [
          Expanded(child: Divider(thickness: 1, color: const Color(0xFFEFEFF0))),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Text(
              'or',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: cs.onSurface.withValues(alpha: 0.6),
              ),
            ),
          ),
          Expanded(child: Divider(thickness: 1, color: const Color(0xFFEFEFF0))),
        ],
      ),
    );
  }
}

class BlurEffect extends StatelessWidget {
  final VoidCallback onTap;
  const BlurEffect({super.key, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        color: Colors.black.withValues(alpha: 0.3),
        child: BackdropFilter(
          filter: ui.ImageFilter.blur(sigmaX: 4, sigmaY: 4),
          child: Container(color: Colors.transparent),
        ),
      ),
    );
  }
}
