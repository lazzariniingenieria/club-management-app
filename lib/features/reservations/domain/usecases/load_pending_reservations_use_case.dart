import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../../../courts/domain/entities/court.dart';
import '../../../courts/domain/repositories/court_repository.dart';
import '../../../members/domain/entities/member.dart';
import '../../../members/domain/repositories/member_repository.dart';
import '../entities/reservation.dart';
import '../entities/upcoming_reservations.dart';
import '../repositories/reservation_repository.dart';

class LoadPendingReservationsUseCase {
  final CourtRepository courts;
  final ReservationRepository reservations;
  final MemberRepository members;

  LoadPendingReservationsUseCase({
    required this.courts,
    required this.reservations,
    required this.members,
  });

  Future<Either<Failure, UpcomingReservations>> call({
    List<Member>? knownMembers,
  }) async {
    final results = await Future.wait<Object>([
      courts.loadCourts(),
      reservations.loadPendingReservations(),
    ]);
    final courtList = results[0] as Either<Failure, List<Court>>;
    final pendingList = results[1] as Either<Failure, List<Reservation>>;
    final failure =
        courtList.getLeft().toNullable() ?? pendingList.getLeft().toNullable();
    if (failure != null) return Left(failure);

    final pending = UpcomingReservations(
      items: _itemsOf(
        courtList.getRight().toNullable()!,
        pendingList.getRight().toNullable()!,
      ),
      roster: knownMembers,
    );

    return _withRoster(pending);
  }

  Future<Either<Failure, UpcomingReservations>> _withRoster(
    UpcomingReservations pending,
  ) async {
    if (pending.roster != null || !pending.needsRoster) {
      return Right(pending);
    }

    final roster = await members.loadMembers();

    return roster.map(
      (list) => UpcomingReservations(items: pending.items, roster: list),
    );
  }

  static List<UpcomingReservation> _itemsOf(
    List<Court> courtList,
    List<Reservation> pendingList,
  ) {
    final courtById = {for (final court in courtList) court.id: court};

    return [
      for (final reservation in pendingList)
        if (courtById[reservation.courtId] case final court?)
          UpcomingReservation(reservation: reservation, court: court),
    ]..sort((a, b) => a.startsAt.compareTo(b.startsAt));
  }
}
