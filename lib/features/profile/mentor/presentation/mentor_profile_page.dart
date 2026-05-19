import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:edtech/global/core/constants/images/images.dart';
import 'package:edtech/features/profile/student/presentation/widgets/video_list_section.dart';
import 'package:edtech/features/profile/student/presentation/widgets/completed_courses_list.dart';
import 'package:edtech/features/profile/student/presentation/widgets/section_header.dart';
import 'package:edtech/features/profile/student/presentation/widgets/skill_badges_row.dart';
import 'package:edtech/features/profile/student/presentation/widgets/social_links_row.dart';

// -------------------------------------------------------------------------
// API-FRIENDLY STATIC DATA MODEL
// -------------------------------------------------------------------------
class MentorProfileModel {
  final String name;
  final String username;
  final String role;
  final String location;
  final String bannerUrl;
  final String avatarUrl;
  final int videoCount;
  final int courseCount;

  const MentorProfileModel({
    required this.name,
    required this.username,
    required this.role,
    required this.location,
    required this.bannerUrl,
    required this.avatarUrl,
    required this.videoCount,
    required this.courseCount,
  });
}

// -------------------------------------------------------------------------
// MOCK DATA LISTS (matching the student profile defaults)
// -------------------------------------------------------------------------
const _mockVideoList = <VideoItem>[
  VideoItem(
    title: 'UI Design Principles',
    duration: '22:10',
    thumbnailUrl:
        'https://images.unsplash.com/photo-1618005182384-a83a8bd57fbe?w=400',
    videoUrl:
        'https://flutter.github.io/assets-for-api-docs/assets/videos/bee.mp4',
  ),
  VideoItem(
    title: 'Design System',
    duration: '22:10',
    thumbnailUrl:
        'https://images.unsplash.com/photo-1614741118887-7a4ee193a5fa?w=400',
    videoUrl:
        'https://flutter.github.io/assets-for-api-docs/assets/videos/butterfly.mp4',
  ),
  VideoItem(
    title: 'Figma Tutorial',
    duration: '15:40',
    thumbnailUrl:
        'https://images.unsplash.com/photo-1634017839464-5c339ebe3cb4?w=400',
    videoUrl:
        'https://flutter.github.io/assets-for-api-docs/assets/videos/bee.mp4',
  ),
];

const _mockCourseList = <CourseItem>[
  CourseItem(
    title: 'Node.js Fundamentals',
    author: 'by Fundamentals',
    assetImage:
        'https://images.unsplash.com/photo-1618477388954-7852f32655ec?w=150',
  ),
  CourseItem(
    title: 'UX Research Fundamentals',
    author: 'by Fundamentals',
    assetImage:
        'https://images.unsplash.com/photo-1531403009284-440f080d1e12?w=150',
  ),
  CourseItem(
    title: 'Web Design Masterclass',
    author: 'by Fundamentals',
    assetImage:
        'https://images.unsplash.com/photo-1507238691740-187a5b1d37b8?w=150',
  ),
];

// -------------------------------------------------------------------------
// MAIN CLEAN PROFILE PAGE (Short forms layout container)
// -------------------------------------------------------------------------
class MentorProfilePage extends StatelessWidget {
  const MentorProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    // API DATA HOOK: Simply replace this mock object when calling your service layer
    const currentMentor = MentorProfileModel(
      name: 'Arif Hossain',
      username: '@arifhossain',
      role: 'UI/UX Designer Mentor',
      location: 'Bangladesh',
      bannerUrl:
          'https://images.unsplash.com/photo-1618005182384-a83a8bd57fbe?w=800',
      avatarUrl:
          'https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=400',
      videoCount: 24,
      courseCount: 6,
    );

    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Banner is edge-to-edge — no padding
            MentorHeroBannerSection(mentor: currentMentor),
            // Content below banner has horizontal padding
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const SizedBox(
                    height: 58,
                  ), // Accommodates the floating avatar overlay height offset
                  MentorIdentityHeader(mentor: currentMentor),
                  const SizedBox(height: 12),
                  MentorMetricsStripBar(mentor: currentMentor),
                  const SizedBox(height: 28),
                  const SectionHeader(title: 'Skill Badges'),
                  const SkillBadgesRow(),
                  const SizedBox(height: 28),
                  const SectionHeader(title: 'Social Links'),
                  const SocialLinksRow(),
                  const SizedBox(height: 28),
                  const SectionHeader(title: 'Videos', showSeeAll: true),
                  VideosHorizontalListView(videos: _mockVideoList),
                  const SizedBox(height: 28),
                  const SectionHeader(
                    title: 'Completed Courses',
                    showSeeAll: true,
                  ),
                  CompletedCoursesVerticalListView(courses: _mockCourseList),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// =========================================================================
// EXTRACTED MODULAR WIDGETS (Ready to split into dedicated file modules)
// =========================================================================

class MentorHeroBannerSection extends StatelessWidget {
  final MentorProfileModel mentor;

  const MentorHeroBannerSection({super.key, required this.mentor});

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.center,
      children: [
        // Background Image Canvas Card with Fading Gradient Overlay Mask
        Container(
          height: 195,
          width: double.infinity,
          decoration: BoxDecoration(
            image: DecorationImage(
              image: NetworkImage(mentor.bannerUrl),
              fit: BoxFit.cover,
            ),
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

        // Navigation Context Translucent Dismiss Trigger Button
        Positioned(
          top: 48,
          left: 20,
          child: CircleAvatar(
            backgroundColor: Colors.white,
            radius: 22,
            child: IconButton(
              icon: const Icon(
                Icons.arrow_back_ios_new,
                size: 16,
                color: Color(0xFF1F2937),
              ),
              onPressed: () => Navigator.maybePop(context),
            ),
          ),
        ),

        // Contextual Edit Routing Profile Action Trigger Button
        Positioned(
          top: 48,
          right: 20,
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
              onPressed: () {},
            ),
          ),
        ),

        // Overlapping Profile Avatar Frame featuring dynamic blue Camera Badge
        Positioned(
          bottom: -45,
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
                  backgroundImage: NetworkImage(mentor.avatarUrl),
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
      ],
    );
  }
}

class MentorIdentityHeader extends StatelessWidget {
  final MentorProfileModel mentor;

  const MentorIdentityHeader({super.key, required this.mentor});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          mentor.name,
          style: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Color(0xFF1F2937),
            letterSpacing: -0.5,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          mentor.username,
          style: const TextStyle(
            color: Color(0xFF2563EB),
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          mentor.role,
          style: const TextStyle(
            color: Color(0xFF4B5563),
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

class MentorMetricsStripBar extends StatelessWidget {
  final MentorProfileModel mentor;

  const MentorMetricsStripBar({super.key, required this.mentor});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(Icons.videocam_outlined, size: 18, color: Color(0xFF2563EB)),
        const SizedBox(width: 4),
        Text(
          '${mentor.videoCount} Video',
          style: const TextStyle(
            fontSize: 13,
            color: Color(0xFF1F2937),
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(width: 14),
        const Icon(Icons.book, size: 15, color: Color(0xFF2563EB)),
        const SizedBox(width: 4),
        Text(
          '${mentor.courseCount} Course',
          style: const TextStyle(
            fontSize: 13,
            color: Color(0xFF1F2937),
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(width: 14),
        const Icon(
          Icons.location_on_outlined,
          size: 16,
          color: Color(0xFF2563EB),
        ),
        const SizedBox(width: 4),
        Text(
          mentor.location,
          style: const TextStyle(
            fontSize: 13,
            color: Color(0xFF1F2937),
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
