import '../repositories/own_reservations_repository.dart';

class WatchOwnReservationChangesUseCase {
  final OwnReservationsRepository repository;

  WatchOwnReservationChangesUseCase(this.repository);

  Stream<void> call() => repository.ownReservationChanges;
}
