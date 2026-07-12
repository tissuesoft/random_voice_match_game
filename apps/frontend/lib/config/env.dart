/// Runtime configuration via --dart-define.
class Env {
  static const apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://localhost:3000/api',
  );

  static const socketUrl = String.fromEnvironment(
    'SOCKET_URL',
    defaultValue: 'http://localhost:3000',
  );

  static const livekitWsUrl = String.fromEnvironment(
    'LIVEKIT_WS_URL',
    defaultValue: 'ws://localhost:7880',
  );

  /// Google OAuth entry (Passport redirect).
  static String get googleOAuthUrl {
    final base = apiBaseUrl.endsWith('/')
        ? apiBaseUrl.substring(0, apiBaseUrl.length - 1)
        : apiBaseUrl;
    return '$base/auth/google';
  }
}
