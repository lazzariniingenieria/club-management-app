import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/errors/failures.dart';
import '../../domain/usecases/load_own_payments_use_case.dart';
import 'own_payments_state.dart';

class OwnPaymentsCubit extends Cubit<OwnPaymentsState> {
  final LoadOwnPaymentsUseCase _loadOwnPayments;
  final DateTime Function() _clock;

  OwnPaymentsCubit({
    required LoadOwnPaymentsUseCase loadOwnPayments,
    DateTime Function() clock = DateTime.now,
  })  : _loadOwnPayments = loadOwnPayments,
        _clock = clock,
        super(const OwnPaymentsLoading());

  Future<void> load() async {
    if (state is! OwnPaymentsReady) emit(const OwnPaymentsLoading());

    final result = await _loadOwnPayments();
    if (isClosed) return;

    emit(
      result.fold(
        _stateFor,
        (ownPayments) => OwnPaymentsReady(ownPayments, today: _clock()),
      ),
    );
  }

  static OwnPaymentsState _stateFor(Failure failure) {
    return OwnPaymentsFailure(isOffline: failure is NetworkFailure);
  }
}
