import 'dart:ui' as ui;

import 'package:edtech/global/core/routes/app_routes.dart';
import 'package:flutter/material.dart';
import '../../../../global/core/constants/images/images.dart';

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
    return Material(
      type: MaterialType.transparency,
      child: Stack(
        children: [
          BlurEffect(onTap: () => Navigator.of(context).pop()),
          Center(
              child: Container(
                width: 343,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                  GestureDetector(
                    onTap: (){
                      Navigator.pushNamed(context,AppRoutes.uploadCoursePage);
                    },
                    child: _PostOptionCard(
                      icon: Images.uploadCourse,
                      title: 'Upload Course',
                      subtitle: 'Upload your courses and help\nlearners grow their skills.',
                    ),
                  ),
                  const SizedBox(height: 4),
                  const _OrDivider(),
                  const SizedBox(height: 4),
                  GestureDetector(
                    onTap: (){
                      Navigator.pushNamed(context,AppRoutes.uploadVidoePage);
                    },
                    child: _PostOptionCard(
                      icon: Images.postVideo,
                      title: 'Upload Video',
                      subtitle: 'Grow audience & turn your\nthoughts into video stories',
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

  const _PostOptionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 319,
      decoration: BoxDecoration(
        color: const Color(0xFFF5F5F5),
        borderRadius: BorderRadius.circular(16),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Image.asset(icon, width: 89, height: 89),
          const SizedBox(height: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1F2937),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                  color: Color(0xFF6B7280),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _OrDivider extends StatelessWidget {
  const _OrDivider();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 20,
      child: Row(
        children: [
          const Expanded(child: Divider(thickness: 1, color: Color(0xFFE5E7EB))),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
              decoration: BoxDecoration(
                border: Border.all(color: const Color(0xFFD1D5DB)),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Text(
                'or',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF6B7280),
                ),
              ),
            ),
          ),
          const Expanded(child: Divider(thickness: 1, color: Color(0xFFE5E7EB))),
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
