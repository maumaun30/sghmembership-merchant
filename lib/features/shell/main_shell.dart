import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';

/// Authenticated shell with a bottom tab bar. Scan is the flagship action and
/// is visually emphasized at the center.
class MainShell extends StatelessWidget {
  const MainShell({super.key, required this.child});
  final Widget child;

  static const _tabs = [
    _TabSpec('/today', Icons.insights_rounded, 'Today'),
    _TabSpec('/scan', Icons.qr_code_scanner_rounded, 'Scan'),
    _TabSpec('/profile', Icons.menu_rounded, 'More'),
  ];

  int _indexFor(String loc) {
    final i = _tabs.indexWhere((t) => loc.startsWith(t.path));
    return i < 0 ? 1 : i;
  }

  @override
  Widget build(BuildContext context) {
    final loc = GoRouterState.of(context).matchedLocation;
    final index = _indexFor(loc);

    return Scaffold(
      body: child,
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: AppColors.border)),
        ),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: 68,
            child: Row(
              children: [
                for (var i = 0; i < _tabs.length; i++)
                  Expanded(child: _TabButton(spec: _tabs[i], active: i == index)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TabSpec {
  const _TabSpec(this.path, this.icon, this.label);
  final String path;
  final IconData icon;
  final String label;
}

class _TabButton extends StatelessWidget {
  const _TabButton({required this.spec, required this.active});
  final _TabSpec spec;
  final bool active;

  bool get _isScan => spec.path == '/scan';

  @override
  Widget build(BuildContext context) {
    if (_isScan) {
      return InkResponse(
        onTap: () => context.go(spec.path),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: active ? AppColors.slate900 : AppColors.slate800,
                borderRadius: BorderRadius.circular(14),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.slate900.withValues(alpha: 0.25),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: const Icon(Icons.qr_code_scanner_rounded, color: Colors.white, size: 24),
            ),
            const SizedBox(height: 2),
            Text(spec.label,
                style: const TextStyle(
                    fontSize: 10.5, fontWeight: FontWeight.w600, color: AppColors.textPrimary,),),
          ],
        ),
      );
    }

    final color = active ? AppColors.slate900 : AppColors.slate400;
    return InkResponse(
      onTap: () => context.go(spec.path),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(spec.icon, color: color, size: 24),
          const SizedBox(height: 3),
          Text(spec.label,
              style: TextStyle(
                  fontSize: 11,
                  fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                  color: color,),),
        ],
      ),
    );
  }
}
