import '../../../../core/errors/exceptions.dart';
import '../../../courts/data/datasources/court_fake_data_source.dart';
import '../../../courts/domain/entities/clock_time.dart';
import '../../domain/entities/court_availability.dart';
import '../../domain/entities/own_reservation.dart';
import '../../domain/entities/own_reservation_request.dart';
import '../models/court_availability_model.dart';
import '../models/own_reservation_model.dart';
import 'own_reservations_remote_data_source.dart';

class OwnReservationsFakeDataSource implements OwnReservationsRemoteDataSource {
  OwnReservationsFakeDataSource({
    required int? Function() currentMemberId,
    this.latency = const Duration(milliseconds: 600),
    DateTime Function() clock = DateTime.now,
  })  : _currentMemberId = currentMemberId,
        _clock = clock;

  final Duration latency;
  final int? Function() _currentMemberId;
  final DateTime Function() _clock;
  late final List<OwnReservationModel> _reservations = _seeded(_clock());

  static const String tennisCourt = 'Cancha de Tenis 1';
  static const String padelCourt = 'Cancha de Pádel 1';
  static const int _padelCourtId = 1;
  static const OccupiedSlot dailyPadelLesson = OccupiedSlot(
    ClockTime(12, 0),
    ClockTime(13, 30),
  );

  @override
  Future<List<OwnReservationModel>> fetchOwnReservations() async {
    await _respondToLinkedMember();

    return [..._reservations]
      ..sort((a, b) => a.startsAt.compareTo(b.startsAt));
  }

  @override
  Future<List<CourtAvailabilityModel>> fetchAvailability(DateTime day) async {
    await Future<void>.delayed(latency);

    return _availabilityOn(day);
  }

  @override
  Future<void> requestReservation(OwnReservationRequest request) async {
    await _respondToLinkedMember();
    final court = _availabilityOn(request.date).firstWhere(
      (candidate) => candidate.courtId == request.courtId,
      orElse: () => throw NotFoundException('court not found'),
    );
    if (court.isOccupied(request.startTime, request.endTime)) {
      throw ConflictException('court already reserved');
    }

    _reservations.add(_pendingFrom(request, court.courtName));
  }

  @override
  Future<void> cancelReservation(int reservationId) async {
    await _respondToLinkedMember();
    final index = _reservations.indexWhere(
      (reservation) => reservation.id == reservationId,
    );
    if (index < 0) throw NotFoundException('reservation not found');

    final reservation = _reservations[index];
    if (reservation.status == OwnReservationStatus.cancelled ||
        reservation.status == OwnReservationStatus.rejected) {
      throw ConflictException('reservation already resolved');
    }
    if (!reservation.canBeCancelledAt(_clock())) {
      throw ValidationException('reservation cannot be cancelled');
    }

    _reservations[index] =
        reservation.withStatus(OwnReservationStatus.cancelled);
  }

  Future<void> _respondToLinkedMember() async {
    await Future<void>.delayed(latency);
    if (_currentMemberId() == null) {
      throw NotFoundException('the account is not linked to a member');
    }
  }

  OwnReservationModel _pendingFrom(
    OwnReservationRequest request,
    String courtName,
  ) =>
      OwnReservationModel(
        id: _reservations.last.id + 1,
        courtId: request.courtId,
        courtName: courtName,
        date: request.date,
        startTime: request.startTime,
        endTime: request.endTime,
        status: OwnReservationStatus.pending,
      );

  List<CourtAvailabilityModel> _availabilityOn(DateTime day) => [
        for (final court in CourtFakeDataSource.seeded)
          if (court.isActive)
            CourtAvailabilityModel(
              courtId: court.id,
              courtName: court.name,
              openingTime: court.openingTime,
              closingTime: court.closingTime,
              occupiedSlots: _occupiedSlotsOf(court.id, day),
            ),
      ];

  List<OccupiedSlot> _occupiedSlotsOf(int courtId, DateTime day) => [
        if (courtId == _padelCourtId) dailyPadelLesson,
        for (final reservation in _reservations)
          if (reservation.courtId == courtId &&
              reservation.date == day &&
              reservation.status == OwnReservationStatus.confirmed)
            OccupiedSlot(reservation.startTime, reservation.endTime),
      ];

  static List<OwnReservationModel> _seeded(DateTime now) {
    DateTime inDays(int days) => DateTime(now.year, now.month, now.day + days);

    return [
      OwnReservationModel(
        id: 1,
        courtId: 2,
        courtName: tennisCourt,
        date: inDays(1),
        startTime: const ClockTime(19, 0),
        endTime: const ClockTime(20, 0),
        status: OwnReservationStatus.confirmed,
      ),
      OwnReservationModel(
        id: 201,
        courtId: 1,
        courtName: padelCourt,
        date: inDays(2),
        startTime: const ClockTime(10, 0),
        endTime: const ClockTime(11, 30),
        status: OwnReservationStatus.rejected,
      ),
      OwnReservationModel(
        id: 202,
        courtId: 1,
        courtName: padelCourt,
        date: inDays(3),
        startTime: const ClockTime(18, 0),
        endTime: const ClockTime(19, 0),
        status: OwnReservationStatus.pending,
      ),
    ];
  }
}
