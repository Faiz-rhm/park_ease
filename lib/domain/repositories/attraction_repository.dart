import '../entities/attraction.dart';
import '../entities/time_slot.dart';

/// Abstract repository interface for attraction operations
abstract class AttractionRepository {
  /// Gets the featured attraction (Dubai Frame)
  Future<Attraction> getAttraction();

  /// Gets available time slots for a specific date
  Future<List<TimeSlot>> getTimeSlotsForDate(DateTime date);

  /// Gets slot availability for a specific time on a date
  Future<TimeSlot?> getTimeSlot(DateTime date, String time);

  /// Updates slot availability after booking
  Future<void> updateSlotAvailability({
    required DateTime date,
    required String time,
    required int ticketsBooked,
  });
}
