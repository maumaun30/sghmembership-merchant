import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/async_states.dart';
import '../../auth/providers/auth_provider.dart';
import '../../scan/data/scan_repository.dart';

/// merchant.today — this staff member's running totals for the day.
class TodayScreen extends ConsumerWidget {
  const TodayScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statsAsync = ref.watch(todayStatsProvider);
    final user = ref.watch(authProvider).user;
    final peso = NumberFormat.currency(locale: 'en_PH', symbol: '₱', decimalDigits: 0);
    final today = DateFormat('EEEE, MMM d').format(DateTime.now());

    return Scaffold(
      appBar: AppBar(title: const Text('Today')),
      body: RefreshIndicator(
        onRefresh: () async => ref.invalidate(todayStatsProvider),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            Text(today, style: const TextStyle(color: AppColors.textSecondary, fontSize: 13)),
            if (user != null) ...[
              const SizedBox(height: 2),
              Text(user.name,
                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800),),
              if (user.role != null)
                Text(user.role!, style: const TextStyle(color: AppColors.textMuted, fontSize: 13)),
            ],
            const SizedBox(height: 20),

            statsAsync.when(
              loading: () => const _StatsSkeleton(),
              error: (e, _) => ErrorRetry(
                message: '$e',
                onRetry: () => ref.invalidate(todayStatsProvider),
              ),
              data: (s) => Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: _StatCard(
                          icon: Icons.receipt_long_rounded,
                          label: 'Transactions',
                          value: '${s.transactions}',
                          color: AppColors.brand,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _StatCard(
                          icon: Icons.stars_rounded,
                          label: 'Points issued',
                          value: '${s.pointsIssued}',
                          color: AppColors.violet,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _StatCard(
                    icon: Icons.payments_rounded,
                    label: 'Gross amount',
                    value: peso.format(s.grossAmount),
                    color: AppColors.success,
                    wide: true,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
    this.wide = false,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color color;
  final bool wide;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        mainAxisAlignment: wide ? MainAxisAlignment.start : MainAxisAlignment.start,
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(width: 14),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(value, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
              Text(label, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatsSkeleton extends StatelessWidget {
  const _StatsSkeleton();
  @override
  Widget build(BuildContext context) {
    return const Column(
      children: [
        Row(
          children: [
            Expanded(child: ShimmerBox(height: 84, radius: 16)),
            SizedBox(width: 12),
            Expanded(child: ShimmerBox(height: 84, radius: 16)),
          ],
        ),
        SizedBox(height: 12),
        ShimmerBox(height: 84, radius: 16),
      ],
    );
  }
}
