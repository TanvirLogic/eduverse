import 'package:flutter/material.dart';

class SkillBadgeList extends StatelessWidget {
  const SkillBadgeList({super.key});

  @override
  Widget build(BuildContext context) {
    // Mock data for now, will replace with API data later
    final badges = [
      {"title": "UI Design", "icon": Icons.palette_outlined},
      {"title": "Figma", "icon": Icons.layers_outlined},
      {"title": "Wireframing", "icon": Icons.gesture},
      {"title": "Prototyping", "icon": Icons.widgets_outlined},
      {"title": "User Research", "icon": Icons.group_outlined},
    ];

    return SizedBox(
      height: 95,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        itemCount: badges.length,
        separatorBuilder: (_, __) => const SizedBox(width: 20),
        itemBuilder: (context, index) {
          final badge = badges[index];
          return Column(
            children: [
              Stack(
                alignment: Alignment.center,
                children: [
                  Icon(
                    Icons.brightness_low,
                    color: const Color(0xFF2563EB).withOpacity(0.15),
                    size: 56,
                  ),
                  Icon(
                    Icons.brightness_7,
                    color: const Color(0xFF2563EB),
                    size: 48,
                  ),
                  Icon(
                    badge['icon'] as IconData,
                    color: Colors.white,
                    size: 22,
                  ),
                  Positioned(
                    bottom: 2,
                    right: 2,
                    child: Container(
                      padding: const EdgeInsets.all(1),
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.check_circle,
                        color: Color(0xFF2563EB),
                        size: 14,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                badge['title'] as String,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF4B5563),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
