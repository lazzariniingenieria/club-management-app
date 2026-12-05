import '../../../../core/errors/exceptions.dart';
import '../../../payments/data/datasources/payment_remote_data_source.dart';
import '../../../payments/domain/entities/billing_month.dart';
import '../../../payments/domain/entities/member_ledger.dart';
import '../../domain/entities/own_payment.dart';
import '../models/own_payments_model.dart';
import 'own_payments_remote_data_source.dart';

class OwnPaymentsFakeDataSource implements OwnPaymentsRemoteDataSource {
  OwnPaymentsFakeDataSource({
    required PaymentRemoteDataSource payments,
    required int? Function() currentMemberId,
  })  : _payments = payments,
        _currentMemberId = currentMemberId;

  final PaymentRemoteDataSource _payments;
  final int? Function() _currentMemberId;

  @override
  Future<OwnPaymentsModel> fetchOwnPayments() async {
    final memberId = _currentMemberId();
    if (memberId == null) {
      throw NotFoundException('the account is not linked to a member');
    }

    return _ownPaymentsOf(await _payments.fetchLedger(memberId));
  }

  static OwnPaymentsModel _ownPaymentsOf(MemberLedger ledger) {
    final live = [...ledger.livePayments]
      ..sort((a, b) => b.month.compareTo(a.month));

    return OwnPaymentsModel(
      lastPaidMonth: ledger.lastPaidMonth,
      unpaidMonths: _unpaidMonthsOf(ledger, DateTime.now()),
      payments: [
        for (final payment in live)
          OwnPayment(
            id: payment.id,
            amountCents: payment.amountCents,
            month: payment.month,
            method: payment.method,
            paidAt: payment.paidAt,
          ),
      ],
    );
  }

  static List<BillingMonth> _unpaidMonthsOf(
      MemberLedger ledger, DateTime today) {
    final member = ledger.member;
    if (!member.isActive || member.daysOverdue == 0) return const [];

    final current = BillingMonth.of(today);

    return [
      for (var month = ledger.suggestedMonth(today);
          !current.isBefore(month);
          month = month.next)
        month,
    ];
  }
}
