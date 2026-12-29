import 'package:club_management_app/core/errors/failures.dart';
import 'package:club_management_app/features/courts/domain/entities/clock_time.dart';
import 'package:club_management_app/features/member_reservations/domain/entities/own_reservation.dart';
import 'package:club_management_app/features/member_reservations/domain/repositories/own_reservations_repository.dart';
import 'package:club_management_app/features/member_reservations/domain/usecases/cancel_own_reservation_use_case.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

class MockOwnReservationsRepository extends Mock
    implements OwnReservationsRepository {}

void main() {
  late MockOwnReservationsRepository repository;

  Future<Either<Failure, void>> cancelWith(
    Either<Failure, void> answer, {
    OwnReservationStatus listedAs = OwnReservationStatus.confirmed,
  }) {
    when(() => repository.cancelReservation(20))
        .thenAnswer((_) async => answer);
    when(repository.loadOwnReservations).thenAnswer(
      (_) async => Right([
        OwnReservation(
          id: 20,
          courtId: 3,
          courtName: 'Cancha de Pádel 1',
          date: DateTime(2026, 12, 30),
          startTime: const ClockTime(18, 0),
          endTime: const ClockTime(19, 0),
          status: listedAs,
        ),
      ]),
    );

    return CancelOwnReservationUseCase(repository)(20);
  }

  setUp(() => repository = MockOwnReservationsRepository());

  test('cancels without rereading', () async {
    final result = await cancelWith(const Right(null));

    expect(result.isRight(), isTrue);
    verifyNever(repository.loadOwnReservations);
  });

  test('one that is already cancelled, or got in after a timeout, is done',
      () async {
    for (final failure in const [
      ConflictFailure(),
      ResponseTimeoutFailure(),
    ]) {
      final result = await cancelWith(
        Left(failure),
        listedAs: OwnReservationStatus.cancelled,
      );

      expect(result.isRight(), isTrue);
    }
  });

  test('one the club had rejected stays a conflict', () async {
    final result = await cancelWith(
      const Left(ConflictFailure()),
      listedAs: OwnReservationStatus.rejected,
    );

    expect(result.getLeft().toNullable(), isA<ConflictFailure>());
  });

  test('a timeout that did not get in stays a timeout', () async {
    final result = await cancelWith(const Left(ResponseTimeoutFailure()));

    expect(result.getLeft().toNullable(), isA<ResponseTimeoutFailure>());
  });
}
