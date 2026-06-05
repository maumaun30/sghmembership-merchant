import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_providers.dart';
import '../../../core/api/dio_client.dart';
import '../../../core/storage/secure_storage.dart';

/// The signed-in staff/merchant user.
class AuthUser {
  AuthUser({required this.id, required this.name, required this.email, this.role});

  final int id;
  final String name;
  final String email;
  final String? role;

  factory AuthUser.fromJson(Map<String, dynamic> j) => AuthUser(
        id: (j['id'] as num).toInt(),
        name: (j['name'] ?? '') as String,
        email: (j['email'] ?? '') as String,
        role: j['role'] as String?,
      );
}

/// Talks to POST /auth/login and DELETE /auth/logout.
class AuthRepository {
  AuthRepository(this._client);
  final DioClient _client;

  Future<AuthUser> login({required String email, required String password}) async {
    final res = await _client.raw.post('/auth/login', data: {
      'email': email,
      'password': password,
    },);
    final data = res.data as Map<String, dynamic>;
    final token = data['token'] as String;
    await SecureStorage.instance.saveToken(token);
    return AuthUser.fromJson(data['user'] as Map<String, dynamic>);
  }

  Future<AuthUser> me() async {
    final res = await _client.raw.get('/me');
    final data = (res.data as Map<String, dynamic>)['data'] ?? res.data;
    final m = data as Map<String, dynamic>;
    return AuthUser(
      id: (m['id'] as num?)?.toInt() ?? 0,
      name: (m['name'] ?? '${m['first_name'] ?? ''} ${m['last_name'] ?? ''}').toString().trim(),
      email: (m['email'] ?? '') as String,
      role: m['role'] as String?,
    );
  }

  Future<void> logout() async {
    try {
      await _client.raw.delete('/auth/logout');
    } catch (_) {
      // Best-effort; clear local token regardless.
    }
    await SecureStorage.instance.clearToken();
  }
}

final authRepositoryProvider =
    Provider<AuthRepository>((ref) => AuthRepository(ref.watch(dioClientProvider)));
