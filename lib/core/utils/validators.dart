import '../constants/app_constants.dart';

/// Validation utilities for form inputs
class Validators {
  Validators._();

  /// Email validation regex pattern
  static final RegExp _emailRegex = RegExp(
    r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
  );

  /// Name validation regex pattern (letters, spaces, hyphens, apostrophes)
  static final RegExp _nameRegex = RegExp(
    r"^[a-zA-Z]+(([',. -][a-zA-Z ])?[a-zA-Z]*)*$",
  );

  /// Validates email address
  static String? validateEmail(String? value) {
    if (value == null || value.isEmpty) {
      return 'Email is required';
    }

    final trimmedValue = value.trim();

    if (!_emailRegex.hasMatch(trimmedValue)) {
      return 'Please enter a valid email address';
    }

    return null;
  }

  /// Validates visitor name
  static String? validateName(String? value) {
    if (value == null || value.isEmpty) {
      return 'Name is required';
    }

    final trimmedValue = value.trim();

    if (trimmedValue.length < AppConstants.minNameLength) {
      return 'Name must be at least ${AppConstants.minNameLength} characters';
    }

    if (trimmedValue.length > AppConstants.maxNameLength) {
      return 'Name must be less than ${AppConstants.maxNameLength} characters';
    }

    if (!_nameRegex.hasMatch(trimmedValue)) {
      return 'Please enter a valid name (letters only)';
    }

    return null;
  }

  /// Validates ticket count
  static String? validateTicketCount(int? count) {
    if (count == null) {
      return 'Please select number of tickets';
    }

    if (count < AppConstants.minTicketsPerBooking) {
      return 'Minimum ${AppConstants.minTicketsPerBooking} ticket required';
    }

    if (count > AppConstants.maxTicketsPerBooking) {
      return 'Maximum ${AppConstants.maxTicketsPerBooking} tickets allowed per booking';
    }

    return null;
  }

  /// Validates date selection
  static String? validateDate(DateTime? date) {
    if (date == null) {
      return 'Please select a visit date';
    }

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final selectedDate = DateTime(date.year, date.month, date.day);

    if (selectedDate.isBefore(today)) {
      return 'Cannot select a past date';
    }

    final maxDate = today.add(
      Duration(days: AppConstants.advanceBookingDays),
    );

    if (selectedDate.isAfter(maxDate)) {
      return 'Cannot book more than ${AppConstants.advanceBookingDays} days in advance';
    }

    return null;
  }

  /// Validates time slot selection
  static String? validateTimeSlot(String? timeSlot) {
    if (timeSlot == null || timeSlot.isEmpty) {
      return 'Please select a time slot';
    }

    if (!AppConstants.timeSlots.contains(timeSlot)) {
      return 'Invalid time slot selected';
    }

    return null;
  }

  /// Validates phone number (optional field)
  static String? validatePhone(String? value) {
    if (value == null || value.isEmpty) {
      return null; // Phone is optional
    }

    final trimmedValue = value.trim().replaceAll(RegExp(r'[\s-]'), '');

    if (trimmedValue.length < 10 || trimmedValue.length > 15) {
      return 'Please enter a valid phone number';
    }

    if (!RegExp(r'^[+]?[0-9]+$').hasMatch(trimmedValue)) {
      return 'Phone number can only contain digits and +';
    }

    return null;
  }
}
