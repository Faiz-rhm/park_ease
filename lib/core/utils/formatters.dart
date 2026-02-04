import 'package:intl/intl.dart';
import '../constants/app_constants.dart';

/// Formatting utilities for dates, currency, and other values
class Formatters {
  Formatters._();

  // Date Formatters
  static final DateFormat _fullDateFormat = DateFormat('EEEE, MMMM d, yyyy');
  static final DateFormat _shortDateFormat = DateFormat('MMM d, yyyy');
  static final DateFormat _dayMonthFormat = DateFormat('d MMM');
  static final DateFormat _dayNameFormat = DateFormat('EEE');
  static final DateFormat _dayNumberFormat = DateFormat('d');
  static final DateFormat _monthYearFormat = DateFormat('MMMM yyyy');
  static final DateFormat _timeFormat = DateFormat('hh:mm a');
  static final DateFormat _iso8601Format = DateFormat('yyyy-MM-dd');

  // Currency Formatter
  static final NumberFormat _currencyFormat = NumberFormat.currency(
    symbol: AppConstants.currencySymbol,
    decimalDigits: 2,
  );

  static final NumberFormat _compactCurrencyFormat = NumberFormat.currency(
    symbol: AppConstants.currencySymbol,
    decimalDigits: 0,
  );

  /// Formats date to full format (e.g., "Monday, January 15, 2024")
  static String formatFullDate(DateTime date) {
    return _fullDateFormat.format(date);
  }

  /// Formats date to short format (e.g., "Jan 15, 2024")
  static String formatShortDate(DateTime date) {
    return _shortDateFormat.format(date);
  }

  /// Formats date to day and month (e.g., "15 Jan")
  static String formatDayMonth(DateTime date) {
    return _dayMonthFormat.format(date);
  }

  /// Gets day name abbreviation (e.g., "Mon")
  static String getDayName(DateTime date) {
    return _dayNameFormat.format(date);
  }

  /// Gets day number (e.g., "15")
  static String getDayNumber(DateTime date) {
    return _dayNumberFormat.format(date);
  }

  /// Formats month and year (e.g., "January 2024")
  static String formatMonthYear(DateTime date) {
    return _monthYearFormat.format(date);
  }

  /// Formats time (e.g., "09:30 AM")
  static String formatTime(DateTime time) {
    return _timeFormat.format(time);
  }

  /// Formats date to ISO 8601 format (e.g., "2024-01-15")
  static String formatIso8601(DateTime date) {
    return _iso8601Format.format(date);
  }

  /// Parses ISO 8601 date string
  static DateTime parseIso8601(String dateString) {
    return _iso8601Format.parse(dateString);
  }

  /// Formats currency with symbol (e.g., "AED 50.00")
  static String formatCurrency(double amount) {
    return _currencyFormat.format(amount);
  }

  /// Formats currency without decimals (e.g., "AED 50")
  static String formatCompactCurrency(double amount) {
    return _compactCurrencyFormat.format(amount);
  }

  /// Formats price with proper formatting
  static String formatPrice(double price) {
    if (price == price.roundToDouble()) {
      return formatCompactCurrency(price);
    }
    return formatCurrency(price);
  }

  /// Generates booking reference number
  static String generateBookingReference(String bookingId) {
    final prefix = 'PK';
    final suffix = bookingId.substring(0, 8).toUpperCase();
    return '$prefix-$suffix';
  }

  /// Formats ticket count with proper pluralization
  static String formatTicketCount(int count) {
    if (count == 1) {
      return '$count Ticket';
    }
    return '$count Tickets';
  }

  /// Formats visitor name (capitalizes first letter of each word)
  static String formatName(String name) {
    return name.split(' ').map((word) {
      if (word.isEmpty) return word;
      return word[0].toUpperCase() + word.substring(1).toLowerCase();
    }).join(' ');
  }

  /// Formats email to lowercase
  static String formatEmail(String email) {
    return email.toLowerCase().trim();
  }

  /// Gets relative date description
  static String getRelativeDateDescription(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final targetDate = DateTime(date.year, date.month, date.day);
    final difference = targetDate.difference(today).inDays;

    if (difference == 0) {
      return 'Today';
    } else if (difference == 1) {
      return 'Tomorrow';
    } else if (difference == -1) {
      return 'Yesterday';
    } else if (difference > 0 && difference < 7) {
      return getDayName(date);
    } else {
      return formatShortDate(date);
    }
  }
}
