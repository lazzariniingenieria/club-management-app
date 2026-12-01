import 'package:equatable/equatable.dart';

import '../../../payments/domain/entities/billing_month.dart';
import '../../../payments/domain/entities/payment_method.dart';

class OwnPayment extends Equatable {
  final int id;
  final int amountCents;
  final BillingMonth month;
  final PaymentMethod method;
  final DateTime paidAt;

  const OwnPayment({
    required this.id,
    required this.amountCents,
    required this.month,
    required this.method,
    required this.paidAt,
  });

  @override
  List<Object?> get props => [id, amountCents, month, method, paidAt];
}
