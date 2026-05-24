import 'package:edtech/features/profile/avatar/presentation/widgets/avatar_options_bottom_sheet.dart';
import 'package:edtech/features/profile/avatar/presentation/widgets/custom_crop_screen.dart';
import 'package:edtech/features/profile/avatar/presentation/widgets/cover_reposition_screen.dart';
import 'package:edtech/global/core/constants/text/text_color.dart';
import 'package:edtech/global/core/routes/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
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

          return const Scaffold(
            backgroundColor: Colors.white,
            appBar: _LoadingAppBar(),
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
        onRefresh: () => context.read<MentorProfileProvider>().fetchProfile(),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            children: [
              // ── Section 1: Hero banner (edge-to-edge, no horizontal padding) ──
              MentorHeroBanner(
                coverUrl: profile.coverUrl,
                avatarUrl: profile.avatarUrl,
                onAvatarTap: () => _showAvatarOptions(context, profile),
                onCoverTap: () => _showCoverOptions(context, profile),
                onEdit: () =>
                    Navigator.pushNamed(context, AppRoutes.editProfilePage),
              ),
              const SizedBox(height: 45), // 12px between sections
              // ── Remaining content with 16px horizontal padding ──
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ── Section 2: Identity header & metrics (centered) ──
                    SizedBox(
                      width: double.infinity,
                      child: Column(
                        spacing: 4,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          MentorIdentityHeader(
                            name: profile.name,
                            username: profile.username,
                            role: profile.profession ?? "",
                          ),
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
                    const SizedBox(height: 12), // 12px between sections
                    // ── Section 3: About ──
                    const SectionHeader(title: 'About Him/Her'),
                    if (profile.bio != null && profile.bio!.isNotEmpty)
                      Text(
                        profile.bio!,
                        style: const TextStyle(
                          color: TextColor.subTextColor,
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          height: 1.4,
                        ),
                      ),
                    const SizedBox(height: 12),
                    // ── Section 4: Skill Badges (left-aligned under start) ──
                    const SectionHeader(title: 'Skill Badges'),
                    const SkillBadgesRow(),
                    const SizedBox(height: 12), // 12px between sections
                    const SectionHeader(title: 'Social Links'),
                    SocialLinksRow(socialLinks: profile.socialLinks),
                    const SizedBox(height: 12), // 12px between sections
                    // ── Section 6: Videos ──
                    const SectionHeader(
                      title: 'Latest Videos',
                      showSeeAll: true,
                    ),
                    VideosHorizontalListView(videos: profile.videos),
                    const SizedBox(height: 12), // 12px between sections
                    // ── Section 7: Completed Courses ──
                    const SectionHeader(
                      title: 'Featured Courses',
                      showSeeAll: true,
                    ),
                    CompletedCoursesVerticalListView(courses: profile.courses),
                    const SizedBox(height: 24), // bottom padding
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

/// ─────────────────────────────────────────────────────────────────────────────
/// Helper functions called from [_MentorProfileBody.build]
/// ─────────────────────────────────────────────────────────────────────────────

/// Shows the avatar options bottom sheet (Facebook / View / Upload) for mentors.
Future<void> _showAvatarOptions(
  BuildContext context,
  UserProfileEntity profile,
) async {
  final option = await showAvatarOptionsBottomSheet(
    context: context,
    currentImageUrl: profile.avatarUrl,
    isAvatar: true,
  );

  if (option == null) return;

  switch (option) {
    case AvatarOption.facebook:
      _openFacebookProfile(context, profile);
    case AvatarOption.view:
      Navigator.pushNamed(
        context,
        AppRoutes.fullScreenImage,
        arguments: {'imageUrl': profile.avatarUrl, 'heroTag': 'mentor_avatar'},
      );
    case AvatarOption.upload:
      await _pickAndCropAvatarThenUpload(context);
  }
}

/// Pick image at full phone quality → custom crop (circular) → upload avatar.
Future<void> _pickAndCropAvatarThenUpload(BuildContext context) async {
  final avatarProvider = context.read<AvatarUploadProvider>();

  // 1. Pick at full phone quality (no downsampling).
  final pickedFile = await avatarProvider.pickImage();
  if (pickedFile == null) return;

  // 2. Navigate to custom crop screen (circular, 1:1).
  final croppedFile = await Navigator.push<CroppedFile>(
    context,
    MaterialPageRoute(
      builder: (_) => CustomCropScreen(
        imageFile: pickedFile,
        aspectRatio: const CropAspectRatio(ratioX: 1, ratioY: 1),
        outputMaxWidth: 1024,
        outputMaxHeight: 1024,
        outputQuality: 95,
        isCircular: true,
        toolbarTitle: 'Crop Avatar',
      ),
    ),
  );

  // 3. Upload the cropped result.
  if (croppedFile != null) {
    await avatarProvider.uploadAvatarFromFile(XFile(croppedFile.path));
  }
}

/// Shows the cover options bottom sheet (View / Upload) for mentors.
Future<void> _showCoverOptions(
  BuildContext context,
  UserProfileEntity profile,
) async {
  final option = await showAvatarOptionsBottomSheet(
    context: context,
    currentImageUrl: profile.coverUrl,
    isAvatar: false,
  );

  if (option == null) return;

  switch (option) {
    case AvatarOption.facebook:
      // No Facebook action for cover photos
      break;
    case AvatarOption.view:
      Navigator.pushNamed(
        context,
        AppRoutes.fullScreenImage,
        arguments: {'imageUrl': profile.coverUrl, 'heroTag': 'mentor_cover'},
      );
    case AvatarOption.upload:
      await _pickAndCropCoverThenUpload(context, profile);
  }
}

/// Pick image at full phone quality → Facebook-style reposition → upload cover.
///
/// Unlike the fixed-ratio avatar crop, the cover uses [CoverRepositionScreen]
/// which shows the image at the **exact banner aspect ratio** (full width ×
/// 195px). The user simply drags to reposition the focal area — what they see
/// is exactly what the final cover will look like. No more guessing how
/// `BoxFit.cover` will clip the edges.
Future<void> _pickAndCropCoverThenUpload(
  BuildContext context,
  UserProfileEntity profile,
) async {
  final coverProvider = context.read<CoverUploadProvider>();

  // 1. Pick at full phone quality (no downsampling).
  final pickedFile = await coverProvider.pickImage();
  if (pickedFile == null) return;

  // 2. Navigate to Facebook-style reposition screen.
  final croppedFile = await Navigator.push<CroppedFile>(
    context,
    MaterialPageRoute(
      builder: (_) =>
          CoverRepositionScreen(imageFile: pickedFile, bannerHeight: 195),
    ),
  );

  // 3. Upload the cropped result.
  if (croppedFile != null) {
    await coverProvider.uploadCoverFromFile(XFile(croppedFile.path));
  }
}

/// Opens the mentor's Facebook profile URL in the default browser.
Future<void> _openFacebookProfile(
  BuildContext context,
  UserProfileEntity profile,
) async {
  final facebookLink = profile.socialLinks.firstWhere(
    (link) =>
        link.platform.toLowerCase() == 'facebook' ||
        link.url.toLowerCase().contains('facebook.com'),
    orElse: () => const SocialLink(platform: '', url: ''),
  );

  if (facebookLink.url.isNotEmpty) {
    final uri = Uri.tryParse(facebookLink.url);
    if (uri != null && await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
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
