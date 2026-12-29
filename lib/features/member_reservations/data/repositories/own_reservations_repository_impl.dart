import 'dart:async';

import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failure_mapper.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/logging/app_logger.dart';
import '../../domain/entities/court_availability.dart';
import '../../domain/entities/own_reservation.dart';
import '../../domain/entities/own_reservation_request.dart';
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

  final _changes = StreamController<void>.broadcast();

  @override
  Stream<void> get ownReservationChanges => _changes.stream;

  @override
  Future<Either<Failure, List<OwnReservation>>> loadOwnReservations() =>
      _guard('loadOwnReservations', remoteDataSource.fetchOwnReservations);

  @override
  Future<Either<Failure, List<CourtAvailability>>> loadAvailability(
    DateTime day,
  ) =>
      _guard(
        'loadAvailability',
        () => remoteDataSource.fetchAvailability(day),
      );

  @override
  Future<Either<Failure, void>> requestReservation(
    OwnReservationRequest request,
  ) =>
      _guardChange(
        'requestReservation',
        () => remoteDataSource.requestReservation(request),
      );

  @override
  Future<Either<Failure, void>> cancelReservation(int reservationId) =>
      _guardChange(
        'cancelReservation',
        () => remoteDataSource.cancelReservation(reservationId),
      );

  Future<Either<Failure, void>> _guardChange(
    String operation,
    Future<void> Function() run,
  ) async {
    final result = await _guard(operation, run);
    if (_mayHaveChanged(result.getLeft().toNullable())) _changes.add(null);

    return result;
  }

  static bool _mayHaveChanged(Failure? failure) => switch (failure) {
        null ||
        ConflictFailure() ||
        ValidationFailure() ||
        NotFoundFailure() ||
        ResponseTimeoutFailure() =>
          true,
        _ => false,
      };

  Future<Either<Failure, T>> _guard<T>(
    String operation,
    Future<T> Function() run,
  ) async {
    try {
      return Right(await run());
    } catch (error) {
      logger.error('$operation failed', context: _logContext, cause: error);

      return Left(failureFromException(error));
    }
  }
}
