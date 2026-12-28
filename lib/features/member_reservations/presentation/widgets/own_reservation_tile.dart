import 'package:flutter/material.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/widgets/app_pill.dart';
import '../../../courts/presentation/formatting/court_block_formats.dart';
import '../../../reservations/presentation/formatting/reservation_formats.dart';
import '../../domain/entities/own_reservation.dart';

class OwnReservationTile extends StatelessWidget {
  final OwnReservation reservation;
  final DateTime now;
  final Widget? action;

  const OwnReservationTile({
    super.key,
    required this.reservation,
    required this.now,
    this.action,
  });

  String get _when => AppStrings.reservationDayAndHours(
        CourtBlockFormats.day(reservation.date),
        ReservationFormats.hours(reservation.startTime, reservation.endTime),
      );

  (String, AppPillTone) get _status {
    if (reservation.isUnansweredAt(now)) {
      return (AppStrings.ownReservationUnanswered, AppPillTone.neutral);
    }

    return switch (reservation.status) {
      OwnReservationStatus.pending => (
          AppStrings.ownReservationPending,
          AppPillTone.highlight
        ),
      OwnReservationStatus.confirmed => (
          AppStrings.ownReservationConfirmed,
          AppPillTone.success
        ),
      OwnReservationStatus.rejected => (
          AppStrings.ownReservationRejected,
          AppPillTone.danger
        ),
      OwnReservationStatus.cancelled => (
          AppStrings.ownReservationCancelled,
          AppPillTone.neutral
        ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final (label, tone) = _status;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.mdAll,
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          MergeSemantics(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: _details()),
                const SizedBox(width: AppSpacing.sm),
                AppPill(label: label, tone: tone),
              ],
            ),
          ),
          if (action != null)
            Align(alignment: AlignmentDirectional.centerEnd, child: action),
        ],
      ),
    );
  }

  Widget _details() {
    final secondary = AppTextStyles.bodyMedium.copyWith(
      color: AppColors.textSecondary,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(reservation.courtName, style: AppTextStyles.labelLarge),
        const SizedBox(height: AppSpacing.xs),
        Text(_when, style: AppTextStyles.bodyMedium),
        if (reservation.isRecurring)
          Text(AppStrings.ownReservationRecurring, style: secondary),
        if (reservation.onlyTheClubCanCancelAt(now))
          Text(AppStrings.ownReservationRecurringCancelHint, style: secondary),
      ],
    );
  }
}
