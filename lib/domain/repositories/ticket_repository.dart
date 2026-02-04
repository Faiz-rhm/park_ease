import '../entities/ticket.dart';

/// Abstract repository interface for ticket operations
abstract class TicketRepository {
  /// Saves a new ticket to storage
  Future<void> saveTicket(Ticket ticket);

  /// Gets a ticket by its booking ID
  Future<Ticket?> getTicketById(String bookingId);

  /// Gets all tickets
  Future<List<Ticket>> getAllTickets();

  /// Gets valid (not used, not expired) tickets
  Future<List<Ticket>> getValidTickets();

  /// Gets upcoming tickets (sorted by visit date)
  Future<List<Ticket>> getUpcomingTickets();

  /// Gets past tickets
  Future<List<Ticket>> getPastTickets();

  /// Marks a ticket as used
  Future<void> markTicketAsUsed(String bookingId);

  /// Deletes a ticket
  Future<void> deleteTicket(String bookingId);

  /// Clears all tickets (for testing/debug)
  Future<void> clearAllTickets();

  /// Checks if a booking exists
  Future<bool> ticketExists(String bookingId);
}
