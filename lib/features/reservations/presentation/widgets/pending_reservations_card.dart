import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/widgets/inline_error_card.dart';
import '../cubit/pending_reservations_cubit.dart';
import '../cubit/pending_reservations_state.dart';

class PendingReservationsCard extends StatelessWidget {
  final VoidCallback onReview;

  const PendingReservationsCard({super.key, required this.onReview});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PendingReservationsCubit, PendingReservationsState>(
      builder: (context, state) => switch (state) {
        PendingReservationsHidden() ||
        PendingReservationsLoading() ||
        PendingReservationsFailure(clubFailed: true) =>
          const SizedBox.shrink(),
        PendingReservationsFailure(:final isOffline) => Padding(
            padding: const EdgeInsets.only(top: AppSpacing.xl),
            child: InlineErrorCard(
              title: AppStrings.reservationRequestsErrorTitle,
              message: isOffline
                  ? AppStrings.networkErrorMessage
                  : AppStrings.ledgerServerErrorMessage,
              onRetry: context.read<PendingReservationsCubit>().load,
            ),
          ),
        PendingReservationsReady(:final pending) when pending.items.isEmpty =>
          const SizedBox.shrink(),
        PendingReservationsReady(:final pending) => Padding(
            padding: const EdgeInsets.only(top: AppSpacing.xl),
            child: _PendingPanel(
              count: pending.items.length,
              onTap: onReview,
            ),
          ),
      },
    );
  }
}

class _PendingPanel extends StatelessWidget {
  final int count;
  final VoidCallback onTap;

  const _PendingPanel({required this.count, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.infoSurface,
      shape: const RoundedRectangleBorder(borderRadius: AppRadius.lgAll),
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.lgAll,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Semantics(
            button: true,
            label: '${AppStrings.reservationRequestsOpen}. '
                '${AppStrings.reservationRequestsCount(count)}',
            excludeSemantics: true,
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppStrings.reservationRequestsTitle.toUpperCase(),
                        style: AppTextStyles.sectionLabel.copyWith(
                          color: AppColors.brandNavy,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        AppStrings.reservationRequestsCount(count),
                        style: AppTextStyles.labelLarge,
                      ),
                    ],
                  ),
                ),
                Text(
                  AppStrings.reservationRequestsReview,
                  style: AppTextStyles.labelLarge.copyWith(
                    color: AppColors.accentBlue,
                  ),
                ),
                const Icon(
                  Icons.chevron_right_rounded,
                  color: AppColors.accentBlue,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
