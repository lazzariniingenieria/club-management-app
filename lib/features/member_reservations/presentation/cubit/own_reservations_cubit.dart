import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/errors/failures.dart';
import '../../../club/domain/usecases/load_club_use_case.dart';
import '../../domain/usecases/cancel_own_reservation_use_case.dart';
import '../../domain/usecases/load_own_reservations_use_case.dart';
import '../../domain/usecases/watch_own_reservation_changes_use_case.dart';
import 'own_reservations_state.dart';

class OwnReservationsCubit extends Cubit<OwnReservationsState> {
  final LoadClubUseCase _loadClub;
  final LoadOwnReservationsUseCase _loadOwnReservations;
  final CancelOwnReservationUseCase _cancelReservation;
  final DateTime Function() _clock;
  late final StreamSubscription<void> _changes;

  OwnReservationsCubit({
    required LoadClubUseCase loadClub,
    required LoadOwnReservationsUseCase loadOwnReservations,
    required CancelOwnReservationUseCase cancelReservation,
    required WatchOwnReservationChangesUseCase watchChanges,
    DateTime Function() clock = DateTime.now,
  })  : _loadClub = loadClub,
        _loadOwnReservations = loadOwnReservations,
        _cancelReservation = cancelReservation,
        _clock = clock,
        super(const OwnReservationsLoading()) {
    _changes = watchChanges().listen((_) => load());
  }

  Future<void> load() async {
    if (state is! OwnReservationsReady) emit(const OwnReservationsLoading());

    final club = await _loadClub();
    if (isClosed) return;
    final failure = club.getLeft().toNullable();
    if (failure != null) {
      emit(_failureOf(failure));
      return;
    }
    if (!club.getRight().toNullable()!.courtsEnabled) {
      emit(const OwnReservationsWithoutCourts());
      return;
    }

    final reservations = await _loadOwnReservations();
    if (isClosed) return;

    emit(
      reservations.fold(
        _failureOf,
        (list) => OwnReservationsReady(list, now: _clock()),
      ),
    );
  }

  Future<Failure?> cancel(int reservationId) async {
    final result = await _cancelReservation(reservationId);

    return result.getLeft().toNullable();
  }

  @override
  Future<void> close() async {
    await _changes.cancel();

    return super.close();
  }

  static OwnReservationsState _failureOf(Failure failure) =>
      OwnReservationsFailure(isOffline: failure is NetworkFailure);
}
