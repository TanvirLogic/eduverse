import 'package:edtech/global/core/routes/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../avatar/presentation/providers/avatar_upload_provider.dart';
import '../../../avatar/presentation/providers/cover_upload_provider.dart';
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

/// Mentor profile page rendered from the provider's [UserProfileEntity].
class MentorProfilePage extends StatefulWidget {
  const MentorProfilePage({super.key});

  @override
  State<MentorProfilePage> createState() => _MentorProfilePageState();
}

class _MentorProfilePageState extends State<MentorProfilePage> {
  @override
  void initState() {
    super.initState();
    // Fetch profile data on page load
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<MentorProfileProvider>().fetchProfile();

      // ── Set up avatar upload success callback ──
      context.read<AvatarUploadProvider>().onUploadSuccess = (newAvatarUrl) {
        final currentProfile = context.read<MentorProfileProvider>().profile;
        if (currentProfile != null) {
          final updatedProfile = currentProfile.copyWith(
            avatarUrl: newAvatarUrl,
          );
          context.read<MentorProfileProvider>().refreshProfile(updatedProfile);
        }
      };

      // ── Set up cover upload success callback ──
      context.read<CoverUploadProvider>().onUploadSuccess = (newCoverUrl) {
        final currentProfile = context.read<MentorProfileProvider>().profile;
        if (currentProfile != null) {
          final updatedProfile = currentProfile.copyWith(coverUrl: newCoverUrl);
          context.read<MentorProfileProvider>().refreshProfile(updatedProfile);
        }
      };
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<MentorProfileProvider>(
      builder: (context, provider, _) {
        if (provider.profile == null) {
          if (provider.errorMessage != null) {
            return Scaffold(
              backgroundColor: Colors.white,
              appBar: AppBar(
                backgroundColor: Colors.white,
                elevation: 0,
                scrolledUnderElevation: 0,
              ),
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

          return const Scaffold(
            backgroundColor: Colors.white,
            body: Center(child: CircularProgressIndicator()),
          );
        }

        return _MentorProfileBody(profile: provider.profile!);
      },
    );
  }
}

/// Main body of the mentor profile page once data is available.
class _MentorProfileBody extends StatelessWidget {
  final UserProfileEntity profile;

  const _MentorProfileBody({required this.profile});

  @override
  Widget build(BuildContext context) {
      return Scaffold(
        backgroundColor: Colors.white,
        body: RefreshIndicator(
          color: const Color(0xFF2563EB),
          onRefresh: () =>
              context.read<MentorProfileProvider>().fetchProfile(),
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: Column(
          children: [
            MentorHeroBanner(
              coverUrl: profile.coverUrl,
              avatarUrl: profile.avatarUrl,
              onAvatarTap: () => context
                  .read<AvatarUploadProvider>()
                  .uploadAvatarFromGallery(),
              onCoverTap: () =>
                  context.read<CoverUploadProvider>().uploadCoverFromGallery(),
              onEdit: () =>
                  Navigator.pushNamed(context, AppRoutes.editProfilePage),
            ),
            SizedBox(height: 30),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const SizedBox(height: 20),
                  MentorIdentityHeader(
                    name: profile.name,
                    username: profile.username,
                    role: profile.role,
                  ),
                  const SizedBox(height: 16),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Center(
                      child: MentorMetricsBar(
                        videoCount: profile.videoCount,
                        courseCount: profile.courseCount,
                        location: profile.country,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 16),
                  const SectionHeader(title: 'About Him/Her'),
                  Text('${profile.bio}'),
                  const SizedBox(height: 16),
                  const SectionHeader(title: 'Skill Badges'),
                  const SkillBadgesRow(),
                  const SizedBox(height: 16),
                  const SectionHeader(title: 'Social Links'),
                  SocialLinksRow(socialLinks: profile.socialLinks),
                  const SizedBox(height: 16),
                  const SectionHeader(title: 'Videos', showSeeAll: true),
                  VideosHorizontalListView(videos: profile.videos),
                  const SizedBox(height: 16),
                  const SectionHeader(
                    title: 'Completed Courses',
                    showSeeAll: true,
                  ),
                  CompletedCoursesVerticalListView(courses: profile.courses),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ],
        ),
      ),
      ),
    );
  }
}
