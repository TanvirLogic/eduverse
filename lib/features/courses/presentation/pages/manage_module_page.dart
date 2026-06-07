import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:edtech/global/core/constants/images/images.dart';
import 'package:edtech/global/core/constants/text/text_color.dart';
import 'package:edtech/global/core/widgets/app_back_button.dart';
import 'package:edtech/global/core/widgets/auth_button.dart';

enum LessonType { video, resource }

int _nextModuleId = 1;
int _nextLessonId = 1;

class Lesson {
  final int id;
  String title;
  final String duration;
  final LessonType type;
  Lesson({required this.id, required this.title, required this.duration, required this.type});
}

class CourseModule {
  final int id;
  String title;
  final List<Lesson> lessons;
  bool isExpanded;
  CourseModule({required this.id, required this.title, this.lessons = const [], this.isExpanded = false});
}

class ManageModulePage extends StatefulWidget {
  const ManageModulePage({super.key});

  @override
  State<ManageModulePage> createState() => _ManageModulePageState();
}

class _ManageModulePageState extends State<ManageModulePage> {
  final List<CourseModule> _modules = [
    CourseModule(id: _nextModuleId++, title: "Getting Started with Web Development", lessons: [], isExpanded: false)
  ];
  bool _isEditing = false;
  bool _hasUnsavedChanges = false;

  /// Serializes current module & lesson order for future API submission.
  List<Map<String, dynamic>> getSerializedOrder() {
    return _modules.asMap().entries.map((entry) {
      final module = entry.value;
      return {
        'module_id': module.id,
        'sort_order': entry.key,
        'title': module.title,
        'lessons': module.lessons.asMap().entries.map((le) {
          return {
            'lesson_id': le.value.id,
            'sort_order': le.key,
            'title': le.value.title,
            'type': le.value.type.name,
          };
        }).toList(),
      };
    }).toList();
  }

  void _saveOrder() {
    final serialized = getSerializedOrder();
    debugPrint('Saving order: $serialized');
    setState(() => _hasUnsavedChanges = false);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Module order saved')),
    );
  }

  void _showRenameDialog(String currentName, ValueChanged<String> onSaved) {
    final controller = TextEditingController(text: currentName);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Rename'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(hintText: 'Enter new name'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              final newName = controller.text.trim();
              if (newName.isNotEmpty) {
                onSaved(newName);
                Navigator.pop(context);
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isDark = cs.brightness == Brightness.dark;
    final iconBg = isDark ? cs.surfaceContainerHighest : const Color(0xFFF5F5F5);

    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: SingleChildScrollView(
              padding: const EdgeInsets.only(bottom: 100),
              physics: const BouncingScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeaderImage(cs, iconBg),
                  _buildCourseMeta(cs),
                  _buildDescriptionSection("Description", cs),
                  _buildDescriptionSection("Requirements", cs),
                  const SizedBox(height: 16),
                  _buildModulesList(cs, isDark),
                ],
              ),
            ),
          ),
          Positioned(
            bottom: 0, left: 0, right: 0,
            child: _buildBottomBar(),
          ),
        ],
      ),
    );
  }

  Widget _buildHeaderImage(ColorScheme cs, Color iconBg) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        SizedBox(
          height: 195,
          width: double.infinity,
          child: CachedNetworkImage(
            imageUrl: 'https://images.unsplash.com/photo-1618005182384-a83a8bd57fbe',
            fit: BoxFit.cover,
          ),
        ),
        Container(
          height: 195,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.black.withValues(alpha: 0.15),
                Colors.white.withValues(alpha: 0.0),
                cs.brightness == Brightness.dark ? Theme.of(context).scaffoldBackgroundColor : Colors.white,
              ],
              stops: const [0.0, 0.85, 1.0],
            ),
          ),
        ),
        Positioned(
          top: 48,
          left: 12,
          child: const AppBackButton(),
        ),
        Positioned(
          top: 48,
          right: 12,
          child: CircleAvatar(
            backgroundColor: iconBg,
            child: IconButton(
              icon: _isEditing
                  ? const Icon(Icons.check, size: 20)
                  : Padding(
                      padding: const EdgeInsets.all(3),
                      child: SvgPicture.asset(
                        Images.edit_profile,
                        width: 20,
                        height: 20,
                        colorFilter: ColorFilter.mode(cs.onSurface, BlendMode.srcIn),
                      ),
                    ),
              onPressed: () => setState(() => _isEditing = !_isEditing),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCourseMeta(ColorScheme cs) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "App Development with flutter & AI",
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w600,
              color: cs.onSurface,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            "With 70 live classes, you'll learn everything from the very basics to advanced levels of app development!",
            style: TextStyle(
              fontSize: 13,
              color: cs.onSurface.withValues(alpha: 0.6),
              height: 1.4,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _buildTag(Images.languageIcon, "Bangla", cs),
              const SizedBox(width: 12),
              _buildTag(Images.bookNoC, "Advanced", cs),
              const SizedBox(width: 12),
              _buildTag(Images.dollar, "Paid", cs),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTag(String assetPath, String label, ColorScheme cs) {
    return Row(
      children: [
        SvgPicture.asset(
          assetPath,
          width: 16,
          height: 16,
          colorFilter: ColorFilter.mode(cs.primary, BlendMode.srcIn),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: cs.onSurface.withValues(alpha: 0.6),
          ),
        ),
      ],
    );
  }

  Widget _buildDescriptionSection(String title, ColorScheme cs) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: cs.onSurface,
            ),
          ),
          const SizedBox(height: 4),
          RichText(
            text: TextSpan(
              text: "Passionate educator with over a decade of industry experience. Helping aspiring ",
              style: TextStyle(fontSize: 13, color: cs.onSurface.withValues(alpha: 0.6), height: 1.4),
              children: [
                TextSpan(
                  text: "See More...",
                  style: TextStyle(
                    color: cs.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildModulesList(ColorScheme cs, bool isDark) {
    return ReorderableListView.builder(
      buildDefaultDragHandles: false,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: _modules.length,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      onReorder: (oldIndex, newIndex) {
        setState(() {
          if (newIndex > oldIndex) newIndex--;
          final module = _modules.removeAt(oldIndex);
          _modules.insert(newIndex, module);
          _hasUnsavedChanges = true;
        });
      },
      proxyDecorator: (child, index, animation) => AnimatedBuilder(
        animation: animation,
        builder: (context, child) => Material(
          elevation: 4,
          borderRadius: BorderRadius.circular(12),
          child: child,
        ),
        child: child,
      ),
      itemBuilder: (context, index) {
        final module = _modules[index];
        return ReorderableDragStartListener(
          key: ValueKey('module_${module.id}'),
          index: index,
          child: _ModuleCard(
            module: module,
            index: index,
            cs: cs,
            isDark: isDark,
            isEditing: _isEditing,
            onToggleExpand: () => setState(() => module.isExpanded = !module.isExpanded),
            onRename: (newName) => setState(() => module.title = newName),
            onShowRenameDialog: _showRenameDialog,
            onAddVideo: () => _addLessonToModule(index, LessonType.video),
            onAddResource: () => _addLessonToModule(index, LessonType.resource),
            onReorderLesson: (oldLessonIndex, newLessonIndex) {
              setState(() {
                if (newLessonIndex > oldLessonIndex) newLessonIndex--;
                final lesson = module.lessons.removeAt(oldLessonIndex);
                module.lessons.insert(newLessonIndex, lesson);
                _hasUnsavedChanges = true;
              });
            },
            onRenameLesson: (lessonIndex, newName) {
              setState(() => module.lessons[lessonIndex].title = newName);
            },
          ),
        );
      },
    );
  }

  Widget _buildBottomBar() {
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (_hasUnsavedChanges)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: AuthButton(
                text: "Save Changes",
                height: 50,
                borderRadius: 24,
                onPressed: _saveOrder,
              ),
            ),
          AuthButton(
            text: "Add Module",
            height: 50,
            borderRadius: 24,
            onPressed: () {
              setState(() {
                _modules.add(
                  CourseModule(
                    id: _nextModuleId++,
                    title: "New Dynamic Module #${_modules.length + 1}",
                    lessons: [],
                    isExpanded: true,
                  ),
                );
              });
            },
          ),
        ],
      ),
    );
  }

  void _addLessonToModule(int moduleIndex, LessonType type) {
    setState(() {
      if (type == LessonType.video) {
        _modules[moduleIndex].lessons.add(
          Lesson(id: _nextLessonId++, title: "Setting Up Your Environment", duration: "18:20", type: LessonType.video),
        );
      } else {
        _modules[moduleIndex].lessons.add(
          Lesson(id: _nextLessonId++, title: "HTML Fundamentals", duration: "18:20", type: LessonType.resource),
        );
      }
    });
  }
}

class _ModuleCard extends StatelessWidget {
  final CourseModule module;
  final int index;
  final ColorScheme cs;
  final bool isDark;
  final bool isEditing;
  final VoidCallback onToggleExpand;
  final ValueChanged<String> onRename;
  final void Function(String, ValueChanged<String>) onShowRenameDialog;
  final VoidCallback onAddVideo;
  final VoidCallback onAddResource;
  final void Function(int, int) onReorderLesson;
  final void Function(int, String) onRenameLesson;

  const _ModuleCard({
    super.key,
    required this.module,
    required this.index,
    required this.cs,
    required this.isDark,
    required this.isEditing,
    required this.onToggleExpand,
    required this.onRename,
    required this.onShowRenameDialog,
    required this.onAddVideo,
    required this.onAddResource,
    required this.onReorderLesson,
    required this.onRenameLesson,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: isDark ? cs.surfaceContainerLow : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE3E3E4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(12),
              topRight: Radius.circular(12),
            ),
            onTap: onToggleExpand,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        GestureDetector(
                          onTap: isEditing ? () => onShowRenameDialog(module.title, onRename) : null,
                          child: Text(
                            module.title,
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: cs.onSurface),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          "${module.lessons.length} lessons",
                          style: TextStyle(fontSize: 13, color: cs.onSurface.withValues(alpha: 0.6)),
                        ),
                      ],
                    ),
                  ),
                  if (isEditing) ...[
                    GestureDetector(
                      onTap: () => onShowRenameDialog(module.title, onRename),
                      child: SvgPicture.asset(
                        Images.edit_profile,
                        width: 16,
                        height: 16,
                        colorFilter: ColorFilter.mode(cs.primary, BlendMode.srcIn),
                      ),
                    ),
                    const SizedBox(width: 8),
                  ],
                  Icon(
                    module.isExpanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                    color: cs.onSurface,
                  ),
                ],
              ),
            ),
          ),
          if (module.isExpanded) ...[
            Container(height: 1, color: const Color(0xFFE3E3E4)),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      _ActionButton(label: "Add Video", onPressed: onAddVideo),
                      const SizedBox(width: 8),
                      _ActionButton(label: "Add Resource", onPressed: onAddResource),
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (module.lessons.isNotEmpty)
                    ReorderableListView.builder(
                      buildDefaultDragHandles: false,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: module.lessons.length,
                      onReorder: onReorderLesson,
                      proxyDecorator: (child, index, animation) => AnimatedBuilder(
                        animation: animation,
                        builder: (context, child) => Material(
                          elevation: 4,
                          borderRadius: BorderRadius.circular(12),
                          child: child,
                        ),
                        child: child,
                      ),
                      itemBuilder: (context, lessonIndex) {
                        final lesson = module.lessons[lessonIndex];
                        return ReorderableDragStartListener(
                          key: ValueKey('lesson_${lesson.id}'),
                          index: lessonIndex,
                          child: Container(
                            margin: EdgeInsets.only(top: lessonIndex == 0 ? 0 : 8),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: isDark ? cs.surfaceContainerHighest : const Color(0xFFF8F9FA),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: const Color(0xFFEFEFF0)),
                            ),
                            child: Row(
                            children: [
                              Container(
                                width: 36,
                                height: 36,
                                decoration: BoxDecoration(
                                  color: isDark ? cs.surfaceContainerLow : const Color(0xFFEAEBFE),
                                  shape: BoxShape.circle,
                                ),
                                child: Center(
                                  child: SvgPicture.asset(
                                    lesson.type == LessonType.video
                                        ? Images.learn_video
                                        : Images.resource,
                                    width: 16,
                                    height: 16,
                                    colorFilter: ColorFilter.mode(cs.onSurface, BlendMode.srcIn),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: GestureDetector(
                                  onTap: isEditing ? () => onShowRenameDialog(
                                    lesson.title,
                                    (newName) => onRenameLesson(lessonIndex, newName),
                                  ) : null,
                                  child: Text(
                                    lesson.title,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: cs.onSurface),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                lesson.duration,
                                style: TextStyle(fontSize: 13, color: cs.onSurface.withValues(alpha: 0.6)),
                              ),
                              if (isEditing) ...[
                                const SizedBox(width: 8),
                                GestureDetector(
                                  onTap: () => onShowRenameDialog(
                                    lesson.title,
                                    (newName) => onRenameLesson(lessonIndex, newName),
                                  ),
                                  child: SvgPicture.asset(
                                    Images.edit_profile,
                                    width: 14,
                                    height: 14,
                                    colorFilter: ColorFilter.mode(cs.primary, BlendMode.srcIn),
                                  ),
                                ),
                              ],
                              const SizedBox(width: 8),
                              Icon(Icons.chevron_right, size: 18, color: cs.onSurface),
                            ],
                          ),
                        ),
                      );
                      },
                    ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;

  const _ActionButton({required this.label, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return Material(
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onPressed,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: TextColor.appColor,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            label,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.white),
          ),
        ),
      ),
    );
  }
}
