import 'package:equatable/equatable.dart';

import '../../../payments/domain/entities/billing_month.dart';
import 'own_payment.dart';

class OwnPayments extends Equatable {
  final BillingMonth? lastPaidMonth;
  final List<BillingMonth> unpaidMonths;
  final List<OwnPayment> payments;

  const OwnPayments({
    required this.lastPaidMonth,
    required this.unpaidMonths,
    required this.payments,
  });

  bool get isOverdue => unpaidMonths.isNotEmpty;

  @override
  List<Object?> get props => [lastPaidMonth, unpaidMonths, payments];
}
