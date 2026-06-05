import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_logo.dart';

/// merchant.welcome — brand splash with a single "Sign in" CTA.
/// Merchant/staff accounts are admin-provisioned; there is no public sign-up.
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AppColors.slate900, Color(0xFF111827), AppColors.slate900],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 32, 24, 28),
            child: Column(
              children: [
                const Spacer(flex: 2),
                const AppLogo(size: 76),
                const SizedBox(height: 28),
                const Text(
                  'SGH Merchant',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Scan members, record transactions,\nand award points at the counter.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.slate400, fontSize: 15, height: 1.5),
                ),
                const Spacer(flex: 1),
                const _ValueProps(),
                const Spacer(flex: 2),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () => context.go('/signin'),
                    style: FilledButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: AppColors.slate900,
                    ),
                    child: const Text('Sign in'),
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Accounts are provisioned by your administrator.',
                  style: TextStyle(color: AppColors.slate500, fontSize: 12),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ValueProps extends StatelessWidget {
  const _ValueProps();

  @override
  Widget build(BuildContext context) {
    const items = [
      (Icons.qr_code_scanner_rounded, 'Scan a member card'),
      (Icons.point_of_sale_rounded, 'Record the spend'),
      (Icons.stars_rounded, 'Points are awarded instantly'),
    ];
    return Column(
      children: [
        for (final (icon, label) in items)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 7),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: Colors.white, size: 20),
                ),
                const SizedBox(width: 14),
                Text(label,
                    style: const TextStyle(
                        color: Colors.white, fontSize: 15, fontWeight: FontWeight.w500,),),
              ],
            ),
          ),
      ],
    );
  }
}
