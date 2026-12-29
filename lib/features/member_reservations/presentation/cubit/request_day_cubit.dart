import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/errors/failures.dart';
import '../../domain/usecases/load_request_day_use_case.dart';
import '../../domain/usecases/watch_own_reservation_changes_use_case.dart';
import 'request_day_state.dart';

class RequestDayCubit extends Cubit<RequestDayState> {
  final LoadRequestDayUseCase _loadRequestDay;
  final DateTime Function() _clock;
  late final StreamSubscription<void> _changes;
  late DateTime _day = _dayOf(_clock());

  RequestDayCubit({
    required LoadRequestDayUseCase loadRequestDay,
    required WatchOwnReservationChangesUseCase watchChanges,
    DateTime Function() clock = DateTime.now,
  })  : _loadRequestDay = loadRequestDay,
        _clock = clock,
        super(const RequestDayLoading()) {
    _changes = watchChanges().listen((_) => _load());
  }

  Future<void> showDay(DateTime day) {
    _day = _dayOf(day);

    return retry();
  }

  Future<void> retry() {
    emit(const RequestDayLoading());

    return _load();
  }

  Future<void> _load() async {
    final requestedDay = _day;
    final result = await _loadRequestDay(requestedDay);
    if (isClosed || requestedDay != _day) return;

    emit(
      result.fold<RequestDayState>(
        (failure) => RequestDayFailure(isOffline: failure is NetworkFailure),
        (requestDay) => RequestDayReady(requestDay, now: _clock()),
      ),
    );
  }

  static DateTime _dayOf(DateTime value) =>
      DateTime(value.year, value.month, value.day);

  @override
  Future<void> close() async {
    await _changes.cancel();

    return super.close();
  }
}
