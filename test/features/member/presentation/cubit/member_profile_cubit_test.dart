import 'package:club_management_app/core/errors/failures.dart';
import 'package:club_management_app/features/admins/domain/usecases/change_own_password_use_case.dart';
import 'package:club_management_app/features/member/presentation/cubit/member_profile_cubit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

class MockChangeOwnPasswordUseCase extends Mock
    implements ChangeOwnPasswordUseCase {}

void main() {
  late MockChangeOwnPasswordUseCase changeOwnPassword;
  late MemberProfileCubit cubit;

  setUp(() {
    changeOwnPassword = MockChangeOwnPasswordUseCase();
    cubit = MemberProfileCubit(changeOwnPassword);
  });

  tearDown(() => cubit.close());

  test('changing the password returns nothing when it goes through', () async {
    when(() => changeOwnPassword('nueva-clave-1'))
        .thenAnswer((_) async => const Right(null));

    expect(await cubit.changePassword('nueva-clave-1'), isNull);
    verify(() => changeOwnPassword('nueva-clave-1')).called(1);
  });

  test('changing the password returns the failure to explain it', () async {
    when(() => changeOwnPassword('nueva-clave-1'))
        .thenAnswer((_) async => const Left(NetworkFailure()));

    expect(await cubit.changePassword('nueva-clave-1'), const NetworkFailure());
  });
}
