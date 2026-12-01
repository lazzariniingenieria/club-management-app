import 'package:club_management_app/features/member_payments/domain/entities/own_payments.dart';
import 'package:club_management_app/features/payments/domain/entities/billing_month.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final today = DateTime(2026, 12, 10);

  OwnPayments ownPayments({BillingMonth? lastPaid, required int daysOverdue}) =>
      OwnPayments(
        lastPaidMonth: lastPaid,
        daysOverdue: daysOverdue,
        payments: const [],
      );

  test('a member up to date owes no month', () {
    final upToDate = ownPayments(
      lastPaid: const BillingMonth(2026, 12),
      daysOverdue: 0,
    );

    expect(upToDate.isOverdue, isFalse);
    expect(upToDate.unpaidMonths(today), isEmpty);
  });

  test('owes every month after the last one paid, up to the current one', () {
    final overdue = ownPayments(
      lastPaid: const BillingMonth(2026, 9),
      daysOverdue: 70,
    );

    expect(overdue.unpaidMonths(today), const [
      BillingMonth(2026, 10),
      BillingMonth(2026, 11),
      BillingMonth(2026, 12),
    ]);
  });

  test('crosses the year when the last month paid was in the previous one', () {
    final overdue = ownPayments(
      lastPaid: const BillingMonth(2026, 11),
      daysOverdue: 40,
    );

    expect(overdue.unpaidMonths(DateTime(2027, 1, 10)), const [
      BillingMonth(2026, 12),
      BillingMonth(2027, 1),
    ]);
  });

  test('without payments, the first month owed comes from the days overdue',
      () {
    final neverPaid = ownPayments(daysOverdue: 39);

    expect(neverPaid.unpaidMonths(today), const [
      BillingMonth(2026, 11),
      BillingMonth(2026, 12),
    ]);
  });
}
