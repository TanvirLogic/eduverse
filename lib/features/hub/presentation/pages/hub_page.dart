import 'package:edtech/global/core/constants/text/text_color.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class HubPage extends StatelessWidget {
  const HubPage({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isDark = cs.brightness == Brightness.dark;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(left: 16, right: 16, top: 8, bottom: 24),
        physics: const BouncingScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _HubHeader(cs: cs, isDark: isDark),
            const SizedBox(height: 16),
            _SettingsGroupCard(
              title: 'General Settings',
              cs: cs,
              isDark: isDark,
              children: [
                _MenuRowTile(icon: Icons.person_outline_rounded, label: 'Profile Details', cs: cs, isDark: isDark),
                _MenuRowTile(icon: Icons.lock_open_outlined, label: 'Password & Security', cs: cs, isDark: isDark),
              ],
            ),
            const SizedBox(height: 16),
            _SettingsGroupCard(
              title: 'Payment & Activity',
              cs: cs,
              isDark: isDark,
              children: [
                _MenuRowTile(icon: Icons.grid_view_rounded, label: 'Mentor Dashboard', cs: cs, isDark: isDark),
                _MenuRowTile(icon: Icons.account_balance_wallet_outlined, label: 'Transactions & Revenue', cs: cs, isDark: isDark),
                _MenuRowTile(icon: Icons.campaign_outlined, label: 'Ad Account', cs: cs, isDark: isDark),
              ],
            ),
            const SizedBox(height: 16),
            _SettingsGroupCard(
              title: 'Personalise',
              cs: cs,
              isDark: isDark,
              children: [
                _ToggleRowTile(icon: Icons.dark_mode_outlined, label: 'Dark Mode', initialValue: false, cs: cs, isDark: isDark),
                _ToggleRowTile(icon: Icons.notifications_none_rounded, label: 'Notification', initialValue: true, cs: cs, isDark: isDark),
                _ToggleRowTile(icon: Icons.mail_outline_rounded, label: 'Email Notification', initialValue: false, cs: cs, isDark: isDark),
              ],
            ),
            const SizedBox(height: 16),
            _SettingsGroupCard(
              title: 'Links',
              cs: cs,
              isDark: isDark,
              children: [
                _MenuRowTile(icon: Icons.help_outline_rounded, label: 'Terms & Policy', cs: cs, isDark: isDark),
                _MenuRowTile(icon: Icons.headset_mic_outlined, label: 'Help Center', cs: cs, isDark: isDark),
                _MenuRowTile(icon: Icons.phone_android_rounded, label: 'App Version', trailingText: 'v 2.37.0', cs: cs, isDark: isDark),
              ],
            ),
            const SizedBox(height: 32),
            _LogoutButton(cs: cs, isDark: isDark),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

class _HubHeader extends StatelessWidget {
  final ColorScheme cs;
  final bool isDark;

  const _HubHeader({required this.cs, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(0, 8, 0, 16),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Good Morning',
                  style: GoogleFonts.urbanist(
                    fontSize: 13,
                    color: cs.onSurface.withValues(alpha: 0.6),
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Md Maruf Hassan',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w500,
                    fontSize: 20,
                    color: isDark ? Colors.white : TextColor.primaryTextColor,
                  ),
                ),
              ],
            ),
          ),
          CircleAvatar(
            radius: 24,
            backgroundColor: isDark ? const Color(0xFF374151) : const Color(0xFFE5E7EB),
            backgroundImage: const NetworkImage(
              'https://images.unsplash.com/photo-1534528741775-53994a69daeb?q=80&w=150',
            ),
          ),
        ],
      ),
    );
  }
}

class _SettingsGroupCard extends StatelessWidget {
  final String title;
  final List<Widget> children;
  final ColorScheme cs;
  final bool isDark;

  const _SettingsGroupCard({
    required this.title,
    required this.children,
    required this.cs,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? cs.surfaceContainerLow : Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: isDark ? const Color(0xFF374151) : const Color(0xFFF3F4F6),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 12),
            child: Text(
              title,
              style: GoogleFonts.urbanist(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: cs.onSurface.withValues(alpha: 0.6),
              ),
            ),
          ),
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: children.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (_, index) => children[index],
          ),
        ],
      ),
    );
  }
}

class _MenuRowTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String? trailingText;
  final VoidCallback? onTap;
  final ColorScheme cs;
  final bool isDark;

  const _MenuRowTile({
    required this.icon,
    required this.label,
    this.trailingText,
    this.onTap,
    required this.cs,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap ?? () {},
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: isDark ? cs.surfaceContainerHighest : const Color(0xFFF9FAFB),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Icon(icon, size: 22, color: cs.onSurface.withValues(alpha: 0.6)),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                label,
                style: GoogleFonts.urbanist(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: isDark ? Colors.white : TextColor.primaryTextColor,
                ),
              ),
            ),
            if (trailingText != null)
              Text(
                trailingText!,
                style: GoogleFonts.urbanist(
                  fontSize: 13,
                  color: cs.onSurface.withValues(alpha: 0.6),
                  fontWeight: FontWeight.w500,
                ),
              )
            else
              Icon(
                Icons.arrow_forward_ios_rounded,
                size: 14,
                color: cs.onSurface.withValues(alpha: 0.4),
              ),
          ],
        ),
      ),
    );
  }
}

class _ToggleRowTile extends StatefulWidget {
  final IconData icon;
  final String label;
  final bool initialValue;
  final ColorScheme cs;
  final bool isDark;

  const _ToggleRowTile({
    required this.icon,
    required this.label,
    required this.initialValue,
    required this.cs,
    required this.isDark,
  });

  @override
  State<_ToggleRowTile> createState() => _ToggleRowTileState();
}

class _ToggleRowTileState extends State<_ToggleRowTile> {
  late bool _toggle;

  @override
  void initState() {
    super.initState();
    _toggle = widget.initialValue;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: widget.isDark ? widget.cs.surfaceContainerHighest : const Color(0xFFF9FAFB),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Icon(widget.icon, size: 22, color: widget.cs.onSurface.withValues(alpha: 0.6)),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              widget.label,
              style: GoogleFonts.urbanist(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: widget.isDark ? Colors.white : TextColor.primaryTextColor,
              ),
            ),
          ),
          Transform.scale(
            scale: 0.85,
            child: Switch.adaptive(
              value: _toggle,
              activeColor: TextColor.appColor,
              activeTrackColor: TextColor.appColor.withValues(alpha: 0.2),
              onChanged: (value) => setState(() => _toggle = value),
            ),
          ),
        ],
      ),
    );
  }
}

class _LogoutButton extends StatelessWidget {
  final ColorScheme cs;
  final bool isDark;

  const _LogoutButton({required this.cs, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: () {},
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(double.infinity, 54),
        backgroundColor: const Color(0xFFFEF2F2),
        side: const BorderSide(color: Color(0xFFFEE2E2)),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(28),
        ),
        elevation: 0,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            'Logout',
            style: GoogleFonts.urbanist(
              fontSize: 15,
              fontWeight: FontWeight.w500,
              color: const Color(0xFFDC2626),
            ),
          ),
          const SizedBox(width: 8),
          const Icon(Icons.logout_rounded, size: 18, color: Color(0xFFDC2626)),
        ],
      ),
    );
  }
}
