/// Booking status enum
enum BookingStatus {
  pending,
  confirmed,
  cancelled,
  used,
}

/// Entity representing a booking
class Booking {
  const Booking({
    required this.id,
    required this.visitorName,
    required this.visitorEmail,
    required this.visitDate,
    required this.timeSlot,
    required this.numberOfTickets,
    required this.totalPrice,
    required this.status,
    required this.createdAt,
    this.qrCodeData,
    this.usedAt,
  });

  final String id;
  final String visitorName;
  final String visitorEmail;
  final DateTime visitDate;
  final String timeSlot;
  final int numberOfTickets;
  final double totalPrice;
  final BookingStatus status;
  final DateTime createdAt;
  final String? qrCodeData;
  final DateTime? usedAt;

  /// Checks if booking is active
  bool get isActive =>
      status == BookingStatus.confirmed || status == BookingStatus.pending;

  /// Checks if booking can be cancelled
  bool get canCancel {
    if (status != BookingStatus.confirmed && status != BookingStatus.pending) {
      return false;
    }
    final now = DateTime.now();
    final visitDateTime = DateTime(
      visitDate.year,
      visitDate.month,
      visitDate.day,
    );
    return visitDateTime.isAfter(now);
  }

  /// Gets the price per ticket
  double get pricePerTicket => totalPrice / numberOfTickets;

  /// Gets formatted booking reference
  String get bookingReference {
    return 'PK-${id.substring(0, 8).toUpperCase()}';
  }

  Booking copyWith({
    String? id,
    String? visitorName,
    String? visitorEmail,
    DateTime? visitDate,
    String? timeSlot,
    int? numberOfTickets,
    double? totalPrice,
    BookingStatus? status,
    DateTime? createdAt,
    String? qrCodeData,
    DateTime? usedAt,
  }) {
    return Booking(
      id: id ?? this.id,
      visitorName: visitorName ?? this.visitorName,
      visitorEmail: visitorEmail ?? this.visitorEmail,
      visitDate: visitDate ?? this.visitDate,
      timeSlot: timeSlot ?? this.timeSlot,
      numberOfTickets: numberOfTickets ?? this.numberOfTickets,
      totalPrice: totalPrice ?? this.totalPrice,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      qrCodeData: qrCodeData ?? this.qrCodeData,
      usedAt: usedAt ?? this.usedAt,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Booking && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
}
