import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../domain/entities/user_profile_entity.dart';
import '../providers/student_profile_provider.dart';
import '../widgets/completed_courses_list.dart';
import '../widgets/profile_app_bar.dart';
import '../widgets/profile_header_card.dart';
import '../widgets/section_header.dart';
import '../widgets/skill_badges_row.dart';
import '../widgets/social_links_row.dart';
import '../widgets/video_list_section.dart';

/// Student profile page rendered from the provider's [UserProfileEntity].
///
/// Both [videoList] and [courseList] are optional and default to the mock
/// data currently used for development.  Pass empty lists in widget tests
/// to avoid [NetworkImageLoadException] from real image URLs.
class StudentProfilePage extends StatefulWidget {
  /// Optional injected video list (defaults to mock data).
  final List<VideoItem> videoList;

  /// Optional injected course list (defaults to mock data).
  final List<CourseItem> courseList;

  const StudentProfilePage({
    super.key,
    this.videoList = _defaultVideoList,
    this.courseList = _defaultCourseList,
  });

  /// Default mock videos — replace with API-driven data when endpoints are ready.
  static const _defaultVideoList = <VideoItem>[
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

  /// Default mock courses — replace with API-driven data when endpoints are ready.
  static const _defaultCourseList = <CourseItem>[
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

  @override
  State<StudentProfilePage> createState() => _StudentProfilePageState();
}

class _StudentProfilePageState extends State<StudentProfilePage> {
  @override
  void initState() {
    super.initState();
    // Fetch profile data on page load
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<StudentProfileProvider>().fetchProfile();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<StudentProfileProvider>(
      builder: (context, provider, _) {
        // ── No profile loaded yet: loading or error ──
        if (provider.profile == null) {
          // Error state
          if (provider.errorMessage != null) {
            return Scaffold(
              backgroundColor: Colors.white,
              appBar: const _LoadingAppBar(),
              body: Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.cloud_off,
                        size: 48,
                        color: Color(0xFF9CA3AF),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        provider.errorMessage!,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Color(0xFF6B7280),
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 16),
                      TextButton.icon(
                        onPressed: () => provider.fetchProfile(),
                        icon: const Icon(Icons.refresh),
                        label: const Text('Retry'),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }

          // Loading or initial idle state
          return const Scaffold(
            backgroundColor: Colors.white,
            appBar: _LoadingAppBar(),
            body: Center(child: CircularProgressIndicator()),
          );
        }

        // ── Profile data available ──
        return _ProfileBody(
          profile: provider.profile!,
          videoList: widget.videoList,
          courseList: widget.courseList,
        );
      },
    );
  }
}

/// Main profile body rendered once data is available.
class _ProfileBody extends StatelessWidget {
  final UserProfileEntity profile;
  final List<VideoItem> videoList;
  final List<CourseItem> courseList;

  const _ProfileBody({
    required this.profile,
    required this.videoList,
    required this.courseList,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: const ProfileAppBar(),
      body: ListView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
        children: [
          ProfileHeaderCard(student: profile),
          const SizedBox(height: 28),
          const SectionHeader(title: 'Skill Badges'),
          const SkillBadgesRow(),
          const SizedBox(height: 28),
          const SectionHeader(title: 'Social Links'),
          const SocialLinksRow(),
          const SizedBox(height: 28),
          const SectionHeader(title: 'Videos', showSeeAll: true),
          VideosHorizontalListView(videos: videoList),
          const SizedBox(height: 28),
          const SectionHeader(title: 'Completed Courses', showSeeAll: true),
          CompletedCoursesVerticalListView(courses: courseList),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

/// Minimal app bar shown while loading / error state.
class _LoadingAppBar extends StatelessWidget implements PreferredSizeWidget {
  const _LoadingAppBar();

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      scrolledUnderElevation: 0,
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
