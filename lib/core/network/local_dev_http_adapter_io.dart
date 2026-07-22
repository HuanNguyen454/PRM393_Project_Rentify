import 'dart:io';

import 'package:dio/dio.dart';
import 'package:dio/io.dart';

void allowLocalDevCertificates(Dio dio, String? host) {
  dio.httpClientAdapter = IOHttpClientAdapter(
    createHttpClient: () {
      final client = HttpClient();
      client.badCertificateCallback = (cert, certHost, port) {
        return certHost == host;
      };
      return client;
    },
  );
}
