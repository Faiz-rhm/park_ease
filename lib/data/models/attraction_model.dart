import '../../domain/entities/attraction.dart';

/// Data transfer object for Attraction entity
class AttractionModel {
  const AttractionModel({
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

  /// Creates an AttractionModel from JSON map
  factory AttractionModel.fromJson(Map<String, dynamic> json) {
    return AttractionModel(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String,
      location: json['location'] as String,
      openingTime: json['openingTime'] as String,
      closingTime: json['closingTime'] as String,
      adultPrice: (json['adultPrice'] as num).toDouble(),
      childPrice: (json['childPrice'] as num).toDouble(),
      imageUrl: json['imageUrl'] as String,
      galleryImages: List<String>.from(json['galleryImages'] as List),
      highlights: List<String>.from(json['highlights'] as List),
      operatingDays: List<String>.from(json['operatingDays'] as List),
    );
  }

  /// Converts AttractionModel to JSON map
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'location': location,
      'openingTime': openingTime,
      'closingTime': closingTime,
      'adultPrice': adultPrice,
      'childPrice': childPrice,
      'imageUrl': imageUrl,
      'galleryImages': galleryImages,
      'highlights': highlights,
      'operatingDays': operatingDays,
    };
  }

  /// Converts to domain entity
  Attraction toEntity() {
    return Attraction(
      id: id,
      name: name,
      description: description,
      location: location,
      openingTime: openingTime,
      closingTime: closingTime,
      adultPrice: adultPrice,
      childPrice: childPrice,
      imageUrl: imageUrl,
      galleryImages: galleryImages,
      highlights: highlights,
      operatingDays: operatingDays,
    );
  }

  /// Creates from domain entity
  factory AttractionModel.fromEntity(Attraction attraction) {
    return AttractionModel(
      id: attraction.id,
      name: attraction.name,
      description: attraction.description,
      location: attraction.location,
      openingTime: attraction.openingTime,
      closingTime: attraction.closingTime,
      adultPrice: attraction.adultPrice,
      childPrice: attraction.childPrice,
      imageUrl: attraction.imageUrl,
      galleryImages: attraction.galleryImages,
      highlights: attraction.highlights,
      operatingDays: attraction.operatingDays,
    );
  }
}
