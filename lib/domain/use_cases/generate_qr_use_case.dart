import 'dart:convert';
import '../../core/failures/failures.dart';

/// Parameters for QR generation
class GenerateQRParams {
  const GenerateQRParams({
    required this.bookingId,
    required this.visitorName,
    required this.visitDate,
    required this.timeSlot,
    required this.numberOfTickets,
    this.additionalData,
  });

  final String bookingId;
  final String visitorName;
  final DateTime visitDate;
  final String timeSlot;
  final int numberOfTickets;
  final Map<String, dynamic>? additionalData;
}

/// Result type for QR generation
sealed class GenerateQRResult {
  const GenerateQRResult();
}

final class GenerateQRSuccess extends GenerateQRResult {
  const GenerateQRSuccess(this.qrData);
  final String qrData;
}

final class GenerateQRError extends GenerateQRResult {
  const GenerateQRError(this.failure);
  final Failure failure;
}

/// Use case for generating QR code data
class GenerateQRUseCase {
  const GenerateQRUseCase();

  GenerateQRResult call(GenerateQRParams params) {
    try {
      if (params.bookingId.isEmpty) {
        return const GenerateQRError(
          ValidationFailure(
            message: 'Booking ID is required for QR generation',
            field: 'bookingId',
          ),
        );
      }

      final qrPayload = {
        'type': 'PARKEASE_TICKET',
        'version': '1.0',
        'booking': {
          'id': params.bookingId,
          'reference': 'PK-${params.bookingId.substring(0, 8).toUpperCase()}',
          'visitor': params.visitorName,
          'date': params.visitDate.toIso8601String().split('T')[0],
          'time': params.timeSlot,
          'quantity': params.numberOfTickets,
        },
        'venue': {
          'name': 'Dubai Frame',
          'location': 'Zabeel Park, Dubai, UAE',
        },
        'meta': {
          'generatedAt': DateTime.now().toIso8601String(),
          'expiresAt': DateTime(
            params.visitDate.year,
            params.visitDate.month,
            params.visitDate.day,
            23,
            59,
            59,
          ).toIso8601String(),
        },
        if (params.additionalData != null) ...params.additionalData!,
      };

      final qrData = jsonEncode(qrPayload);
      return GenerateQRSuccess(qrData);
    } catch (e, stackTrace) {
      return GenerateQRError(
        QRGenerationFailure(
          message: 'Failed to generate QR code: ${e.toString()}',
          stackTrace: stackTrace,
        ),
      );
    }
  }

  /// Decodes QR data back to a map
  static Map<String, dynamic>? decodeQRData(String qrData) {
    try {
      return jsonDecode(qrData) as Map<String, dynamic>;
    } catch (_) {
      return null;
    }
  }

  /// Validates QR data
  static bool isValidQRData(String qrData) {
    try {
      final decoded = jsonDecode(qrData) as Map<String, dynamic>;
      return decoded.containsKey('type') &&
          decoded['type'] == 'PARKEASE_TICKET' &&
          decoded.containsKey('booking');
    } catch (_) {
      return false;
    }
  }
}
