import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/signin_screen.dart';
import '../../features/auth/presentation/welcome_screen.dart';
import '../../features/auth/providers/auth_provider.dart';
import '../../features/profile/presentation/profile_screen.dart';
import '../../features/scan/data/scan_models.dart';
import '../../features/scan/presentation/member_lookup_screen.dart';
import '../../features/scan/presentation/scan_screen.dart';
import '../../features/shell/main_shell.dart';
import '../../features/today/presentation/today_screen.dart';
import '../../features/txn/presentation/txn_entry_screen.dart';
import '../../features/txn/presentation/txn_success_screen.dart';

/// Bridges Riverpod auth state to go_router's [refreshListenable].
class _AuthRefresh extends ChangeNotifier {
  _AuthRefresh(this.ref) {
    ref.listen(authProvider, (_, __) => notifyListeners());
  }
  final Ref ref;
}

final routerProvider = Provider<GoRouter>((ref) {
  final refresh = _AuthRefresh(ref);

  return GoRouter(
    initialLocation: '/scan',
    refreshListenable: refresh,
    redirect: (context, state) {
      final auth = ref.read(authProvider).status;
      final loc = state.matchedLocation;

      if (auth == AuthStatus.unknown) return null;

      final loggingIn = loc == '/welcome' || loc == '/signin';

      if (auth == AuthStatus.unauthenticated) {
        return loggingIn ? null : '/welcome';
      }
      if (loggingIn) return '/scan';
      return null;
    },
    routes: [
      GoRoute(path: '/welcome', builder: (_, __) => const WelcomeScreen()),
      GoRoute(path: '/signin', builder: (_, __) => const SignInScreen()),

      // Authenticated shell with bottom navigation.
      ShellRoute(
        builder: (_, __, child) => MainShell(child: child),
        routes: [
          GoRoute(path: '/scan', builder: (_, __) => const ScanScreen()),
          GoRoute(path: '/today', builder: (_, __) => const TodayScreen()),
          GoRoute(path: '/profile', builder: (_, __) => const ProfileScreen()),
        ],
      ),

      // Manual member lookup (pushed from the scan screen).
      GoRoute(path: '/lookup', builder: (_, __) => const MemberLookupScreen()),

      // Transaction flow (pushed over the shell, own back button).
      GoRoute(
        path: '/txn',
        builder: (_, state) => TxnEntryScreen(scan: state.extra as ScanResult),
      ),
      GoRoute(
        path: '/txn/success',
        builder: (_, state) => TxnSuccessScreen(receipt: state.extra as TxnReceipt),
      ),
    ],
  );
});
