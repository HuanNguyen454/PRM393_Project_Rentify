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
  });

  static const fallbackApiBaseUrl = 'https://localhost:7051';

  final String apiBaseUrl;
  final int timeoutSeconds;
  final String appName;
  final String environment;

  bool get isDevelopment => environment.toLowerCase() == 'development';

  factory AppConfig.fromJson(
    Map<String, dynamic> json, {
    String? apiBaseUrlOverride,
  }) {
    final apiSettings =
        (json['ApiSettings'] as Map?)?.cast<String, dynamic>() ?? {};
    final appSettings =
        (json['AppSettings'] as Map?)?.cast<String, dynamic>() ?? {};
    final configuredBaseUrl = apiSettings['BaseUrl']?.toString().trim();
    final override = apiBaseUrlOverride?.trim();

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
    );
  }
}
