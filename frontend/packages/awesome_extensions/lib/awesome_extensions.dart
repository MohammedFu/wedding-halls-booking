import 'package:flutter/material.dart';

extension IntDurationX on int {
  Duration get seconds => Duration(seconds: this);
  Duration get days => Duration(days: this);
}

extension NumMathX on num {
  num subtract(num value) => this - value;
  double divide(num value) => this / value;
}

extension StringX on String {
  bool get isEmail {
    return RegExp(
      r'^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$',
    ).hasMatch(this);
  }

  String get capitalizeFirst {
    if (isEmpty) return this;
    return '${this[0].toUpperCase()}${substring(1)}';
  }
}

extension BuildContextThemeX on BuildContext {
  Size get mqSize => MediaQuery.of(this).size;
  double get mqWidth => mqSize.width;
  double get mqHeight => mqSize.height;
  double get width => mqWidth;
  double get height => mqHeight;
  EdgeInsets get mqViewPadding => MediaQuery.of(this).viewPadding;

  TextStyle? get bodySmall => Theme.of(this).textTheme.bodySmall;
  TextStyle? get bodyMedium => Theme.of(this).textTheme.bodyMedium;
  TextStyle? get bodyLarge => Theme.of(this).textTheme.bodyLarge;
  TextStyle? get titleSmall => Theme.of(this).textTheme.titleSmall;
  TextStyle? get titleMedium => Theme.of(this).textTheme.titleMedium;
  TextStyle? get titleLarge => Theme.of(this).textTheme.titleLarge;
  TextStyle? get labelSmall => Theme.of(this).textTheme.labelSmall;
  TextStyle? get labelMedium => Theme.of(this).textTheme.labelMedium;
  TextStyle? get labelLarge => Theme.of(this).textTheme.labelLarge;
  TextStyle? get headlineMedium => Theme.of(this).textTheme.headlineMedium;
  TextStyle? get displaySmall => Theme.of(this).textTheme.displaySmall;
  TextStyle? get displayLarge => Theme.of(this).textTheme.displayLarge;
}

extension BuildContextNavigationX on BuildContext {
  void pop<T extends Object?>([T? result]) {
    Navigator.of(this).pop<T>(result);
  }

  Future<T?> pushReplacement<T extends Object?, TO extends Object?>(
    Widget page,
  ) {
    return Navigator.of(this).pushReplacement<T, TO>(
      MaterialPageRoute(builder: (_) => page),
    );
  }

  Future<T?> pushAndRemoveUntil<T extends Object?>(Widget page) {
    return Navigator.of(this).pushAndRemoveUntil<T>(
      MaterialPageRoute(builder: (_) => page),
      (_) => false,
    );
  }
}
