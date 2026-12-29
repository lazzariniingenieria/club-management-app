import 'dart:async';

import 'package:club_management_app/core/errors/failures.dart';
import 'package:club_management_app/features/club/domain/entities/club.dart';
import 'package:club_management_app/features/club/domain/usecases/load_club_use_case.dart';
import 'package:club_management_app/features/courts/domain/entities/clock_time.dart';
import 'package:club_management_app/features/member_reservations/domain/entities/own_reservation.dart';
import 'package:club_management_app/features/member_reservations/domain/usecases/cancel_own_reservation_use_case.dart';
import 'package:club_management_app/features/member_reservations/domain/usecases/load_own_reservations_use_case.dart';
import 'package:club_management_app/features/member_reservations/domain/usecases/watch_own_reservation_changes_use_case.dart';
import 'package:club_management_app/features/member_reservations/presentation/cubit/own_reservations_cubit.dart';
import 'package:club_management_app/features/member_reservations/presentation/cubit/own_reservations_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

class MockLoadClubUseCase extends Mock implements LoadClubUseCase {}

class MockLoadOwnReservationsUseCase extends Mock
    implements LoadOwnReservationsUseCase {}

class MockCancelOwnReservationUseCase extends Mock
    implements CancelOwnReservationUseCase {}

class MockWatchOwnReservationChangesUseCase extends Mock
    implements WatchOwnReservationChangesUseCase {}

void main() {
  final now = DateTime(2026, 12, 6, 10);
  final reservation = OwnReservation(
    id: 20,
    courtId: 3,
    courtName: 'Cancha de Pádel 1',
    date: DateTime(2026, 12, 9),
    startTime: const ClockTime(18, 0),
    endTime: const ClockTime(19, 0),
    status: OwnReservationStatus.pending,
  );
  late MockLoadClubUseCase loadClub;
  late MockLoadOwnReservationsUseCase loadOwnReservations;
  late MockWatchOwnReservationChangesUseCase watchChanges;
  late StreamController<void> changes;
  late MockCancelOwnReservationUseCase cancelReservation;

  OwnReservationsCubit build() => OwnReservationsCubit(
        loadClub: loadClub,
        loadOwnReservations: loadOwnReservations,
        cancelReservation: cancelReservation,
        watchChanges: watchChanges,
        clock: () => now,
      );

  void clubWithCourts({required bool enabled}) {
    when(loadClub.call).thenAnswer(
      (_) async => Right(Club(id: 1, name: 'Club 1', courtsEnabled: enabled)),
    );
  }

  setUp(() {
    loadClub = MockLoadClubUseCase();
    loadOwnReservations = MockLoadOwnReservationsUseCase();
    cancelReservation = MockCancelOwnReservationUseCase();
    watchChanges = MockWatchOwnReservationChangesUseCase();
    changes = StreamController<void>.broadcast();
    when(watchChanges.call).thenAnswer((_) => changes.stream);
  });

  tearDown(() => changes.close());

  test('a change of the own reservations reloads the list', () async {
    clubWithCourts(enabled: true);
    when(loadOwnReservations.call)
        .thenAnswer((_) async => Right([reservation]));
    final cubit = build();

    changes.add(null);
    await pumpEventQueue();

    expect(cubit.state, OwnReservationsReady([reservation], now: now));
    await cubit.close();
  });

  test('cancelling reports the failure, if any', () async {
    final cubit = build();
    when(() => cancelReservation(20)).thenAnswer((_) async => const Right(null));
    expect(await cubit.cancel(20), isNull);

    when(() => cancelReservation(20))
        .thenAnswer((_) async => const Left(NetworkFailure()));
    expect(await cubit.cancel(20), isA<NetworkFailure>());
    await cubit.close();
  });

  test('lists the own reservations', () async {
    clubWithCourts(enabled: true);
    when(loadOwnReservations.call)
        .thenAnswer((_) async => Right([reservation]));
    final cubit = build();

    await cubit.load();

    expect(cubit.state, OwnReservationsReady([reservation], now: now));
    await cubit.close();
  });

  test('says so when the club has no courts, without asking for them',
      () async {
    clubWithCourts(enabled: false);
    final cubit = build();

    await cubit.load();

    expect(cubit.state, const OwnReservationsWithoutCourts());
    verifyNever(loadOwnReservations.call);
    await cubit.close();
  });

  test('reports a failure to load the club', () async {
    when(loadClub.call)
        .thenAnswer((_) async => const Left(NetworkFailure()));
    final cubit = build();

    await cubit.load();

    expect(cubit.state, const OwnReservationsFailure(isOffline: true));
    await cubit.close();
  });

  test('reports a failure to load the reservations', () async {
    clubWithCourts(enabled: true);
    when(loadOwnReservations.call)
        .thenAnswer((_) async => const Left(ServerFailure()));
    final cubit = build();

    await cubit.load();

    expect(cubit.state, const OwnReservationsFailure(isOffline: false));
    await cubit.close();
  });

  test('refreshing keeps the list on screen while it reloads', () async {
    clubWithCourts(enabled: true);
    when(loadOwnReservations.call)
        .thenAnswer((_) async => Right([reservation]));
    final cubit = build();
    await cubit.load();
    final states = <OwnReservationsState>[];
    final subscription = cubit.stream.listen(states.add);

    await cubit.load();

    expect(states.whereType<OwnReservationsLoading>(), isEmpty);
    await subscription.cancel();
    await cubit.close();
  });
}
