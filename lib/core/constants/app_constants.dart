/// Application-wide constants
class AppConstants {
  AppConstants._();

  // App Info
  static const String appName = 'ParkEase';
  static const String appTagline = 'Experience Dubai Frame';

  // Dubai Frame Attraction Details
  static const String attractionName = 'Dubai Frame';
  static const String attractionLocation = 'Zabeel Park, Dubai, UAE';
  static const String attractionDescription = '''
The Dubai Frame is an iconic landmark that offers breathtaking panoramic views of both old and new Dubai. Standing at 150 meters tall and 93 meters wide, this architectural marvel serves as a symbolic bridge between the emirate's rich past and its ambitious future.

Step onto the glass-floored Sky Deck and witness the stunning contrast between the historic Deira and Karama areas on one side, and the glittering skyscrapers of Sheikh Zayed Road on the other. The experience includes an immersive museum showcasing Dubai's transformation from a fishing village to a global metropolis.
''';

  // Timings
  static const String openingTime = '09:00 AM';
  static const String closingTime = '09:00 PM';
  static const String lastEntry = '08:30 PM';
  static const List<String> operatingDays = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];

  // Ticket Prices (in AED)
  static const double adultPrice = 50.0;
  static const double childPrice = 20.0;
  static const String currency = 'AED';
  static const String currencySymbol = 'AED ';

  // Booking Limits
  static const int maxTicketsPerBooking = 10;
  static const int minTicketsPerBooking = 1;
  static const int advanceBookingDays = 30;

  // Time Slots
  static const List<String> timeSlots = [
    '09:00 AM',
    '10:00 AM',
    '11:00 AM',
    '12:00 PM',
    '01:00 PM',
    '02:00 PM',
    '03:00 PM',
    '04:00 PM',
    '05:00 PM',
    '06:00 PM',
    '07:00 PM',
    '08:00 PM',
  ];

  // Slot Capacity
  static const int maxSlotCapacity = 100;

  // Hive Box Names
  static const String ticketBoxName = 'tickets';
  static const String bookingBoxName = 'bookings';
  static const String attractionBoxName = 'attractions';

  // Animation Durations
  static const Duration shortAnimation = Duration(milliseconds: 200);
  static const Duration mediumAnimation = Duration(milliseconds: 350);
  static const Duration longAnimation = Duration(milliseconds: 500);

  // Validation
  static const int minNameLength = 2;
  static const int maxNameLength = 50;
}
