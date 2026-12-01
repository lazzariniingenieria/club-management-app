import 'package:equatable/equatable.dart';

import '../../../payments/domain/entities/billing_month.dart';
import 'own_payment.dart';

class OwnPayments extends Equatable {
  final BillingMonth? lastPaidMonth;
  final int daysOverdue;
  final List<OwnPayment> payments;

  const OwnPayments({
    required this.lastPaidMonth,
    required this.daysOverdue,
    required this.payments,
  });

  bool get isOverdue => daysOverdue > 0;

  List<BillingMonth> unpaidMonths(DateTime today) {
    if (!isOverdue) return const [];

    final current = BillingMonth.of(today);
    final months = <BillingMonth>[];
    for (var month = _firstUnpaidMonth(today);
        !current.isBefore(month);
        month = month.next) {
      months.add(month);
    }

    return months;
  }

  BillingMonth _firstUnpaidMonth(DateTime today) {
    final lastPaid = lastPaidMonth;
    if (lastPaid != null) return lastPaid.next;

    final coverageStart = DateTime(
      today.year,
      today.month,
      today.day - daysOverdue,
    );

    return BillingMonth.of(coverageStart);
  }

  @override
  List<Object?> get props => [lastPaidMonth, daysOverdue, payments];
}
