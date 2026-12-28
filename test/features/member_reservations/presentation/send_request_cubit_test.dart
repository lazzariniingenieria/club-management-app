import 'package:club_management_app/core/constants/app_strings.dart';
import 'package:club_management_app/core/errors/failures.dart';
import 'package:club_management_app/features/courts/domain/entities/clock_time.dart';
import 'package:club_management_app/features/member_reservations/domain/entities/own_reservation_request.dart';
import 'package:club_management_app/features/member_reservations/domain/usecases/request_own_reservation_use_case.dart';
import 'package:club_management_app/features/member_reservations/presentation/cubit/send_request_cubit.dart';
import 'package:club_management_app/features/member_reservations/presentation/cubit/send_request_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

class MockRequestOwnReservationUseCase extends Mock
    implements RequestOwnReservationUseCase {}

void main() {
  final request = OwnReservationRequest(
    courtId: 3,
    date: DateTime(2026, 12, 30),
    startTime: const ClockTime(18, 0),
    endTime: const ClockTime(19, 0),
  );

  Future<SendRequestState> stateAfter(Either<Failure, void> result) async {
    final requestReservation = MockRequestOwnReservationUseCase();
    when(() => requestReservation(request)).thenAnswer((_) async => result);
    final cubit = SendRequestCubit(requestReservation);
    await cubit.send(request);
    await cubit.close();

    return cubit.state;
  }

  test('a request that got in is sent', () async {
    expect(await stateAfter(const Right(null)), const SendRequestSent());
  });

  test('a slot taken meanwhile has to be chosen again', () async {
    expect(
      await stateAfter(const Left(ConflictFailure())),
      const SendRequestSlotLost(AppStrings.reservationSlotTaken),
    );
  });

  test('a slot the club no longer accepts has to be chosen again', () async {
    const notAccepted = SendRequestSlotLost(AppStrings.ownRequestNotAccepted);

    expect(await stateAfter(const Left(ValidationFailure())), notAccepted);
    expect(await stateAfter(const Left(NotFoundFailure())), notAccepted);
  });

  test('a timeout does not say that the request was lost', () async {
    expect(
      await stateAfter(const Left(ResponseTimeoutFailure())),
      const SendRequestFailure(AppStrings.ownRequestUnconfirmed),
    );
  });

  test('being offline can be retried', () async {
    expect(
      await stateAfter(const Left(NetworkFailure())),
      const SendRequestFailure(AppStrings.networkErrorMessage),
    );
  });
}
