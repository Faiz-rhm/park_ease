import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/local/local_data_source.dart';
import '../../data/repositories/local_attraction_repository.dart';
import '../../data/repositories/local_ticket_repository.dart';
import '../../domain/entities/attraction.dart';
import '../../domain/entities/ticket.dart';
import '../../domain/repositories/attraction_repository.dart';
import '../../domain/repositories/ticket_repository.dart';
import '../../domain/use_cases/book_ticket_use_case.dart';
import '../../domain/use_cases/get_tickets_use_case.dart';
import 'booking_notifier.dart';
import 'booking_state.dart';

// ==================== Data Sources ====================

/// Provider for local data source
final localDataSourceProvider = Provider<LocalDataSource>((ref) {
  return LocalDataSource.instance;
});

// ==================== Repositories ====================

/// Provider for ticket repository
final ticketRepositoryProvider = Provider<TicketRepository>((ref) {
  return LocalTicketRepository(
    localDataSource: ref.watch(localDataSourceProvider),
  );
});

/// Provider for attraction repository
final attractionRepositoryProvider = Provider<AttractionRepository>((ref) {
  return LocalAttractionRepository(
    localDataSource: ref.watch(localDataSourceProvider),
  );
});

// ==================== Use Cases ====================

/// Provider for book ticket use case
final bookTicketUseCaseProvider = Provider<BookTicketUseCase>((ref) {
  return BookTicketUseCase(
    ticketRepository: ref.watch(ticketRepositoryProvider),
    attractionRepository: ref.watch(attractionRepositoryProvider),
  );
});

/// Provider for get tickets use case
final getTicketsUseCaseProvider = Provider<GetTicketsUseCase>((ref) {
  return GetTicketsUseCase(
    ticketRepository: ref.watch(ticketRepositoryProvider),
  );
});

/// Provider for get ticket by ID use case
final getTicketByIdUseCaseProvider = Provider<GetTicketByIdUseCase>((ref) {
  return GetTicketByIdUseCase(
    ticketRepository: ref.watch(ticketRepositoryProvider),
  );
});

// ==================== State Providers ====================

/// Provider for booking state notifier
final bookingNotifierProvider =
    StateNotifierProvider.autoDispose<BookingNotifier, BookingState>((ref) {
  return BookingNotifier(
    attractionRepository: ref.watch(attractionRepositoryProvider),
  );
});

// ==================== Future Providers ====================

/// Provider for attraction data
final attractionProvider = FutureProvider<Attraction>((ref) async {
  final repository = ref.watch(attractionRepositoryProvider);
  return repository.getAttraction();
});

/// Provider for all tickets (auto-refresh capable)
final allTicketsProvider = FutureProvider.autoDispose<List<Ticket>>((ref) async {
  final useCase = ref.watch(getTicketsUseCaseProvider);
  final result = await useCase.call(filter: TicketFilter.all);

  return switch (result) {
    GetTicketsSuccess(tickets: final tickets) => tickets,
    GetTicketsError(failure: final failure) => throw Exception(failure.message),
  };
});

/// Provider for upcoming tickets (auto-refresh capable)
final upcomingTicketsProvider = FutureProvider.autoDispose<List<Ticket>>((ref) async {
  final useCase = ref.watch(getTicketsUseCaseProvider);
  final result = await useCase.call(filter: TicketFilter.upcoming);

  return switch (result) {
    GetTicketsSuccess(tickets: final tickets) => tickets,
    GetTicketsError(failure: final failure) => throw Exception(failure.message),
  };
});

/// Notifier to trigger ticket list refresh
final ticketRefreshProvider = StateProvider<int>((ref) => 0);

/// Provider for my tickets with manual refresh support
final myTicketsProvider = FutureProvider<List<Ticket>>((ref) async {
  // Watch the refresh trigger to rebuild when tickets change
  ref.watch(ticketRefreshProvider);
  
  final useCase = ref.watch(getTicketsUseCaseProvider);
  final result = await useCase.call(filter: TicketFilter.all);

  return switch (result) {
    GetTicketsSuccess(tickets: final tickets) => tickets,
    GetTicketsError(failure: final failure) => throw Exception(failure.message),
  };
});

/// Provider for getting a single ticket by ID
final ticketByIdProvider =
    FutureProvider.family<Ticket?, String>((ref, bookingId) async {
  final useCase = ref.watch(getTicketByIdUseCaseProvider);
  final result = await useCase.call(bookingId);

  return switch (result) {
    GetTicketSuccess(ticket: final ticket) => ticket,
    GetTicketError() => null,
  };
});

// ==================== State for Current Booking ====================

/// Provider for the currently booked ticket (after successful booking)
final currentTicketProvider = StateProvider<Ticket?>((ref) => null);

/// Provider for payment confirmation state
final paymentConfirmedProvider = StateProvider<bool>((ref) => false);
