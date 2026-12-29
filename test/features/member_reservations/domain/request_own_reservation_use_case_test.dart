import 'package:club_management_app/core/errors/failures.dart';
import 'package:club_management_app/features/courts/domain/entities/clock_time.dart';
import 'package:club_management_app/features/member_reservations/domain/entities/own_reservation.dart';
import 'package:club_management_app/features/member_reservations/domain/entities/own_reservation_request.dart';
import 'package:club_management_app/features/member_reservations/domain/repositories/own_reservations_repository.dart';
import 'package:club_management_app/features/member_reservations/domain/usecases/request_own_reservation_use_case.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

class MockOwnReservationsRepository extends Mock
    implements OwnReservationsRepository {}

void main() {
  final day = DateTime(2026, 12, 30);
  final request = OwnReservationRequest(
    courtId: 3,
    date: day,
    startTime: const ClockTime(18, 0),
    endTime: const ClockTime(19, 0),
  );
  final listed = OwnReservation(
    id: 20,
    courtId: 3,
    courtName: 'Cancha de Pádel 1',
    date: day,
    startTime: const ClockTime(18, 0),
    endTime: const ClockTime(19, 0),
    status: OwnReservationStatus.pending,
  );
  late MockOwnReservationsRepository repository;
  late RequestOwnReservationUseCase requestReservation;

  void answerLists(List<Either<Failure, List<OwnReservation>>> answers) {
    final pending = [...answers];
    when(repository.loadOwnReservations)
        .thenAnswer((_) async => pending.removeAt(0));
  }

  void answerRequest(Either<Failure, void> answer) {
    when(() => repository.requestReservation(request))
        .thenAnswer((_) async => answer);
  }

  setUp(() {
    repository = MockOwnReservationsRepository();
    requestReservation = RequestOwnReservationUseCase(repository);
  });

  test('sends a request that is not listed yet', () async {
    answerLists([const Right([])]);
    answerRequest(const Right(null));

    final result = await requestReservation(request);

    expect(result.isRight(), isTrue);
    verify(() => repository.requestReservation(request)).called(1);
  });

  test('a retry whose first attempt got in is not sent again', () async {
    answerLists([
      Right([listed]),
    ]);

    final result = await requestReservation(request);

    expect(result.isRight(), isTrue);
    verifyNever(() => repository.requestReservation(request));
  });

  test('nothing is sent when the reservations cannot be read', () async {
    answerLists([const Left(ResponseTimeoutFailure())]);

    final result = await requestReservation(request);

    final failure = result.getLeft().toNullable();
    expect(failure, isA<NetworkFailure>());
    expect(failure, isNot(isA<ResponseTimeoutFailure>()));
    verifyNever(() => repository.requestReservation(request));
  });

  test('a timeout whose request got in counts as sent', () async {
    answerLists([
      const Right([]),
      Right([listed]),
    ]);
    answerRequest(const Left(ResponseTimeoutFailure()));

    final result = await requestReservation(request);

    expect(result.isRight(), isTrue);
  });

  test('a timeout whose request is not listed stays a timeout', () async {
    answerLists([const Right([]), const Right([])]);
    answerRequest(const Left(ResponseTimeoutFailure()));

    final result = await requestReservation(request);

    expect(result.getLeft().toNullable(), isA<ResponseTimeoutFailure>());
  });

  test('a conflict is returned as it is', () async {
    answerLists([const Right([])]);
    answerRequest(const Left(ConflictFailure()));

    final result = await requestReservation(request);

    expect(result.getLeft().toNullable(), isA<ConflictFailure>());
  });
}
