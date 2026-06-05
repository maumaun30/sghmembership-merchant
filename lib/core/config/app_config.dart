import 'package:flutter/foundation.dart';

/// Centralized runtime configuration.
///
/// Platform-specific loopback handling:
///  - Android emulator reaches the host machine via 10.0.2.2
///  - iOS simulator / web / desktop can use localhost directly
/// Override [apiBaseUrl] for a physical device by pointing at your LAN IP via
/// `--dart-define=API_BASE_URL=...`.
class AppConfig {
  AppConfig._();

  static const String _hostPort = '8880';

  static String get apiBaseUrl {
    const override = String.fromEnvironment('API_BASE_URL');
    if (override.isNotEmpty) return override;

    // Web/iOS/desktop hit localhost directly; Android emulator needs 10.0.2.2.
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:$_hostPort';
    }
    return 'http://localhost:$_hostPort';
  }

  static String get apiV1 => '$apiBaseUrl/api/v1';

  /// Root used to resolve relative asset paths returned by the API
  /// (e.g. `assets/images/promos/x.png`).
  static String get assetBaseUrl => apiBaseUrl;

  /// QR rotating-token refresh window (must stay <= server TTL of 60s).
  static const Duration qrRefreshInterval = Duration(seconds: 50);
}
