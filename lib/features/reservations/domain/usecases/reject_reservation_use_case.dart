import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../repositories/reservation_repository.dart';

class RejectReservationUseCase {
  final ReservationRepository repository;

  RejectReservationUseCase(this.repository);

  Future<Either<Failure, void>> call(int reservationId) =>
      repository.rejectReservation(reservationId);
}
