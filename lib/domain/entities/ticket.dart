import 'package:hive/hive.dart';

part 'ticket.g.dart';

/// Entity representing a generated ticket
@HiveType(typeId: 0)
class Ticket extends HiveObject {
  Ticket({
    required this.bookingId,
    required this.visitorName,
    required this.visitorEmail,
    required this.visitDate,
    required this.timeSlot,
    required this.numberOfTickets,
    required this.totalPrice,
    required this.qrCodeData,
    required this.createdAt,
    this.isUsed = false,
  });

  @HiveField(0)
  final String bookingId;

  @HiveField(1)
  final String visitorName;

  @HiveField(2)
  final String visitorEmail;

  @HiveField(3)
  final DateTime visitDate;

  @HiveField(4)
  final String timeSlot;

  @HiveField(5)
  final int numberOfTickets;

  @HiveField(6)
  final double totalPrice;

  @HiveField(7)
  final String qrCodeData;

  @HiveField(8)
  final DateTime createdAt;

  @HiveField(9)
  bool isUsed;

  /// Gets formatted booking reference
  String get bookingReference {
    return 'PK-${bookingId.substring(0, 8).toUpperCase()}';
  }

  /// Gets price per ticket
  double get pricePerTicket => totalPrice / numberOfTickets;

  /// Checks if ticket is valid (not used and not expired)
  bool get isValid {
    if (isUsed) return false;
    final now = DateTime.now();
    final visitDateTime = DateTime(
      visitDate.year,
      visitDate.month,
      visitDate.day,
      23,
      59,
      59,
    );
    return now.isBefore(visitDateTime);
  }

  /// Marks ticket as used
  void markAsUsed() {
    isUsed = true;
    save();
  }

  Ticket copyWith({
    String? bookingId,
    String? visitorName,
    String? visitorEmail,
    DateTime? visitDate,
    String? timeSlot,
    int? numberOfTickets,
    double? totalPrice,
    String? qrCodeData,
    DateTime? createdAt,
    bool? isUsed,
  }) {
    return Ticket(
      bookingId: bookingId ?? this.bookingId,
      visitorName: visitorName ?? this.visitorName,
      visitorEmail: visitorEmail ?? this.visitorEmail,
      visitDate: visitDate ?? this.visitDate,
      timeSlot: timeSlot ?? this.timeSlot,
      numberOfTickets: numberOfTickets ?? this.numberOfTickets,
      totalPrice: totalPrice ?? this.totalPrice,
      qrCodeData: qrCodeData ?? this.qrCodeData,
      createdAt: createdAt ?? this.createdAt,
      isUsed: isUsed ?? this.isUsed,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Ticket &&
          runtimeType == other.runtimeType &&
          bookingId == other.bookingId;

  @override
  int get hashCode => bookingId.hashCode;
}
