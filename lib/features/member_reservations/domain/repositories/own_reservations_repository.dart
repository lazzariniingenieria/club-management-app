import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../entities/own_reservation.dart';

abstract class OwnReservationsRepository {
  Future<Either<Failure, List<OwnReservation>>> loadOwnReservations();
}
