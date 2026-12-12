import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failure_mapper.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/logging/app_logger.dart';
import '../../domain/entities/own_reservation.dart';
import '../../domain/repositories/own_reservations_repository.dart';
import '../datasources/own_reservations_remote_data_source.dart';

class OwnReservationsRepositoryImpl implements OwnReservationsRepository {
  final OwnReservationsRemoteDataSource remoteDataSource;
  final AppLogger logger;

  OwnReservationsRepositoryImpl({
    required this.remoteDataSource,
    required this.logger,
  });

  static const String _logContext = 'OwnReservationsRepository';

  @override
  Future<Either<Failure, List<OwnReservation>>> loadOwnReservations() async {
    try {
      return Right(await remoteDataSource.fetchOwnReservations());
    } catch (error) {
      logger.error(
        'loadOwnReservations failed',
        context: _logContext,
        cause: error,
      );

      return Left(failureFromException(error));
    }
  }
}
