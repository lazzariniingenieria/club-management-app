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
  final now = DateTime(2026, 11, 14, 12);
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
      clock: () => now,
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

  test('reports a club that does not load, instead of saying there are none',
      () async {
    when(loadClub.call).thenAnswer((_) async => const Left(NetworkFailure()));
    final cubit = build();

    await cubit.load();

    expect(
      cubit.state,
      const PendingReservationsFailure(isOffline: true, clubFailed: true),
    );
    verifyNever(() => loadPending(knownMembers: any(named: 'knownMembers')));
    await cubit.close();
  });

  test('shows the pending requests', () async {
    clubWithCourts(enabled: true);
    final pending = pendingOf([2, 3], roster: roster);
    answerWith((_) => pending);
    final cubit = build();

    await cubit.load();

    expect(cubit.state, PendingReservationsReady(pending, now));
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

    expect(cubit.state, PendingReservationsReady(pendingOf([2]), now));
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

  test('approving says so when it goes through', () async {
    when(() => approve(5)).thenAnswer((_) async => const Right(null));
    final cubit = build();

    expect(await cubit.approve(5), RequestDecision.approved);
    await cubit.close();
  });

  test('approving a slot taken or a request already answered says so',
      () async {
    when(() => approve(5))
        .thenAnswer((_) async => const Left(ConflictFailure()));
    final cubit = build();

    expect(await cubit.approve(5), RequestDecision.slotUnavailable);
    await cubit.close();
  });

  test('a request the API no longer approves is reloaded to show it started',
      () async {
    clubWithCourts(enabled: true);
    answerWith((_) => pendingOf([5]));
    when(() => approve(5))
        .thenAnswer((_) async => const Left(ValidationFailure('started')));
    final cubit = build();

    expect(await cubit.approve(5), RequestDecision.notApprovable);
    verify(() => loadPending(knownMembers: any(named: 'knownMembers')))
        .called(1);
    expect(cubit.state, PendingReservationsReady(pendingOf([5]), now));
    await cubit.close();
  });

  test('approving without connection says so', () async {
    when(() => approve(5))
        .thenAnswer((_) async => const Left(NetworkFailure()));
    final cubit = build();

    expect(await cubit.approve(5), RequestDecision.offline);
    await cubit.close();
  });

  test('rejecting says so when it goes through', () async {
    when(() => reject(5)).thenAnswer((_) async => const Right(null));
    final cubit = build();

    expect(await cubit.reject(5), RequestDecision.rejected);
    await cubit.close();
  });

  test('rejecting a request already answered is not an error', () async {
    when(() => reject(5))
        .thenAnswer((_) async => const Left(ConflictFailure()));
    final cubit = build();

    expect(await cubit.reject(5), RequestDecision.alreadyResolved);
    await cubit.close();
  });

  test('rejecting without connection or with a server error says which',
      () async {
    when(() => reject(5)).thenAnswer((_) async => const Left(NetworkFailure()));
    when(() => reject(6)).thenAnswer((_) async => const Left(ServerFailure()));
    final cubit = build();

    expect(await cubit.reject(5), RequestDecision.offline);
    expect(await cubit.reject(6), RequestDecision.failed);
    await cubit.close();
  });
}
