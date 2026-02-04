import '../../domain/entities/ticket.dart';

/// Data transfer object for Ticket entity
class TicketModel {
  const TicketModel({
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

  final String bookingId;
  final String visitorName;
  final String visitorEmail;
  final DateTime visitDate;
  final String timeSlot;
  final int numberOfTickets;
  final double totalPrice;
  final String qrCodeData;
  final DateTime createdAt;
  final bool isUsed;

  /// Creates a TicketModel from JSON map
  factory TicketModel.fromJson(Map<String, dynamic> json) {
    return TicketModel(
      bookingId: json['bookingId'] as String,
      visitorName: json['visitorName'] as String,
      visitorEmail: json['visitorEmail'] as String,
      visitDate: DateTime.parse(json['visitDate'] as String),
      timeSlot: json['timeSlot'] as String,
      numberOfTickets: json['numberOfTickets'] as int,
      totalPrice: (json['totalPrice'] as num).toDouble(),
      qrCodeData: json['qrCodeData'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      isUsed: json['isUsed'] as bool? ?? false,
    );
  }

  /// Converts TicketModel to JSON map
  Map<String, dynamic> toJson() {
    return {
      'bookingId': bookingId,
      'visitorName': visitorName,
      'visitorEmail': visitorEmail,
      'visitDate': visitDate.toIso8601String(),
      'timeSlot': timeSlot,
      'numberOfTickets': numberOfTickets,
      'totalPrice': totalPrice,
      'qrCodeData': qrCodeData,
      'createdAt': createdAt.toIso8601String(),
      'isUsed': isUsed,
    };
  }

  /// Creates a TicketModel from domain entity
  factory TicketModel.fromEntity(Ticket ticket) {
    return TicketModel(
      bookingId: ticket.bookingId,
      visitorName: ticket.visitorName,
      visitorEmail: ticket.visitorEmail,
      visitDate: ticket.visitDate,
      timeSlot: ticket.timeSlot,
      numberOfTickets: ticket.numberOfTickets,
      totalPrice: ticket.totalPrice,
      qrCodeData: ticket.qrCodeData,
      createdAt: ticket.createdAt,
      isUsed: ticket.isUsed,
    );
  }

  /// Converts to domain entity
  Ticket toEntity() {
    return Ticket(
      bookingId: bookingId,
      visitorName: visitorName,
      visitorEmail: visitorEmail,
      visitDate: visitDate,
      timeSlot: timeSlot,
      numberOfTickets: numberOfTickets,
      totalPrice: totalPrice,
      qrCodeData: qrCodeData,
      createdAt: createdAt,
      isUsed: isUsed,
    );
  }

  TicketModel copyWith({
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
    return TicketModel(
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
}
