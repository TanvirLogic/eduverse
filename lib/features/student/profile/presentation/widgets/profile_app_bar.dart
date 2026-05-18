import 'package:flutter/material.dart';
import 'action_btn.dart';

class ProfileAppBar extends StatelessWidget implements PreferredSizeWidget {
  const ProfileAppBar({super.key});
  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      scrolledUnderElevation: 0,
      leading: ActionBtn(icon: Icons.arrow_back_ios_new, onTap: () {}),
      actions: [
        ActionBtn(icon: Icons.more_vert, onTap: () {}),
        const SizedBox(width: 12),
      ],
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
