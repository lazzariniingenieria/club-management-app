import '../../../../core/errors/exceptions.dart';
import '../../../courts/domain/entities/clock_time.dart';
import '../../domain/entities/own_reservation.dart';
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

  static const String tennisCourt = 'Cancha de Tenis 1';
  static const String padelCourt = 'Cancha de Pádel 1';

  @override
  Future<List<OwnReservationModel>> fetchOwnReservations() async {
    await Future<void>.delayed(latency);
    if (_currentMemberId() == null) {
      throw NotFoundException('the account is not linked to a member');
    }

    return _seeded(_clock());
  }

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
