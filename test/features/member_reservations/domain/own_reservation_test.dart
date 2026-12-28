import 'package:club_management_app/features/courts/domain/entities/clock_time.dart';
import 'package:club_management_app/features/member_reservations/domain/entities/own_reservation.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final before = DateTime(2026, 12, 30, 17, 59);
  final start = DateTime(2026, 12, 30, 18);

  OwnReservation reservation(
    OwnReservationStatus status, {
    bool isRecurring = false,
  }) =>
      OwnReservation(
        id: 20,
        courtId: 3,
        courtName: 'Cancha de Pádel 1',
        isRecurring: isRecurring,
        date: DateTime(2026, 12, 30),
        startTime: const ClockTime(18, 0),
        endTime: const ClockTime(19, 0),
        status: status,
      );

  test('only pending and confirmed ones can be cancelled', () {
    final cancellable = OwnReservationStatus.values
        .where((status) => reservation(status).canBeCancelledAt(before));

    expect(cancellable, [
      OwnReservationStatus.pending,
      OwnReservationStatus.confirmed,
    ]);
  });

  test('one that is starting can no longer be cancelled', () {
    final confirmed = reservation(OwnReservationStatus.confirmed);

    expect(confirmed.canBeCancelledAt(start), isFalse);
  });

  test('only a confirmed one that has not started is upcoming', () {
    final upcoming = OwnReservationStatus.values
        .where((status) => reservation(status).isUpcomingAt(before));

    expect(upcoming, [OwnReservationStatus.confirmed]);
    expect(
      reservation(OwnReservationStatus.confirmed).isUpcomingAt(start),
      isFalse,
    );
  });

  test('an upcoming date of a fixed slot is cancelled by the club', () {
    final recurring = reservation(
      OwnReservationStatus.confirmed,
      isRecurring: true,
    );

    expect(recurring.canBeCancelledAt(before), isFalse);
    expect(recurring.onlyTheClubCanCancelAt(before), isTrue);
    expect(recurring.onlyTheClubCanCancelAt(start), isFalse);
  });
}
