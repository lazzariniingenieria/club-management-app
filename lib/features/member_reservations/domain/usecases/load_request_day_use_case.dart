import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../entities/request_day.dart';
import '../repositories/own_reservations_repository.dart';

class LoadRequestDayUseCase {
  final OwnReservationsRepository repository;

  LoadRequestDayUseCase(this.repository);

  Future<Either<Failure, RequestDay>> call(DateTime day) async {
    final (availability, reservations) = await (
      repository.loadAvailability(day),
      repository.loadOwnReservations(),
    ).wait;

    return availability.flatMap(
      (courts) => reservations.map(
        (own) => RequestDay(day: day, courts: courts, ownReservations: own),
      ),
    );
  }
}
