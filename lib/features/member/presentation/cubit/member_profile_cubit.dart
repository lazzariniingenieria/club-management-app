import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/errors/failures.dart';
import '../../../admins/domain/usecases/change_own_password_use_case.dart';

class MemberProfileCubit extends Cubit<void> {
  final ChangeOwnPasswordUseCase _changeOwnPassword;

  MemberProfileCubit(this._changeOwnPassword) : super(null);

  Future<Failure?> changePassword(String newPassword) async {
    final result = await _changeOwnPassword(newPassword);

    return result.getLeft().toNullable();
  }
}
