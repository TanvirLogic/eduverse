import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../avatar/presentation/providers/avatar_upload_provider.dart';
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
/// Videos, courses, and social platforms are read directly from the
/// [StudentProfileProvider] which fetches data from the `profile/me` endpoint.
class StudentProfilePage extends StatefulWidget {
  const StudentProfilePage({super.key});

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

      // ── Set up avatar upload success callback ──
      context.read<AvatarUploadProvider>().onUploadSuccess = (newAvatarUrl) {
        final currentProfile = context.read<StudentProfileProvider>().profile;
        if (currentProfile != null) {
          final updatedProfile = currentProfile.copyWith(
            avatarUrl: newAvatarUrl,
          );
          context.read<StudentProfileProvider>().refreshProfile(updatedProfile);
        }
      };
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
        return _ProfileBody(profile: provider.profile!);
      },
    );
  }
}

/// Main profile body rendered once data is available.
class _ProfileBody extends StatelessWidget {
  final UserProfileEntity profile;

  const _ProfileBody({required this.profile});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: const ProfileAppBar(),
      body: RefreshIndicator(
        color: const Color(0xFF2563EB),
        onRefresh: () => context.read<StudentProfileProvider>().fetchProfile(),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.only(
            left: 16,
            right: 16,
            top: 8,
            bottom: 24,
          ),
          children: [
            ProfileHeaderCard(
              student: profile,
              onAvatarTap: () => context
                  .read<AvatarUploadProvider>()
                  .uploadAvatarFromGallery(),
            ),
            const SizedBox(height: 12),
            const SectionHeader(title: 'Skill Badges'),
            const SkillBadgesRow(),
            const SizedBox(height: 12),
            const SectionHeader(title: 'Social Links'),
            SocialLinksRow(socialLinks: profile.socialLinks),
            const SizedBox(height: 12),
            const SectionHeader(title: 'Videos', showSeeAll: true),
            VideosHorizontalListView(videos: profile.videos),
            const SizedBox(height: 12),
            const SectionHeader(title: 'Completed Courses', showSeeAll: true),
            CompletedCoursesVerticalListView(courses: profile.courses),
            const SizedBox(height: 24),
          ],
        ),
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
      leading: Padding(
        padding: const EdgeInsets.only(left: 24),
        child: const SizedBox.shrink(),
      ),
      actions: [
        Padding(
          padding: const EdgeInsets.only(right: 24),
          child: const SizedBox.shrink(),
        ),
      ],
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
