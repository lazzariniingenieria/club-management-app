import 'package:club_management_app/features/member_payments/domain/entities/own_payments.dart';
import 'package:club_management_app/features/payments/domain/entities/billing_month.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('a member with months the API lists as unpaid is overdue', () {
    const overdue = OwnPayments(
      lastPaidMonth: BillingMonth(2026, 9),
      unpaidMonths: [BillingMonth(2026, 10), BillingMonth(2026, 11)],
      payments: [],
    );

    expect(overdue.isOverdue, isTrue);
  });

  test('a member without unpaid months is up to date', () {
    const upToDate = OwnPayments(
      lastPaidMonth: BillingMonth(2026, 12),
      unpaidMonths: [],
      payments: [],
    );

    expect(upToDate.isOverdue, isFalse);
  });
}
