import '../../../courts/data/models/court_model.dart';
import '../../domain/entities/court_availability.dart';

class CourtAvailabilityModel extends CourtAvailability {
  const CourtAvailabilityModel({
    required super.courtId,
    required super.courtName,
    required super.openingTime,
    required super.closingTime,
    required super.occupiedSlots,
  });

  static const String _courtIdKey = 'courtId';
  static const String _nameKey = 'name';
  static const String _openingTimeKey = 'openingTime';
  static const String _closingTimeKey = 'closingTime';
  static const String _occupiedSlotsKey = 'occupiedSlots';
  static const String _startTimeKey = 'startTime';
  static const String _endTimeKey = 'endTime';

  factory CourtAvailabilityModel.fromJson(Map<String, dynamic> json) {
    return CourtAvailabilityModel(
      courtId: (json[_courtIdKey] as num).toInt(),
      courtName: json[_nameKey] as String,
      openingTime:
          CourtModel.clockTimeFromJson(json[_openingTimeKey] as String),
      closingTime:
          CourtModel.clockTimeFromJson(json[_closingTimeKey] as String),
      occupiedSlots: [
        for (final slot in json[_occupiedSlotsKey] as List<dynamic>)
          _slotFromJson(slot as Map<String, dynamic>),
      ],
    );
  }

  static OccupiedSlot _slotFromJson(Map<String, dynamic> json) => OccupiedSlot(
        CourtModel.clockTimeFromJson(json[_startTimeKey] as String),
        CourtModel.clockTimeFromJson(json[_endTimeKey] as String),
      );
}
