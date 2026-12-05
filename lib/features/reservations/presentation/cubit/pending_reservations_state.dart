import 'package:equatable/equatable.dart';

import '../../domain/entities/upcoming_reservations.dart';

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

  const PendingReservationsReady(this.pending);

  @override
  List<Object?> get props => [pending];
}

class PendingReservationsFailure extends PendingReservationsState {
  final bool isOffline;

  const PendingReservationsFailure({required this.isOffline});

  @override
  List<Object?> get props => [isOffline];
}
