import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/errors/failures.dart';
import '../../../club/domain/usecases/load_club_use_case.dart';
import '../../../members/domain/entities/member.dart';
import '../../../members/domain/usecases/watch_roster_changes_use_case.dart';
import '../../domain/entities/upcoming_reservations.dart';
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
  final DateTime Function() _clock;
  late final List<StreamSubscription<void>> _changes;
  List<Member>? _knownMembers;

  PendingReservationsCubit({
    required LoadClubUseCase loadClub,
    required LoadPendingReservationsUseCase loadPending,
    required ApproveReservationUseCase approveReservation,
    required RejectReservationUseCase rejectReservation,
    required WatchReservationChangesUseCase watchReservations,
    required WatchRosterChangesUseCase watchRoster,
    DateTime Function() clock = DateTime.now,
  })  : _loadClub = loadClub,
        _loadPending = loadPending,
        _approveReservation = approveReservation,
        _rejectReservation = rejectReservation,
        _clock = clock,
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
    final clubFailure = club.getLeft().toNullable();
    if (clubFailure != null) {
      emit(
        PendingReservationsFailure(
          isOffline: clubFailure is NetworkFailure,
          clubFailed: true,
        ),
      );
      return;
    }
    if (!club.getRight().toNullable()!.courtsEnabled) {
      emit(const PendingReservationsHidden());
      return;
    }

    if (state is! PendingReservationsReady) {
      emit(const PendingReservationsLoading());
    }
    final pending = await _loadPending(knownMembers: _knownMembers);
    if (isClosed) return;
    _knownMembers = pending.getRight().toNullable()?.roster ?? _knownMembers;

    emit(pending.fold(_failureOf, _readyOf));
  }

  Future<RequestDecision> approve(int reservationId) async {
    final result = await _approveReservation(reservationId);
    final failure = result.getLeft().toNullable();
    if (failure is ValidationFailure) await load();

    return switch (failure) {
      null => RequestDecision.approved,
      ConflictFailure() => RequestDecision.slotUnavailable,
      ValidationFailure() => RequestDecision.notApprovable,
      final Failure other => _failedBy(other),
    };
  }

  Future<RequestDecision> reject(int reservationId) async {
    final result = await _rejectReservation(reservationId);

    return switch (result.getLeft().toNullable()) {
      null => RequestDecision.rejected,
      ConflictFailure() => RequestDecision.alreadyResolved,
      final Failure other => _failedBy(other),
    };
  }

  PendingReservationsState _readyOf(UpcomingReservations pending) =>
      PendingReservationsReady(pending, _clock());

  static RequestDecision _failedBy(Failure failure) => failure is NetworkFailure
      ? RequestDecision.offline
      : RequestDecision.failed;

  static PendingReservationsState _failureOf(Failure failure) =>
      PendingReservationsFailure(isOffline: failure is NetworkFailure);
}
