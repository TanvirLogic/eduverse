import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../../../../global/core/constants/images/images.dart';
import '../../domain/entities/user_profile_entity.dart';

/// Displays the student's avatar, username, role, stats (videos/courses), and bio.
class ProfileHeaderCard extends StatelessWidget {
  final UserProfileEntity student;
  const ProfileHeaderCard({super.key, required this.student});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Stack(
          children: [
            Container(
              padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0xFFE5E7EB), width: 1),
              ),
              child: CircleAvatar(
                radius: 40,
                backgroundColor: const Color(0xFFF3F4F6),
                backgroundImage:
                    (student.avatarUrl != null && student.avatarUrl!.isNotEmpty)
                    ? NetworkImage(student.avatarUrl!)
                    : null,
              ),
            ),
          ],
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Flexible(
                    child: Text(
                      "@${student.username}",
                      style: const TextStyle(
                        color: Color(0xFF2563EB),
                        fontWeight: FontWeight.bold,
                        fontSize: 19,
                        letterSpacing: 0.7,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 4),
                  // Image.asset(Images.verified_icon, width: 16, height: 16),
                ],
              ),
              const SizedBox(height: 2),
              Text(
                student.profession!,
                style: const TextStyle(
                  color: Color(0xFF4B5563),
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Wrap(
                spacing: 4,
                runSpacing: 2,
                children: [
                  SingleChildScrollView(
                    scrollDirection: .horizontal,
                    child: Expanded(
                      child: Row(
                        spacing: 5,
                        children: [
                          SvgPicture.asset(
                            Images.video_icon,
                            width: 14,
                            height: 14,
                            colorFilter: const ColorFilter.mode(
                              Color(0xFF2563EB),
                              BlendMode.srcIn,
                            ),
                          ),
                          Text(
                            '${student.videoCount} Video',
                            style: const TextStyle(
                              color: Color(0xFF1F2937),
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SvgPicture.asset(
                            Images.book_icon,
                            width: 14,
                            height: 14,
                            colorFilter: const ColorFilter.mode(
                              Color(0xFF2563EB),
                              BlendMode.srcIn,
                            ),
                          ),
                          Text(
                            '${student.courseCount} Course',
                            style: const TextStyle(
                              color: Color(0xFF1F2937),
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              if (student.bio != null && student.bio!.isNotEmpty) ...[
                const SizedBox(height: 6),
                Text(
                  student.bio!,
                  style: const TextStyle(
                    color: Color(0xFF6B7280),
                    fontSize: 11,
                    height: 1,
                    fontWeight: FontWeight.w400,
                  ),
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
