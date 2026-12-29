import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../entities/own_payments.dart';
import '../repositories/own_payments_repository.dart';

class LoadOwnPaymentsUseCase {
  final OwnPaymentsRepository repository;

  LoadOwnPaymentsUseCase(this.repository);

  Future<Either<Failure, OwnPayments>> call() => repository.loadOwnPayments();
}
