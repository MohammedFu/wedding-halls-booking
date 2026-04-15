import 'package:awesome_extensions/awesome_extensions.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:frontend/common/view/app_colors.dart';
import 'package:retrofit/retrofit.dart';
import 'package:shared_preferences/shared_preferences.dart';

extension DateTimeX on DateTime {
  bool isSameDate(DateTime other) {
    return year == other.year && month == other.month && day == other.day;
  }

  String get monthName => switch (month) {
        DateTime.january => 'Jan',
        DateTime.february => 'Feb',
        DateTime.march => 'Mar',
        DateTime.april => 'Apr',
        DateTime.may => 'May',
        DateTime.june => 'Jun',
        DateTime.july => 'Jul',
        DateTime.august => 'Aug',
        DateTime.september => 'Sep',
        DateTime.october => 'Oct',
        DateTime.november => 'Nov',
        _ => 'Dec',
      };

  String get dayName => switch (weekday) {
        DateTime.sunday => 'Sunday',
        DateTime.monday => 'Monday',
        DateTime.tuesday => 'Tuesday',
        DateTime.wednesday => 'Wednesday',
        DateTime.thursday => 'Thursday',
        DateTime.friday => 'Friday',
        _ => 'Saturday',
      };
}

extension ObjectX on Object {
  Exception get dioHandledError {
    if (this is DioException) {
      return UserFacingException((this as DioException).userFriendlyMessage);
    }

    if (this is Exception) {
      return this as Exception;
    }

    return UserFacingException(toString());
  }
}

class UserFacingException implements Exception {
  const UserFacingException(this.message);

  final String message;

  @override
  String toString() => message;
}

extension DioExceptionX on DioException {
  String get userFriendlyMessage {
    if (type == DioExceptionType.connectionTimeout ||
        type == DioExceptionType.sendTimeout ||
        type == DioExceptionType.receiveTimeout ||
        type == DioExceptionType.connectionError) {
      final origin = requestOptions.uri.origin;
      final host = requestOptions.uri.host;
      final isLocalDevHost = host == '127.0.0.1' || host == 'localhost';
      final androidHint =
          !kIsWeb && defaultTargetPlatform == TargetPlatform.android
              ? ' On Android, localhost points to the device itself. '
                  'If this is a real device, run adb reverse tcp:8080 '
                  'tcp:8080 before launching the app. If this is an emulator, '
                  'use http://10.0.2.2:8080 as BASE_URL instead.'
              : '';

      return 'Cannot reach the server at $origin. Make sure the backend is '
          'running and reachable from this device.'
          '${isLocalDevHost ? androidHint : ''}';
    }

    return response?.errorMessage ?? message ?? 'Unexpected error!';
  }
}

extension HttpResponseX<T> on HttpResponse<T> {
  bool get hasError => response.hasError;
  String? get errorMessage => response.errorMessage;
}

extension ResponseX<T> on Response<T> {
  bool get hasError => (statusCode ?? 0) >= 400;
  String? get errorMessage => data as String?;
}

extension BuildContextX on BuildContext {
  void showSnackbar(String message) {
    ScaffoldMessenger.of(this)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: Text(
            message,
            style: bodyMedium?.copyWith(color: appColors.secondaryDark),
          ),
          backgroundColor: appColors.surface,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
  }
}

extension SharedPreferencesX on SharedPreferences {
  String? get accessToken => getString(_accessTokenKey);

  Future<void> setAccessToken(String token) {
    return setString(_accessTokenKey, token);
  }

  Future<void> deleteAccessToken() => remove(_accessTokenKey);

  String? get refreshToken => getString(_refreshTokenKey);

  Future<void> setRefreshToken(String? token) async {
    if (token != null) {
      await setString(_refreshTokenKey, token);
    }
  }

  String? get activeEventOrderId => getString(_activeEventOrderIdKey);

  Future<void> setActiveEventOrderId(String orderId) {
    return setString(_activeEventOrderIdKey, orderId);
  }

  Future<void> deleteActiveEventOrderId() => remove(_activeEventOrderIdKey);
}

const _accessTokenKey = 'access_token';
const _refreshTokenKey = 'refresh_token';
const _activeEventOrderIdKey = 'active_event_order_id';
