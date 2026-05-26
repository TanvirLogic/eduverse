import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../../global/core/constants/images/images.dart';
import '../pages/post_page.dart';
import '../pages/hub_page.dart';
import '../pages/courses_page.dart';
import '../pages/social_page.dart';
import 'post_options_overlay.dart';

class MainNavShell extends StatefulWidget {
  const MainNavShell({super.key});

  @override
  State<MainNavShell> createState() => _MainNavShellState();
}

class _MainNavShellState extends State<MainNavShell> {
  int _currentIndex = 0;

  final List<Widget> _pages = const [
    SocialPage(),
    PostPage(),
    CoursesPage(),
    HubPage(),
  ];

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _pages,
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(
              color: const Color(0xFF94989C).withValues(alpha: 0.23),
              width: 1,
            ),
          ),
        ),
        child: NavigationBar(
          selectedIndex: _currentIndex,
          onDestinationSelected: (index) {
            if (index == 1) {
              PostOptionsOverlay.show(context);
            } else {
              setState(() => _currentIndex = index);
            }
          },
          elevation: 0,
          backgroundColor: cs.brightness == Brightness.light
              ? Colors.white
              : cs.surface,
          indicatorColor: cs.primary.withValues(alpha: 0.12),
          destinations: [
            _navDestination(Images.navSocial, 'Social', cs),
            _navDestination(Images.navPost, 'Post', cs),
            _navDestination(Images.navCourses, 'Courses', cs),
            _navDestination(Images.navHub, 'Hub', cs),
          ],
        ),
      ),
    );
  }

  NavigationDestination _navDestination(String icon, String label, ColorScheme cs) {
    return NavigationDestination(
      icon: SvgPicture.asset(
        icon,
        width: 24,
        height: 24,
        colorFilter: ColorFilter.mode(
          cs.onSurface.withValues(alpha: 0.6),
          BlendMode.srcIn,
        ),
      ),
      selectedIcon: SvgPicture.asset(
        icon,
        width: 24,
        height: 24,
        colorFilter: ColorFilter.mode(cs.primary, BlendMode.srcIn),
      ),
      label: label,
    );
  }
}
