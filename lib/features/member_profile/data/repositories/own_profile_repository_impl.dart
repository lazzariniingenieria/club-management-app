import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failure_mapper.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/logging/app_logger.dart';
import '../../domain/entities/own_profile.dart';
import '../../domain/repositories/own_profile_repository.dart';
import '../datasources/own_profile_remote_data_source.dart';

class OwnProfileRepositoryImpl implements OwnProfileRepository {
  final OwnProfileRemoteDataSource remoteDataSource;
  final AppLogger logger;

  OwnProfileRepositoryImpl({
    required this.remoteDataSource,
    required this.logger,
  });

  static const String _logContext = 'OwnProfileRepository';

  @override
  Future<Either<Failure, OwnProfile>> loadOwnProfile() async {
    try {
      return Right(await remoteDataSource.fetchOwnProfile());
    } catch (error) {
      logger.error(
        'loadOwnProfile failed',
        context: _logContext,
        cause: error,
      );

      return Left(failureFromException(error));
    }
  }
}
