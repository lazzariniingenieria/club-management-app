import 'package:club_management_app/core/constants/app_strings.dart';
import 'package:club_management_app/core/di/injection_container.dart' as di;
import 'package:club_management_app/core/errors/exceptions.dart';
import 'package:club_management_app/core/router/app_router.dart';
import 'package:club_management_app/core/router/app_routes.dart';
import 'package:club_management_app/features/auth/domain/entities/user.dart';
import 'package:club_management_app/features/member_profile/data/datasources/own_profile_remote_data_source.dart';
import 'package:club_management_app/features/member_profile/data/models/own_profile_model.dart';
import 'package:club_management_app/features/member_profile/domain/entities/own_profile.dart';
import 'package:club_management_app/shared/widgets/logout_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/app_test_harness.dart';
import '../../../../helpers/in_memory_secure_storage.dart';

class ScriptedOwnProfileSource implements OwnProfileRemoteDataSource {
  ScriptedOwnProfileSource(this.profile, {this.failedLoadsLeft = 0});

  final OwnProfileModel profile;
  int failedLoadsLeft;

  @override
  Future<OwnProfileModel> fetchOwnProfile() async {
    if (failedLoadsLeft > 0) {
      failedLoadsLeft--;
      throw NetworkException('offline');
    }

    return profile;
  }
}

void main() {
  const withFamily = OwnProfileModel(
    memberId: 2,
    firstName: 'María',
    lastName: 'Álvarez',
    dni: '30111222',
    familyGroupId: 5,
    familyGroupName: 'Familia Álvarez',
    familyMembers: [
      FamilyMember(memberId: 3, firstName: 'Juan', lastName: 'Álvarez'),
    ],
  );
  const alone = OwnProfileModel(
    memberId: 2,
    firstName: 'María',
    lastName: 'Álvarez',
  );

  String currentLocation() =>
      di.sl<AppRouter>().router.routerDelegate.currentConfiguration.uri.path;

  Finder passwordLink() =>
      find.widgetWithText(TextButton, AppStrings.profileChangePassword);

  Future<InMemorySecureStorage> openProfile(
    WidgetTester tester, {
    OwnProfileRemoteDataSource? source,
  }) async {
    final storage = await bootApp(
      tester,
      signedInAs: UserRole.member,
      ownProfileSource: source,
    );
    di.sl<AppRouter>().router.go(AppRoutes.memberProfile);
    await tester.pumpAndSettle();

    return storage;
  }

  Future<void> saveNewPassword(WidgetTester tester, String password) async {
    final link = passwordLink();
    await tester.ensureVisible(link);
    await tester.pumpAndSettle();
    await tester.tap(link);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), password);
    await tester.tap(
      find.widgetWithText(ElevatedButton, AppStrings.passwordChangeAction),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('the member reaches the password change under Cerrar sesión', (
    tester,
  ) async {
    await openProfile(tester);
    final link = passwordLink();
    await tester.ensureVisible(link);
    await tester.pumpAndSettle();

    final logout = tester.getRect(find.byType(LogoutButton));
    final password = tester.getRect(link);
    expect(password.top, greaterThanOrEqualTo(logout.bottom));
    expect(password.width, logout.width);
    expect(find.text(AppStrings.memberProfilePasswordHelp), findsOneWidget);
  });

  testWidgets('a new password signs the member out to log in again', (
    tester,
  ) async {
    final storage = await openProfile(tester);

    await saveNewPassword(tester, 'nueva-clave-1');
    expect(find.text(AppStrings.passwordChangedTitle), findsOneWidget);

    await tester.tap(find.text(AppStrings.passwordChangedAction));
    await settleSession(tester);

    expect(currentLocation(), AppRoutes.login);
    expect(storage.values, isEmpty);
  });

  testWidgets('a short new password is explained in the field', (
    tester,
  ) async {
    await openProfile(tester);

    await saveNewPassword(tester, '1234');

    expect(find.text(AppStrings.passwordTooShort), findsOneWidget);
    expect(find.text(AppStrings.passwordChangedTitle), findsNothing);
  });

  testWidgets('shows the name, the DNI and the rest of the family group', (
    tester,
  ) async {
    await openProfile(tester, source: ScriptedOwnProfileSource(withFamily));

    expect(find.text('María Álvarez'), findsOneWidget);
    expect(find.text(AppStrings.memberProfileDni('30.111.222')), findsOneWidget);
    expect(find.text('Familia Álvarez'), findsOneWidget);
    expect(find.text('Juan Álvarez'), findsOneWidget);
  });

  testWidgets('a member without family group is told who builds it', (
    tester,
  ) async {
    await openProfile(tester, source: ScriptedOwnProfileSource(alone));

    expect(find.text('María Álvarez'), findsOneWidget);
    expect(find.text(AppStrings.memberWithoutDni), findsOneWidget);
    expect(find.text(AppStrings.memberProfileNoFamilyGroup), findsOneWidget);
  });

  testWidgets('a profile that fails to load is retried, and signing out still works',
      (tester) async {
    await openProfile(
      tester,
      source: ScriptedOwnProfileSource(withFamily, failedLoadsLeft: 1),
    );

    expect(find.text(AppStrings.memberProfileErrorTitle), findsOneWidget);
    expect(find.byType(LogoutButton), findsOneWidget);
    expect(passwordLink(), findsOneWidget);

    await tester.tap(find.text(AppStrings.retryAction));
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.memberProfileErrorTitle), findsNothing);
    expect(find.text('Juan Álvarez'), findsOneWidget);
  });
}
