import 'package:awesome_extensions/awesome_extensions.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:frontend/common/view/app_colors.dart';
import 'package:frontend/l10n/app_localizations.dart';
import 'package:frontend/utils/constants.dart';
import 'package:intl/intl.dart';
import 'package:retrofit/retrofit.dart';
import 'package:shared_preferences/shared_preferences.dart';

extension DateTimeX on DateTime {
  bool isSameDate(DateTime other) {
    return year == other.year && month == other.month && day == other.day;
  }

  String get monthName => DateFormat.MMM().format(this);

  String get dayName => DateFormat.EEEE().format(this);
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
    final l10n = AppLocalizations.current();
    if (type == DioExceptionType.connectionTimeout ||
        type == DioExceptionType.sendTimeout ||
        type == DioExceptionType.receiveTimeout ||
        type == DioExceptionType.connectionError) {
      final origin = requestOptions.uri.origin;
      final host = requestOptions.uri.host;
      final isLocalDevHost = host == '127.0.0.1' || host == 'localhost';
      return l10n.cannotReachServer(
        origin,
        showAndroidHint: isLocalDevHost &&
            !kIsWeb &&
            defaultTargetPlatform == TargetPlatform.android,
      );
    }

    return response?.errorMessage ?? message ?? l10n.unexpectedError;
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
  AppLocalizations get l10n => AppLocalizations.of(this);

  bool get isArabic => Localizations.localeOf(this).languageCode == 'ar';

  String get displayFontFamily =>
      isArabic ? Constants.fontElMessiri : Constants.fontDMSerifDisplay;

  String get bodyFontFamily =>
      isArabic ? Constants.fontElMessiri : Constants.fontKantumruy;

  String get decorativeFontFamily =>
      isArabic ? Constants.fontElMessiri : Constants.fontKrylon;

  String get handwrittenFontFamily =>
      isArabic ? Constants.fontElMessiri : Constants.fontComforter;

  void showSnackbar(String message) {
    ScaffoldMessenger.of(this)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: Text(
            message,
            style: bodyMedium?.copyWith(
              color: appColors.secondaryDark,
              fontFamily: bodyFontFamily,
            ),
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
