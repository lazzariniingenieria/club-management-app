import 'package:club_management_app/core/constants/app_strings.dart';
import 'package:club_management_app/core/errors/exceptions.dart';
import 'package:club_management_app/features/auth/domain/entities/user.dart';
import 'package:club_management_app/features/member_payments/data/datasources/own_payments_remote_data_source.dart';
import 'package:club_management_app/features/member_payments/data/models/own_payments_model.dart';
import 'package:club_management_app/features/member_payments/domain/entities/own_payment.dart';
import 'package:club_management_app/features/payments/domain/entities/billing_month.dart';
import 'package:club_management_app/features/payments/domain/entities/payment_method.dart';
import 'package:club_management_app/shared/formatters/display_formats.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/app_test_harness.dart';

class ScriptedOwnPaymentsSource implements OwnPaymentsRemoteDataSource {
  ScriptedOwnPaymentsSource(this.ownPayments);

  final OwnPaymentsModel ownPayments;
  int failedLoadsLeft = 0;

  @override
  Future<OwnPaymentsModel> fetchOwnPayments() async {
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

  OwnPaymentsModel overdue() => OwnPaymentsModel(
        lastPaidMonth: lastPaid,
        daysOverdue: 40,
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
      find.descendant(of: find.byType(NavigationBar), matching: find.text(label)),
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
      daysOverdue: 0,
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

  testWidgets('reservations are coming soon and the profile signs out', (
    tester,
  ) async {
    await openMemberApp(tester, ScriptedOwnPaymentsSource(overdue()));

    await tapTab(tester, AppStrings.memberTabReservations);
    expect(find.text(AppStrings.memberReservationsComingSoon), findsOneWidget);

    await tapTab(tester, AppStrings.memberTabProfile);
    expect(find.text(AppStrings.logoutAction), findsOneWidget);
  });
}
