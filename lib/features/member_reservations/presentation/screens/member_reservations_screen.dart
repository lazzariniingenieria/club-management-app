import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/widgets/skeleton_box.dart';
import '../../../../shared/widgets/status_message_view.dart';
import '../../domain/entities/own_reservation.dart';
import '../cubit/own_reservations_cubit.dart';
import '../cubit/own_reservations_state.dart';
import '../widgets/cancellable_reservation_tile.dart';

class MemberReservationsScreen extends StatelessWidget {
  const MemberReservationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<OwnReservationsCubit>(
      create: (_) => sl<OwnReservationsCubit>()..load(),
      child: Scaffold(
        appBar: AppBar(title: const Text(AppStrings.memberReservationsTitle)),
        floatingActionButton: const _RequestButton(),
        body: const _ReservationsBody(),
      ),
    );
  }
}

class _RequestButton extends StatelessWidget {
  const _RequestButton();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<OwnReservationsCubit, OwnReservationsState>(
      builder: (context, state) => state is OwnReservationsReady
          ? FloatingActionButton.extended(
              onPressed: () => context.push(AppRoutes.memberReservationRequest),
              icon: const Icon(Icons.add_rounded),
              label: const Text(AppStrings.ownRequestAction),
            )
          : const SizedBox.shrink(),
    );
  }
}

class _ReservationsBody extends StatelessWidget {
  const _ReservationsBody();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<OwnReservationsCubit, OwnReservationsState>(
      builder: (context, state) => switch (state) {
        OwnReservationsLoading() => const _ReservationsSkeleton(),
        OwnReservationsWithoutCourts() => const _WithoutCourts(),
        OwnReservationsFailure(:final isOffline) => StatusMessageView(
            icon: isOffline ? Icons.wifi_off_rounded : Icons.cloud_off_rounded,
            title: isOffline
                ? AppStrings.ownReservationsOfflineTitle
                : AppStrings.ownReservationsServerErrorTitle,
            message: isOffline
                ? AppStrings.ownReservationsOfflineMessage
                : AppStrings.ownReservationsServerErrorMessage,
            actionLabel: AppStrings.retryAction,
            onAction: context.read<OwnReservationsCubit>().load,
          ),
        OwnReservationsReady(:final reservations, :final now) =>
          _ReservationsList(reservations: reservations, now: now),
      },
    );
  }
}

class _WithoutCourts extends StatelessWidget {
  const _WithoutCourts();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.sports_tennis_rounded,
              size: 40,
              color: AppColors.textSecondary,
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              AppStrings.ownReservationsWithoutCourts,
              style: AppTextStyles.bodyLargeMuted,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _ReservationsList extends StatelessWidget {
  final List<OwnReservation> reservations;
  final DateTime now;

  const _ReservationsList({required this.reservations, required this.now});

  static const double _spaceForTheButton = 96;

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: context.read<OwnReservationsCubit>().load,
      child: reservations.isEmpty
          ? ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(AppSpacing.xl),
              children: [
                Text(
                  AppStrings.ownReservationsEmpty,
                  textAlign: TextAlign.center,
                  style: AppTextStyles.bodyLargeMuted,
                ),
              ],
            )
          : ListView.separated(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.lg,
                AppSpacing.lg,
                _spaceForTheButton,
              ),
              itemCount: reservations.length,
              separatorBuilder: (_, __) =>
                  const SizedBox(height: AppSpacing.sm),
              itemBuilder: (_, index) => CancellableReservationTile(
                key: ValueKey(reservations[index].id),
                reservation: reservations[index],
                now: now,
              ),
            ),
    );
  }
}

class _ReservationsSkeleton extends StatelessWidget {
  const _ReservationsSkeleton();

  static const int _placeholderRows = 3;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        children: [
          for (var row = 0; row < _placeholderRows; row++) ...[
            const SkeletonBox(height: 84),
            const SizedBox(height: AppSpacing.sm),
          ],
        ],
      ),
    );
  }
}
