import '../../core/failures/failures.dart';
import '../../domain/entities/ticket.dart';
import '../../domain/repositories/ticket_repository.dart';
import '../local/local_data_source.dart';

/// Concrete implementation of TicketRepository using local storage
class LocalTicketRepository implements TicketRepository {
  const LocalTicketRepository({
    required this.localDataSource,
  });

  final LocalDataSource localDataSource;

  @override
  Future<void> saveTicket(Ticket ticket) async {
    try {
      await localDataSource.saveTicket(ticket);
    } catch (e, stackTrace) {
      throw StorageFailure(
        message: 'Failed to save ticket: ${e.toString()}',
        code: 'SAVE_TICKET_ERROR',
        stackTrace: stackTrace,
      );
    }
  }

  @override
  Future<Ticket?> getTicketById(String bookingId) async {
    try {
      return localDataSource.getTicketById(bookingId);
    } catch (e, stackTrace) {
      throw StorageFailure(
        message: 'Failed to get ticket: ${e.toString()}',
        code: 'GET_TICKET_ERROR',
        stackTrace: stackTrace,
      );
    }
  }

  @override
  Future<List<Ticket>> getAllTickets() async {
    try {
      return localDataSource.getAllTickets();
    } catch (e, stackTrace) {
      throw StorageFailure(
        message: 'Failed to get all tickets: ${e.toString()}',
        code: 'GET_ALL_TICKETS_ERROR',
        stackTrace: stackTrace,
      );
    }
  }

  @override
  Future<List<Ticket>> getValidTickets() async {
    try {
      return localDataSource.getValidTickets();
    } catch (e, stackTrace) {
      throw StorageFailure(
        message: 'Failed to get valid tickets: ${e.toString()}',
        code: 'GET_VALID_TICKETS_ERROR',
        stackTrace: stackTrace,
      );
    }
  }

  @override
  Future<List<Ticket>> getUpcomingTickets() async {
    try {
      return localDataSource.getUpcomingTickets();
    } catch (e, stackTrace) {
      throw StorageFailure(
        message: 'Failed to get upcoming tickets: ${e.toString()}',
        code: 'GET_UPCOMING_TICKETS_ERROR',
        stackTrace: stackTrace,
      );
    }
  }

  @override
  Future<List<Ticket>> getPastTickets() async {
    try {
      return localDataSource.getPastTickets();
    } catch (e, stackTrace) {
      throw StorageFailure(
        message: 'Failed to get past tickets: ${e.toString()}',
        code: 'GET_PAST_TICKETS_ERROR',
        stackTrace: stackTrace,
      );
    }
  }

  @override
  Future<void> markTicketAsUsed(String bookingId) async {
    try {
      await localDataSource.markTicketAsUsed(bookingId);
    } catch (e, stackTrace) {
      throw StorageFailure(
        message: 'Failed to mark ticket as used: ${e.toString()}',
        code: 'MARK_TICKET_USED_ERROR',
        stackTrace: stackTrace,
      );
    }
  }

  @override
  Future<void> deleteTicket(String bookingId) async {
    try {
      await localDataSource.deleteTicket(bookingId);
    } catch (e, stackTrace) {
      throw StorageFailure(
        message: 'Failed to delete ticket: ${e.toString()}',
        code: 'DELETE_TICKET_ERROR',
        stackTrace: stackTrace,
      );
    }
  }

  @override
  Future<void> clearAllTickets() async {
    try {
      await localDataSource.clearAllTickets();
    } catch (e, stackTrace) {
      throw StorageFailure(
        message: 'Failed to clear tickets: ${e.toString()}',
        code: 'CLEAR_TICKETS_ERROR',
        stackTrace: stackTrace,
      );
    }
  }

  @override
  Future<bool> ticketExists(String bookingId) async {
    try {
      return localDataSource.ticketExists(bookingId);
    } catch (e, stackTrace) {
      throw StorageFailure(
        message: 'Failed to check ticket existence: ${e.toString()}',
        code: 'TICKET_EXISTS_ERROR',
        stackTrace: stackTrace,
      );
    }
  }
}
