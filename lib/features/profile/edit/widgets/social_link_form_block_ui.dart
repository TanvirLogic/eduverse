import 'package:flutter/material.dart';

/// A self-contained social links form block that renders a dynamic list of
/// (platform, URL) rows with add/remove capabilities.
///
/// Each row provides a URL/paste-link text field and a platform dropdown
/// populated from [socialPlatforms] (e.g. 'github', 'linkedin', etc. from
/// the /profile/me API response). Rows can be deleted by swiping right or
/// left, with a confirmation alert.
///
/// The parent supplies the parallel controller lists (same length), plus
/// [onAdd] and [onRemove] callbacks for state management.
class SocialLinksFormBlockUi extends StatelessWidget {
  final List<TextEditingController> platformControllers;
  final List<TextEditingController> urlControllers;
  final List<String> socialPlatforms;
  final VoidCallback onAdd;
  final ValueChanged<int> onRemove;

  const SocialLinksFormBlockUi({
    super.key,
    required this.platformControllers,
    required this.urlControllers,
    required this.socialPlatforms,
    required this.onAdd,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    assert(
      platformControllers.length == urlControllers.length,
      'platformControllers and urlControllers must have the same length',
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ── Label header with required indicator ──
        Row(
          mainAxisSize: MainAxisSize.min,
          children: const [
            Text(
              "Social links",
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Color(0xFF374151),
                letterSpacing: -0.2,
              ),
            ),
            Text(
              "*",
              style: TextStyle(
                color: Color(0xFFEF4444),
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),

        // ── Action instructions subtitle ──
        const Text(
          "To Delete Social link Swipe right or left",
          style: TextStyle(
            color: Color(0xFF2563EB),
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 14),

        // ── Dynamic list of social link rows ──
        ...List.generate(platformControllers.length, (index) {
          return Padding(
            key: ValueKey('social_link_padding_$index'),
            padding: const EdgeInsets.only(bottom: 12),
            child: _SocialLinkFormRow(
              key: ObjectKey(platformControllers[index]),
              platformController: platformControllers[index],
              urlController: urlControllers[index],
              socialPlatforms: socialPlatforms,
              onRemove: () => onRemove(index),
            ),
          );
        }),
        // ── "Add a Social link +" button ──
        UnconstrainedBox(
          alignment: Alignment.centerLeft,
          child: GestureDetector(
            onTap: onAdd,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFE5E7EB), width: 1),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: const [
                  Text(
                    "Add a Social link",
                    style: TextStyle(
                      color: Color(0xFF374151),
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(width: 8),
                  Icon(Icons.add, size: 18, color: Color(0xFF2563EB)),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// =============================================================================
// INTERNAL SOCIAL LINK ROW WIDGET
// =============================================================================

class _SocialLinkFormRow extends StatefulWidget {
  final TextEditingController platformController;
  final TextEditingController urlController;
  final List<String> socialPlatforms;
  final VoidCallback onRemove;

  const _SocialLinkFormRow({
    super.key,
    required this.platformController,
    required this.urlController,
    required this.socialPlatforms,
    required this.onRemove,
  });

  @override
  State<_SocialLinkFormRow> createState() => _SocialLinkFormRowState();
}

class _SocialLinkFormRowState extends State<_SocialLinkFormRow> {
  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: widget.key ?? const ValueKey('dismissible_row'),
      direction: DismissDirection.horizontal,
      background: Container(
        decoration: BoxDecoration(
          color: const Color(0xFFFEE2E2),
          borderRadius: BorderRadius.circular(14),
        ),
        alignment: Alignment.center,
        child: const Icon(
          Icons.delete_outline,
          color: Color(0xFFEF4444),
          size: 28,
        ),
      ),
      confirmDismiss: (_) async {
        final confirmed = await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            title: const Text(
              "Delete Social Link",
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
            ),
            content: const Text(
              "Are you sure you want to delete this social link?",
              style: TextStyle(fontSize: 14),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(false),
                child: const Text(
                  "Cancel",
                  style: TextStyle(color: Color(0xFF6B7280)),
                ),
              ),
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(true),
                child: const Text(
                  "Delete",
                  style: TextStyle(color: Color(0xFFEF4444)),
                ),
              ),
            ],
          ),
        );
        return confirmed ?? false;
      },
      onDismissed: (_) => widget.onRemove(),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Left Input Box: Paste Profile Link Text field (227w x 45h)
            SizedBox(
              width: 205,
              height: 45,
              child: TextFormField(
                controller: widget.urlController,
                style: const TextStyle(fontSize: 14, color: Color(0xFF1F2937)),
                decoration: InputDecoration(
                  hintText: "Paste your Profile Link",
                  hintStyle: const TextStyle(
                    color: Color(0xFF9CA3AF),
                    fontSize: 14,
                    fontWeight: FontWeight.w400,
                  ),
                  filled: true,
                  fillColor: const Color(0xFFFAFAFA),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(
                      color: Color(0xFFE5E7EB),
                      width: 1,
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(
                      color: Color(0xFF2563EB),
                      width: 1.5,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),

            // Right Box: Platform dropdown (108w x 45h)
            SizedBox(
              width: 130,
              height: 45,
              child: DropdownButtonFormField<String>(
                value:
                    widget.socialPlatforms.contains(
                      widget.platformController.text.trim(),
                    )
                    ? widget.platformController.text.trim()
                    : null,
                isExpanded: true,
                hint: const Text(
                  "Platform",
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Color(0xFF9CA3AF),
                    fontSize: 14,
                    fontWeight: FontWeight.w400,
                  ),
                ),
                items: widget.socialPlatforms.map((platform) {
                  return DropdownMenuItem<String>(
                    value: platform,
                    child: Text(
                      platform,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 14,
                        color: Color(0xFF1F2937),
                      ),
                    ),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value != null) {
                    widget.platformController.text = value;
                  }
                },
                style: const TextStyle(fontSize: 14, color: Color(0xFF1F2937)),
                decoration: InputDecoration(
                  filled: true,
                  fillColor: const Color(0xFFFAFAFA),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(
                      color: Color(0xFFE5E7EB),
                      width: 1,
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(
                      color: Color(0xFF2563EB),
                      width: 1.5,
                    ),
                  ),
                ),
                icon: const Icon(
                  Icons.keyboard_arrow_down_rounded,
                  color: Color(0xFF4B5563),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
