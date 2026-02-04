import 'dart:math';
import 'package:hive_flutter/hive_flutter.dart';
import '../../core/constants/app_constants.dart';
import '../../domain/entities/ticket.dart';
import '../../domain/entities/attraction.dart';
import '../../domain/entities/time_slot.dart';

/// Local data source using Hive for persistence
class LocalDataSource {
  LocalDataSource._();

  static LocalDataSource? _instance;
  static LocalDataSource get instance => _instance ??= LocalDataSource._();

  late Box<Ticket> _ticketBox;
  late Box<dynamic> _slotAvailabilityBox;

  bool _isInitialized = false;

  /// Initializes the local data source
  Future<void> init() async {
    if (_isInitialized) return;

    await Hive.initFlutter();

    // Register adapters
    if (!Hive.isAdapterRegistered(0)) {
      Hive.registerAdapter(TicketAdapter());
    }

    // Open boxes
    _ticketBox = await Hive.openBox<Ticket>(AppConstants.ticketBoxName);
    _slotAvailabilityBox = await Hive.openBox('slot_availability');

    _isInitialized = true;
  }

  // ==================== Ticket Operations ====================

  /// Saves a ticket
  Future<void> saveTicket(Ticket ticket) async {
    await _ticketBox.put(ticket.bookingId, ticket);
  }

  /// Gets a ticket by booking ID
  Ticket? getTicketById(String bookingId) {
    return _ticketBox.get(bookingId);
  }

  /// Gets all tickets
  List<Ticket> getAllTickets() {
    return _ticketBox.values.toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  /// Gets valid tickets (not used and not expired)
  List<Ticket> getValidTickets() {
    return _ticketBox.values.where((ticket) => ticket.isValid).toList()
      ..sort((a, b) => a.visitDate.compareTo(b.visitDate));
  }

  /// Gets upcoming tickets
  List<Ticket> getUpcomingTickets() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    return _ticketBox.values.where((ticket) {
      final visitDate = DateTime(
        ticket.visitDate.year,
        ticket.visitDate.month,
        ticket.visitDate.day,
      );
      return !visitDate.isBefore(today);
    }).toList()
      ..sort((a, b) => a.visitDate.compareTo(b.visitDate));
  }

  /// Gets past tickets
  List<Ticket> getPastTickets() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    return _ticketBox.values.where((ticket) {
      final visitDate = DateTime(
        ticket.visitDate.year,
        ticket.visitDate.month,
        ticket.visitDate.day,
      );
      return visitDate.isBefore(today);
    }).toList()
      ..sort((a, b) => b.visitDate.compareTo(a.visitDate));
  }

  /// Marks a ticket as used
  Future<void> markTicketAsUsed(String bookingId) async {
    final ticket = _ticketBox.get(bookingId);
    if (ticket != null) {
      ticket.isUsed = true;
      await ticket.save();
    }
  }

  /// Deletes a ticket
  Future<void> deleteTicket(String bookingId) async {
    await _ticketBox.delete(bookingId);
  }

  /// Clears all tickets
  Future<void> clearAllTickets() async {
    await _ticketBox.clear();
  }

  /// Checks if a ticket exists
  bool ticketExists(String bookingId) {
    return _ticketBox.containsKey(bookingId);
  }

  // ==================== Attraction Operations ====================

  /// Gets the Dubai Frame attraction (mock data)
  Attraction getAttraction() {
    return Attraction(
      id: 'dubai-frame-001',
      name: 'Dubai Frame',
      description: '''
The Dubai Frame is an iconic landmark that offers breathtaking panoramic views of both old and new Dubai. Standing at 150 meters tall and 93 meters wide, this architectural marvel serves as a symbolic bridge between the emirate's rich past and its ambitious future.

Step onto the glass-floored Sky Deck and witness the stunning contrast between the historic Deira and Karama areas on one side, and the glittering skyscrapers of Sheikh Zayed Road on the other.

The experience includes an immersive museum showcasing Dubai's remarkable transformation from a humble fishing village to a glittering global metropolis, featuring state-of-the-art technology and captivating exhibits.''',
      location: 'Zabeel Park, Dubai, UAE',
      openingTime: AppConstants.openingTime,
      closingTime: AppConstants.closingTime,
      adultPrice: AppConstants.adultPrice,
      childPrice: AppConstants.childPrice,
      imageUrl: 'https://images.unsplash.com/photo-1597659840241-37e2b9c2f55f',
      galleryImages: [
        'https://images.unsplash.com/photo-1597659840241-37e2b9c2f55f',
        'https://images.unsplash.com/photo-1512453979798-5ea266f8880c',
        'https://images.unsplash.com/photo-1518684079-3c830dcef090',
      ],
      highlights: [
        '150m tall architectural masterpiece',
        '360° panoramic views of Dubai',
        'Glass-floored Sky Deck experience',
        'Interactive museum galleries',
        'Past, present & future of Dubai',
        'Award-winning landmark attraction',
      ],
      operatingDays: AppConstants.operatingDays,
    );
  }

  // ==================== Time Slot Operations ====================

  /// Gets time slots for a specific date
  List<TimeSlot> getTimeSlotsForDate(DateTime date) {
    final dateKey = _getDateKey(date);
    final random = Random(date.day + date.month * 31 + date.year * 365);

    return AppConstants.timeSlots.map((time) {
      final slotKey = '$dateKey-$time';
      final storedAvailability = _slotAvailabilityBox.get(slotKey);

      int availableSpots;
      if (storedAvailability != null) {
        availableSpots = storedAvailability as int;
      } else {
        // Generate random availability for demo purposes
        availableSpots = _generateMockAvailability(random);
        _slotAvailabilityBox.put(slotKey, availableSpots);
      }

      return TimeSlot.fromAvailability(
        time: time,
        availableSpots: availableSpots,
        totalCapacity: AppConstants.maxSlotCapacity,
      );
    }).toList();
  }

  /// Gets a specific time slot
  TimeSlot? getTimeSlot(DateTime date, String time) {
    final slots = getTimeSlotsForDate(date);
    try {
      return slots.firstWhere((slot) => slot.time == time);
    } catch (_) {
      return null;
    }
  }

  /// Updates slot availability after booking - marks slot as SOLD (0 availability)
  Future<void> updateSlotAvailability({
    required DateTime date,
    required String time,
    required int ticketsBooked,
  }) async {
    final dateKey = _getDateKey(date);
    final slotKey = '$dateKey-$time';

    // Mark the slot as sold (0 availability) once booked
    await _slotAvailabilityBox.put(slotKey, 0);
  }

  String _getDateKey(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  int _generateMockAvailability(Random random) {
    // Generate varied availability for realistic demo
    final probability = random.nextDouble();
    if (probability < 0.1) {
      return 0; // 10% sold out
    } else if (probability < 0.25) {
      return random.nextInt(15) + 5; // 15% limited (5-20 spots)
    } else {
      return random.nextInt(50) + 50; // 75% available (50-100 spots)
    }
  }

  /// Closes all boxes
  Future<void> close() async {
    await _ticketBox.close();
    await _slotAvailabilityBox.close();
  }
}
