import '../../../../core/network/money_json.dart';
import '../../../payments/data/models/payment_model.dart';
import '../../../payments/domain/entities/billing_month.dart';
import '../../domain/entities/own_payment.dart';
import '../../domain/entities/own_payments.dart';

class OwnPaymentsModel extends OwnPayments {
  const OwnPaymentsModel({
    required super.lastPaidMonth,
    required super.unpaidMonths,
    required super.payments,
  });

  static const String _lastPeriodCoveredKey = 'lastPeriodCovered';
  static const String _unpaidPeriodsKey = 'unpaidPeriods';
  static const String _paymentsKey = 'payments';
  static const String _idKey = 'id';
  static const String _amountKey = 'amount';
  static const String _periodCoveredKey = 'periodCovered';
  static const String _paymentMethodKey = 'paymentMethod';
  static const String _paidAtKey = 'paidAt';

  factory OwnPaymentsModel.fromJson(Map<String, dynamic> json) {
    final lastPeriodCovered = json[_lastPeriodCoveredKey] as String?;

    return OwnPaymentsModel(
      lastPaidMonth: lastPeriodCovered == null
          ? null
          : BillingMonth.parse(lastPeriodCovered),
      unpaidMonths: [
        for (final period in json[_unpaidPeriodsKey] as List<dynamic>)
          BillingMonth.parse(period as String),
      ],
      payments: [
        for (final row in (json[_paymentsKey] as List<dynamic>)
            .cast<Map<String, dynamic>>())
          _paymentFromJson(row),
      ],
    );
  }

  static OwnPayment _paymentFromJson(Map<String, dynamic> json) {
    return OwnPayment(
      id: (json[_idKey] as num).toInt(),
      amountCents: centsFromJson(json[_amountKey] as num),
      month: BillingMonth.parse(json[_periodCoveredKey] as String),
      method: PaymentModel.methodFromCode(json[_paymentMethodKey] as String),
      paidAt: DateTime.parse(json[_paidAtKey] as String),
    );
  }
}
