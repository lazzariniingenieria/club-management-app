import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../entities/own_reservation_request.dart';
import '../repositories/own_reservations_repository.dart';

class RequestOwnReservationUseCase {
  final OwnReservationsRepository repository;

  RequestOwnReservationUseCase(this.repository);

  Future<Either<Failure, void>> call(OwnReservationRequest request) async {
    final listed = await _isListed(request);
    final readFailure = listed.getLeft().toNullable();
    if (readFailure != null) return Left(_beforeSending(readFailure));
    if (_isTrue(listed)) return const Right(null);

    final sent = await repository.requestReservation(request);
    if (sent.getLeft().toNullable() is! ResponseTimeoutFailure) return sent;

    return _isTrue(await _isListed(request)) ? const Right(null) : sent;
  }

  Future<Either<Failure, bool>> _isListed(
    OwnReservationRequest request,
  ) async {
    final reservations = await repository.loadOwnReservations();

    return reservations.map(request.isAlreadyIn);
  }

  static bool _isTrue(Either<Failure, bool> listed) =>
      listed.getOrElse((_) => false);

  static Failure _beforeSending(Failure failure) =>
      failure is ResponseTimeoutFailure ? const NetworkFailure() : failure;
}
