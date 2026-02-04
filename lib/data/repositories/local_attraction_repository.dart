import '../../core/failures/failures.dart';
import '../../domain/entities/attraction.dart';
import '../../domain/entities/time_slot.dart';
import '../../domain/repositories/attraction_repository.dart';
import '../local/local_data_source.dart';

/// Concrete implementation of AttractionRepository using local storage
class LocalAttractionRepository implements AttractionRepository {
  const LocalAttractionRepository({
    required this.localDataSource,
  });

  final LocalDataSource localDataSource;

  @override
  Future<Attraction> getAttraction() async {
    try {
      return localDataSource.getAttraction();
    } catch (e, stackTrace) {
      throw StorageFailure(
        message: 'Failed to get attraction: ${e.toString()}',
        code: 'GET_ATTRACTION_ERROR',
        stackTrace: stackTrace,
      );
    }
  }

  @override
  Future<List<TimeSlot>> getTimeSlotsForDate(DateTime date) async {
    try {
      return localDataSource.getTimeSlotsForDate(date);
    } catch (e, stackTrace) {
      throw StorageFailure(
        message: 'Failed to get time slots: ${e.toString()}',
        code: 'GET_TIME_SLOTS_ERROR',
        stackTrace: stackTrace,
      );
    }
  }

  @override
  Future<TimeSlot?> getTimeSlot(DateTime date, String time) async {
    try {
      return localDataSource.getTimeSlot(date, time);
    } catch (e, stackTrace) {
      throw StorageFailure(
        message: 'Failed to get time slot: ${e.toString()}',
        code: 'GET_TIME_SLOT_ERROR',
        stackTrace: stackTrace,
      );
    }
  }

  @override
  Future<void> updateSlotAvailability({
    required DateTime date,
    required String time,
    required int ticketsBooked,
  }) async {
    try {
      await localDataSource.updateSlotAvailability(
        date: date,
        time: time,
        ticketsBooked: ticketsBooked,
      );
    } catch (e, stackTrace) {
      throw StorageFailure(
        message: 'Failed to update slot availability: ${e.toString()}',
        code: 'UPDATE_SLOT_ERROR',
        stackTrace: stackTrace,
      );
    }
  }
}
