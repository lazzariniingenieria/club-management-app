import 'dart:async';

import 'package:club_management_app/core/errors/failures.dart';
import 'package:club_management_app/features/member_reservations/domain/entities/request_day.dart';
import 'package:club_management_app/features/member_reservations/domain/usecases/load_request_day_use_case.dart';
import 'package:club_management_app/features/member_reservations/domain/usecases/watch_own_reservation_changes_use_case.dart';
import 'package:club_management_app/features/member_reservations/presentation/cubit/request_day_cubit.dart';
import 'package:club_management_app/features/member_reservations/presentation/cubit/request_day_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

class MockLoadRequestDayUseCase extends Mock implements LoadRequestDayUseCase {}

class MockWatchOwnReservationChangesUseCase extends Mock
    implements WatchOwnReservationChangesUseCase {}

void main() {
  final now = DateTime(2026, 12, 28, 10);
  final today = DateTime(2026, 12, 28);
  final tomorrow = DateTime(2026, 12, 29);
  late MockLoadRequestDayUseCase loadRequestDay;
  late StreamController<void> changes;
  late RequestDayCubit cubit;

  RequestDay emptyDay(DateTime day) =>
      RequestDay(day: day, courts: const [], ownReservations: const []);

  void answer(DateTime day, FutureOr<Either<Failure, RequestDay>> result) {
    when(() => loadRequestDay(day)).thenAnswer((_) async => result);
  }

  setUp(() {
    loadRequestDay = MockLoadRequestDayUseCase();
    changes = StreamController<void>.broadcast();
    final watchChanges = MockWatchOwnReservationChangesUseCase();
    when(watchChanges.call).thenAnswer((_) => changes.stream);
    cubit = RequestDayCubit(
      loadRequestDay: loadRequestDay,
      watchChanges: watchChanges,
      clock: () => now,
    );
  });

  tearDown(() async {
    await cubit.close();
    await changes.close();
  });

  test('loads the chosen day', () async {
    answer(today, Right(emptyDay(today)));

    await cubit.showDay(now);

    expect(cubit.state, RequestDayReady(emptyDay(today), now: now));
  });

  test('a late answer of the previous day is discarded', () async {
    final late = Completer<Either<Failure, RequestDay>>();
    answer(today, late.future);
    answer(tomorrow, Right(emptyDay(tomorrow)));

    final first = cubit.showDay(today);
    await cubit.showDay(tomorrow);
    late.complete(Right(emptyDay(today)));
    await first;

    expect(cubit.state, RequestDayReady(emptyDay(tomorrow), now: now));
  });

  test('a failure tells whether it is the connection, and is retried',
      () async {
    answer(today, const Left(NetworkFailure()));
    await cubit.showDay(today);
    expect(cubit.state, const RequestDayFailure(isOffline: true));

    answer(today, const Left(ServerFailure()));
    await cubit.retry();
    expect(cubit.state, const RequestDayFailure(isOffline: false));
  });

  test('a change of the own reservations reloads the day without a skeleton',
      () async {
    answer(today, Right(emptyDay(today)));
    await cubit.showDay(today);
    final states = <RequestDayState>[];
    final subscription = cubit.stream.listen(states.add);

    changes.add(null);
    await pumpEventQueue();

    verify(() => loadRequestDay(today)).called(2);
    expect(states.whereType<RequestDayLoading>(), isEmpty);
    await subscription.cancel();
  });
}
