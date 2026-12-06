import 'dart:async';

import 'package:club_management_app/core/errors/failures.dart';
import 'package:club_management_app/features/club/domain/entities/club.dart';
import 'package:club_management_app/features/club/domain/usecases/load_club_use_case.dart';
import 'package:club_management_app/features/courts/domain/entities/clock_time.dart';
import 'package:club_management_app/features/courts/domain/entities/court.dart';
import 'package:club_management_app/features/members/domain/entities/member.dart';
import 'package:club_management_app/features/members/domain/usecases/watch_roster_changes_use_case.dart';
import 'package:club_management_app/features/reservations/domain/entities/reservation.dart';
import 'package:club_management_app/features/reservations/domain/entities/upcoming_reservations.dart';
import 'package:club_management_app/features/reservations/domain/usecases/approve_reservation_use_case.dart';
import 'package:club_management_app/features/reservations/domain/usecases/load_pending_reservations_use_case.dart';
import 'package:club_management_app/features/reservations/domain/usecases/reject_reservation_use_case.dart';
import 'package:club_management_app/features/reservations/domain/usecases/watch_reservation_changes_use_case.dart';
import 'package:club_management_app/features/reservations/presentation/cubit/pending_reservations_cubit.dart';
import 'package:club_management_app/features/reservations/presentation/cubit/pending_reservations_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

class MockLoadClubUseCase extends Mock implements LoadClubUseCase {}

class MockLoadPendingReservationsUseCase extends Mock
    implements LoadPendingReservationsUseCase {}

class MockApproveReservationUseCase extends Mock
    implements ApproveReservationUseCase {}

class MockRejectReservationUseCase extends Mock
    implements RejectReservationUseCase {}

class MockWatchReservationChangesUseCase extends Mock
    implements WatchReservationChangesUseCase {}

class MockWatchRosterChangesUseCase extends Mock
    implements WatchRosterChangesUseCase {}

void main() {
  const court = Court(
    id: 1,
    name: 'Cancha de Pádel 1',
    openingTime: ClockTime(8, 0),
    closingTime: ClockTime(23, 0),
    isActive: true,
  );
  const roster = [
    Member(
      id: 1,
      firstName: 'Marcos',
      lastName: 'Gómez',
      dni: '30111222',
      status: MemberStatus.active,
      daysOverdue: 0,
    ),
  ];
  late MockLoadClubUseCase loadClub;
  late MockLoadPendingReservationsUseCase loadPending;
  late MockApproveReservationUseCase approve;
  late MockRejectReservationUseCase reject;
  late StreamController<void> changes;
  late StreamController<void> rosterChanges;

  Club club({required bool courtsEnabled}) =>
      Club(id: 1, name: 'Club 1', courtsEnabled: courtsEnabled);

  UpcomingReservations pendingOf(List<int> ids, {List<Member>? roster}) =>
      UpcomingReservations(
        items: [
          for (final id in ids)
            UpcomingReservation(
              reservation: Reservation(
                id: id,
                courtId: 1,
                memberId: 1,
                date: DateTime(2026, 11, 14),
                startTime: const ClockTime(18, 0),
                endTime: const ClockTime(19, 0),
              ),
              court: court,
            ),
        ],
        roster: roster,
      );

  void answerWith(UpcomingReservations Function(List<Member>?) answer) {
    when(() => loadPending(knownMembers: any(named: 'knownMembers')))
        .thenAnswer(
      (invocation) async => Right(
        answer(invocation.namedArguments[#knownMembers] as List<Member>?),
      ),
    );
  }

  PendingReservationsCubit build() {
    final watch = MockWatchReservationChangesUseCase();
    when(watch.call).thenAnswer((_) => changes.stream);
    final watchRoster = MockWatchRosterChangesUseCase();
    when(watchRoster.call).thenAnswer((_) => rosterChanges.stream);

    return PendingReservationsCubit(
      loadClub: loadClub,
      loadPending: loadPending,
      approveReservation: approve,
      rejectReservation: reject,
      watchReservations: watch,
      watchRoster: watchRoster,
    );
  }

  void clubWithCourts({required bool enabled}) {
    when(loadClub.call)
        .thenAnswer((_) async => Right(club(courtsEnabled: enabled)));
  }

  setUp(() {
    loadClub = MockLoadClubUseCase();
    loadPending = MockLoadPendingReservationsUseCase();
    approve = MockApproveReservationUseCase();
    reject = MockRejectReservationUseCase();
    changes = StreamController<void>.broadcast();
    rosterChanges = StreamController<void>.broadcast();
  });

  tearDown(() async {
    await changes.close();
    await rosterChanges.close();
  });

  test('stays hidden when the club has no courts', () async {
    clubWithCourts(enabled: false);
    final cubit = build();

    await cubit.load();

    expect(cubit.state, const PendingReservationsHidden());
    verifyNever(() => loadPending(knownMembers: any(named: 'knownMembers')));
    await cubit.close();
  });

  test('shows the pending requests', () async {
    clubWithCourts(enabled: true);
    final pending = pendingOf([2, 3], roster: roster);
    answerWith((_) => pending);
    final cubit = build();

    await cubit.load();

    expect(cubit.state, PendingReservationsReady(pending));
    await cubit.close();
  });

  test('reports a failure to load the requests', () async {
    clubWithCourts(enabled: true);
    when(() => loadPending(knownMembers: any(named: 'knownMembers')))
        .thenAnswer((_) async => const Left(NetworkFailure()));
    final cubit = build();

    await cubit.load();

    expect(cubit.state, const PendingReservationsFailure(isOffline: true));
    await cubit.close();
  });

  test('reloads when a reservation changes', () async {
    clubWithCourts(enabled: true);
    var calls = 0;
    answerWith((_) => pendingOf(calls++ == 0 ? [1, 2] : [2]));
    final cubit = build();
    await cubit.load();

    changes.add(null);
    await Future<void>.delayed(Duration.zero);
    await Future<void>.delayed(Duration.zero);

    expect(cubit.state, PendingReservationsReady(pendingOf([2])));
    await cubit.close();
  });

  test('reuses the roster between reloads, rereads it on refresh', () async {
    clubWithCourts(enabled: true);
    final asked = <List<Member>?>[];
    answerWith((known) {
      asked.add(known);
      return pendingOf([1], roster: known ?? roster);
    });
    final cubit = build();

    await cubit.load();
    await cubit.load();
    await cubit.refresh();

    expect(asked, [null, roster, null]);
    await cubit.close();
  });

  test('approving returns nothing when it goes through', () async {
    when(() => approve(5)).thenAnswer((_) async => const Right(null));
    final cubit = build();

    expect(await cubit.approve(5), isNull);
    await cubit.close();
  });

  test('approving returns the failure when the court was taken', () async {
    when(() => approve(5))
        .thenAnswer((_) async => const Left(ConflictFailure()));
    final cubit = build();

    expect(await cubit.approve(5), isA<ConflictFailure>());
    await cubit.close();
  });

  test('rejecting returns nothing when it goes through', () async {
    when(() => reject(5)).thenAnswer((_) async => const Right(null));
    final cubit = build();

    expect(await cubit.reject(5), isNull);
    await cubit.close();
  });

  test('rejecting returns the failure when it cannot be done', () async {
    when(() => reject(5)).thenAnswer((_) async => const Left(NetworkFailure()));
    final cubit = build();

    expect(await cubit.reject(5), isA<NetworkFailure>());
    await cubit.close();
  });
}
