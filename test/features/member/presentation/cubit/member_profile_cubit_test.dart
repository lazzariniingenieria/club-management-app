import 'package:club_management_app/core/errors/failures.dart';
import 'package:club_management_app/features/admins/domain/usecases/change_own_password_use_case.dart';
import 'package:club_management_app/features/member/presentation/cubit/member_profile_cubit.dart';
import 'package:club_management_app/features/member/presentation/cubit/member_profile_state.dart';
import 'package:club_management_app/features/member_profile/domain/entities/own_profile.dart';
import 'package:club_management_app/features/member_profile/domain/usecases/load_own_profile_use_case.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

class MockLoadOwnProfileUseCase extends Mock implements LoadOwnProfileUseCase {}

class MockChangeOwnPasswordUseCase extends Mock
    implements ChangeOwnPasswordUseCase {}

void main() {
  const profile = OwnProfile(
    memberId: 34,
    firstName: 'María',
    lastName: 'Álvarez',
    dni: '30111222',
  );
  late MockLoadOwnProfileUseCase loadOwnProfile;
  late MockChangeOwnPasswordUseCase changeOwnPassword;
  late MemberProfileCubit cubit;

  setUp(() {
    loadOwnProfile = MockLoadOwnProfileUseCase();
    changeOwnPassword = MockChangeOwnPasswordUseCase();
    cubit = MemberProfileCubit(
      loadOwnProfile: loadOwnProfile,
      changeOwnPassword: changeOwnPassword,
    );
  });

  tearDown(() => cubit.close());

  test('starts loading', () {
    expect(cubit.state, const MemberProfileLoading());
  });

  test('shows the profile', () async {
    when(loadOwnProfile.call).thenAnswer((_) async => const Right(profile));

    await cubit.load();

    expect(cubit.state, const MemberProfileReady(profile));
  });

  test('says whether a failure to load is offline', () async {
    when(loadOwnProfile.call)
        .thenAnswer((_) async => const Left(NetworkFailure()));

    await cubit.load();
    expect(cubit.state, const MemberProfileFailure(isOffline: true));

    when(loadOwnProfile.call)
        .thenAnswer((_) async => const Left(ServerFailure()));

    await cubit.load();
    expect(cubit.state, const MemberProfileFailure(isOffline: false));
  });

  test('refreshing a loaded profile does not go back to the skeleton',
      () async {
    when(loadOwnProfile.call).thenAnswer((_) async => const Right(profile));
    await cubit.load();
    final states = <MemberProfileState>[];
    final subscription = cubit.stream.listen(states.add);

    await cubit.load();
    await subscription.cancel();

    expect(states, isNot(contains(const MemberProfileLoading())));
  });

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
