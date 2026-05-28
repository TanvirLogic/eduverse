import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import '../../../../../../global/core/constants/images/images.dart';
import '../../domain/entities/user_profile_entity.dart';

/// Vertical list of completed courses from the API.
class CompletedCoursesVerticalListView extends StatelessWidget {
  final List<ProfileCourse> courses;

  const CompletedCoursesVerticalListView({super.key, required this.courses});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    if (courses.isEmpty) return const SizedBox.shrink();

    return Column(
      children: List.generate(courses.length * 2 - 1, (index) {
        if (index.isOdd) {
          return Divider(
            height: 1,
            color: cs.outlineVariant,
            thickness: 1,
          );
        }
        final item = courses[index ~/ 2];
        return Padding(
          padding: const EdgeInsets.all(5),
          child: Row(
            children: [
              Container(
                width: 72,
                height: 52,
                decoration: BoxDecoration(
                  color: cs.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(8),
                  image: DecorationImage(
                    image: CachedNetworkImageProvider(item.image),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.title,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                        color: cs.onSurface,
                        letterSpacing: -0.1,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      item.by,
                      style: TextStyle(
                        fontSize: 11,
                        color: cs.onSurface.withValues(alpha: 0.6),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFE8F5E9),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: const Color(0xFFC8E6C9),
                    width: 0.5,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Image.asset(Images.blue_tick, width: 18, height: 18),
                    const SizedBox(width: 4),
                    const Text(
                      'Complete',
                      style: TextStyle(
                        color: Color(0xFF2E7D32),
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      }),
    );
  }
}
