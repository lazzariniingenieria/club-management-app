import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../repositories/reservation_repository.dart';

class ApproveReservationUseCase {
  final ReservationRepository repository;

  ApproveReservationUseCase(this.repository);

  Future<Either<Failure, void>> call(int reservationId) =>
      repository.approveReservation(reservationId);
}
