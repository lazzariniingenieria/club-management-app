import 'package:club_management_app/features/member_payments/data/models/own_payments_model.dart';
import 'package:club_management_app/features/member_payments/domain/entities/own_payment.dart';
import 'package:club_management_app/features/payments/domain/entities/billing_month.dart';
import 'package:club_management_app/features/payments/domain/entities/payment_method.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('parses the own payments of the member', () {
    final model = OwnPaymentsModel.fromJson(const {
      'lastPeriodCovered': '2026-11-01',
      'daysOverdue': 0,
      'payments': [
        {
          'id': 81,
          'amount': 15000.5,
          'paidAt': '2026-11-05T13:20:00Z',
          'periodCovered': '2026-11-01',
          'paymentMethod': 'TRANSFER',
        },
      ],
    });

    expect(model.lastPaidMonth, const BillingMonth(2026, 11));
    expect(model.daysOverdue, 0);
    expect(model.payments, [
      OwnPayment(
        id: 81,
        amountCents: 1500050,
        month: const BillingMonth(2026, 11),
        method: PaymentMethod.transfer,
        paidAt: DateTime.utc(2026, 11, 5, 13, 20),
      ),
    ]);
  });

  test('a member who never paid has no last month', () {
    final model = OwnPaymentsModel.fromJson(const {
      'lastPeriodCovered': null,
      'daysOverdue': 12,
      'payments': <Object>[],
    });

    expect(model.lastPaidMonth, isNull);
    expect(model.daysOverdue, 12);
    expect(model.payments, isEmpty);
  });
}
