import 'package:edtech/global/core/routes/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../student/domain/entities/user_profile_entity.dart';
import '../../../student/presentation/widgets/completed_courses_list.dart';
import '../../../student/presentation/widgets/section_header.dart';
import '../../../student/presentation/widgets/skill_badges_row.dart';
import '../../../student/presentation/widgets/social_links_row.dart';
import '../../../student/presentation/widgets/video_list_section.dart';
import '../providers/mentor_profile_provider.dart';
import '../widgets/mentor_hero_banner.dart';
import '../widgets/mentor_identity_header.dart';
import '../widgets/mentor_metrics_bar.dart';

/// Mentor profile page that reads from [MentorProfileProvider] (same
/// `profile/me` endpoint as the student profile).
class MentorProfilePage extends StatefulWidget {
  const MentorProfilePage({super.key});

  @override
  State<MentorProfilePage> createState() => _MentorProfilePageState();
}

class _MentorProfilePageState extends State<MentorProfilePage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<MentorProfileProvider>().fetchProfile();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<MentorProfileProvider>(
      builder: (context, provider, _) {
        // ── No profile loaded yet: loading or error ──
        if (provider.profile == null) {
          // Error state
          if (provider.errorMessage != null) {
            return Scaffold(
              backgroundColor: Colors.white,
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
            body: Center(child: CircularProgressIndicator()),
          );
        }

        // ── Profile data available ──
        return _MentorProfileBody(profile: provider.profile!);
      },
    );
  }
}

/// Main profile body rendered once data is available.
class _MentorProfileBody extends StatelessWidget {
  final UserProfileEntity profile;

  const _MentorProfileBody({required this.profile});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Hero banner — edge-to-edge
            MentorHeroBanner(
              coverUrl: profile.coverUrl,
              avatarUrl: profile.avatarUrl,
              onBack: () => Navigator.maybePop(context),
              onEdit: () {
                Navigator.pushNamed(context, AppRoutes.editProfilePage);
              },
            ),

            // Content below banner
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const SizedBox(height: 58),
                  MentorIdentityHeader(
                    name: profile.name,
                    username: profile.username,
                    role: profile.role,
                  ),
                  const SizedBox(height: 12),
                  MentorMetricsBar(
                    videoCount: profile.videoCount,
                    courseCount: profile.courseCount,
                    location: profile.country,
                  ),
                  const SizedBox(height: 28),
                  const SectionHeader(title: 'Skill Badges'),
                  const SkillBadgesRow(),
                  const SizedBox(height: 28),
                  const SectionHeader(title: 'Social Links'),
                  SocialLinksRow(platforms: profile.socialPlatforms),
                  const SizedBox(height: 28),
                  const SectionHeader(title: 'Videos', showSeeAll: true),
                  VideosHorizontalListView(videos: profile.videos),
                  const SizedBox(height: 28),
                  const SectionHeader(
                    title: 'Completed Courses',
                    showSeeAll: true,
                  ),
                  CompletedCoursesVerticalListView(courses: profile.courses),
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
