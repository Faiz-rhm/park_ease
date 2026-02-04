import 'package:uuid/uuid.dart';
import 'dart:convert';
import '../../core/failures/failures.dart';
import '../../core/utils/validators.dart';
import '../entities/ticket.dart';
import '../repositories/ticket_repository.dart';
import '../repositories/attraction_repository.dart';

/// Parameters required for booking a ticket
class BookTicketParams {
  const BookTicketParams({
    required this.visitorName,
    required this.visitorEmail,
    required this.visitDate,
    required this.timeSlot,
    required this.numberOfTickets,
    required this.totalPrice,
  });

  final String visitorName;
  final String visitorEmail;
  final DateTime visitDate;
  final String timeSlot;
  final int numberOfTickets;
  final double totalPrice;
}

/// Result type for book ticket operation
sealed class BookTicketResult {
  const BookTicketResult();
}

final class BookTicketSuccess extends BookTicketResult {
  const BookTicketSuccess(this.ticket);
  final Ticket ticket;
}

final class BookTicketError extends BookTicketResult {
  const BookTicketError(this.failure);
  final Failure failure;
}

/// Use case for booking a ticket
class BookTicketUseCase {
  const BookTicketUseCase({
    required this.ticketRepository,
    required this.attractionRepository,
  });

  final TicketRepository ticketRepository;
  final AttractionRepository attractionRepository;

  Future<BookTicketResult> call(BookTicketParams params) async {
    try {
      // Validate inputs
      final nameError = Validators.validateName(params.visitorName);
      if (nameError != null) {
        return BookTicketError(
          ValidationFailure(message: nameError, field: 'name'),
        );
      }

      final emailError = Validators.validateEmail(params.visitorEmail);
      if (emailError != null) {
        return BookTicketError(
          ValidationFailure(message: emailError, field: 'email'),
        );
      }

      final dateError = Validators.validateDate(params.visitDate);
      if (dateError != null) {
        return BookTicketError(
          ValidationFailure(message: dateError, field: 'date'),
        );
      }

      final timeSlotError = Validators.validateTimeSlot(params.timeSlot);
      if (timeSlotError != null) {
        return BookTicketError(
          ValidationFailure(message: timeSlotError, field: 'timeSlot'),
        );
      }

      final ticketCountError =
          Validators.validateTicketCount(params.numberOfTickets);
      if (ticketCountError != null) {
        return BookTicketError(
          ValidationFailure(message: ticketCountError, field: 'ticketCount'),
        );
      }

      // Check slot availability
      final slot = await attractionRepository.getTimeSlot(
        params.visitDate,
        params.timeSlot,
      );

      if (slot == null || !slot.isBookable) {
        return const BookTicketError(
          BookingFailure(message: 'Selected time slot is no longer available'),
        );
      }

      if (slot.availableSpots < params.numberOfTickets) {
        return BookTicketError(
          BookingFailure(
            message:
                'Only ${slot.availableSpots} spots available for this time slot',
          ),
        );
      }

      // Generate unique booking ID
      final bookingId = const Uuid().v4();

      // Generate QR code data
      final qrCodeData = _generateQRData(
        bookingId: bookingId,
        visitorName: params.visitorName,
        visitDate: params.visitDate,
        timeSlot: params.timeSlot,
        numberOfTickets: params.numberOfTickets,
      );

      // Create ticket
      final ticket = Ticket(
        bookingId: bookingId,
        visitorName: params.visitorName.trim(),
        visitorEmail: params.visitorEmail.trim().toLowerCase(),
        visitDate: params.visitDate,
        timeSlot: params.timeSlot,
        numberOfTickets: params.numberOfTickets,
        totalPrice: params.totalPrice,
        qrCodeData: qrCodeData,
        createdAt: DateTime.now(),
      );

      // Save ticket
      await ticketRepository.saveTicket(ticket);

      // Update slot availability
      await attractionRepository.updateSlotAvailability(
        date: params.visitDate,
        time: params.timeSlot,
        ticketsBooked: params.numberOfTickets,
      );

      return BookTicketSuccess(ticket);
    } on StorageFailure catch (e) {
      return BookTicketError(e);
    } catch (e, stackTrace) {
      return BookTicketError(
        UnexpectedFailure(
          message: 'Failed to complete booking: ${e.toString()}',
          stackTrace: stackTrace,
        ),
      );
    }
  }

  String _generateQRData({
    required String bookingId,
    required String visitorName,
    required DateTime visitDate,
    required String timeSlot,
    required int numberOfTickets,
  }) {
    final data = {
      'bookingId': bookingId,
      'ref': 'PK-${bookingId.substring(0, 8).toUpperCase()}',
      'name': visitorName,
      'date': visitDate.toIso8601String().split('T')[0],
      'time': timeSlot,
      'tickets': numberOfTickets,
      'venue': 'Dubai Frame',
      'valid': true,
    };
    return jsonEncode(data);
  }
}
