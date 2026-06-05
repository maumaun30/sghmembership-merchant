import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/storage/secure_storage.dart';
import '../data/auth_repository.dart';

enum AuthStatus { unknown, authenticated, unauthenticated }

class AuthState {
  const AuthState({required this.status, this.user});

  final AuthStatus status;
  final AuthUser? user;

  const AuthState.unknown()
      : status = AuthStatus.unknown,
        user = null;
}

final authProvider = NotifierProvider<AuthNotifier, AuthState>(AuthNotifier.new);

class AuthNotifier extends Notifier<AuthState> {
  @override
  AuthState build() {
    _bootstrap();
    return const AuthState.unknown();
  }

  Future<void> _bootstrap() async {
    final hasToken = await SecureStorage.instance.hasToken();
    if (!hasToken) {
      state = const AuthState(status: AuthStatus.unauthenticated);
      return;
    }
    // Re-hydrate the user profile so the UI knows who is signed in.
    try {
      final user = await ref.read(authRepositoryProvider).me();
      state = AuthState(status: AuthStatus.authenticated, user: user);
    } catch (_) {
      // Token still present but profile fetch failed — keep them signed in;
      // the 401 hook will boot them if the token is truly invalid.
      state = const AuthState(status: AuthStatus.authenticated);
    }
  }

  void onAuthenticated(AuthUser user) {
    state = AuthState(status: AuthStatus.authenticated, user: user);
  }

  Future<void> signOut() async {
    await ref.read(authRepositoryProvider).logout();
    state = const AuthState(status: AuthStatus.unauthenticated);
  }

  Future<void> forceSignOut() async {
    await SecureStorage.instance.clearToken();
    state = const AuthState(status: AuthStatus.unauthenticated);
  }
}
