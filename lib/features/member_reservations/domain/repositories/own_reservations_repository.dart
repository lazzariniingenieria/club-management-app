import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../entities/court_availability.dart';
import '../entities/own_reservation.dart';
import '../entities/own_reservation_request.dart';

abstract class OwnReservationsRepository {
  Stream<void> get ownReservationChanges;

  Future<Either<Failure, List<OwnReservation>>> loadOwnReservations();

  Future<Either<Failure, List<CourtAvailability>>> loadAvailability(
    DateTime day,
  );

  Future<Either<Failure, void>> requestReservation(
    OwnReservationRequest request,
  );

  Future<Either<Failure, void>> cancelReservation(int reservationId);
}
