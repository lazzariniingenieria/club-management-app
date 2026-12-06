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

  const OwnReservationTile({
    super.key,
    required this.reservation,
    required this.now,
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

    return MergeSemantics(
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.lg),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: AppRadius.mdAll,
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(reservation.courtName, style: AppTextStyles.labelLarge),
                  const SizedBox(height: AppSpacing.xs),
                  Text(_when, style: AppTextStyles.bodyMedium),
                  if (reservation.isRecurring)
                    Text(
                      AppStrings.ownReservationRecurring,
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            AppPill(label: label, tone: tone),
          ],
        ),
      ),
    );
  }
}
