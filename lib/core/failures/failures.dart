/// Base failure class for application errors
sealed class Failure {
  const Failure({
    required this.message,
    this.code,
    this.stackTrace,
  });

  final String message;
  final String? code;
  final StackTrace? stackTrace;

  @override
  String toString() => 'Failure: $message (code: $code)';
}

/// Failure related to local storage operations
final class StorageFailure extends Failure {
  const StorageFailure({
    required super.message,
    super.code,
    super.stackTrace,
  });
}

/// Failure related to validation errors
final class ValidationFailure extends Failure {
  const ValidationFailure({
    required super.message,
    super.code,
    super.stackTrace,
    this.field,
  });

  final String? field;

  @override
  String toString() => 'ValidationFailure: $message (field: $field)';
}

/// Failure related to booking operations
final class BookingFailure extends Failure {
  const BookingFailure({
    required super.message,
    super.code,
    super.stackTrace,
  });
}

/// Failure related to QR generation
final class QRGenerationFailure extends Failure {
  const QRGenerationFailure({
    required super.message,
    super.code,
    super.stackTrace,
  });
}

/// Failure when a resource is not found
final class NotFoundFailure extends Failure {
  const NotFoundFailure({
    required super.message,
    super.code,
    super.stackTrace,
  });
}

/// Generic unexpected failure
final class UnexpectedFailure extends Failure {
  const UnexpectedFailure({
    required super.message,
    super.code,
    super.stackTrace,
  });
}

/// Extension to convert exceptions to failures
extension ExceptionToFailure on Exception {
  Failure toFailure() {
    return UnexpectedFailure(
      message: toString(),
      code: 'UNEXPECTED_ERROR',
    );
  }
}
