import '../../../../core/constants/api_constants.dart';
import '../../../../core/logging/app_logger.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_list_reader.dart';
import '../models/own_reservation_model.dart';

abstract class OwnReservationsRemoteDataSource {
  Future<List<OwnReservationModel>> fetchOwnReservations();
}

class OwnReservationsRemoteDataSourceImpl
    implements OwnReservationsRemoteDataSource {
  OwnReservationsRemoteDataSourceImpl(ApiClient apiClient, AppLogger logger)
      : _reader = ApiListReader(
          apiClient: apiClient,
          logger: logger,
          logContext: _logContext,
        );

  final ApiListReader _reader;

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
}
