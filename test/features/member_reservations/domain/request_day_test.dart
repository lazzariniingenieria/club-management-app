import 'package:club_management_app/features/courts/domain/entities/clock_time.dart';
import 'package:club_management_app/features/member_reservations/domain/entities/court_availability.dart';
import 'package:club_management_app/features/member_reservations/domain/entities/own_reservation.dart';
import 'package:club_management_app/features/member_reservations/domain/entities/own_reservation_request.dart';
import 'package:club_management_app/features/member_reservations/domain/entities/request_day.dart';
import 'package:club_management_app/features/reservations/domain/entities/start_option.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final day = DateTime(2026, 12, 30);
  final dayBefore = DateTime(2026, 12, 29, 12);

  CourtAvailability court({
    ClockTime opening = const ClockTime(8, 0),
    ClockTime closing = const ClockTime(12, 0),
    List<OccupiedSlot> occupied = const [],
  }) =>
      CourtAvailability(
        courtId: 3,
        courtName: 'Cancha de Pádel 1',
        openingTime: opening,
        closingTime: closing,
        occupiedSlots: occupied,
      );

  OwnReservation own(OwnReservationStatus status, {int courtId = 3}) =>
      OwnReservation(
        id: 20,
        courtId: courtId,
        courtName: 'Cancha',
        date: day,
        startTime: const ClockTime(9, 0),
        endTime: const ClockTime(10, 0),
        status: status,
      );

  Map<ClockTime, SlotUnavailability?> optionsOf(
    CourtAvailability court, {
    List<OwnReservation> reservations = const [],
    int durationMinutes = 60,
    DateTime? now,
  }) {
    final requestDay = RequestDay(
      day: day,
      courts: [court],
      ownReservations: reservations,
    );
    final options = requestDay.startOptions(
      court,
      durationMinutes: durationMinutes,
      now: now ?? dayBefore,
    );

    return {
      for (final option in options) option.start: option.unavailability,
    };
  }

  test('offers a start every half hour that ends before closing', () {
    final options = optionsOf(court(), durationMinutes: 120);

    expect(options.keys, const [
      ClockTime(8, 0),
      ClockTime(8, 30),
      ClockTime(9, 0),
      ClockTime(9, 30),
      ClockTime(10, 0),
    ]);
    expect(options.values, everyElement(isNull));
  });

  test('a court that opens off the half hour starts on the next one', () {
    final options = optionsOf(court(opening: const ClockTime(8, 15)));

    expect(options.keys.first, const ClockTime(8, 30));
  });

  test(
      'a start that overlaps an occupied slot is taken, a consecutive one is '
      'free', () {
    final options = optionsOf(
      court(
        occupied: const [OccupiedSlot(ClockTime(9, 0), ClockTime(10, 0))],
      ),
    );

    expect(options[const ClockTime(8, 0)], isNull);
    expect(options[const ClockTime(8, 30)], SlotUnavailability.reserved);
    expect(options[const ClockTime(9, 30)], SlotUnavailability.reserved);
    expect(options[const ClockTime(10, 0)], isNull);
  });

  test('a start that already passed is not offered', () {
    final options = optionsOf(court(), now: DateTime(2026, 12, 30, 9, 10));

    expect(options[const ClockTime(9, 0)], SlotUnavailability.past);
    expect(options[const ClockTime(9, 30)], isNull);
  });

  test('the same pending request cannot be asked for twice', () {
    final options = optionsOf(
      court(),
      reservations: [own(OwnReservationStatus.pending)],
    );

    expect(options[const ClockTime(9, 0)], SlotUnavailability.requested);
    expect(options[const ClockTime(9, 30)], isNull);
  });

  test('a rejected or cancelled one, or one of another court, can be asked for',
      () {
    final options = optionsOf(
      court(),
      reservations: [
        own(OwnReservationStatus.rejected),
        own(OwnReservationStatus.cancelled),
        own(OwnReservationStatus.pending, courtId: 4),
      ],
    );

    expect(options[const ClockTime(9, 0)], isNull);
  });

  test('requests reach up to thirty days ahead', () {
    expect(
      OwnReservationRequest.lastDayFrom(DateTime(2026, 12, 28)),
      DateTime(2027, 1, 27),
    );
  });
}
