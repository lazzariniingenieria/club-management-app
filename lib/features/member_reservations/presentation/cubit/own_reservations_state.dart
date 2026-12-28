import 'package:equatable/equatable.dart';

import '../../domain/entities/own_reservation.dart';

sealed class OwnReservationsState extends Equatable {
  const OwnReservationsState();

  @override
  List<Object?> get props => [];
}

class OwnReservationsLoading extends OwnReservationsState {
  const OwnReservationsLoading();
}

class OwnReservationsWithoutCourts extends OwnReservationsState {
  const OwnReservationsWithoutCourts();
}

class OwnReservationsReady extends OwnReservationsState {
  final List<OwnReservation> reservations;
  final DateTime now;

  const OwnReservationsReady(this.reservations, {required this.now});

  OwnReservation? get nextConfirmed {
    for (final reservation in reservations) {
      if (reservation.isUpcomingAt(now)) return reservation;
    }

    return null;
  }

  @override
  List<Object?> get props => [reservations, now];
}

class OwnReservationsFailure extends OwnReservationsState {
  final bool isOffline;

  const OwnReservationsFailure({required this.isOffline});

  @override
  List<Object?> get props => [isOffline];
}
