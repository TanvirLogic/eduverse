import 'package:edtech/global/core/constants/images/images.dart';
import 'package:edtech/global/core/constants/text/text_color.dart';
import 'package:edtech/global/core/routes/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';
import '../providers/student_profile_provider.dart';

/// Custom app bar for the profile page with back button and edit action.
class ProfileAppBar extends StatelessWidget implements PreferredSizeWidget {
  const ProfileAppBar({super.key});

  @override
  Widget build(BuildContext context) {
    final profileName = context.watch<StudentProfileProvider>().profile?.name;
    return SafeArea(
      child: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        title: Text(
          profileName ?? 'Profile',
          style: const TextStyle(
            color: TextColor.primaryTextColor,
            fontSize: 18,
            fontWeight: FontWeight.w600,
            letterSpacing: -0.3,
          ),
        ),
        leading: Padding(
          padding: const EdgeInsets.only(left: 24),
          child: CircleAvatar(
            backgroundColor: const Color(0xFFF9FAFB),
            child: IconButton(
              icon: const Icon(
                Icons.arrow_back_ios_new,
                size: 14,
                color: Color(0xFF4B5563),
              ),
              onPressed: () => Navigator.maybePop(context),
            ),
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 24),
            child: CircleAvatar(
              backgroundColor: const Color(0xFFF9FAFB),
              child: IconButton(
                icon: Padding(
                  padding: const EdgeInsets.all(3),
                  child: SvgPicture.asset(
                    Images.edit_profile,
                    width: 20,
                    height: 20,
                    colorFilter: const ColorFilter.mode(
                      Color(0xFF4B5563),
                      BlendMode.srcIn,
                    ),
                  ),
                ),
                onPressed: () {
                  Navigator.pushNamed(context, AppRoutes.editProfilePage);
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
