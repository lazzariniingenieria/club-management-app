import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/errors/failure_messages.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/own_reservation_request.dart';
import '../../domain/usecases/request_own_reservation_use_case.dart';
import 'send_request_state.dart';

class SendRequestCubit extends Cubit<SendRequestState> {
  final RequestOwnReservationUseCase _requestReservation;

  SendRequestCubit(this._requestReservation) : super(const SendRequestIdle());

  Future<void> send(OwnReservationRequest request) async {
    emit(const SendRequestInProgress());

    final result = await _requestReservation(request);
    if (isClosed) return;

    emit(
      result.fold<SendRequestState>(
        _stateFor,
        (_) => const SendRequestSent(),
      ),
    );
  }

  static SendRequestState _stateFor(Failure failure) => switch (failure) {
        ConflictFailure() =>
          const SendRequestSlotLost(AppStrings.reservationSlotTaken),
        ValidationFailure() ||
        NotFoundFailure() =>
          const SendRequestSlotLost(AppStrings.ownRequestNotAccepted),
        ResponseTimeoutFailure() =>
          const SendRequestFailure(AppStrings.ownRequestUnconfirmed),
        _ => SendRequestFailure(failure.userMessage),
      };
}
