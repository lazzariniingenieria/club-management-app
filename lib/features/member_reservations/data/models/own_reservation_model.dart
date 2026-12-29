import '../../../courts/data/models/court_block_model.dart';
import '../../../courts/data/models/court_model.dart';
import '../../domain/entities/own_reservation.dart';
import '../../domain/entities/own_reservation_request.dart';

class OwnReservationModel extends OwnReservation {
  const OwnReservationModel({
    required super.id,
    required super.courtId,
    required super.courtName,
    required super.date,
    required super.startTime,
    required super.endTime,
    required super.status,
    super.isRecurring,
  });

  static const String _idKey = 'id';
  static const String _courtIdKey = 'courtId';
  static const String _courtNameKey = 'courtName';
  static const String _sourceKey = 'source';
  static const String _dateKey = 'date';
  static const String _startTimeKey = 'startTime';
  static const String _endTimeKey = 'endTime';
  static const String _statusKey = 'status';
  static const String _recurringSource = 'RECURRING';

  static const Map<String, OwnReservationStatus> _statuses = {
    'PENDING': OwnReservationStatus.pending,
    'CONFIRMED': OwnReservationStatus.confirmed,
    'REJECTED': OwnReservationStatus.rejected,
    'CANCELLED': OwnReservationStatus.cancelled,
  };

  factory OwnReservationModel.fromJson(Map<String, dynamic> json) {
    return OwnReservationModel(
      id: (json[_idKey] as num).toInt(),
      courtId: (json[_courtIdKey] as num).toInt(),
      courtName: json[_courtNameKey] as String,
      isRecurring: json[_sourceKey] == _recurringSource,
      date: DateTime.parse(json[_dateKey] as String),
      startTime: CourtModel.clockTimeFromJson(json[_startTimeKey] as String),
      endTime: CourtModel.clockTimeFromJson(json[_endTimeKey] as String),
      status: _statuses[json[_statusKey] as String]!,
    );
  }

  OwnReservationModel withStatus(OwnReservationStatus status) =>
      OwnReservationModel(
        id: id,
        courtId: courtId,
        courtName: courtName,
        isRecurring: isRecurring,
        date: date,
        startTime: startTime,
        endTime: endTime,
        status: status,
      );

  static Map<String, dynamic> bodyFromRequest(OwnReservationRequest request) {
    return {
      _courtIdKey: request.courtId,
      _dateKey: CourtBlockModel.dayToJson(request.date),
      _startTimeKey: CourtModel.clockTimeToJson(request.startTime),
      _endTimeKey: CourtModel.clockTimeToJson(request.endTime),
    };
  }
}
