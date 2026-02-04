/// Availability status for a time slot
enum SlotStatus {
  available,
  limited,
  soldOut,
}

/// Entity representing a time slot for booking
class TimeSlot {
  const TimeSlot({
    required this.time,
    required this.availableSpots,
    required this.totalCapacity,
    required this.status,
  });

  final String time;
  final int availableSpots;
  final int totalCapacity;
  final SlotStatus status;

  /// Creates a time slot from availability percentage
  factory TimeSlot.fromAvailability({
    required String time,
    required int availableSpots,
    required int totalCapacity,
  }) {
    final percentage = availableSpots / totalCapacity;
    SlotStatus status;

    if (availableSpots == 0) {
      status = SlotStatus.soldOut;
    } else if (percentage <= 0.2) {
      status = SlotStatus.limited;
    } else {
      status = SlotStatus.available;
    }

    return TimeSlot(
      time: time,
      availableSpots: availableSpots,
      totalCapacity: totalCapacity,
      status: status,
    );
  }

  /// Checks if slot is bookable
  bool get isBookable => status != SlotStatus.soldOut;

  /// Gets availability percentage
  double get availabilityPercentage => availableSpots / totalCapacity;

  /// Gets display text for availability
  String get availabilityText {
    switch (status) {
      case SlotStatus.available:
        return '$availableSpots spots available';
      case SlotStatus.limited:
        return 'Only $availableSpots spots left!';
      case SlotStatus.soldOut:
        return 'Sold Out';
    }
  }

  TimeSlot copyWith({
    String? time,
    int? availableSpots,
    int? totalCapacity,
    SlotStatus? status,
  }) {
    return TimeSlot(
      time: time ?? this.time,
      availableSpots: availableSpots ?? this.availableSpots,
      totalCapacity: totalCapacity ?? this.totalCapacity,
      status: status ?? this.status,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TimeSlot &&
          runtimeType == other.runtimeType &&
          time == other.time;

  @override
  int get hashCode => time.hashCode;
}
