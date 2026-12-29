import '../../../../core/constants/api_constants.dart';
import '../../../../core/logging/app_logger.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_object_reader.dart';
import '../models/own_payments_model.dart';

abstract class OwnPaymentsRemoteDataSource {
  Future<OwnPaymentsModel> fetchOwnPayments();
}

class OwnPaymentsRemoteDataSourceImpl implements OwnPaymentsRemoteDataSource {
  OwnPaymentsRemoteDataSourceImpl(ApiClient apiClient, AppLogger logger)
      : _reader = ApiObjectReader(
          apiClient: apiClient,
          logger: logger,
          logContext: _logContext,
        );

  final ApiObjectReader _reader;

  static const String _logContext = 'OwnPaymentsRemoteDataSource';

  @override
  Future<OwnPaymentsModel> fetchOwnPayments() {
    return _reader.readObject(
      path: ApiConstants.ownPayments,
      build: OwnPaymentsModel.fromJson,
    );
  }
}
