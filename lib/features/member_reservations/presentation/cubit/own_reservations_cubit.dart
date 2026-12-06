import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/errors/failures.dart';
import '../../../club/domain/usecases/load_club_use_case.dart';
import '../../domain/usecases/load_own_reservations_use_case.dart';
import 'own_reservations_state.dart';

class OwnReservationsCubit extends Cubit<OwnReservationsState> {
  final LoadClubUseCase _loadClub;
  final LoadOwnReservationsUseCase _loadOwnReservations;
  final DateTime Function() _clock;

  OwnReservationsCubit({
    required LoadClubUseCase loadClub,
    required LoadOwnReservationsUseCase loadOwnReservations,
    DateTime Function() clock = DateTime.now,
  })  : _loadClub = loadClub,
        _loadOwnReservations = loadOwnReservations,
        _clock = clock,
        super(const OwnReservationsLoading());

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

  static OwnReservationsState _failureOf(Failure failure) =>
      OwnReservationsFailure(isOffline: failure is NetworkFailure);
}
