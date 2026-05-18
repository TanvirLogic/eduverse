import 'package:edtech/features/student/profile/domain/entities/user_profile_entity.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../presentation/providers/student_profile_provider.dart';
import '../widgets/profile_app_bar.dart';
import '../widgets/user_identity_header.dart';
import '../widgets/stats_grid.dart';
import '../widgets/section_heading.dart';
import '../widgets/skill_badge_list.dart';
import '../widgets/social_icon_row.dart';
import '../widgets/video_horizontal_list.dart';
import '../widgets/course_vertical_list.dart';

class StudentProfilePage extends StatefulWidget {
  const StudentProfilePage({super.key});

  @override
  State<StudentProfilePage> createState() => _StudentProfilePageState();
}

class _StudentProfilePageState extends State<StudentProfilePage> {
  @override
  void initState() {
    super.initState();
    // Simulate initial load or trigger the fetch
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<StudentProfileProvider>().fetchProfile();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: const ProfileAppBar(),
      body: Consumer<StudentProfileProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          // For testing purposes, if no profile yet, we show a friendly empty state
          // or you could bypass the null check to show UI with dummy data
          if (provider.profile == null && provider.errorMessage == null) {
            return const Center(child: CircularProgressIndicator());
          }

          final user = provider.profile;

          // Temporary: If null (no API yet), create a mock object to test the UI layout
          final displayUser =
              user ??
              const UserProfileEntity(
                id: '1',
                name: "Arif Hossain",
                username: "@arifhossain",
                role: "UI/UX Designer",
                bio:
                    "Passionate about creating intuitive and user-friendly digital experiences.",
                imageUrl:
                    "https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=400",
                videoCount: 24,
                courseCount: 6,
              );

          return ListView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            children: [
              UserIdentityHeader(user: displayUser),
              const SizedBox(height: 24),
              StatsGrid(user: displayUser),
              const SizedBox(height: 32),
              const SectionHeading(title: "Skill Badges"),
              const SkillBadgeList(),
              const SizedBox(height: 32),
              const SectionHeading(title: "Social Links", hasViewAll: false),
              const SocialIconRow(),
              const SizedBox(height: 32),
              const SectionHeading(title: "Videos"),
              const VideoHorizontalList(),
              const SectionHeading(title: "Completed Courses"),
              const CourseVerticalList(),
              const SizedBox(height: 40),
            ],
          );
        },
      ),
    );
  }
}
