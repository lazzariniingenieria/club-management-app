import 'package:club_management_app/core/constants/app_strings.dart';
import 'package:club_management_app/core/di/injection_container.dart' as di;
import 'package:club_management_app/core/errors/exceptions.dart';
import 'package:club_management_app/core/router/app_router.dart';
import 'package:club_management_app/core/router/app_routes.dart';
import 'package:club_management_app/features/auth/domain/entities/user.dart';
import 'package:club_management_app/features/member_payments/data/datasources/own_payments_remote_data_source.dart';
import 'package:club_management_app/features/member_payments/data/models/own_payments_model.dart';
import 'package:club_management_app/features/member_payments/domain/entities/own_payment.dart';
import 'package:club_management_app/features/member_reservations/data/datasources/own_reservations_fake_data_source.dart';
import 'package:club_management_app/features/payments/domain/entities/billing_month.dart';
import 'package:club_management_app/features/payments/domain/entities/payment_method.dart';
import 'package:club_management_app/shared/formatters/display_formats.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/app_test_harness.dart';

class ScriptedOwnPaymentsSource implements OwnPaymentsRemoteDataSource {
  ScriptedOwnPaymentsSource(this.ownPayments);

  OwnPaymentsModel ownPayments;
  int failedLoadsLeft = 0;
  int loads = 0;

  @override
  Future<OwnPaymentsModel> fetchOwnPayments() async {
    loads++;
    if (failedLoadsLeft > 0) {
      failedLoadsLeft--;
      throw NetworkException('offline');
    }

    return ownPayments;
  }
}

void main() {
  final currentMonth = BillingMonth.of(DateTime.now());
  final lastPaid = currentMonth.previous.previous;

  String currentLocation() =>
      di.sl<AppRouter>().router.routerDelegate.currentConfiguration.uri.path;

  OwnPaymentsModel overdue() => OwnPaymentsModel(
        lastPaidMonth: lastPaid,
        unpaidMonths: [lastPaid.next, currentMonth],
        payments: [
          OwnPayment(
            id: 81,
            amountCents: 1500000,
            month: lastPaid,
            method: PaymentMethod.cash,
            paidAt: DateTime(lastPaid.year, lastPaid.month, 5),
          ),
        ],
      );

  Future<void> openMemberApp(
    WidgetTester tester,
    ScriptedOwnPaymentsSource source,
  ) async {
    await bootApp(
      tester,
      signedInAs: UserRole.member,
      ownPaymentsSource: source,
    );
  }

  Future<void> tapTab(WidgetTester tester, String label) async {
    await tester.tap(
      find.descendant(
          of: find.byType(NavigationBar), matching: find.text(label)),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('the home tells how many months are owed and how to pay', (
    tester,
  ) async {
    await openMemberApp(tester, ScriptedOwnPaymentsSource(overdue()));

    expect(find.text(AppStrings.ownFeeUnpaidCount(2)), findsOneWidget);
    expect(find.text(AppStrings.ownFeeHowToPay), findsOneWidget);
  });

  testWidgets('the fee card of the home opens the payments tab', (
    tester,
  ) async {
    await openMemberApp(tester, ScriptedOwnPaymentsSource(overdue()));

    await tester.tap(find.text(AppStrings.ownFeeUnpaidCount(2)));
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.memberPaymentsTitle), findsOneWidget);
    expect(
      find.text(AppStrings.ledgerHistoryTitle.toUpperCase()),
      findsOneWidget,
    );
  });

  testWidgets('a payment of the history opens its detail', (tester) async {
    await openMemberApp(tester, ScriptedOwnPaymentsSource(overdue()));
    await tapTab(tester, AppStrings.memberTabPayments);

    await tester.tap(find.text(DisplayFormats.pesos(1500000)));
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.ownPaymentDetailPaidOn), findsOneWidget);
    expect(find.text(AppStrings.paymentMethodCash), findsWidgets);
  });

  testWidgets('a member up to date sees until when they paid', (tester) async {
    final upToDate = OwnPaymentsModel(
      lastPaidMonth: currentMonth,
      unpaidMonths: const [],
      payments: const [],
    );

    await openMemberApp(tester, ScriptedOwnPaymentsSource(upToDate));
    await tapTab(tester, AppStrings.memberTabPayments);

    expect(find.text(AppStrings.ownFeeUpToDate), findsOneWidget);
    expect(find.text(AppStrings.ownPaymentsEmpty), findsOneWidget);
  });

  testWidgets('payments that fail to load are retried', (tester) async {
    final source = ScriptedOwnPaymentsSource(overdue())..failedLoadsLeft = 1;

    await openMemberApp(tester, source);
    expect(find.text(AppStrings.ownPaymentsOfflineTitle), findsOneWidget);

    await tester.tap(find.text(AppStrings.retryAction));
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.ownFeeUnpaidCount(2)), findsOneWidget);
  });

  testWidgets('the fee status is read again when the app comes back', (
    tester,
  ) async {
    final source = ScriptedOwnPaymentsSource(overdue());
    await openMemberApp(tester, source);
    expect(find.text(AppStrings.ownFeeUnpaidCount(2)), findsOneWidget);

    source.ownPayments = OwnPaymentsModel(
      lastPaidMonth: currentMonth,
      unpaidMonths: const [],
      payments: const [],
    );
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();

    expect(source.loads, 2);
    expect(find.text(AppStrings.ownFeeUpToDate), findsOneWidget);
  });

  testWidgets('the reservations tab lists the own ones with their status', (
    tester,
  ) async {
    await openMemberApp(tester, ScriptedOwnPaymentsSource(overdue()));

    await tapTab(tester, AppStrings.memberTabReservations);

    expect(find.text(AppStrings.memberReservationsTitle), findsOneWidget);
    expect(
      find.text(OwnReservationsFakeDataSource.tennisCourt),
      findsOneWidget,
    );
    expect(find.text(AppStrings.ownReservationConfirmed), findsOneWidget);
    expect(find.text(AppStrings.ownReservationRejected), findsOneWidget);
    expect(find.text(AppStrings.ownReservationPending), findsOneWidget);
  });

  testWidgets('signing out from the profile returns to the login screen', (
    tester,
  ) async {
    final storage = await bootApp(
      tester,
      signedInAs: UserRole.member,
      ownPaymentsSource: ScriptedOwnPaymentsSource(overdue()),
    );
    await tapTab(tester, AppStrings.memberTabProfile);

    await tester.tap(find.text(AppStrings.logoutAction));
    await settleSession(tester);
    await tester.tap(find.widgetWithText(TextButton, AppStrings.logoutAction));
    await settleSession(tester);
    await tester.pumpAndSettle();

    expect(currentLocation(), AppRoutes.login);
    expect(storage.values, isEmpty);
    expect(find.byType(NavigationBar), findsNothing);
  });
}
