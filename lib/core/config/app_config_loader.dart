import 'dart:convert';

import 'package:flutter/services.dart';

import 'app_config.dart';

class AppConfigLoader {
  static const _environment = String.fromEnvironment(
    'APP_ENV',
    defaultValue: 'Development',
  );
  static const _apiBaseUrlOverride = String.fromEnvironment('API_BASE_URL');

  static Future<AppConfig> load() async {
    final base = await _loadJson('assets/config/appsettings.json');
    final environmentFile =
        'assets/config/appsettings.${_environment.toLowerCase()}.json';
    final environmentOverrides = await _loadJson(
      environmentFile,
      optional: true,
    );
    final merged = _deepMerge(base, environmentOverrides);

    return AppConfig.fromJson(merged, apiBaseUrlOverride: _apiBaseUrlOverride);
  }

  static Future<Map<String, dynamic>> _loadJson(
    String path, {
    bool optional = false,
  }) async {
    try {
      final content = await rootBundle.loadString(path);
      return (jsonDecode(content) as Map).cast<String, dynamic>();
    } catch (_) {
      if (optional) return {};
      rethrow;
    }
  }

  static Map<String, dynamic> _deepMerge(
    Map<String, dynamic> base,
    Map<String, dynamic> overrides,
  ) {
    final result = Map<String, dynamic>.from(base);
    for (final entry in overrides.entries) {
      final existing = result[entry.key];
      final value = entry.value;
      if (existing is Map && value is Map) {
        result[entry.key] = _deepMerge(
          existing.cast<String, dynamic>(),
          value.cast<String, dynamic>(),
        );
      } else {
        result[entry.key] = value;
      }
    }
    return result;
  }
}
