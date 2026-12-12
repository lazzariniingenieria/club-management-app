import 'package:equatable/equatable.dart';

import '../../domain/entities/upcoming_reservations.dart';

enum RequestDecision {
  approved,
  rejected,
  slotUnavailable,
  notApprovable,
  alreadyResolved,
  offline,
  failed,
}

sealed class PendingReservationsState extends Equatable {
  const PendingReservationsState();

  @override
  List<Object?> get props => [];
}

class PendingReservationsHidden extends PendingReservationsState {
  const PendingReservationsHidden();
}

class PendingReservationsLoading extends PendingReservationsState {
  const PendingReservationsLoading();
}

class PendingReservationsReady extends PendingReservationsState {
  final UpcomingReservations pending;
  final DateTime now;

  const PendingReservationsReady(this.pending, this.now);

  @override
  List<Object?> get props => [pending, now];
}

class PendingReservationsFailure extends PendingReservationsState {
  final bool isOffline;
  final bool clubFailed;

  const PendingReservationsFailure({
    required this.isOffline,
    this.clubFailed = false,
  });

  @override
  List<Object?> get props => [isOffline, clubFailed];
}
