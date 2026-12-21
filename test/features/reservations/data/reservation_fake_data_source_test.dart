import 'package:club_management_app/core/errors/exceptions.dart';
import 'package:club_management_app/features/courts/domain/entities/clock_time.dart';
import 'package:club_management_app/features/reservations/data/datasources/reservation_fake_data_source.dart';
import 'package:club_management_app/features/reservations/domain/entities/reservation_draft.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final now = DateTime(2026, 11, 9, 10);
  final tomorrow = DateTime(2026, 11, 10);
  late ReservationFakeDataSource source;

  setUp(() {
    source = ReservationFakeDataSource(
      latency: Duration.zero,
      clock: () => now,
    );
  });

  test('cancelling twice is a conflict, like the API', () async {
    await source.cancelReservation(
      ReservationFakeDataSource.seededReservationId,
    );

    expect(
      () => source.cancelReservation(
        ReservationFakeDataSource.seededReservationId,
      ),
      throwsA(isA<ConflictException>()),
    );
  });

  test('an overlapping reservation of the same court is a conflict', () {
    expect(
      () => source.createReservation(
        ReservationDraft(
          courtId: ReservationFakeDataSource.seededCourtId,
          memberId: 1,
          date: tomorrow,
          startTime: const ClockTime(19, 30),
          endTime: const ClockTime(20, 30),
        ),
      ),
      throwsA(isA<ConflictException>()),
    );
  });

  test('lists only the reservations of the requested day', () async {
    expect(await source.fetchReservations(tomorrow), hasLength(1));
    expect(await source.fetchReservations(DateTime(2026, 11, 9)), isEmpty);
  });

  test('deactivating the court cancels its upcoming reservations', () async {
    source.cancelUpcomingOf(ReservationFakeDataSource.seededCourtId);

    expect(await source.fetchReservations(tomorrow), isEmpty);
  });

  group('requests waiting for approval', () {
    final inThreeDays = DateTime(2026, 11, 12);
    const pendingId = ReservationFakeDataSource.seededPendingId;

    test('are listed apart from the confirmed reservations', () async {
      final pending = await source.fetchPendingReservations();

      expect(
        [for (final reservation in pending) reservation.id],
        [pendingId, ReservationFakeDataSource.seededOverduePendingId],
      );
      expect(await source.fetchReservations(inThreeDays), isEmpty);
    });

    test('approving moves the request to the agenda', () async {
      await source.approveReservation(pendingId);

      expect(
        [for (final each in await source.fetchPendingReservations()) each.id],
        isNot(contains(pendingId)),
      );
      expect(
        [
          for (final each in await source.fetchReservations(inThreeDays))
            each.id
        ],
        contains(pendingId),
      );
    });

    test('approving a request over a taken slot is a conflict', () async {
      await source.createReservation(
        ReservationDraft(
          courtId: 1,
          memberId: 3,
          date: inThreeDays,
          startTime: const ClockTime(10, 30),
          endTime: const ClockTime(11, 30),
        ),
      );

      await expectLater(
        source.approveReservation(pendingId),
        throwsA(isA<ConflictException>()),
      );
      expect(await source.fetchPendingReservations(), hasLength(2));
    });

    test('rejecting drops the request without touching the agenda', () async {
      await source.rejectReservation(pendingId);

      expect(await source.fetchPendingReservations(), hasLength(1));
      expect(await source.fetchReservations(inThreeDays), isEmpty);
    });

    test('answering a request twice is a conflict, like the API', () async {
      await source.rejectReservation(pendingId);

      await expectLater(
        source.rejectReservation(pendingId),
        throwsA(isA<ConflictException>()),
      );
      await expectLater(
        source.approveReservation(pendingId),
        throwsA(isA<ConflictException>()),
      );
    });
  });
}
