import 'package:club_management_app/core/errors/failures.dart';
import 'package:club_management_app/features/member_payments/domain/entities/own_payments.dart';
import 'package:club_management_app/features/member_payments/domain/usecases/load_own_payments_use_case.dart';
import 'package:club_management_app/features/member_payments/presentation/cubit/own_payments_cubit.dart';
import 'package:club_management_app/features/member_payments/presentation/cubit/own_payments_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

class _MockLoadOwnPayments extends Mock implements LoadOwnPaymentsUseCase {}

void main() {
  final today = DateTime(2026, 12, 10);
  const ownPayments = OwnPayments(
    lastPaidMonth: null,
    daysOverdue: 0,
    payments: [],
  );
  late _MockLoadOwnPayments loadOwnPayments;
  late OwnPaymentsCubit cubit;

  setUp(() {
    loadOwnPayments = _MockLoadOwnPayments();
    cubit = OwnPaymentsCubit(
      loadOwnPayments: loadOwnPayments,
      clock: () => today,
    );
  });

  tearDown(() => cubit.close());

  test('shows the own payments with the day they were read', () async {
    when(() => loadOwnPayments()).thenAnswer((_) async => const Right(ownPayments));

    await cubit.load();

    expect(cubit.state, OwnPaymentsReady(ownPayments, today: today));
  });

  test('tells a missing connection apart from a server error', () async {
    when(() => loadOwnPayments())
        .thenAnswer((_) async => const Left(NetworkFailure('offline')));
    await cubit.load();
    expect(cubit.state, const OwnPaymentsFailure(isOffline: true));

    when(() => loadOwnPayments())
        .thenAnswer((_) async => const Left(ServerFailure('boom')));
    await cubit.load();
    expect(cubit.state, const OwnPaymentsFailure(isOffline: false));
  });

  test('a refresh keeps the payments on screen while it loads', () async {
    when(() => loadOwnPayments()).thenAnswer((_) async => const Right(ownPayments));
    await cubit.load();
    final states = <OwnPaymentsState>[];
    final subscription = cubit.stream.listen(states.add);

    await cubit.load();
    await subscription.cancel();

    expect(states.whereType<OwnPaymentsLoading>(), isEmpty);
  });
}
