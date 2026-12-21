import 'package:club_management_app/features/courts/domain/entities/clock_time.dart';
import 'package:club_management_app/features/courts/domain/entities/court.dart';
import 'package:club_management_app/features/reservations/domain/entities/reservation.dart';
import 'package:club_management_app/features/reservations/domain/entities/upcoming_reservations.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final request = UpcomingReservation(
    reservation: Reservation(
      id: 1,
      courtId: 1,
      memberId: 1,
      date: DateTime(2026, 11, 14),
      startTime: const ClockTime(10, 0),
      endTime: const ClockTime(11, 0),
    ),
    court: const Court(
      id: 1,
      name: 'Cancha de Pádel 1',
      openingTime: ClockTime(8, 0),
      closingTime: ClockTime(23, 0),
      isActive: true,
    ),
  );

  test('a reservation later today has not started', () {
    expect(request.hasStartedAt(DateTime(2026, 11, 14, 9, 59)), isFalse);
  });

  test('a reservation starting right now has not started, like the API', () {
    expect(request.hasStartedAt(DateTime(2026, 11, 14, 10)), isFalse);
  });

  test('a reservation whose start already passed has started', () {
    expect(request.hasStartedAt(DateTime(2026, 11, 14, 10, 1)), isTrue);
    expect(request.hasStartedAt(DateTime(2026, 11, 15, 8)), isTrue);
  });
}
