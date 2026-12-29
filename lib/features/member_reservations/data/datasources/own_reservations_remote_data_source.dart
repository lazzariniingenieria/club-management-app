import '../../../../core/constants/api_constants.dart';
import '../../../../core/logging/app_logger.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_list_reader.dart';
import '../../../../core/network/api_writer.dart';
import '../../../courts/data/models/court_block_model.dart';
import '../../domain/entities/own_reservation_request.dart';
import '../models/court_availability_model.dart';
import '../models/own_reservation_model.dart';

abstract class OwnReservationsRemoteDataSource {
  Future<List<OwnReservationModel>> fetchOwnReservations();

  Future<List<CourtAvailabilityModel>> fetchAvailability(DateTime day);

  Future<void> requestReservation(OwnReservationRequest request);

  Future<void> cancelReservation(int reservationId);
}

class OwnReservationsRemoteDataSourceImpl
    implements OwnReservationsRemoteDataSource {
  OwnReservationsRemoteDataSourceImpl(ApiClient apiClient, AppLogger logger)
      : _reader = ApiListReader(
          apiClient: apiClient,
          logger: logger,
          logContext: _logContext,
        ),
        _writer = ApiWriter(
          apiClient: apiClient,
          logger: logger,
          logContext: _logContext,
        );

  final ApiListReader _reader;
  final ApiWriter _writer;

  static const String _logContext = 'OwnReservationsRemoteDataSource';

  @override
  Future<List<OwnReservationModel>> fetchOwnReservations() {
    return _reader.readLists(
      paths: [ApiConstants.ownReservations],
      build: (responses) => [
        for (final row in responses.single)
          OwnReservationModel.fromJson(row as Map<String, dynamic>),
      ],
    );
  }

  @override
  Future<List<CourtAvailabilityModel>> fetchAvailability(DateTime day) {
    final path = ApiConstants.ownCourtAvailabilityOn(
      CourtBlockModel.dayToJson(day),
    );

    return _reader.readLists(
      paths: [path],
      build: (responses) => [
        for (final row in responses.single)
          CourtAvailabilityModel.fromJson(row as Map<String, dynamic>),
      ],
    );
  }

  @override
  Future<void> requestReservation(OwnReservationRequest request) {
    return _writer.post(
      ApiConstants.ownReservations,
      OwnReservationModel.bodyFromRequest(request),
    );
  }

  @override
  Future<void> cancelReservation(int reservationId) {
    return _writer.patch(
      ApiConstants.ownReservationCancellation(reservationId),
    );
  }
}
