import 'package:club_management_app/core/errors/failures.dart';
import 'package:club_management_app/features/courts/domain/entities/clock_time.dart';
import 'package:club_management_app/features/courts/domain/entities/court.dart';
import 'package:club_management_app/features/courts/domain/repositories/court_repository.dart';
import 'package:club_management_app/features/members/domain/entities/member.dart';
import 'package:club_management_app/features/members/domain/repositories/member_repository.dart';
import 'package:club_management_app/features/reservations/domain/entities/reservation.dart';
import 'package:club_management_app/features/reservations/domain/entities/upcoming_reservations.dart';
import 'package:club_management_app/features/reservations/domain/repositories/reservation_repository.dart';
import 'package:club_management_app/features/reservations/domain/usecases/load_pending_reservations_use_case.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

class MockCourtRepository extends Mock implements CourtRepository {}

class MockReservationRepository extends Mock implements ReservationRepository {}

class MockMemberRepository extends Mock implements MemberRepository {}

Court court(int id, {bool isActive = true}) => Court(
      id: id,
      name: 'Cancha $id',
      openingTime: const ClockTime(8, 0),
      closingTime: const ClockTime(23, 0),
      isActive: isActive,
    );

Reservation requestAt(int id, int courtId, int day, int hour) => Reservation(
      id: id,
      courtId: courtId,
      memberId: 1,
      date: DateTime(2026, 11, day),
      startTime: ClockTime(hour, 0),
      endTime: ClockTime(hour + 1, 0),
    );

const Member marcos = Member(
  id: 1,
  firstName: 'Marcos',
  lastName: 'Gómez',
  dni: '30111222',
  status: MemberStatus.active,
  daysOverdue: 0,
);

void main() {
  late MockCourtRepository courts;
  late MockReservationRepository reservations;
  late MockMemberRepository members;
  late LoadPendingReservationsUseCase loadPending;

  void pendingAre(List<Reservation> list) {
    when(() => reservations.loadPendingReservations())
        .thenAnswer((_) async => Right(list));
  }

  List<int> idsOf(Either<Failure, UpcomingReservations> result) => [
        for (final item in result.getRight().toNullable()!.items)
          item.reservation.id,
      ];

  setUp(() {
    courts = MockCourtRepository();
    reservations = MockReservationRepository();
    members = MockMemberRepository();
    loadPending = LoadPendingReservationsUseCase(
      courts: courts,
      reservations: reservations,
      members: members,
    );
    when(() => courts.loadCourts())
        .thenAnswer((_) async => Right([court(1), court(2)]));
    when(() => members.loadMembers())
        .thenAnswer((_) async => const Right([marcos]));
  });

  test('lists the requests of every court, the soonest first', () async {
    pendingAre([
      requestAt(1, 1, 20, 10),
      requestAt(2, 2, 18, 19),
      requestAt(3, 1, 18, 9),
    ]);

    final result = await loadPending();

    expect(idsOf(result), [3, 2, 1]);
  });

  test('keeps the requests of an inactive court so they can be answered',
      () async {
    when(() => courts.loadCourts())
        .thenAnswer((_) async => Right([court(1), court(2, isActive: false)]));
    pendingAre([requestAt(1, 2, 18, 9), requestAt(2, 1, 18, 10)]);

    final result = await loadPending();

    expect(idsOf(result), [1, 2]);
  });

  test('pairs each request with its court and the member roster', () async {
    pendingAre([requestAt(1, 2, 18, 9)]);

    final pending = (await loadPending()).getRight().toNullable()!;

    expect(pending.items.single.court.name, 'Cancha 2');
    expect(pending.memberOf(pending.items.single.reservation), marcos);
  });

  test('does not read the roster when there is nothing to show', () async {
    pendingAre(const []);

    final result = await loadPending();

    expect(result.getRight().toNullable()!.items, isEmpty);
    verifyNever(() => members.loadMembers());
  });

  test('reuses the roster it was given', () async {
    pendingAre([requestAt(1, 1, 18, 9)]);

    await loadPending(knownMembers: const [marcos]);

    verifyNever(() => members.loadMembers());
  });

  test('fails when the requests cannot be loaded', () async {
    when(() => reservations.loadPendingReservations())
        .thenAnswer((_) async => const Left(NetworkFailure()));

    final result = await loadPending();

    expect(result.getLeft().toNullable(), isA<NetworkFailure>());
  });

  test('fails when the courts cannot be loaded', () async {
    pendingAre([requestAt(1, 1, 18, 9)]);
    when(() => courts.loadCourts())
        .thenAnswer((_) async => const Left(ServerFailure()));

    final result = await loadPending();

    expect(result.getLeft().toNullable(), isA<ServerFailure>());
  });

  test('fails when the roster cannot be loaded', () async {
    pendingAre([requestAt(1, 1, 18, 9)]);
    when(() => members.loadMembers())
        .thenAnswer((_) async => const Left(NetworkFailure()));

    final result = await loadPending();

    expect(result.getLeft().toNullable(), isA<NetworkFailure>());
  });
}
