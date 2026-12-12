import '../../../../core/constants/api_constants.dart';
import '../../../../core/logging/app_logger.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_object_reader.dart';
import '../models/own_profile_model.dart';

abstract class OwnProfileRemoteDataSource {
  Future<OwnProfileModel> fetchOwnProfile();
}

class OwnProfileRemoteDataSourceImpl implements OwnProfileRemoteDataSource {
  OwnProfileRemoteDataSourceImpl(ApiClient apiClient, AppLogger logger)
      : _reader = ApiObjectReader(
          apiClient: apiClient,
          logger: logger,
          logContext: _logContext,
        );

  final ApiObjectReader _reader;

  static const String _logContext = 'OwnProfileRemoteDataSource';

  @override
  Future<OwnProfileModel> fetchOwnProfile() {
    return _reader.readObject(
      path: ApiConstants.ownProfile,
      build: OwnProfileModel.fromJson,
    );
  }
}
