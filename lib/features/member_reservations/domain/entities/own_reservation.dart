import 'package:equatable/equatable.dart';

import '../../../courts/domain/entities/clock_time.dart';
import '../../../courts/domain/entities/court_block_draft.dart';

enum OwnReservationStatus { pending, confirmed, rejected, cancelled }

class OwnReservation extends Equatable {
  final int id;
  final int courtId;
  final String courtName;
  final bool isRecurring;
  final DateTime date;
  final ClockTime startTime;
  final ClockTime endTime;
  final OwnReservationStatus status;

  const OwnReservation({
    required this.id,
    required this.courtId,
    required this.courtName,
    required this.date,
    required this.startTime,
    required this.endTime,
    required this.status,
    this.isRecurring = false,
  });

  DateTime get startsAt => CourtBlockDraft.at(date, startTime);

  bool isUnansweredAt(DateTime now) =>
      status == OwnReservationStatus.pending && !startsAt.isAfter(now);

  bool isUpcomingAt(DateTime now) =>
      status == OwnReservationStatus.confirmed && startsAt.isAfter(now);

  bool canBeCancelledAt(DateTime now) =>
      !isRecurring && _isActive && startsAt.isAfter(now);

  bool onlyTheClubCanCancelAt(DateTime now) =>
      isRecurring && _isActive && startsAt.isAfter(now);

  bool get _isActive =>
      status == OwnReservationStatus.pending ||
      status == OwnReservationStatus.confirmed;

  @override
  List<Object?> get props => [
        id,
        courtId,
        courtName,
        isRecurring,
        date,
        startTime,
        endTime,
        status,
      ];
}
