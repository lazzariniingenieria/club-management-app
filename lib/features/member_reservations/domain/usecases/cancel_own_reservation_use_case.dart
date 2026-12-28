import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../entities/own_reservation.dart';
import '../repositories/own_reservations_repository.dart';

class CancelOwnReservationUseCase {
  final OwnReservationsRepository repository;

  CancelOwnReservationUseCase(this.repository);

  Future<Either<Failure, void>> call(int reservationId) async {
    final result = await repository.cancelReservation(reservationId);
    if (!_mayBeCancelled(result.getLeft().toNullable())) return result;

    return await _isCancelled(reservationId) ? const Right(null) : result;
  }

  static bool _mayBeCancelled(Failure? failure) =>
      failure is ConflictFailure || failure is ResponseTimeoutFailure;

  Future<bool> _isCancelled(int reservationId) async {
    final listed = await repository.loadOwnReservations();

    return listed.fold(
      (_) => false,
      (reservations) => reservations.any(
        (reservation) =>
            reservation.id == reservationId &&
            reservation.status == OwnReservationStatus.cancelled,
      ),
    );
  }
}
