import '../../domain/entities/time_slot.dart';

/// State class for booking flow
class BookingState {
  const BookingState({
    this.selectedDate,
    this.selectedTimeSlot,
    this.ticketCount = 1,
    this.visitorName = '',
    this.visitorEmail = '',
    this.totalPrice = 0.0,
    this.isLoading = false,
    this.error,
    this.availableSlots = const [],
  });

  final DateTime? selectedDate;
  final TimeSlot? selectedTimeSlot;
  final int ticketCount;
  final String visitorName;
  final String visitorEmail;
  final double totalPrice;
  final bool isLoading;
  final String? error;
  final List<TimeSlot> availableSlots;

  /// Checks if booking can proceed
  bool get canProceed =>
      selectedDate != null &&
      selectedTimeSlot != null &&
      ticketCount > 0 &&
      visitorName.isNotEmpty &&
      visitorEmail.isNotEmpty;

  /// Checks if date is selected
  bool get hasDate => selectedDate != null;

  /// Checks if time slot is selected
  bool get hasTimeSlot => selectedTimeSlot != null;

  /// Checks if user details are filled
  bool get hasUserDetails => visitorName.isNotEmpty && visitorEmail.isNotEmpty;

  BookingState copyWith({
    DateTime? selectedDate,
    TimeSlot? selectedTimeSlot,
    int? ticketCount,
    String? visitorName,
    String? visitorEmail,
    double? totalPrice,
    bool? isLoading,
    String? error,
    List<TimeSlot>? availableSlots,
    bool clearError = false,
    bool clearTimeSlot = false,
  }) {
    return BookingState(
      selectedDate: selectedDate ?? this.selectedDate,
      selectedTimeSlot:
          clearTimeSlot ? null : (selectedTimeSlot ?? this.selectedTimeSlot),
      ticketCount: ticketCount ?? this.ticketCount,
      visitorName: visitorName ?? this.visitorName,
      visitorEmail: visitorEmail ?? this.visitorEmail,
      totalPrice: totalPrice ?? this.totalPrice,
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : (error ?? this.error),
      availableSlots: availableSlots ?? this.availableSlots,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BookingState &&
          runtimeType == other.runtimeType &&
          selectedDate == other.selectedDate &&
          selectedTimeSlot == other.selectedTimeSlot &&
          ticketCount == other.ticketCount &&
          visitorName == other.visitorName &&
          visitorEmail == other.visitorEmail &&
          totalPrice == other.totalPrice &&
          isLoading == other.isLoading &&
          error == other.error;

  @override
  int get hashCode =>
      selectedDate.hashCode ^
      selectedTimeSlot.hashCode ^
      ticketCount.hashCode ^
      visitorName.hashCode ^
      visitorEmail.hashCode ^
      totalPrice.hashCode ^
      isLoading.hashCode ^
      error.hashCode;
}
