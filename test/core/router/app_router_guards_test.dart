import 'package:club_management_app/core/constants/app_strings.dart';
import 'package:club_management_app/core/di/injection_container.dart' as di;
import 'package:club_management_app/core/router/app_router.dart';
import 'package:club_management_app/core/router/app_routes.dart';
import 'package:club_management_app/features/auth/domain/entities/user.dart';
import 'package:club_management_app/features/club/data/datasources/club_fake_data_source.dart';
import 'package:club_management_app/features/members/domain/entities/member_collection_filter.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../helpers/app_test_harness.dart';

void main() {
  GoRouter routerUnderTest() => di.sl<AppRouter>().router;

  String currentLocation() =>
      routerUnderTest().routerDelegate.currentConfiguration.uri.path;

  Future<void> navigateTo(WidgetTester tester, String location) async {
    routerUnderTest().go(location);
    await settleSession(tester);
  }

  group('without a session', () {
    testWidgets('a protected route redirects to the login screen', (
      tester,
    ) async {
      await bootApp(tester);

      expect(currentLocation(), AppRoutes.login);

      await navigateTo(tester, AppRoutes.adminHome);
      expect(currentLocation(), AppRoutes.login);
    });
  });

  group('member', () {
    testWidgets('lands on the home of the member shell', (tester) async {
      await bootApp(tester, signedInAs: UserRole.member);

      expect(currentLocation(), AppRoutes.memberHome);
      expect(find.text(AppStrings.memberTabPayments), findsOneWidget);
      expect(find.text(AppStrings.adminTabMembers), findsNothing);
    });

    testWidgets('cannot reach the admin surface', (tester) async {
      await bootApp(tester, signedInAs: UserRole.member);

      await navigateTo(tester, AppRoutes.adminHome);
      expect(currentLocation(), AppRoutes.memberHome);

      await navigateTo(tester, AppRoutes.adminMembers);
      expect(currentLocation(), AppRoutes.memberHome);
    });
  });

  group('member reservation requests', () {
    testWidgets('a member reaches the form, but not the review without a slot',
        (tester) async {
      await bootApp(tester, signedInAs: UserRole.member);

      await navigateTo(tester, AppRoutes.memberReservationRequest);
      expect(currentLocation(), AppRoutes.memberReservationRequest);
      await tester.pumpAndSettle();

      await navigateTo(tester, AppRoutes.memberReservationReview);
      expect(currentLocation(), AppRoutes.memberReservations);
    });

    testWidgets('an admin cannot reach the form', (tester) async {
      await bootApp(tester, signedInAs: UserRole.admin);

      await navigateTo(tester, AppRoutes.memberReservationRequest);

      expect(currentLocation(), AppRoutes.adminHome);
    });
  });

  group('admin', () {
    testWidgets('cannot reach the member surface', (tester) async {
      await bootApp(tester, signedInAs: UserRole.admin);

      await navigateTo(tester, AppRoutes.memberPayments);

      expect(currentLocation(), AppRoutes.adminHome);
    });

    testWidgets('lands on the admin home and shows only the working tabs', (
      tester,
    ) async {
      await bootApp(tester, signedInAs: UserRole.admin);

      expect(currentLocation(), AppRoutes.adminHome);

      for (final tab in const [
        AppStrings.adminTabHome,
        AppStrings.adminTabMembers,
        AppStrings.adminTabProfile,
      ]) {
        expect(
          find.descendant(
            of: find.byType(NavigationBar),
            matching: find.text(tab),
          ),
          findsOneWidget,
        );
      }
    });

    testWidgets('shows the agenda tab when the club has courts enabled', (
      tester,
    ) async {
      await bootApp(tester, signedInAs: UserRole.admin);

      final navigationBar =
          tester.widget<NavigationBar>(find.byType(NavigationBar));

      expect(navigationBar.destinations, hasLength(4));
      expect(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text(AppStrings.adminTabReservations),
        ),
        findsOneWidget,
      );
    });

    testWidgets('has no agenda tab when the club has courts disabled', (
      tester,
    ) async {
      await bootApp(
        tester,
        signedInAs: UserRole.admin,
        clubSource: ClubFakeDataSource(
          latency: Duration.zero,
          courtsEnabled: false,
        ),
      );

      final navigationBar =
          tester.widget<NavigationBar>(find.byType(NavigationBar));

      expect(navigationBar.destinations, hasLength(3));
      expect(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text(AppStrings.adminTabReservations),
        ),
        findsNothing,
      );
    });

    testWidgets('reaches the admin push routes', (tester) async {
      await bootApp(tester, signedInAs: UserRole.admin);

      await navigateTo(tester, AppRoutes.adminCourts);
      expect(currentLocation(), AppRoutes.adminCourts);
    });

    testWidgets('reaches the payments tab carrying a filter', (tester) async {
      await bootApp(tester, signedInAs: UserRole.admin);

      await navigateTo(
        tester,
        AppRoutes.adminMembersWithFilter(MemberCollectionFilter.overdue),
      );

      expect(currentLocation(), AppRoutes.adminMembers);
    });

    testWidgets('is pushed out of the super-admin route', (tester) async {
      await bootApp(tester, signedInAs: UserRole.admin);

      await navigateTo(tester, AppRoutes.adminAdmins);
      expect(currentLocation(), AppRoutes.adminHome);
    });

    testWidgets('cannot go back to the login screen while signed in', (
      tester,
    ) async {
      await bootApp(tester, signedInAs: UserRole.admin);

      await navigateTo(tester, AppRoutes.login);
      expect(currentLocation(), AppRoutes.adminHome);
    });
  });

  group('super admin', () {
    testWidgets('shares the admin shell', (tester) async {
      await bootApp(tester, signedInAs: UserRole.superAdmin);

      expect(currentLocation(), AppRoutes.adminHome);
      expect(find.text(AppStrings.roleBadgeSuperAdmin), findsOneWidget);
    });

    testWidgets('reaches the admin management route', (tester) async {
      await bootApp(tester, signedInAs: UserRole.superAdmin);

      await navigateTo(tester, AppRoutes.adminAdmins);
      expect(currentLocation(), AppRoutes.adminAdmins);
    });
  });
}
