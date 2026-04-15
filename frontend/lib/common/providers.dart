import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:frontend/utils/extensions.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

part 'providers.g.dart';

@riverpod
Future<SharedPreferences> sharedPreferences(Ref ref) {
  return SharedPreferences.getInstance();
}

@riverpod
String baseUrl(Ref ref) {
  const baseUrlOverride = String.fromEnvironment('BASE_URL');
  final baseUrl = baseUrlOverride.isNotEmpty
      ? baseUrlOverride
      : dotenv.env['BASE_URL'];
  if (baseUrl == null) {
    throw Exception('BASE_URL not found in environment variables!');
  }
  return baseUrl;
}

@riverpod
Dio dio(Ref ref) {
  return Dio(
    BaseOptions(
      baseUrl: ref.watch(baseUrlProvider),
      connectTimeout: _connectTimeout,
      sendTimeout: _sendTimeout,
      receiveTimeout: _receiveTimeout,
    ),
  )..interceptors.addAll([
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final sharedPrefs = await ref.read(sharedPreferencesProvider.future);
          final accessToken = sharedPrefs.accessToken;
          if (accessToken?.isNotEmpty ?? false) {
            options.headers['Authorization'] = 'Bearer $accessToken';
          } else {
            options.headers.remove('Authorization');
          }

          handler.next(options);
        },
      ),
      PrettyDioLogger(
        // ignore: avoid_redundant_argument_values
        enabled: kDebugMode,
        requestHeader: true,
        requestBody: true,
        responseHeader: true,
      ),
    ]);
}

const _connectTimeout = Duration(seconds: 10);
const _sendTimeout = Duration(seconds: 15);
const _receiveTimeout = Duration(seconds: 15);
