import 'package:flutter/material.dart';

/// Extension on BuildContext for easier access to theme and media query
extension BuildContextExtensions on BuildContext {
  /// Gets the current theme
  ThemeData get theme => Theme.of(this);

  /// Gets the current color scheme
  ColorScheme get colorScheme => theme.colorScheme;

  /// Gets the current text theme
  TextTheme get textTheme => theme.textTheme;

  /// Gets media query data
  MediaQueryData get mediaQuery => MediaQuery.of(this);

  /// Gets screen width
  double get screenWidth => mediaQuery.size.width;

  /// Gets screen height
  double get screenHeight => mediaQuery.size.height;

  /// Gets padding
  EdgeInsets get padding => mediaQuery.padding;

  /// Gets view insets (keyboard, etc.)
  EdgeInsets get viewInsets => mediaQuery.viewInsets;

  /// Checks if device is in landscape mode
  bool get isLandscape => mediaQuery.orientation == Orientation.landscape;

  /// Checks if device is in portrait mode
  bool get isPortrait => mediaQuery.orientation == Orientation.portrait;

  /// Checks if screen is considered small (phone)
  bool get isSmallScreen => screenWidth < 600;

  /// Checks if screen is considered medium (tablet)
  bool get isMediumScreen => screenWidth >= 600 && screenWidth < 1024;

  /// Checks if screen is considered large (desktop)
  bool get isLargeScreen => screenWidth >= 1024;

  /// Shows a snackbar with the given message
  void showSnackBar(String message, {bool isError = false}) {
    ScaffoldMessenger.of(this).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? colorScheme.error : null,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  /// Shows a success snackbar
  void showSuccessSnackBar(String message) {
    ScaffoldMessenger.of(this).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(Icons.check_circle, color: colorScheme.onPrimary),
            const SizedBox(width: 12),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: Colors.green.shade600,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  /// Shows an error snackbar
  void showErrorSnackBar(String message) {
    ScaffoldMessenger.of(this).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(Icons.error_outline, color: colorScheme.onError),
            const SizedBox(width: 12),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: colorScheme.error,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}

/// Extension on DateTime for easier manipulation
extension DateTimeExtensions on DateTime {
  /// Checks if date is today
  bool get isToday {
    final now = DateTime.now();
    return year == now.year && month == now.month && day == now.day;
  }

  /// Checks if date is tomorrow
  bool get isTomorrow {
    final tomorrow = DateTime.now().add(const Duration(days: 1));
    return year == tomorrow.year &&
        month == tomorrow.month &&
        day == tomorrow.day;
  }

  /// Checks if date is in the past
  bool get isPast {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return isBefore(today);
  }

  /// Checks if date is in the future
  bool get isFuture {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return isAfter(today);
  }

  /// Gets date only (removes time component)
  DateTime get dateOnly => DateTime(year, month, day);

  /// Checks if same day as another date
  bool isSameDay(DateTime other) {
    return year == other.year && month == other.month && day == other.day;
  }

  /// Adds business days (excludes weekends)
  DateTime addBusinessDays(int days) {
    var result = this;
    var addedDays = 0;

    while (addedDays < days) {
      result = result.add(const Duration(days: 1));
      if (result.weekday != DateTime.saturday &&
          result.weekday != DateTime.sunday) {
        addedDays++;
      }
    }

    return result;
  }
}

/// Extension on String for common operations
extension StringExtensions on String {
  /// Capitalizes the first letter
  String get capitalize {
    if (isEmpty) return this;
    return '${this[0].toUpperCase()}${substring(1)}';
  }

  /// Capitalizes each word
  String get titleCase {
    return split(' ').map((word) => word.capitalize).join(' ');
  }

  /// Checks if string is a valid email
  bool get isValidEmail {
    return RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$')
        .hasMatch(this);
  }

  /// Truncates string with ellipsis
  String truncate(int maxLength, {String suffix = '...'}) {
    if (length <= maxLength) return this;
    return '${substring(0, maxLength - suffix.length)}$suffix';
  }

  /// Removes all whitespace
  String get removeWhitespace => replaceAll(RegExp(r'\s+'), '');
}

/// Extension on num for formatting
extension NumExtensions on num {
  /// Converts to duration in milliseconds
  Duration get milliseconds => Duration(milliseconds: toInt());

  /// Converts to duration in seconds
  Duration get seconds => Duration(seconds: toInt());

  /// Converts to duration in minutes
  Duration get minutes => Duration(minutes: toInt());
}
