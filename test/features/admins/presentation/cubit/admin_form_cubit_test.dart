import 'package:club_management_app/core/errors/failures.dart';
import 'package:club_management_app/features/admins/domain/entities/admin_draft.dart';
import 'package:club_management_app/features/admins/domain/usecases/reset_admin_password_use_case.dart';
import 'package:club_management_app/features/admins/domain/usecases/save_admin_use_case.dart';
import 'package:club_management_app/features/admins/domain/usecases/set_admin_active_use_case.dart';
import 'package:club_management_app/features/admins/presentation/cubit/admin_form_cubit.dart';
import 'package:club_management_app/features/admins/presentation/cubit/admin_form_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

class _MockSaveAdmin extends Mock implements SaveAdminUseCase {}

class _MockSetAdminActive extends Mock implements SetAdminActiveUseCase {}

class _MockResetPassword extends Mock implements ResetAdminPasswordUseCase {}

void main() {
  late _MockSaveAdmin saveAdmin;
  late AdminFormCubit cubit;

  setUpAll(() => registerFallbackValue(const AdminDraft(dni: '')));

  setUp(() {
    saveAdmin = _MockSaveAdmin();
    cubit = AdminFormCubit(
      saveAdmin: saveAdmin,
      setAdminActive: _MockSetAdminActive(),
      resetPassword: _MockResetPassword(),
    );
    when(() => saveAdmin.create(any(), any())).thenAnswer(
      (_) async => const Left(ConflictFailure('Duplicated')),
    );
  });

  tearDown(() => cubit.close());

  test('a conflict with a linked member may be its member account', () async {
    await cubit.create(const AdminDraft(dni: '40111222', memberId: 2), 'x');

    expect(cubit.state, const AdminFormConflict(linksMember: true));
  });

  test('a conflict without a linked member can only be the dni', () async {
    await cubit.create(const AdminDraft(dni: '40111222'), 'x');

    expect(cubit.state, const AdminFormConflict());
  });
}
