import 'package:flutter/material.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/formatters/display_formats.dart';
import '../../../../shared/widgets/summary_table.dart';
import '../../../payments/presentation/formatting/payment_formats.dart';
import '../../domain/entities/own_payment.dart';

class OwnPaymentDetailSheet extends StatelessWidget {
  final OwnPayment payment;

  const OwnPaymentDetailSheet({super.key, required this.payment});

  static Future<void> show(BuildContext context, OwnPayment payment) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => OwnPaymentDetailSheet(payment: payment),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.xl,
          0,
          AppSpacing.xl,
          AppSpacing.xl,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              AppStrings.paymentDetailTitle(
                PaymentFormats.monthWithYear(payment.month),
              ),
              style: AppTextStyles.titleLarge,
            ),
            const SizedBox(height: AppSpacing.lg),
            SummaryTable(rows: _rows()),
            const SizedBox(height: AppSpacing.lg),
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text(AppStrings.closeAction),
            ),
          ],
        ),
      ),
    );
  }

  List<SummaryRow> _rows() {
    return [
      SummaryRow(
        AppStrings.paymentDetailAmount,
        DisplayFormats.pesos(payment.amountCents),
      ),
      SummaryRow(
        AppStrings.paymentDetailMethod,
        PaymentFormats.method(payment.method),
      ),
      SummaryRow(
        AppStrings.ownPaymentDetailPaidOn,
        PaymentFormats.day(payment.paidAt),
      ),
    ];
  }
}
