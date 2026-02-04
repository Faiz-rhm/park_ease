import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_constants.dart';
import '../../domain/entities/time_slot.dart';
import '../../domain/repositories/attraction_repository.dart';
import 'booking_state.dart';

/// StateNotifier for managing booking flow state
class BookingNotifier extends StateNotifier<BookingState> {
  BookingNotifier({
    required this.attractionRepository,
  }) : super(const BookingState());

  final AttractionRepository attractionRepository;

  /// Selects a date and loads available time slots
  Future<void> selectDate(DateTime date) async {
    state = state.copyWith(
      selectedDate: date,
      isLoading: true,
      clearError: true,
      clearTimeSlot: true,
    );

    try {
      final slots = await attractionRepository.getTimeSlotsForDate(date);
      state = state.copyWith(
        availableSlots: slots,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Failed to load time slots. Please try again.',
      );
    }
  }

  /// Selects a time slot
  void selectTimeSlot(TimeSlot slot) {
    if (!slot.isBookable) return;

    state = state.copyWith(
      selectedTimeSlot: slot,
      clearError: true,
    );
    _calculatePrice();
  }

  /// Updates ticket count
  void updateTicketCount(int count) {
    if (count < AppConstants.minTicketsPerBooking ||
        count > AppConstants.maxTicketsPerBooking) {
      return;
    }

    state = state.copyWith(ticketCount: count);
    _calculatePrice();
  }

  /// Increments ticket count
  void incrementTickets() {
    if (state.ticketCount < AppConstants.maxTicketsPerBooking) {
      updateTicketCount(state.ticketCount + 1);
    }
  }

  /// Decrements ticket count
  void decrementTickets() {
    if (state.ticketCount > AppConstants.minTicketsPerBooking) {
      updateTicketCount(state.ticketCount - 1);
    }
  }

  /// Updates visitor name
  void updateVisitorName(String name) {
    state = state.copyWith(visitorName: name, clearError: true);
  }

  /// Updates visitor email
  void updateVisitorEmail(String email) {
    state = state.copyWith(visitorEmail: email, clearError: true);
  }

  /// Calculates total price
  void _calculatePrice() {
    final price = state.ticketCount * AppConstants.adultPrice;
    state = state.copyWith(totalPrice: price);
  }

  /// Sets error message
  void setError(String error) {
    state = state.copyWith(error: error);
  }

  /// Clears error message
  void clearError() {
    state = state.copyWith(clearError: true);
  }

  /// Sets loading state
  void setLoading(bool loading) {
    state = state.copyWith(isLoading: loading);
  }

  /// Resets booking state
  void reset() {
    state = const BookingState();
  }

  /// Validates current booking state
  String? validate() {
    if (state.selectedDate == null) {
      return 'Please select a visit date';
    }
    if (state.selectedTimeSlot == null) {
      return 'Please select a time slot';
    }
    if (state.visitorName.trim().isEmpty) {
      return 'Please enter your name';
    }
    if (state.visitorEmail.trim().isEmpty) {
      return 'Please enter your email';
    }
    if (!_isValidEmail(state.visitorEmail)) {
      return 'Please enter a valid email address';
    }
    return null;
  }

  bool _isValidEmail(String email) {
    return RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$')
        .hasMatch(email.trim());
  }
}
