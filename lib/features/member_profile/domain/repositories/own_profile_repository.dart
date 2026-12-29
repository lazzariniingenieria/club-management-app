import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../entities/own_profile.dart';

abstract class OwnProfileRepository {
  Future<Either<Failure, OwnProfile>> loadOwnProfile();
}
