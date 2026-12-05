import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../entities/own_payments.dart';

abstract class OwnPaymentsRepository {
  Future<Either<Failure, OwnPayments>> loadOwnPayments();
}
