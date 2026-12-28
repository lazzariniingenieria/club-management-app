import 'package:equatable/equatable.dart';

import '../../../courts/domain/entities/clock_time.dart';
import '../../../courts/domain/entities/court_block_draft.dart';
import '../../../reservations/domain/entities/start_option.dart';
import 'court_availability.dart';
import 'own_reservation.dart';
import 'own_reservation_request.dart';

class RequestDay extends Equatable {
  final DateTime day;
  final List<CourtAvailability> courts;
  final List<OwnReservation> ownReservations;

  const RequestDay({
    required this.day,
    required this.courts,
    required this.ownReservations,
  });

  CourtAvailability? courtOf(int? courtId) {
    for (final court in courts) {
      if (court.courtId == courtId) return court;
    }

    return null;
  }

  List<StartOption> startOptions(
    CourtAvailability court, {
    required int durationMinutes,
    required DateTime now,
  }) {
    final closing = court.closingTime.minutesOfDay;

    return [
      for (var minutes = _firstStartOnTheGrid(court.openingTime);
          minutes + durationMinutes <= closing;
          minutes += SlotRules.stepMinutes)
        _optionAt(court, SlotRules.clockTime(minutes), durationMinutes, now),
    ];
  }

  StartOption _optionAt(
    CourtAvailability court,
    ClockTime start,
    int durationMinutes,
    DateTime now,
  ) {
    final request = OwnReservationRequest(
      courtId: court.courtId,
      date: day,
      startTime: start,
      endTime: SlotRules.endFor(start, durationMinutes),
    );

    return StartOption(start, unavailability: _why(court, request, now));
  }

  SlotUnavailability? _why(
    CourtAvailability court,
    OwnReservationRequest request,
    DateTime now,
  ) {
    if (CourtBlockDraft.at(day, request.startTime).isBefore(now)) {
      return SlotUnavailability.past;
    }
    if (court.isOccupied(request.startTime, request.endTime)) {
      return SlotUnavailability.reserved;
    }

    return request.isAlreadyIn(ownReservations)
        ? SlotUnavailability.requested
        : null;
  }

  static int _firstStartOnTheGrid(ClockTime opening) =>
      (opening.minutesOfDay / SlotRules.stepMinutes).ceil() *
      SlotRules.stepMinutes;

  @override
  List<Object?> get props => [day, courts, ownReservations];
}
