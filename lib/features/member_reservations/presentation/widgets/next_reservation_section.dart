import 'package:flutter/material.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/widgets/app_secondary_button.dart';
import '../../../../shared/widgets/inline_error_card.dart';
import '../../../../shared/widgets/skeleton_box.dart';
import '../../../courts/presentation/formatting/court_block_formats.dart';
import '../../../reservations/presentation/formatting/reservation_formats.dart';
import '../../domain/entities/own_reservation.dart';
import '../cubit/own_reservations_state.dart';

class NextReservationSection extends StatelessWidget {
  final OwnReservationsState state;
  final VoidCallback onOpen;
  final VoidCallback onRequest;
  final VoidCallback onRetry;

  const NextReservationSection({
    super.key,
    required this.state,
    required this.onOpen,
    required this.onRequest,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final current = state;
    if (current is OwnReservationsWithoutCourts) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: AppSpacing.xl),
        Semantics(
          header: true,
          child: Text(
            AppStrings.memberHomeReservationSection.toUpperCase(),
            style: AppTextStyles.sectionLabel,
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        if (current is OwnReservationsReady) ...[
          _NextReservationCard(next: current.nextConfirmed, onOpen: onOpen),
          const SizedBox(height: AppSpacing.md),
          AppSecondaryButton(
            label: AppStrings.ownRequestAction,
            onPressed: onRequest,
          ),
        ] else if (current is OwnReservationsFailure)
          _LoadError(isOffline: current.isOffline, onRetry: onRetry)
        else
          const SkeletonBox(height: 92, borderRadius: AppRadius.lgAll),
      ],
    );
  }
}

class _NextReservationCard extends StatelessWidget {
  final OwnReservation? next;
  final VoidCallback onOpen;

  const _NextReservationCard({required this.next, required this.onOpen});

  @override
  Widget build(BuildContext context) {
    final reservation = next;

    return Semantics(
      container: true,
      button: true,
      child: Material(
        color: AppColors.infoSurface,
        borderRadius: AppRadius.lgAll,
        child: InkWell(
          onTap: onOpen,
          borderRadius: AppRadius.lgAll,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Row(
              children: [
                Expanded(
                  child: reservation == null
                      ? Text(
                          AppStrings.memberHomeNoReservation,
                          style: AppTextStyles.bodyMedium,
                        )
                      : _ReservationSummary(reservation: reservation),
                ),
                const Icon(
                  Icons.chevron_right_rounded,
                  color: AppColors.textSecondary,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ReservationSummary extends StatelessWidget {
  final OwnReservation reservation;

  const _ReservationSummary({required this.reservation});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          CourtBlockFormats.day(reservation.date),
          style: AppTextStyles.titleMedium,
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          ReservationFormats.hours(reservation.startTime, reservation.endTime),
          style: AppTextStyles.labelLarge,
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(reservation.courtName, style: AppTextStyles.bodyMedium),
      ],
    );
  }
}

class _LoadError extends StatelessWidget {
  final bool isOffline;
  final VoidCallback onRetry;

  const _LoadError({required this.isOffline, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return InlineErrorCard(
      title: isOffline
          ? AppStrings.ownReservationsOfflineTitle
          : AppStrings.ownReservationsServerErrorTitle,
      message: isOffline
          ? AppStrings.ownReservationsOfflineMessage
          : AppStrings.ownReservationsServerErrorMessage,
      onRetry: onRetry,
    );
  }
}
