import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../entities/own_profile.dart';
import '../repositories/own_profile_repository.dart';

class LoadOwnProfileUseCase {
  final OwnProfileRepository repository;

  LoadOwnProfileUseCase(this.repository);

  Future<Either<Failure, OwnProfile>> call() => repository.loadOwnProfile();
}
