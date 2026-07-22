import 'dart:io';

import 'package:dio/dio.dart';
import 'package:dio/io.dart';

void configureLocalCertificateAdapter(
  Dio dio,
  String apiBaseUrl,
  bool isDevelopment,
) {
  if (!isDevelopment) return;

  final apiUri = Uri.tryParse(apiBaseUrl);
  final isLocalDevApi =
      apiUri?.host == '10.0.2.2' ||
      apiUri?.host == 'localhost' ||
      apiUri?.host == '127.0.0.1';

  if (!isLocalDevApi) return;

  dio.httpClientAdapter = IOHttpClientAdapter(
    createHttpClient: () {
      final client = HttpClient();
      client.badCertificateCallback = (cert, host, port) {
        return host == apiUri?.host;
      };
      return client;
    },
  );
}
