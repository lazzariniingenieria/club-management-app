import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failure_mapper.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/logging/app_logger.dart';
import '../../domain/entities/own_payments.dart';
import '../../domain/repositories/own_payments_repository.dart';
import '../datasources/own_payments_remote_data_source.dart';

class OwnPaymentsRepositoryImpl implements OwnPaymentsRepository {
  final OwnPaymentsRemoteDataSource remoteDataSource;
  final AppLogger logger;

  OwnPaymentsRepositoryImpl({
    required this.remoteDataSource,
    required this.logger,
  });

  static const String _logContext = 'OwnPaymentsRepository';

  @override
  Future<Either<Failure, OwnPayments>> loadOwnPayments() async {
    try {
      return Right(await remoteDataSource.fetchOwnPayments());
    } catch (error) {
      logger.error(
        'loadOwnPayments failed',
        context: _logContext,
        cause: error,
      );

      return Left(failureFromException(error));
    }
  }
}
