import 'package:edtech/global/core/widgets/app_back_button.dart';
import 'package:edtech/global/core/widgets/auth_button.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

enum LessonType { video, resource }

class Lesson {
  String title;
  final String duration;
  final LessonType type;
  Lesson({required this.title, required this.duration, required this.type});
}

class CourseModule {
  String title;
  final List<Lesson> lessons;
  bool isExpanded;
  CourseModule({required this.title, this.lessons = const [], this.isExpanded = false});
}

class ManageModulePage extends StatefulWidget {
  const ManageModulePage({super.key});

  @override
  State<ManageModulePage> createState() => _ManageModulePageState();
}

class _ManageModulePageState extends State<ManageModulePage> {
  final List<CourseModule> _modules = [
    CourseModule(title: "Getting Started with Web Development", lessons: [], isExpanded: false)
  ];
  bool _isEditing = false;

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
                  _buildHeaderImage(cs, isDark, iconBg),
                  _buildCourseMeta(cs, isDark),
                  _buildDescriptionSection("Description", cs, isDark),
                  _buildDescriptionSection("Requirements", cs, isDark),
                  const SizedBox(height: 16),
                  _buildModulesList(cs, isDark),
                ],
              ),
            ),
          ),
          Positioned(
            bottom: 0, left: 0, right: 0,
            child: _buildAddModuleButton(),
          ),
        ],
      ),
    );
  }

  Widget _buildHeaderImage(ColorScheme cs, bool isDark, Color iconBg) {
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
                isDark ? const Color(0xFF111827) : Colors.white,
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
            radius: 22,
            child: IconButton(
              icon: Icon(
                _isEditing ? Icons.check : Icons.edit_outlined,
                color: cs.onSurface,
                size: 20,
              ),
              onPressed: () {
                setState(() {
                  _isEditing = !_isEditing;
                });
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCourseMeta(ColorScheme cs, bool isDark) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "App Development with flutter & AI",
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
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
              _buildTag(Icons.translate, "Bangla", cs),
              const SizedBox(width: 8),
              _buildTag(Icons.menu_book, "Advanced", cs),
              const SizedBox(width: 8),
              _buildTag(Icons.monetization_on_outlined, "Paid", cs),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTag(IconData icon, String label, ColorScheme cs) {
    return Row(
      children: [
        Icon(icon, size: 16, color: cs.primary),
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

  Widget _buildDescriptionSection(String title, ColorScheme cs, bool isDark) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: isDark ? Colors.white : const Color(0xFF1F2937),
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
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: _modules.length,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      itemBuilder: (context, index) {
        final module = _modules[index];
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: isDark ? cs.surfaceContainerLow : Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isDark ? const Color(0xFF374151) : const Color(0xFFF3F4F6),
            ),
          ),
          child: Column(
            children: [
              ListTile(
                title: _isEditing
                    ? GestureDetector(
                        onTap: () => _showRenameDialog(
                          module.title,
                          (newName) => setState(() => module.title = newName),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                module.title,
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: cs.onSurface,
                                ),
                              ),
                            ),
                            Icon(Icons.edit_outlined, size: 14, color: cs.primary),
                          ],
                        ),
                      )
                    : Text(
                        module.title,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: cs.onSurface,
                        ),
                      ),
                subtitle: Text(
                  "${module.lessons.length} lessons",
                  style: TextStyle(fontSize: 12, color: cs.onSurface.withValues(alpha: 0.5)),
                ),
                trailing: Icon(
                  module.isExpanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                  color: cs.onSurface.withValues(alpha: 0.4),
                ),
                onTap: () {
                  setState(() {
                    module.isExpanded = !module.isExpanded;
                  });
                },
              ),
              if (module.isExpanded) ...[
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Row(
                    children: [
                      _buildActionButton(
                        label: "Add Video",
                        onPressed: () => _addLessonToModule(index, LessonType.video),
                      ),
                      const SizedBox(width: 12),
                      _buildActionButton(
                        label: "Add Resource",
                        onPressed: () => _addLessonToModule(index, LessonType.resource),
                      ),
                    ],
                  ),
                ),
                if (module.lessons.isNotEmpty) ...[
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: module.lessons.length,
                    itemBuilder: (context, lessonIndex) {
                      final lesson = module.lessons[lessonIndex];
                      return Container(
                        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: isDark ? cs.surfaceContainerHighest : const Color(0xFFF9FAFB),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isDark ? const Color(0xFF374151) : const Color(0xFFF3F4F6),
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              lesson.type == LessonType.video
                                  ? Icons.play_circle_fill
                                  : Icons.description_outlined,
                              color: cs.onSurface.withValues(alpha: 0.5),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _isEditing
                                  ? GestureDetector(
                                      onTap: () => _showRenameDialog(
                                        lesson.title,
                                        (newName) => setState(() => lesson.title = newName),
                                      ),
                                      child: Row(
                                        children: [
                                          Expanded(
                                            child: Text(
                                              lesson.title,
                                              style: TextStyle(
                                                fontSize: 13,
                                                fontWeight: FontWeight.w500,
                                                color: cs.onSurface,
                                              ),
                                            ),
                                          ),
                                          Icon(Icons.edit_outlined, size: 14, color: cs.primary),
                                        ],
                                      ),
                                    )
                                  : Text(
                                      lesson.title,
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w500,
                                        color: cs.onSurface,
                                      ),
                                    ),
                            ),
                            Text(
                              lesson.duration,
                              style: TextStyle(fontSize: 12, color: cs.onSurface.withValues(alpha: 0.5)),
                            ),
                            const SizedBox(width: 4),
                            Icon(Icons.chevron_right, size: 16, color: cs.onSurface.withValues(alpha: 0.4)),
                          ],
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 12),
                ],
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _buildActionButton({
    required String label,
    required VoidCallback onPressed,
  }) {
    return Material(
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onPressed,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF2564EA), Color(0xFF134BBF)],
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
            ),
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

  Widget _buildAddModuleButton() {
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
      ),
      child: AuthButton(
        text: "Add Module",
        height: 50,
        borderRadius: 24,
        onPressed: () {
          setState(() {
            _modules.add(
              CourseModule(
                title: "New Dynamic Module #${_modules.length + 1}",
                lessons: [],
                isExpanded: true,
              ),
            );
          });
        },
      ),
    );
  }

  void _addLessonToModule(int moduleIndex, LessonType type) {
    setState(() {
      if (type == LessonType.video) {
        _modules[moduleIndex].lessons.add(
          Lesson(title: "Setting Up Your Environment", duration: "18:20", type: LessonType.video),
        );
      } else {
        _modules[moduleIndex].lessons.add(
          Lesson(title: "HTML Fundamentals", duration: "18:20", type: LessonType.resource),
        );
      }
    });
  }
}
