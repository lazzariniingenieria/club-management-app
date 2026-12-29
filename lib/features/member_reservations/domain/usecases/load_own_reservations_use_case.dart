import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../entities/own_reservation.dart';
import '../repositories/own_reservations_repository.dart';

class LoadOwnReservationsUseCase {
  final OwnReservationsRepository repository;

  LoadOwnReservationsUseCase(this.repository);

  Future<Either<Failure, List<OwnReservation>>> call() =>
      repository.loadOwnReservations();
}
