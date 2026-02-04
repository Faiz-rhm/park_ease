import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:parkease/domain/use_cases/generate_qr_use_case.dart';

void main() {
  late GenerateQRUseCase useCase;

  setUp(() {
    useCase = const GenerateQRUseCase();
  });

  group('GenerateQRUseCase', () {
    final validParams = GenerateQRParams(
      bookingId: 'test-booking-123',
      visitorName: 'John Doe',
      visitDate: DateTime(2024, 12, 25),
      timeSlot: '10:00 AM',
      numberOfTickets: 2,
    );

    test('should return GenerateQRSuccess with valid params', () {
      // Act
      final result = useCase.call(validParams);

      // Assert
      expect(result, isA<GenerateQRSuccess>());
      final success = result as GenerateQRSuccess;
      expect(success.qrData.isNotEmpty, true);
    });

    test('should generate valid JSON data', () {
      // Act
      final result = useCase.call(validParams);

      // Assert
      expect(result, isA<GenerateQRSuccess>());
      final success = result as GenerateQRSuccess;

      // Verify JSON is valid
      final decoded = jsonDecode(success.qrData) as Map<String, dynamic>;
      expect(decoded['type'], 'PARKEASE_TICKET');
      expect(decoded['version'], '1.0');
      expect(decoded['booking'], isNotNull);
    });

    test('should include booking details in QR data', () {
      // Act
      final result = useCase.call(validParams);

      // Assert
      expect(result, isA<GenerateQRSuccess>());
      final success = result as GenerateQRSuccess;
      final decoded = jsonDecode(success.qrData) as Map<String, dynamic>;
      final booking = decoded['booking'] as Map<String, dynamic>;

      expect(booking['id'], 'test-booking-123');
      expect(booking['visitor'], 'John Doe');
      expect(booking['time'], '10:00 AM');
      expect(booking['quantity'], 2);
    });

    test('should generate booking reference', () {
      // Act
      final result = useCase.call(validParams);

      // Assert
      expect(result, isA<GenerateQRSuccess>());
      final success = result as GenerateQRSuccess;
      final decoded = jsonDecode(success.qrData) as Map<String, dynamic>;
      final booking = decoded['booking'] as Map<String, dynamic>;

      expect(booking['reference'], startsWith('PK-'));
    });

    test('should return GenerateQRError when bookingId is empty', () {
      // Arrange
      final invalidParams = GenerateQRParams(
        bookingId: '',
        visitorName: 'John Doe',
        visitDate: DateTime(2024, 12, 25),
        timeSlot: '10:00 AM',
        numberOfTickets: 2,
      );

      // Act
      final result = useCase.call(invalidParams);

      // Assert
      expect(result, isA<GenerateQRError>());
    });

    test('should include venue information', () {
      // Act
      final result = useCase.call(validParams);

      // Assert
      expect(result, isA<GenerateQRSuccess>());
      final success = result as GenerateQRSuccess;
      final decoded = jsonDecode(success.qrData) as Map<String, dynamic>;
      final venue = decoded['venue'] as Map<String, dynamic>;

      expect(venue['name'], 'Dubai Frame');
      expect(venue['location'], contains('Dubai'));
    });

    test('should include metadata with timestamps', () {
      // Act
      final result = useCase.call(validParams);

      // Assert
      expect(result, isA<GenerateQRSuccess>());
      final success = result as GenerateQRSuccess;
      final decoded = jsonDecode(success.qrData) as Map<String, dynamic>;
      final meta = decoded['meta'] as Map<String, dynamic>;

      expect(meta['generatedAt'], isNotNull);
      expect(meta['expiresAt'], isNotNull);
    });

    test('decodeQRData should return map for valid data', () {
      // Arrange
      final result = useCase.call(validParams);
      final qrData = (result as GenerateQRSuccess).qrData;

      // Act
      final decoded = GenerateQRUseCase.decodeQRData(qrData);

      // Assert
      expect(decoded, isNotNull);
      expect(decoded!['type'], 'PARKEASE_TICKET');
    });

    test('decodeQRData should return null for invalid data', () {
      // Act
      final decoded = GenerateQRUseCase.decodeQRData('invalid json');

      // Assert
      expect(decoded, isNull);
    });

    test('isValidQRData should return true for valid ticket data', () {
      // Arrange
      final result = useCase.call(validParams);
      final qrData = (result as GenerateQRSuccess).qrData;

      // Act
      final isValid = GenerateQRUseCase.isValidQRData(qrData);

      // Assert
      expect(isValid, true);
    });

    test('isValidQRData should return false for non-ticket data', () {
      // Arrange
      final invalidData = jsonEncode({'type': 'OTHER', 'booking': {}});

      // Act
      final isValid = GenerateQRUseCase.isValidQRData(invalidData);

      // Assert
      expect(isValid, false);
    });

    test('should include additional data when provided', () {
      // Arrange
      final paramsWithExtra = GenerateQRParams(
        bookingId: 'test-booking-123',
        visitorName: 'John Doe',
        visitDate: DateTime(2024, 12, 25),
        timeSlot: '10:00 AM',
        numberOfTickets: 2,
        additionalData: {'promotion': 'SUMMER2024'},
      );

      // Act
      final result = useCase.call(paramsWithExtra);

      // Assert
      expect(result, isA<GenerateQRSuccess>());
      final success = result as GenerateQRSuccess;
      final decoded = jsonDecode(success.qrData) as Map<String, dynamic>;

      expect(decoded['promotion'], 'SUMMER2024');
    });
  });
}
