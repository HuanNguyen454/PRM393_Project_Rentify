import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final appConfigProvider = Provider<AppConfig>((ref) {
  throw UnimplementedError('AppConfig must be loaded before runApp.');
});

class AppConfig {
  const AppConfig({
    required this.apiBaseUrl,
    required this.timeoutSeconds,
    required this.appName,
    required this.environment,
    required this.googleServerClientId,
  });

  static const androidEmulatorApiBaseUrl = 'http://10.0.2.2:5143';
  static const localHostApiBaseUrl = 'https://localhost:7051';

  static String get fallbackApiBaseUrl {
    if (kIsWeb) return localHostApiBaseUrl;

    return switch (defaultTargetPlatform) {
      TargetPlatform.android => androidEmulatorApiBaseUrl,
      _ => localHostApiBaseUrl,
    };
  }

  final String apiBaseUrl;
  final int timeoutSeconds;
  final String appName;
  final String environment;
  final String googleServerClientId;

  bool get isDevelopment => environment.toLowerCase() == 'development';

  factory AppConfig.fromJson(
    Map<String, dynamic> json, {
    String? apiBaseUrlOverride,
  }) {
    final apiSettings =
        (json['ApiSettings'] as Map?)?.cast<String, dynamic>() ?? {};
    final appSettings =
        (json['AppSettings'] as Map?)?.cast<String, dynamic>() ?? {};
    final authSettings =
        (json['AuthSettings'] as Map?)?.cast<String, dynamic>() ?? {};
    final configuredBaseUrl = apiSettings['BaseUrl']?.toString().trim();
    final override = apiBaseUrlOverride?.trim();
    const googleServerClientIdOverride = String.fromEnvironment(
      'GOOGLE_SERVER_CLIENT_ID',
    );
    final configuredGoogleServerClientId = authSettings['GoogleServerClientId']
        ?.toString()
        .trim();

    return AppConfig(
      apiBaseUrl: (override != null && override.isNotEmpty)
          ? override
          : (configuredBaseUrl != null && configuredBaseUrl.isNotEmpty)
          ? configuredBaseUrl
          : fallbackApiBaseUrl,
      timeoutSeconds:
          int.tryParse(apiSettings['TimeoutSeconds']?.toString() ?? '') ?? 30,
      appName: appSettings['AppName']?.toString() ?? 'Rentify',
      environment: appSettings['Environment']?.toString() ?? 'Development',
      googleServerClientId: googleServerClientIdOverride.trim().isNotEmpty
          ? googleServerClientIdOverride.trim()
          : configuredGoogleServerClientId ?? '',
    );
  }
}
