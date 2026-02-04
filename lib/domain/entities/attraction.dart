/// Entity representing an attraction/landmark
class Attraction {
  const Attraction({
    required this.id,
    required this.name,
    required this.description,
    required this.location,
    required this.openingTime,
    required this.closingTime,
    required this.adultPrice,
    required this.childPrice,
    required this.imageUrl,
    required this.galleryImages,
    required this.highlights,
    required this.operatingDays,
  });

  final String id;
  final String name;
  final String description;
  final String location;
  final String openingTime;
  final String closingTime;
  final double adultPrice;
  final double childPrice;
  final String imageUrl;
  final List<String> galleryImages;
  final List<String> highlights;
  final List<String> operatingDays;

  /// Checks if attraction is open on a given day
  bool isOpenOnDay(int weekday) {
    const dayNames = [
      '', // Index 0 unused
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ];
    return operatingDays.contains(dayNames[weekday]);
  }

  /// Gets formatted operating hours string
  String get operatingHours => '$openingTime - $closingTime';

  Attraction copyWith({
    String? id,
    String? name,
    String? description,
    String? location,
    String? openingTime,
    String? closingTime,
    double? adultPrice,
    double? childPrice,
    String? imageUrl,
    List<String>? galleryImages,
    List<String>? highlights,
    List<String>? operatingDays,
  }) {
    return Attraction(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      location: location ?? this.location,
      openingTime: openingTime ?? this.openingTime,
      closingTime: closingTime ?? this.closingTime,
      adultPrice: adultPrice ?? this.adultPrice,
      childPrice: childPrice ?? this.childPrice,
      imageUrl: imageUrl ?? this.imageUrl,
      galleryImages: galleryImages ?? this.galleryImages,
      highlights: highlights ?? this.highlights,
      operatingDays: operatingDays ?? this.operatingDays,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Attraction && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
}
