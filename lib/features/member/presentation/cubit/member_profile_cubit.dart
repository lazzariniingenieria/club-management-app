import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/errors/failures.dart';
import '../../../admins/domain/usecases/change_own_password_use_case.dart';
import '../../../member_profile/domain/usecases/load_own_profile_use_case.dart';
import 'member_profile_state.dart';

class MemberProfileCubit extends Cubit<MemberProfileState> {
  final LoadOwnProfileUseCase _loadOwnProfile;
  final ChangeOwnPasswordUseCase _changeOwnPassword;

  MemberProfileCubit({
    required LoadOwnProfileUseCase loadOwnProfile,
    required ChangeOwnPasswordUseCase changeOwnPassword,
  })  : _loadOwnProfile = loadOwnProfile,
        _changeOwnPassword = changeOwnPassword,
        super(const MemberProfileLoading());

  Future<void> load() async {
    if (state is! MemberProfileReady) emit(const MemberProfileLoading());

    final result = await _loadOwnProfile();
    if (isClosed) return;

    emit(result.fold(_stateFor, MemberProfileReady.new));
  }

  Future<Failure?> changePassword(String newPassword) async {
    final result = await _changeOwnPassword(newPassword);

    return result.getLeft().toNullable();
  }

  static MemberProfileState _stateFor(Failure failure) {
    return MemberProfileFailure(isOffline: failure is NetworkFailure);
  }
}
