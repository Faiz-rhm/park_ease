import '../../core/failures/failures.dart';
import '../entities/ticket.dart';
import '../repositories/ticket_repository.dart';

/// Result type for get tickets operation
sealed class GetTicketsResult {
  const GetTicketsResult();
}

final class GetTicketsSuccess extends GetTicketsResult {
  const GetTicketsSuccess(this.tickets);
  final List<Ticket> tickets;
}

final class GetTicketsError extends GetTicketsResult {
  const GetTicketsError(this.failure);
  final Failure failure;
}

/// Filter options for tickets
enum TicketFilter {
  all,
  upcoming,
  past,
  valid,
}

/// Use case for retrieving tickets
class GetTicketsUseCase {
  const GetTicketsUseCase({
    required this.ticketRepository,
  });

  final TicketRepository ticketRepository;

  Future<GetTicketsResult> call({TicketFilter filter = TicketFilter.all}) async {
    try {
      List<Ticket> tickets;

      switch (filter) {
        case TicketFilter.all:
          tickets = await ticketRepository.getAllTickets();
          break;
        case TicketFilter.upcoming:
          tickets = await ticketRepository.getUpcomingTickets();
          break;
        case TicketFilter.past:
          tickets = await ticketRepository.getPastTickets();
          break;
        case TicketFilter.valid:
          tickets = await ticketRepository.getValidTickets();
          break;
      }

      return GetTicketsSuccess(tickets);
    } on StorageFailure catch (e) {
      return GetTicketsError(e);
    } catch (e, stackTrace) {
      return GetTicketsError(
        UnexpectedFailure(
          message: 'Failed to retrieve tickets: ${e.toString()}',
          stackTrace: stackTrace,
        ),
      );
    }
  }
}

/// Use case for getting a single ticket by ID
class GetTicketByIdUseCase {
  const GetTicketByIdUseCase({
    required this.ticketRepository,
  });

  final TicketRepository ticketRepository;

  Future<GetTicketResult> call(String bookingId) async {
    try {
      final ticket = await ticketRepository.getTicketById(bookingId);

      if (ticket == null) {
        return const GetTicketError(
          NotFoundFailure(message: 'Ticket not found'),
        );
      }

      return GetTicketSuccess(ticket);
    } on StorageFailure catch (e) {
      return GetTicketError(e);
    } catch (e, stackTrace) {
      return GetTicketError(
        UnexpectedFailure(
          message: 'Failed to retrieve ticket: ${e.toString()}',
          stackTrace: stackTrace,
        ),
      );
    }
  }
}

/// Result type for get single ticket operation
sealed class GetTicketResult {
  const GetTicketResult();
}

final class GetTicketSuccess extends GetTicketResult {
  const GetTicketSuccess(this.ticket);
  final Ticket ticket;
}

final class GetTicketError extends GetTicketResult {
  const GetTicketError(this.failure);
  final Failure failure;
}
