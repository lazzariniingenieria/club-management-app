import 'package:equatable/equatable.dart';

import '../../../courts/domain/entities/clock_time.dart';

class OccupiedSlot extends Equatable {
  final ClockTime startTime;
  final ClockTime endTime;

  const OccupiedSlot(this.startTime, this.endTime);

  bool overlaps(ClockTime start, ClockTime end) =>
      end.isAfter(startTime) && endTime.isAfter(start);

  @override
  List<Object?> get props => [startTime, endTime];
}

class CourtAvailability extends Equatable {
  final int courtId;
  final String courtName;
  final ClockTime openingTime;
  final ClockTime closingTime;
  final List<OccupiedSlot> occupiedSlots;

  const CourtAvailability({
    required this.courtId,
    required this.courtName,
    required this.openingTime,
    required this.closingTime,
    required this.occupiedSlots,
  });

  bool isOccupied(ClockTime start, ClockTime end) =>
      occupiedSlots.any((slot) => slot.overlaps(start, end));

  @override
  List<Object?> get props => [
        courtId,
        courtName,
        openingTime,
        closingTime,
        occupiedSlots,
      ];
}
