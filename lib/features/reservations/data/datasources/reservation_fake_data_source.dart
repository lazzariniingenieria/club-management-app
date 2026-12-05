import '../../../../core/errors/exceptions.dart';
import '../../../courts/domain/entities/clock_time.dart';
import '../../../courts/domain/entities/court_block_draft.dart';
import '../../domain/entities/reservation.dart';
import '../../domain/entities/reservation_draft.dart';
import '../models/reservation_model.dart';
import 'reservation_remote_data_source.dart';

class ReservationFakeDataSource implements ReservationRemoteDataSource {
  ReservationFakeDataSource({
    this.latency = const Duration(milliseconds: 600),
    DateTime Function() clock = DateTime.now,
  })  : _clock = clock,
        _reservations = _seeded(clock()),
        _pending = _seededPending(clock());

  final Duration latency;
  final DateTime Function() _clock;
  final List<ReservationModel> _reservations;
  final List<ReservationModel> _pending;
  final Set<int> _cancelledIds = {};

  static const int seededReservationId = 1;
  static const int seededCourtId = 2;
  static const int seededMemberId = 2;
  static const ClockTime seededStart = ClockTime(19, 0);
  static const int seededRecurringReservationId = 2;
  static const int seededRecurringMemberId = 1;
  static const int seededActivityReservationId = 3;
  static const String seededActivity = 'Clases de tenis';
  static const int seededPendingId = 101;
  static const int seededPendingMemberId = 2;
  static const int seededOverduePendingId = 102;
  static const int seededOverduePendingMemberId = 1;

  static List<ReservationModel> _seeded(DateTime now) {
    final inTwoDays = DateTime(now.year, now.month, now.day + 2);

    return [
      ReservationModel(
        id: seededReservationId,
        courtId: seededCourtId,
        memberId: seededMemberId,
        date: DateTime(now.year, now.month, now.day + 1),
        startTime: seededStart,
        endTime: const ClockTime(20, 0),
      ),
      ReservationModel(
        id: seededRecurringReservationId,
        courtId: 1,
        memberId: seededRecurringMemberId,
        source: ReservationSource.recurring,
        recurringSlotId: 1,
        date: inTwoDays,
        startTime: const ClockTime(18, 0),
        endTime: const ClockTime(19, 0),
      ),
      ReservationModel(
        id: seededActivityReservationId,
        courtId: seededCourtId,
        source: ReservationSource.activity,
        recurringSlotId: 2,
        description: seededActivity,
        date: inTwoDays,
        startTime: const ClockTime(17, 0),
        endTime: const ClockTime(18, 0),
      ),
    ];
  }

  static List<ReservationModel> _seededPending(DateTime now) {
    final inThreeDays = DateTime(now.year, now.month, now.day + 3);

    return [
      ReservationModel(
        id: seededPendingId,
        courtId: 1,
        memberId: seededPendingMemberId,
        date: inThreeDays,
        startTime: const ClockTime(10, 0),
        endTime: const ClockTime(11, 0),
      ),
      ReservationModel(
        id: seededOverduePendingId,
        courtId: seededCourtId,
        memberId: seededOverduePendingMemberId,
        date: inThreeDays,
        startTime: const ClockTime(12, 0),
        endTime: const ClockTime(13, 30),
      ),
    ];
  }

  @override
  Future<List<ReservationModel>> fetchPendingReservations() async {
    await Future<void>.delayed(latency);

    return List.of(_pending);
  }

  @override
  Future<void> approveReservation(int reservationId) async {
    await Future<void>.delayed(latency);
    final index = _pending.indexWhere((each) => each.id == reservationId);
    if (index < 0) throw NotFoundException('Reservation is not pending');

    final reservation = _pending[index];
    final taken = _reservations.any(
      (each) =>
          each.courtId == reservation.courtId &&
          _sameDay(each.date, reservation.date) &&
          each.overlaps(reservation.startTime, reservation.endTime),
    );
    if (taken) throw ConflictException('court already reserved at that time');

    _pending.removeAt(index);
    _reservations.add(reservation);
  }

  @override
  Future<void> rejectReservation(int reservationId) async {
    await Future<void>.delayed(latency);
    final index = _pending.indexWhere((each) => each.id == reservationId);
    if (index < 0) throw NotFoundException('Reservation is not pending');

    _pending.removeAt(index);
  }

  @override
  Future<List<ReservationModel>> fetchReservations(DateTime day) async {
    await Future<void>.delayed(latency);

    return [
      for (final reservation in _reservations)
        if (_sameDay(reservation.date, day)) reservation,
    ];
  }

  List<DateTime> takenDates({
    required int courtId,
    required List<DateTime> dates,
    required ClockTime start,
    required ClockTime end,
  }) {
    return [
      for (final date in dates)
        if (_reservations.any(
          (each) =>
              each.courtId == courtId &&
              _sameDay(each.date, date) &&
              each.overlaps(start, end),
        ))
          date,
    ];
  }

  void addOccurrences(ReservationModel template, List<DateTime> dates) {
    for (final date in dates) {
      _reservations.add(
        ReservationModel(
          id: _nextId(),
          courtId: template.courtId,
          memberId: template.memberId,
          source: template.source,
          recurringSlotId: template.recurringSlotId,
          description: template.description,
          date: date,
          startTime: template.startTime,
          endTime: template.endTime,
        ),
      );
    }
  }

  @override
  Future<List<ReservationModel>> fetchAffectedByBlock(
    int courtId,
    CourtBlockDraft block,
  ) async {
    await Future<void>.delayed(latency);

    return affectedBy(courtId, block);
  }

  List<ReservationModel> affectedBy(int courtId, CourtBlockDraft block) {
    final now = _clock();

    return [
      for (final reservation in _reservations)
        if (reservation.courtId == courtId &&
            _startOf(reservation).isAfter(now) &&
            block.overlaps(_startOf(reservation), _endOf(reservation)))
          reservation,
    ]..sort((a, b) => _startOf(a).compareTo(_startOf(b)));
  }

  void cancelAll(Iterable<int> reservationIds) {
    final ids = reservationIds.toSet();
    _reservations.removeWhere((reservation) => ids.contains(reservation.id));
    _cancelledIds.addAll(ids);
  }

  void cancelUpcomingOfRecurringSlot(int recurringSlotId) => _cancelUpcoming(
        (reservation) => reservation.recurringSlotId == recurringSlotId,
      );

  void cancelUpcomingOf(int courtId) =>
      _cancelUpcoming((reservation) => reservation.courtId == courtId);

  void cancelUpcomingOfMember(int memberId) =>
      _cancelUpcoming((reservation) => reservation.memberId == memberId);

  void _cancelUpcoming(bool Function(ReservationModel) matches) {
    final now = _clock();
    final upcoming = [
      for (final reservation in _reservations)
        if (matches(reservation) && _startOf(reservation).isAfter(now))
          reservation,
    ];

    for (final reservation in upcoming) {
      _reservations.remove(reservation);
      _cancelledIds.add(reservation.id);
    }
  }

  static DateTime _endOf(ReservationModel reservation) => DateTime(
        reservation.date.year,
        reservation.date.month,
        reservation.date.day,
        reservation.endTime.hour,
        reservation.endTime.minute,
      );

  static DateTime _startOf(ReservationModel reservation) => DateTime(
        reservation.date.year,
        reservation.date.month,
        reservation.date.day,
        reservation.startTime.hour,
        reservation.startTime.minute,
      );

  @override
  Future<void> createReservation(ReservationDraft draft) async {
    await Future<void>.delayed(latency);
    final taken = _reservations.any(
      (each) =>
          each.courtId == draft.courtId &&
          _sameDay(each.date, draft.date) &&
          each.overlaps(draft.startTime, draft.endTime),
    );
    if (taken) throw ConflictException('court already reserved at that time');

    _reservations.add(_fromDraft(_nextId(), draft));
  }

  @override
  Future<void> cancelReservation(int reservationId) async {
    await Future<void>.delayed(latency);
    if (_cancelledIds.contains(reservationId)) {
      throw ConflictException('Reservation already cancelled');
    }
    final index = _reservations.indexWhere((each) => each.id == reservationId);
    if (index < 0) throw NotFoundException('Unknown reservation');

    _reservations.removeAt(index);
    _cancelledIds.add(reservationId);
  }

  static ReservationModel _fromDraft(int id, ReservationDraft draft) {
    return ReservationModel(
      id: id,
      courtId: draft.courtId,
      memberId: draft.memberId,
      date: draft.date,
      startTime: draft.startTime,
      endTime: draft.endTime,
    );
  }

  static bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  int _nextId() {
    var highestId = 0;

    for (final reservation in [..._reservations, ..._pending]) {
      if (reservation.id > highestId) highestId = reservation.id;
    }

    return highestId + 1;
  }
}
