import 'package:flutter/material.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/formatters/display_formats.dart';
import '../../../payments/presentation/formatting/payment_formats.dart';
import '../../domain/entities/own_payment.dart';

class OwnPaymentTile extends StatelessWidget {
  final OwnPayment payment;
  final VoidCallback onOpen;

  const OwnPaymentTile({
    super.key,
    required this.payment,
    required this.onOpen,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: AppStrings.paymentRowSemantics(
        PaymentFormats.monthWithYear(payment.month),
        DisplayFormats.pesos(payment.amountCents),
      ),
      excludeSemantics: true,
      child: Material(
        color: AppColors.surface,
        shape: const RoundedRectangleBorder(
          borderRadius: AppRadius.mdAll,
          side: BorderSide(color: AppColors.border),
        ),
        child: InkWell(
          onTap: onOpen,
          borderRadius: AppRadius.mdAll,
          child: _TileContent(payment: payment),
        ),
      ),
    );
  }
}

class _TileContent extends StatelessWidget {
  final OwnPayment payment;

  const _TileContent({required this.payment});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.md,
        AppSpacing.sm,
        AppSpacing.md,
      ),
      child: Row(
        children: [
          Expanded(child: _TileLines(payment: payment)),
          const SizedBox(width: AppSpacing.sm),
          Text(
            DisplayFormats.pesos(payment.amountCents),
            style: AppTextStyles.labelLarge.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const Icon(
            Icons.chevron_right_rounded,
            color: AppColors.textSecondary,
          ),
        ],
      ),
    );
  }
}

class _TileLines extends StatelessWidget {
  final OwnPayment payment;

  const _TileLines({required this.payment});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          PaymentFormats.monthTitle(payment.month),
          style: AppTextStyles.labelLarge,
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          AppStrings.ownPaymentPaidOn(
            PaymentFormats.day(payment.paidAt),
            PaymentFormats.method(payment.method),
          ),
          style: AppTextStyles.bodyMedium,
        ),
      ],
    );
  }
}
