import 'package:club_management_app/core/errors/failures.dart';
import 'package:club_management_app/features/reservations/domain/repositories/reservation_repository.dart';
import 'package:club_management_app/features/reservations/domain/usecases/approve_reservation_use_case.dart';
import 'package:club_management_app/features/reservations/domain/usecases/reject_reservation_use_case.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

class MockReservationRepository extends Mock implements ReservationRepository {}

void main() {
  late MockReservationRepository repository;

  setUp(() => repository = MockReservationRepository());

  test('approving asks the repository to approve that reservation', () async {
    when(() => repository.approveReservation(20))
        .thenAnswer((_) async => const Right(null));

    final result = await ApproveReservationUseCase(repository)(20);

    expect(result.isRight(), isTrue);
    verify(() => repository.approveReservation(20)).called(1);
  });

  test('approving reports a clash with another reservation', () async {
    when(() => repository.approveReservation(20))
        .thenAnswer((_) async => const Left(ConflictFailure()));

    final result = await ApproveReservationUseCase(repository)(20);

    expect(result.getLeft().toNullable(), isA<ConflictFailure>());
  });

  test('rejecting asks the repository to reject that reservation', () async {
    when(() => repository.rejectReservation(20))
        .thenAnswer((_) async => const Right(null));

    final result = await RejectReservationUseCase(repository)(20);

    expect(result.isRight(), isTrue);
    verify(() => repository.rejectReservation(20)).called(1);
  });

  test('rejecting reports a request that is no longer pending', () async {
    when(() => repository.rejectReservation(20))
        .thenAnswer((_) async => const Left(ConflictFailure()));

    final result = await RejectReservationUseCase(repository)(20);

    expect(result.getLeft().toNullable(), isA<ConflictFailure>());
  });
}
