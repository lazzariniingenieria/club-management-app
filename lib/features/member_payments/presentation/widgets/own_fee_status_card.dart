import 'package:flutter/material.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../payments/presentation/formatting/payment_formats.dart';
import '../../domain/entities/own_payments.dart';

class OwnFeeStatusCard extends StatelessWidget {
  final OwnPayments ownPayments;
  final DateTime today;
  final VoidCallback? onOpen;

  const OwnFeeStatusCard({
    super.key,
    required this.ownPayments,
    required this.today,
    this.onOpen,
  });

  @override
  Widget build(BuildContext context) {
    final status = _FeeStatus.of(ownPayments, today);

    return Semantics(
      container: true,
      button: onOpen != null,
      child: Material(
        color: status.background,
        borderRadius: AppRadius.lgAll,
        child: InkWell(
          onTap: onOpen,
          borderRadius: AppRadius.lgAll,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: _StatusRow(status: status, opens: onOpen != null),
          ),
        ),
      ),
    );
  }
}

class _StatusRow extends StatelessWidget {
  final _FeeStatus status;
  final bool opens;

  const _StatusRow({required this.status, required this.opens});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(status.icon, color: status.accent, size: 26),
        const SizedBox(width: AppSpacing.md),
        Expanded(child: _StatusText(status: status)),
        if (opens)
          const Icon(
            Icons.chevron_right_rounded,
            color: AppColors.textSecondary,
          ),
      ],
    );
  }
}

class _StatusText extends StatelessWidget {
  final _FeeStatus status;

  const _StatusText({required this.status});

  @override
  Widget build(BuildContext context) {
    final note = status.note;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          status.title,
          style: AppTextStyles.titleLarge.copyWith(
            color: status.accent,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(status.detail, style: AppTextStyles.labelLarge),
        if (note != null) ...[
          const SizedBox(height: AppSpacing.xs),
          Text(note, style: AppTextStyles.bodyMedium),
        ],
      ],
    );
  }
}

class _FeeStatus {
  final String title;
  final String detail;
  final String? note;
  final Color background;
  final Color accent;
  final IconData icon;

  const _FeeStatus({
    required this.title,
    required this.detail,
    required this.background,
    required this.accent,
    required this.icon,
    this.note,
  });

  factory _FeeStatus.of(OwnPayments ownPayments, DateTime today) {
    final unpaid = ownPayments.unpaidMonths(today);
    if (unpaid.isEmpty) {
      return _FeeStatus(
        title: AppStrings.ownFeeUpToDate,
        detail: _paidThroughOf(ownPayments),
        background: AppColors.successSurface,
        accent: AppColors.successText,
        icon: Icons.check_circle_outline_rounded,
      );
    }

    return _FeeStatus(
      title: AppStrings.ownFeeUnpaidCount(unpaid.length),
      detail: PaymentFormats.capitalized(PaymentFormats.monthsSummary(unpaid)),
      note: AppStrings.ownFeeHowToPay,
      background: AppColors.dangerSurface,
      accent: AppColors.dangerText,
      icon: Icons.error_outline_rounded,
    );
  }

  static String _paidThroughOf(OwnPayments ownPayments) {
    final lastPaid = ownPayments.lastPaidMonth;
    if (lastPaid == null) return AppStrings.ownFeeNoPaymentsYet;

    return AppStrings.ownFeePaidThrough(PaymentFormats.monthWithYear(lastPaid));
  }
}
