import 'package:equatable/equatable.dart';

import '../../../courts/domain/entities/clock_time.dart';
import 'own_reservation.dart';

class OwnReservationRequest extends Equatable {
  final int courtId;
  final DateTime date;
  final ClockTime startTime;
  final ClockTime endTime;

  const OwnReservationRequest({
    required this.courtId,
    required this.date,
    required this.startTime,
    required this.endTime,
  });

  static const int maxDaysAhead = 30;

  static DateTime lastDayFrom(DateTime today) =>
      DateTime(today.year, today.month, today.day + maxDaysAhead);

  bool isAlreadyIn(List<OwnReservation> reservations) =>
      reservations.any(_describes);

  bool _describes(OwnReservation reservation) =>
      _isActive(reservation.status) &&
      reservation.courtId == courtId &&
      _sameDay(reservation.date, date) &&
      reservation.startTime == startTime &&
      reservation.endTime == endTime;

  static bool _isActive(OwnReservationStatus status) =>
      status == OwnReservationStatus.pending ||
      status == OwnReservationStatus.confirmed;

  static bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  @override
  List<Object?> get props => [courtId, date, startTime, endTime];
}
