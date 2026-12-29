import 'package:club_management_app/core/constants/app_strings.dart';
import 'package:club_management_app/core/di/injection_container.dart' as di;
import 'package:club_management_app/core/router/app_router.dart';
import 'package:club_management_app/core/router/app_routes.dart';
import 'package:club_management_app/features/admin/data/datasources/admin_summary_remote_data_source.dart';
import 'package:club_management_app/features/admin/data/models/admin_summary_model.dart';
import 'package:club_management_app/features/admin/presentation/widgets/quick_access_card.dart';
import 'package:club_management_app/features/admin/presentation/widgets/summary_count_card.dart';
import 'package:club_management_app/features/auth/domain/entities/user.dart';
import 'package:club_management_app/features/members/data/datasources/member_fake_data_source.dart';
import 'package:club_management_app/features/members/data/models/member_model.dart';
import 'package:club_management_app/features/members/domain/entities/member.dart';
import 'package:club_management_app/features/members/domain/entities/member_collection_filter.dart';
import 'package:club_management_app/features/reservations/presentation/widgets/pending_reservations_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/app_test_harness.dart';
import '../../../helpers/member_roster_data_source.dart';

class GrowingClubDataSource implements AdminSummaryRemoteDataSource {
  int calls = 0;

  @override
  Future<AdminSummaryModel> fetchSummary() async {
    calls++;
    return AdminSummaryModel(activeMembers: 229 + calls, overdueMembers: 25);
  }
}

void main() {
  final roster = <MemberModel>[
    buildMember(id: 1, firstName: 'Juan', lastName: 'Zárate', daysOverdue: 42),
    buildMember(id: 2, firstName: 'Ana', lastName: 'Álvarez'),
    buildMember(
      id: 3,
      firstName: 'Luis',
      lastName: 'Gómez',
      status: MemberStatus.inactive,
    ),
  ];

  String currentLocation() => di
      .sl<AppRouter>()
      .router
      .routerDelegate
      .currentConfiguration
      .last
      .matchedLocation;

  String currentUri() => di
      .sl<AppRouter>()
      .router
      .routerDelegate
      .currentConfiguration
      .uri
      .toString();

  bool isChipSelected(WidgetTester tester, String label, int count) {
    final chip = tester.widget<ChoiceChip>(
      find.ancestor(
        of: find.text(AppStrings.withCount(label, count)),
        matching: find.byType(ChoiceChip),
      ),
    );

    return chip.selected;
  }

  Future<void> tapTab(WidgetTester tester, String label) async {
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text(label),
      ),
    );
    await settleSession(tester);
  }

  Future<void> bootHome(
    WidgetTester tester, {
    AdminSummaryRemoteDataSource? summarySource,
    UserRole role = UserRole.admin,
  }) async {
    await bootApp(
      tester,
      signedInAs: role,
      adminSummarySource: summarySource,
      memberSource: MemberRosterDataSource(roster),
    );
  }

  testWidgets('an admin lands on the home with the club summary', (
    tester,
  ) async {
    await bootHome(tester);

    expect(currentLocation(), AppRoutes.adminHome);
    expect(find.text('${MemberFakeDataSource.activeMembers}'), findsOneWidget);
    expect(find.text('${MemberFakeDataSource.overdueMembers}'), findsOneWidget);
  });

  testWidgets('the total members card opens Socios on every member', (
    tester,
  ) async {
    await bootHome(tester);

    await tester.tap(find.byType(SummaryCountCard).first);
    await settleSession(tester);

    expect(
      currentUri(),
      AppRoutes.adminMembersWithFilter(MemberCollectionFilter.all),
    );
    expect(
        isChipSelected(tester, AppStrings.adminMembersFilterAll, 2), isTrue);
  });

  testWidgets('the overdue members card opens Socios already filtered by mora', (
    tester,
  ) async {
    await bootHome(tester);

    await tester.tap(find.byType(SummaryCountCard).last);
    await settleSession(tester);

    expect(
      currentUri(),
      AppRoutes.adminMembersWithFilter(MemberCollectionFilter.overdue),
    );
    expect(
      isChipSelected(tester, AppStrings.adminMembersFilterOverdue, 1),
      isTrue,
    );
    expect(find.text('Juan Zárate'), findsOneWidget);
    expect(find.text('Ana Álvarez'), findsNothing);
  });

  testWidgets('the new member card opens the creation form', (tester) async {
    await bootHome(tester);

    await tester.tap(find.text(AppStrings.adminHomeNewMemberAccess));
    await settleSession(tester);

    expect(currentLocation(), AppRoutes.adminMemberCreation);
  });

  testWidgets('a card tap moves the bottom navigation onto Socios', (
    tester,
  ) async {
    await bootHome(tester);

    await tester.tap(find.byType(SummaryCountCard).last);
    await settleSession(tester);

    final navigationBar = tester.widget<NavigationBar>(
      find.byType(NavigationBar),
    );

    expect(navigationBar.selectedIndex, 1);
  });

  testWidgets('a second visit from another card re-applies its own filter', (
    tester,
  ) async {
    await bootHome(tester);

    await tester.tap(find.byType(SummaryCountCard).last);
    await settleSession(tester);
    await tapTab(tester, AppStrings.adminTabHome);
    await tester.tap(find.byType(SummaryCountCard).first);
    await settleSession(tester);

    expect(
        isChipSelected(tester, AppStrings.adminMembersFilterAll, 2), isTrue);
  });

  testWidgets('the register payment card asks first for the member', (
    tester,
  ) async {
    await bootHome(tester);

    await tester.tap(find.text(AppStrings.adminHomeRegisterPaymentAccess));
    await settleSession(tester);

    expect(currentLocation(), AppRoutes.adminPaymentMemberPicker);
    expect(find.text(AppStrings.paymentPickerQuestion), findsOneWidget);
  });

  testWidgets('a member created from the home already shows up in Socios', (
    tester,
  ) async {
    await bootApp(tester, signedInAs: UserRole.admin);
    await tapTab(tester, AppStrings.adminTabMembers);
    await tapTab(tester, AppStrings.adminTabHome);

    await tester.tap(find.text(AppStrings.adminHomeNewMemberAccess));
    await tester.pumpAndSettle();
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Ana');
    await tester.enterText(fields.at(1), 'Nueva');
    await tester.enterText(fields.at(2), '45999888');
    await tester.tap(find.text(AppStrings.memberFormSaveCreation));
    await tester.pumpAndSettle();
    await tapTab(tester, AppStrings.adminTabMembers);

    expect(
      find.text(
        AppStrings.withCount(
          AppStrings.adminMembersFilterAll,
          MemberFakeDataSource.activeMembers + 1,
        ),
      ),
      findsOneWidget,
    );

    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('a super admin sees the same home surface', (tester) async {
    await bootHome(tester, role: UserRole.superAdmin);

    expect(currentLocation(), AppRoutes.adminHome);
    expect(find.text(AppStrings.roleBadgeSuperAdmin), findsOneWidget);
    expect(find.text('${MemberFakeDataSource.activeMembers}'), findsOneWidget);
  });

  testWidgets('coming back from a pushed screen shows fresh numbers', (
    tester,
  ) async {
    final dataSource = GrowingClubDataSource();
    await bootHome(tester, summarySource: dataSource);

    await tester.tap(find.byType(QuickAccessCard).first);
    await settleSession(tester);
    di.sl<AppRouter>().router.pop();
    await settleSession(tester);

    expect(currentLocation(), AppRoutes.adminHome);
    expect(dataSource.calls, 2);
    expect(find.text('231'), findsOneWidget);
  });

  testWidgets('switching back to the home tab shows fresh numbers', (
    tester,
  ) async {
    final dataSource = GrowingClubDataSource();
    await bootHome(tester, summarySource: dataSource);

    await tapTab(tester, AppStrings.adminTabMembers);
    await tapTab(tester, AppStrings.adminTabHome);

    expect(dataSource.calls, 2);
    expect(find.text('231'), findsOneWidget);
  });

  group('the system back button', () {
    int selectedTab(WidgetTester tester) =>
        tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex;

    testWidgets('on another tab goes to the home instead of leaving the app', (
      tester,
    ) async {
      await bootHome(tester);
      await tapTab(tester, AppStrings.adminTabProfile);

      await tester.binding.handlePopRoute();
      await settleSession(tester);

      expect(currentLocation(), AppRoutes.adminHome);
      expect(selectedTab(tester), 0);
    });

    testWidgets('on the home leaves the app', (tester) async {
      final platformCalls = <String>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          platformCalls.add(call.method);
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger
            .setMockMethodCallHandler(SystemChannels.platform, null),
      );
      await bootHome(tester);

      await tester.binding.handlePopRoute();
      await settleSession(tester);

      expect(platformCalls, contains('SystemNavigator.pop'));
    });

    testWidgets('on a pushed screen goes back to the tab it was opened from', (
      tester,
    ) async {
      await bootHome(tester);
      await tapTab(tester, AppStrings.adminTabMembers);
      await tester.tap(find.text('Ana Álvarez'));
      await settleSession(tester);

      await tester.binding.handlePopRoute();
      await settleSession(tester);

      expect(currentLocation(), AppRoutes.adminMembers);
      expect(selectedTab(tester), 1);
    });
  });

  testWidgets(
      'on a small phone the quick access cards stay on screen above the '
      'upcoming reservations', (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await bootApp(tester, signedInAs: UserRole.admin);

    final navigationTop = tester.getTopLeft(find.byType(NavigationBar)).dy;
    for (final label in [
      AppStrings.adminHomeNewMemberAccess,
      AppStrings.adminHomeRegisterPaymentAccess,
    ]) {
      final card = find.ancestor(
        of: find.text(label),
        matching: find.byType(QuickAccessCard),
      );
      expect(tester.getBottomLeft(card).dy, lessThanOrEqualTo(navigationTop));
    }
    final requests = find.byType(PendingReservationsCard);
    expect(
      tester.getTopLeft(requests).dy,
      greaterThanOrEqualTo(
        tester.getBottomLeft(find.byType(QuickAccessCard).first).dy,
      ),
    );

    final upcoming =
        find.text(AppStrings.upcomingReservationsTitle.toUpperCase());
    await tester.scrollUntilVisible(
      upcoming,
      120,
      scrollable: find
          .descendant(
            of: find.byType(RefreshIndicator),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    expect(
      tester.getTopLeft(upcoming).dy,
      greaterThan(tester.getBottomLeft(requests).dy),
    );
  });
}
