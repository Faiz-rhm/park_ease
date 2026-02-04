import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:parkease/domain/entities/ticket.dart';
import 'package:parkease/domain/entities/time_slot.dart';
import 'package:parkease/domain/repositories/ticket_repository.dart';
import 'package:parkease/domain/repositories/attraction_repository.dart';
import 'package:parkease/domain/use_cases/book_ticket_use_case.dart';

// Mock classes
class MockTicketRepository extends Mock implements TicketRepository {}

class MockAttractionRepository extends Mock implements AttractionRepository {}

class FakeTicket extends Fake implements Ticket {}

void main() {
  late BookTicketUseCase useCase;
  late MockTicketRepository mockTicketRepository;
  late MockAttractionRepository mockAttractionRepository;

  setUpAll(() {
    registerFallbackValue(FakeTicket());
  });

  setUp(() {
    mockTicketRepository = MockTicketRepository();
    mockAttractionRepository = MockAttractionRepository();
    useCase = BookTicketUseCase(
      ticketRepository: mockTicketRepository,
      attractionRepository: mockAttractionRepository,
    );
  });

  group('BookTicketUseCase', () {
    final validParams = BookTicketParams(
      visitorName: 'John Doe',
      visitorEmail: 'john.doe@example.com',
      visitDate: DateTime.now().add(const Duration(days: 1)),
      timeSlot: '10:00 AM',
      numberOfTickets: 2,
      totalPrice: 100.0,
    );

    final availableSlot = TimeSlot(
      time: '10:00 AM',
      availableSpots: 50,
      totalCapacity: 100,
      status: SlotStatus.available,
    );

    test('should return BookTicketSuccess when all validations pass', () async {
      // Arrange
      when(() => mockAttractionRepository.getTimeSlot(any(), any()))
          .thenAnswer((_) async => availableSlot);
      when(() => mockTicketRepository.saveTicket(any()))
          .thenAnswer((_) async {});
      when(() => mockAttractionRepository.updateSlotAvailability(
            date: any(named: 'date'),
            time: any(named: 'time'),
            ticketsBooked: any(named: 'ticketsBooked'),
          )).thenAnswer((_) async {});

      // Act
      final result = await useCase.call(validParams);

      // Assert
      expect(result, isA<BookTicketSuccess>());
      verify(() => mockTicketRepository.saveTicket(any())).called(1);
      verify(() => mockAttractionRepository.updateSlotAvailability(
            date: any(named: 'date'),
            time: any(named: 'time'),
            ticketsBooked: 2,
          )).called(1);
    });

    test('should return ValidationFailure when name is empty', () async {
      // Arrange
      final invalidParams = BookTicketParams(
        visitorName: '',
        visitorEmail: 'john.doe@example.com',
        visitDate: DateTime.now().add(const Duration(days: 1)),
        timeSlot: '10:00 AM',
        numberOfTickets: 2,
        totalPrice: 100.0,
      );

      // Act
      final result = await useCase.call(invalidParams);

      // Assert
      expect(result, isA<BookTicketError>());
      verifyNever(() => mockTicketRepository.saveTicket(any()));
    });

    test('should return ValidationFailure when email is invalid', () async {
      // Arrange
      final invalidParams = BookTicketParams(
        visitorName: 'John Doe',
        visitorEmail: 'invalid-email',
        visitDate: DateTime.now().add(const Duration(days: 1)),
        timeSlot: '10:00 AM',
        numberOfTickets: 2,
        totalPrice: 100.0,
      );

      // Act
      final result = await useCase.call(invalidParams);

      // Assert
      expect(result, isA<BookTicketError>());
      verifyNever(() => mockTicketRepository.saveTicket(any()));
    });

    test('should return ValidationFailure when date is in the past', () async {
      // Arrange
      final invalidParams = BookTicketParams(
        visitorName: 'John Doe',
        visitorEmail: 'john.doe@example.com',
        visitDate: DateTime.now().subtract(const Duration(days: 1)),
        timeSlot: '10:00 AM',
        numberOfTickets: 2,
        totalPrice: 100.0,
      );

      // Act
      final result = await useCase.call(invalidParams);

      // Assert
      expect(result, isA<BookTicketError>());
      verifyNever(() => mockTicketRepository.saveTicket(any()));
    });

    test('should return BookingFailure when slot is sold out', () async {
      // Arrange
      final soldOutSlot = TimeSlot(
        time: '10:00 AM',
        availableSpots: 0,
        totalCapacity: 100,
        status: SlotStatus.soldOut,
      );

      when(() => mockAttractionRepository.getTimeSlot(any(), any()))
          .thenAnswer((_) async => soldOutSlot);

      // Act
      final result = await useCase.call(validParams);

      // Assert
      expect(result, isA<BookTicketError>());
      verifyNever(() => mockTicketRepository.saveTicket(any()));
    });

    test('should return BookingFailure when not enough spots available', () async {
      // Arrange
      final limitedSlot = TimeSlot(
        time: '10:00 AM',
        availableSpots: 1,
        totalCapacity: 100,
        status: SlotStatus.limited,
      );

      when(() => mockAttractionRepository.getTimeSlot(any(), any()))
          .thenAnswer((_) async => limitedSlot);

      // Act
      final result = await useCase.call(validParams);

      // Assert
      expect(result, isA<BookTicketError>());
      verifyNever(() => mockTicketRepository.saveTicket(any()));
    });

    test('should return ValidationFailure when ticket count exceeds maximum',
        () async {
      // Arrange
      final invalidParams = BookTicketParams(
        visitorName: 'John Doe',
        visitorEmail: 'john.doe@example.com',
        visitDate: DateTime.now().add(const Duration(days: 1)),
        timeSlot: '10:00 AM',
        numberOfTickets: 15, // Max is 10
        totalPrice: 750.0,
      );

      // Act
      final result = await useCase.call(invalidParams);

      // Assert
      expect(result, isA<BookTicketError>());
      verifyNever(() => mockTicketRepository.saveTicket(any()));
    });
  });
}
