import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/errors/failures.dart';
import '../../../club/domain/usecases/load_club_use_case.dart';
import '../../../members/domain/entities/member.dart';
import '../../../members/domain/usecases/watch_roster_changes_use_case.dart';
import '../../domain/usecases/approve_reservation_use_case.dart';
import '../../domain/usecases/load_pending_reservations_use_case.dart';
import '../../domain/usecases/reject_reservation_use_case.dart';
import '../../domain/usecases/watch_reservation_changes_use_case.dart';
import 'pending_reservations_state.dart';

class PendingReservationsCubit extends Cubit<PendingReservationsState> {
  final LoadClubUseCase _loadClub;
  final LoadPendingReservationsUseCase _loadPending;
  final ApproveReservationUseCase _approveReservation;
  final RejectReservationUseCase _rejectReservation;
  late final List<StreamSubscription<void>> _changes;
  List<Member>? _knownMembers;

  PendingReservationsCubit({
    required LoadClubUseCase loadClub,
    required LoadPendingReservationsUseCase loadPending,
    required ApproveReservationUseCase approveReservation,
    required RejectReservationUseCase rejectReservation,
    required WatchReservationChangesUseCase watchReservations,
    required WatchRosterChangesUseCase watchRoster,
  })  : _loadClub = loadClub,
        _loadPending = loadPending,
        _approveReservation = approveReservation,
        _rejectReservation = rejectReservation,
        super(const PendingReservationsHidden()) {
    _changes = [
      watchReservations().listen((_) => load()),
      watchRoster().listen((_) => refresh()),
    ];
  }

  @override
  Future<void> close() async {
    for (final subscription in _changes) {
      await subscription.cancel();
    }

    return super.close();
  }

  Future<void> refresh() {
    _knownMembers = null;

    return load();
  }

  Future<void> load() async {
    final club = await _loadClub();
    if (isClosed) return;
    if (!club.fold((_) => false, (club) => club.courtsEnabled)) {
      emit(const PendingReservationsHidden());
      return;
    }

    if (state is! PendingReservationsReady) {
      emit(const PendingReservationsLoading());
    }
    final pending = await _loadPending(knownMembers: _knownMembers);
    if (isClosed) return;
    _knownMembers = pending.getRight().toNullable()?.roster ?? _knownMembers;

    emit(pending.fold(_failureOf, PendingReservationsReady.new));
  }

  Future<Failure?> approve(int reservationId) async {
    final result = await _approveReservation(reservationId);

    return result.getLeft().toNullable();
  }

  Future<Failure?> reject(int reservationId) async {
    final result = await _rejectReservation(reservationId);

    return result.getLeft().toNullable();
  }

  static PendingReservationsState _failureOf(Failure failure) =>
      PendingReservationsFailure(isOffline: failure is NetworkFailure);
}
