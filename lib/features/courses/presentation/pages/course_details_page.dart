import 'package:edtech/global/core/constants/images/images.dart';
import 'package:edtech/global/core/constants/text/text_color.dart';
import 'package:edtech/global/core/routes/app_routes.dart';
import 'package:edtech/global/core/widgets/app_back_button.dart';
import 'package:edtech/global/core/widgets/auth_button.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../domain/entities/course_entity.dart';
import '../../domain/entities/module_entity.dart';
import '../providers/course_detail_provider.dart';
import '../widgets/course_expandable_container.dart';
import '../widgets/course_reviews_tab_view.dart';
import '../widgets/course_stats_row.dart';
import '../widgets/instructor_profile_card.dart';
import '../widgets/lesson_row_tile.dart';

class CourseDetailsPage extends StatelessWidget {
  const CourseDetailsPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => CourseDetailProvider()..loadCourse(),
      child: _CourseDetailsBody(),
    );
  }
}

class _CourseDetailsBody extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isDark = cs.brightness == Brightness.dark;

    return Consumer<CourseDetailProvider>(
      builder: (context, provider, _) {
        final course = provider.course;
        if (course == null) return const SizedBox.shrink();

        return Scaffold(
          appBar: _buildAppBar(context, cs, isDark),
          body: Stack(
            children: [
              Positioned.fill(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 110),
                  physics: const BouncingScrollPhysics(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildThumbnail(cs, isDark, course),
                      const SizedBox(height: 16),
                      Text(
                        course.title,
                        style: theme.textTheme.titleLarge?.copyWith(fontSize: 22, color: cs.onSurface),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        course.description,
                        style: GoogleFonts.urbanist(
                          color: isDark ? cs.onSurface.withValues(alpha: 0.7) : const Color(0xFF6B7280),
                          fontSize: 14,
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 12),
                      CourseStatsRow(
                        videosCount: '${course.videosCount} Video',
                        resourcesCount: '${course.resourcesCount} Resource',
                        isDark: isDark,
                        cs: cs,
                      ),
                      const SizedBox(height: 24),
                      _CourseTabContentView(course: course),
                    ],
                  ),
                ),
              ),
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: BottomEnrollmentBar(price: '৳${course.price.toStringAsFixed(2)}', isDark: isDark, cs: cs),
              ),
            ],
          ),
        );
      },
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context, ColorScheme cs, bool isDark) {
    return AppBar(
      leading: const Padding(
        padding: EdgeInsets.only(left: 8),
        child: AppBackButton(),
      ),
      title: Image.asset(Images.eduverseP, width: 113, height: 32),
      centerTitle: true,
    );
  }

  Widget _buildThumbnail(ColorScheme cs, bool isDark, CourseEntity course) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: SizedBox(
        height: 184,
        child: Stack(
          children: [
            Container(
              height: 184,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [cs.primary.withValues(alpha: 0.6), cs.primary.withValues(alpha: 0.2)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
            ),
            Positioned(
              top: 8,
              left: 8,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: isDark ? cs.surfaceContainerHighest : Colors.white,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  'by ${course.instructorName}',
                  style: TextStyle(
                    color: isDark ? Colors.white : Colors.black87,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            Center(
              child: CircleAvatar(
                radius: 28,
                backgroundColor: (isDark ? cs.surfaceContainerHighest : Colors.white).withValues(alpha: 0.9),
                child: Icon(
                  Icons.play_arrow_rounded,
                  color: isDark ? Colors.white : Colors.black87,
                  size: 36,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CourseTabContentView extends StatefulWidget {
  final CourseEntity course;
  const _CourseTabContentView({required this.course});

  @override
  State<_CourseTabContentView> createState() => _CourseTabContentViewState();
}

class _CourseTabContentViewState extends State<_CourseTabContentView> {
  int _activeIndex = 0;
  final List<String> _tabs = ['Overview', 'Module', 'Reviews'];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cs = Theme.of(context).colorScheme;
    final course = widget.course;

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: List.generate(_tabs.length, (index) {
            final isSelected = _activeIndex == index;
            return Expanded(
              child: GestureDetector(
                onTap: () => setState(() => _activeIndex = index),
                child: Container(
                  alignment: Alignment.center,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                    border: Border(
                      bottom: BorderSide(
                        color: isSelected ? TextColor.appColor : (isDark ? const Color(0xFF374151) : const Color(0xFFE5E7EB)),
                        width: isSelected ? 2.5 : 1.0,
                      ),
                    ),
                  ),
                  child: Text(
                    _tabs[index],
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: isSelected ? TextColor.appColor : (isDark ? Colors.white.withValues(alpha: 0.6) : TextColor.primaryTextColor),
                      fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                      fontSize: 15,
                    ),
                  ),
                ),
              ),
            );
          }),
        ),
        const SizedBox(height: 24),
        if (_activeIndex == 0) ..._overviewContent(isDark, cs, course),
        if (_activeIndex == 1) _NativeModuleTabView(modules: course.modules),
        if (_activeIndex == 2) CourseReviewsTabView(reviews: course.reviews),
      ],
    );
  }

  List<Widget> _overviewContent(bool isDark, ColorScheme cs, CourseEntity course) {
    return [
      InstructorProfileCard(isDark: isDark, cs: cs),
      const SizedBox(height: 16),
      CourseExpandableContainer(
        isDark: isDark,
        cs: cs,
        title: 'Description',
        child: Text(
          '•  Master modern web development with this comprehensive bootcamp. Learn HTML, CSS, JavaScript, React, Node.js, and MongoDB. Build real-world projects and get job-ready skills. Perfect for beginners and intermediate developers looking to advance their careers.',
          style: TextStyle(
            color: isDark ? cs.onSurface.withValues(alpha: 0.8) : const Color(0xFF4B5563),
            fontSize: 14,
            height: 1.5,
          ),
        ),
      ),
      const SizedBox(height: 16),
      CourseExpandableContainer(
        isDark: isDark,
        cs: cs,
        title: 'Requirements',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('•  Basic computer skills', style: TextStyle(color: isDark ? cs.onSurface.withValues(alpha: 0.8) : const Color(0xFF4B5563), height: 1.5)),
            Text('•  No prior programming experience needed', style: TextStyle(color: isDark ? cs.onSurface.withValues(alpha: 0.8) : const Color(0xFF4B5563), height: 1.5)),
            Text('•  A computer with internet connection', style: TextStyle(color: isDark ? cs.onSurface.withValues(alpha: 0.8) : const Color(0xFF4B5563), height: 1.5)),
          ],
        ),
      ),
      const SizedBox(height: 16),
      CourseExpandableContainer(
        isDark: isDark,
        cs: cs,
        title: 'Course Info',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Lessons : 156', style: TextStyle(color: isDark ? cs.onSurface.withValues(alpha: 0.8) : const Color(0xFF4B5563), height: 1.5)),
          ],
        ),
      ),
    ];
  }
}

class _NativeModuleTabView extends StatefulWidget {
  final List<ModuleEntity> modules;
  const _NativeModuleTabView({required this.modules});

  @override
  State<_NativeModuleTabView> createState() => _NativeModuleTabViewState();
}

class _NativeModuleTabViewState extends State<_NativeModuleTabView> {
  String _activeLessonTitle = '';
  final Set<int> _expandedModules = {0};

  @override
  void initState() {
    super.initState();
    if (widget.modules.isNotEmpty && widget.modules[0].lessons.isNotEmpty) {
      _activeLessonTitle = widget.modules[0].lessons[0].title;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cs = Theme.of(context).colorScheme;

    return Column(
      children: List.generate(widget.modules.length, (index) {
        final module = widget.modules[index];
        final isExpanded = _expandedModules.contains(index);

        return Container(
          margin: const EdgeInsets.only(bottom: 16),
          decoration: BoxDecoration(
            color: isDark ? cs.surfaceContainerHighest : const Color(0xFFF9F9F9),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isDark ? const Color(0xFF374151) : const Color(0xFFF3F4F6),
            ),
          ),
          child: Theme(
            data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
            child: ExpansionTile(
              initiallyExpanded: index == 0,
              onExpansionChanged: (expanded) {
                setState(() {
                  if (expanded) {
                    _expandedModules.add(index);
                  } else {
                    _expandedModules.remove(index);
                  }
                });
              },
              tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              trailing: Icon(
                isExpanded ? Icons.keyboard_arrow_up_rounded : Icons.keyboard_arrow_down_rounded,
                color: isDark ? Colors.white : const Color(0xFF1F2937),
                size: 24,
              ),
              title: Text(
                module.title,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                      color: cs.onSurface,
                    ),
              ),
              subtitle: Padding(
                padding: const EdgeInsets.only(top: 4.0),
                child: Text(
                  module.lessonsCount,
                  style: GoogleFonts.urbanist(
                    fontSize: 13,
                    color: isDark ? cs.onSurface.withValues(alpha: 0.7) : const Color(0xFF6B7280),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              children: [
                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: module.lessons.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, lessonIndex) {
                    final lesson = module.lessons[lessonIndex];
                    final isActive = _activeLessonTitle == lesson.title;

                    return LessonRowTile(
                      title: lesson.title,
                      duration: lesson.duration,
                      isLocked: lesson.isLocked,
                      isActive: isActive,
                      isDark: isDark,
                      onTap: () {
                        if (!lesson.isLocked) {
                          setState(() => _activeLessonTitle = lesson.title);
                        }
                      },
                    );
                  },
                ),
              ],
            ),
          ),
        );
      }),
    );
  }
}

class BottomEnrollmentBar extends StatelessWidget {
  final String price;
  final bool isDark;
  final ColorScheme cs;

  const BottomEnrollmentBar({Key? key, required this.price, required this.isDark, required this.cs}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF111827) : theme.scaffoldBackgroundColor,
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: isDark ? cs.surfaceContainerHighest : const Color(0xFFF5F5F5),
              borderRadius: BorderRadius.circular(30),
            ),
            child: Text(
              price,
              style: theme.textTheme.titleLarge?.copyWith(
                fontSize: 26,
                color: cs.primary,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 2,
            child: AuthButton(
              text: 'Enroll Now',
              height: 54,
              borderRadius: 30,
              onPressed: () => Navigator.pushNamed(context, AppRoutes.paymentSuccess),
            ),
          ),
        ],
      ),
    );
  }
}
