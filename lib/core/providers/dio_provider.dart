import 'dart:io';

import 'package:dio/dio.dart';
import 'package:dio/io.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:wayagram/config/environment.dart';
import 'package:wayagram/core/data/secure_data_source.dart';
import 'package:wayagram/core/service/api_service/dio_interceptor.dart';
import 'package:wayagram/core/service/api_service/waya_dio_client.dart';

part 'dio_provider.g.dart';

@riverpod
WayaSecureDataSource secureDataSource(Ref ref) {
  return WayaSecureDataSource();
}

@riverpod
Dio dio(Ref ref) {
  final secureDataSource = ref.watch(secureDataSourceProvider);

  final options = BaseOptions(
    baseUrl: AppEnvironment.apiBaseUrl,
    receiveDataWhenStatusError: true,
    connectTimeout: const Duration(seconds: 30),
    receiveTimeout: const Duration(seconds: 30),
    sendTimeout: const Duration(seconds: 30),
  );

  final dio = Dio(options);

  // Configure HttpClient to prevent network profiling assertion errors
  dio.httpClientAdapter = IOHttpClientAdapter(
    createHttpClient: () {
      final client = HttpClient();
      // Configure timeouts to prevent network profiling assertion errors
      client.connectionTimeout = const Duration(seconds: 30);
      client.idleTimeout = const Duration(seconds: 30);
      // Disable auto-uncompress to prevent race conditions
      client.autoUncompress = false;
      return client;
    },
  );

  dio.interceptors
      .add(DioInterceptor(dio, secureDataSource, AppEnvironment.apiBaseUrl));

      // dio.interceptors.add(PrettyDioLogger(
      //   requestHeader: true,
      //   requestBody: true,
      //   responseBody: true,
      //   responseHeader: false,
      //   error: true,
      //   compact: true,
      //   maxWidth: 90));
   

  return dio;
}

@riverpod
WayaDioClient dioClient(Ref ref) {
  final dio = ref.watch(dioProvider);
  final secureDataSource = ref.watch(secureDataSourceProvider);

  return WayaDioClient(dio, secureDataSource);
}
