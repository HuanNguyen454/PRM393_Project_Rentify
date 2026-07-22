import 'package:dio/dio.dart';

void configureLocalCertificateAdapter(
  Dio dio,
  String apiBaseUrl,
  bool isDevelopment,
) {
  // Browsers own TLS validation; there is no Dart HTTP adapter to customize on web.
}
