import 'package:flutter/material.dart';
import '../../../../global/core/constants/text/text_color.dart';
import '../../../../global/core/widgets/app_back_button.dart';
import '../../../../global/core/widgets/auth_button.dart';

class PaymentsAndRevenuePage extends StatelessWidget {
  const PaymentsAndRevenuePage({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isDark = cs.brightness == Brightness.dark;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 20),
              const Align(
                alignment: Alignment.centerLeft,
                child: AppBackButton(),
              ),
              const SizedBox(height: 24),
              Text(
                'Payments & Revenue',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  color: cs.onSurface,
                ),
              ),
              const SizedBox(height: 24),
              // ── Metrics row ──
              Row(
                children: [
                  Expanded(
                    child: _MetricCard(
                      label: 'Total In',
                      amount: '৳9640',
                      icon: Icons.account_balance_wallet_outlined,
                      iconColor: cs.primary,
                      cs: cs,
                      isDark: isDark,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _MetricCard(
                      label: 'Total Out',
                      amount: '৳7400',
                      icon: Icons.wallet_giftcard_outlined,
                      iconColor: const Color(0xFFEF4444),
                      cs: cs,
                      isDark: isDark,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              // ── Filter pills ──
              const _FilterPillRow(),
              const SizedBox(height: 24),
              // ── Recent activity header ──
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Recent Activity',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: cs.onSurface,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: TextColor.appColor,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      children: [
                        Text(
                          'This Month',
                          style: const TextStyle(fontSize: 12, color: Colors.white, fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(width: 4),
                        const Icon(Icons.keyboard_arrow_down_rounded, color: Colors.white, size: 16),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              // ── Transaction cards ──
              _TransactionCard(
                title: 'Intro to Python',
                subtitle: 'Bkash · 24 May',
                amount: '+৳3500.00',
                status: 'Completed',
                isPositive: true,
                icon: Icons.book_outlined,
                iconBg: const Color(0xFFEEF2FF),
                iconColor: const Color(0xFF134BBF),
              ),
              const SizedBox(height: 12),
              _TransactionCard(
                title: 'Ad payment',
                subtitle: 'Rocket · 25 May',
                amount: '-৳4500.00',
                status: 'Completed',
                isPositive: false,
                icon: Icons.campaign_outlined,
                iconBg: const Color(0xFFFFF7ED),
                iconColor: const Color(0xFFEA580C),
              ),
              const SizedBox(height: 12),
              _TransactionCard(
                title: 'Withdraw',
                subtitle: 'Bank Transfer · 27 May',
                amount: '-৳2950.00',
                status: 'Completed',
                isPositive: false,
                icon: Icons.account_balance_outlined,
                iconBg: const Color(0xFFFEF2F2),
                iconColor: const Color(0xFFEF4444),
              ),
              const SizedBox(height: 12),
              _TransactionCard(
                title: 'Revenue',
                subtitle: 'Wallet · 31 May',
                amount: '+৳6140.00',
                status: 'Completed',
                isPositive: true,
                icon: Icons.account_balance_wallet_outlined,
                iconBg: const Color(0xFFECFDF5),
                iconColor: const Color(0xFF10B981),
              ),
              const SizedBox(height: 12),
              _TransactionCard(
                title: 'Withdraw',
                subtitle: 'Bank Transfer · 27 May',
                amount: '-৳4000.00',
                status: 'Pending',
                isPositive: false,
                icon: Icons.account_balance_outlined,
                iconBg: const Color(0xFFFEF2F2),
                iconColor: const Color(0xFFEF4444),
              ),
              const SizedBox(height: 32),
              AuthButton(
                text: 'Withdraw Funds',
                onPressed: () {},
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Metrics card ───────────────────────────────────────────────────────

class _MetricCard extends StatelessWidget {
  final String label;
  final String amount;
  final IconData icon;
  final Color iconColor;
  final ColorScheme cs;
  final bool isDark;

  const _MetricCard({
    required this.label,
    required this.amount,
    required this.icon,
    required this.iconColor,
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
      child: Row(
        children: [
          CircleAvatar(
            radius: 22,
            backgroundColor: iconColor.withValues(alpha: 0.1),
            child: Icon(icon, color: iconColor, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  amount,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: isDark ? Colors.white : const Color(0xFF1F2937),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    color: cs.onSurface.withValues(alpha: 0.6),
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
}

// ── Filter pills ───────────────────────────────────────────────────────

class _FilterPillRow extends StatefulWidget {
  const _FilterPillRow();

  @override
  State<_FilterPillRow> createState() => _FilterPillRowState();
}

class _FilterPillRowState extends State<_FilterPillRow> {
  final List<String> _categories = ['All', 'Purchase', 'Ads', 'Withdraw', 'Revenue'];
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isDark = cs.brightness == Brightness.dark;

    return SizedBox(
      height: 38,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        itemCount: _categories.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final isSelected = _selectedIndex == index;
          return GestureDetector(
            onTap: () => setState(() => _selectedIndex = index),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              decoration: BoxDecoration(
                  color: isSelected
                      ? TextColor.appColor
                      : (isDark ? const Color(0xFF1F2937) : const Color(0xFFF9FAFB)),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isSelected
                      ? TextColor.appColor
                      : (isDark ? const Color(0xFF374151) : const Color(0xFFF3F4F6)),
                ),
              ),
              child: Text(
                _categories[index],
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: isSelected ? Colors.white : cs.onSurface.withValues(alpha: 0.7),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

// ── Individual transaction card ─────────────────────────────────────────

class _TransactionCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final String amount;
  final String status;
  final bool isPositive;
  final IconData icon;
  final Color iconBg;
  final Color iconColor;

  const _TransactionCard({
    required this.title,
    required this.subtitle,
    required this.amount,
    required this.status,
    required this.isPositive,
    required this.icon,
    required this.iconBg,
    required this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isDark = cs.brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? cs.surfaceContainerLow : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? const Color(0xFF374151) : const Color(0xFFF3F4F6),
        ),
      ),
      child: _TransactionTile(
        title: title,
        subtitle: subtitle,
        amount: amount,
        status: status,
        isPositive: isPositive,
        icon: icon,
        iconBg: iconBg,
        iconColor: iconColor,
      ),
    );
  }
}

// ── Transaction row tile ───────────────────────────────────────────────

class _TransactionTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final String amount;
  final String status;
  final bool isPositive;
  final IconData icon;
  final Color iconBg;
  final Color iconColor;

  const _TransactionTile({
    required this.title,
    required this.subtitle,
    required this.amount,
    required this.status,
    required this.isPositive,
    required this.icon,
    required this.iconBg,
    required this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isDark = cs.brightness == Brightness.dark;

    return Row(
      children: [
        CircleAvatar(
          radius: 24,
          backgroundColor: isDark ? const Color(0xFF1F2937) : iconBg,
          child: Icon(icon, color: iconColor, size: 22),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: isDark ? Colors.white : const Color(0xFF1F2937),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: TextStyle(
                  fontSize: 12,
                  color: cs.onSurface.withValues(alpha: 0.5),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              amount,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: isPositive ? const Color(0xFF10B981) : const Color(0xFFEF4444),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              status,
              style: TextStyle(
                fontSize: 11,
                color: status == 'Pending' ? const Color(0xFFF59E0B) : cs.onSurface.withValues(alpha: 0.5),
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
