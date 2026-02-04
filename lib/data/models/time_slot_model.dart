import '../../domain/entities/time_slot.dart';

/// Data transfer object for TimeSlot entity
class TimeSlotModel {
  const TimeSlotModel({
    required this.time,
    required this.availableSpots,
    required this.totalCapacity,
    required this.status,
  });

  final String time;
  final int availableSpots;
  final int totalCapacity;
  final String status;

  /// Creates a TimeSlotModel from JSON map
  factory TimeSlotModel.fromJson(Map<String, dynamic> json) {
    return TimeSlotModel(
      time: json['time'] as String,
      availableSpots: json['availableSpots'] as int,
      totalCapacity: json['totalCapacity'] as int,
      status: json['status'] as String,
    );
  }

  /// Converts TimeSlotModel to JSON map
  Map<String, dynamic> toJson() {
    return {
      'time': time,
      'availableSpots': availableSpots,
      'totalCapacity': totalCapacity,
      'status': status,
    };
  }

  /// Converts to domain entity
  TimeSlot toEntity() {
    return TimeSlot(
      time: time,
      availableSpots: availableSpots,
      totalCapacity: totalCapacity,
      status: _parseStatus(status),
    );
  }

  /// Creates from domain entity
  factory TimeSlotModel.fromEntity(TimeSlot slot) {
    return TimeSlotModel(
      time: slot.time,
      availableSpots: slot.availableSpots,
      totalCapacity: slot.totalCapacity,
      status: slot.status.name,
    );
  }

  SlotStatus _parseStatus(String status) {
    switch (status) {
      case 'available':
        return SlotStatus.available;
      case 'limited':
        return SlotStatus.limited;
      case 'soldOut':
        return SlotStatus.soldOut;
      default:
        return SlotStatus.available;
    }
  }

  TimeSlotModel copyWith({
    String? time,
    int? availableSpots,
    int? totalCapacity,
    String? status,
  }) {
    return TimeSlotModel(
      time: time ?? this.time,
      availableSpots: availableSpots ?? this.availableSpots,
      totalCapacity: totalCapacity ?? this.totalCapacity,
      status: status ?? this.status,
    );
  }
}
