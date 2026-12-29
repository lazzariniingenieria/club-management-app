import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/widgets/app_snack_bar.dart';
import '../../../../shared/widgets/confirmation_dialog.dart';
import '../../../../shared/widgets/skeleton_box.dart';
import '../../../../shared/widgets/status_message_view.dart';
import '../../../admin/presentation/widgets/admin_scaffold.dart';
import '../../domain/entities/upcoming_reservations.dart';
import '../cubit/pending_reservations_cubit.dart';
import '../cubit/pending_reservations_state.dart';
import '../formatting/reservation_formats.dart';

class PendingReservationsScreen extends StatelessWidget {
  const PendingReservationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<PendingReservationsCubit>(
      create: (_) => sl<PendingReservationsCubit>()..load(),
      child: const AdminScaffold(
        title: AppStrings.reservationRequestsTitle,
        body: _RequestsContent(),
      ),
    );
  }
}

class _RequestsContent extends StatelessWidget {
  const _RequestsContent();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PendingReservationsCubit, PendingReservationsState>(
      builder: (context, state) => switch (state) {
        PendingReservationsLoading() => const _RequestsSkeleton(),
        PendingReservationsFailure(:final isOffline) => StatusMessageView(
            icon: isOffline ? Icons.wifi_off_rounded : Icons.dns_outlined,
            title: AppStrings.reservationRequestsErrorTitle,
            message: isOffline
                ? AppStrings.networkErrorMessage
                : AppStrings.ledgerServerErrorMessage,
            actionLabel: AppStrings.retryAction,
            onAction: context.read<PendingReservationsCubit>().load,
          ),
        PendingReservationsHidden() => const _NoRequests(),
        PendingReservationsReady(:final pending, :final now) =>
          pending.items.isEmpty
              ? const _NoRequests()
              : _RequestsList(pending: pending, now: now),
      },
    );
  }
}

class _NoRequests extends StatelessWidget {
  const _NoRequests();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.event_available_rounded,
            size: 40,
            color: AppColors.textSecondary,
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            AppStrings.reservationRequestsEmptyTitle,
            style: AppTextStyles.titleMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            AppStrings.reservationRequestsEmptyHint,
            style: AppTextStyles.bodyLargeMuted,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _RequestsList extends StatelessWidget {
  final UpcomingReservations pending;
  final DateTime now;

  const _RequestsList({required this.pending, required this.now});

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: context.read<PendingReservationsCubit>().refresh,
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(AppSpacing.lg),
        itemCount: pending.items.length,
        separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.md),
        itemBuilder: (_, index) => _RequestTile(
          key: ValueKey(pending.items[index].reservation.id),
          item: pending.items[index],
          pending: pending,
          hasStarted: pending.items[index].hasStartedAt(now),
        ),
      ),
    );
  }
}

class _RequestTile extends StatefulWidget {
  final UpcomingReservation item;
  final UpcomingReservations pending;
  final bool hasStarted;

  const _RequestTile({
    super.key,
    required this.item,
    required this.pending,
    required this.hasStarted,
  });

  @override
  State<_RequestTile> createState() => _RequestTileState();
}

class _RequestTileState extends State<_RequestTile> {
  bool _isBusy = false;

  UpcomingReservation get _item => widget.item;

  String get _holder => ReservationFormats.holderOf(
        _item.reservation,
        widget.pending.memberOf(_item.reservation),
      );

  String get _when => ReservationFormats.dayAndHours(_item.reservation);

  Future<void> _approve() =>
      _run((cubit) => cubit.approve(_item.reservation.id));

  Future<void> _reject() async {
    final confirmed = await ConfirmationDialog.show(
      context,
      ConfirmationDialog(
        title: AppStrings.reservationRejectTitle(_holder),
        message: AppStrings.reservationRejectMessage(_item.court.name, _when),
        confirmLabel: AppStrings.reservationRejectConfirm,
        dismissLabel: AppStrings.backAction,
        isDestructive: true,
      ),
    );
    if (!confirmed || !mounted) return;

    await _run((cubit) => cubit.reject(_item.reservation.id));
  }

  Future<void> _run(
    Future<RequestDecision> Function(PendingReservationsCubit cubit) action,
  ) async {
    final cubit = context.read<PendingReservationsCubit>();
    setState(() => _isBusy = true);
    final decision = await action(cubit);
    if (!mounted) return;

    setState(() => _isBusy = false);
    showAppSnackBar(
      context,
      _messageOf(decision),
      isError: _isError(decision),
    );
  }

  static String _messageOf(RequestDecision decision) => switch (decision) {
        RequestDecision.approved => AppStrings.reservationApproved,
        RequestDecision.rejected => AppStrings.reservationRejected,
        RequestDecision.slotUnavailable =>
          AppStrings.reservationRequestSlotUnavailable,
        RequestDecision.notApprovable =>
          AppStrings.reservationRequestNotApprovable,
        RequestDecision.alreadyResolved =>
          AppStrings.reservationRequestAlreadyResolved,
        RequestDecision.offline => AppStrings.networkErrorMessage,
        RequestDecision.failed => AppStrings.serverErrorMessage,
      };

  static bool _isError(RequestDecision decision) => switch (decision) {
        RequestDecision.approved ||
        RequestDecision.rejected ||
        RequestDecision.alreadyResolved =>
          false,
        _ => true,
      };

  @override
  Widget build(BuildContext context) {
    final member = widget.pending.memberOf(_item.reservation);
    final hours = ReservationFormats.ofReservation(_item.reservation);

    return Material(
      color: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: AppRadius.mdAll,
        side: BorderSide(color: AppColors.border),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            MergeSemantics(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(_holder, style: AppTextStyles.titleMedium),
                  const SizedBox(height: AppSpacing.xs),
                  Text(_item.court.name, style: AppTextStyles.bodyMedium),
                  Text(_when, style: AppTextStyles.labelLarge),
                ],
              ),
            ),
            if (member != null && member.isOverdue) ...[
              const SizedBox(height: AppSpacing.sm),
              _OverdueBadge(days: member.daysOverdue),
            ],
            const SizedBox(height: AppSpacing.md),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                if (widget.hasStarted)
                  Expanded(
                    child: Text(
                      AppStrings.reservationRequestStarted,
                      style: AppTextStyles.bodyMedium,
                    ),
                  ),
                Semantics(
                  button: true,
                  excludeSemantics: true,
                  label: AppStrings.reservationRejectSemantics(hours, _holder),
                  onTap: _isBusy ? null : _reject,
                  child: TextButton(
                    onPressed: _isBusy ? null : _reject,
                    child: const Text(AppStrings.reservationReject),
                  ),
                ),
                if (!widget.hasStarted) ...[
                  const SizedBox(width: AppSpacing.sm),
                  Semantics(
                    button: true,
                    excludeSemantics: true,
                    label:
                        AppStrings.reservationApproveSemantics(hours, _holder),
                    onTap: _isBusy ? null : _approve,
                    child: FilledButton(
                      onPressed: _isBusy ? null : _approve,
                      child: const Text(AppStrings.reservationApprove),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _OverdueBadge extends StatelessWidget {
  final int days;

  const _OverdueBadge({required this.days});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.xs,
        ),
        decoration: const BoxDecoration(
          color: AppColors.dangerSurface,
          borderRadius: AppRadius.smAll,
        ),
        child: Text(
          AppStrings.daysOverdueBadge(days),
          style: AppTextStyles.labelLarge.copyWith(color: AppColors.dangerText),
        ),
      ),
    );
  }
}

class _RequestsSkeleton extends StatelessWidget {
  const _RequestsSkeleton();

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        children: [
          for (var row = 0; row < 3; row++) ...[
            const SkeletonBox(height: 140),
            const SizedBox(height: AppSpacing.md),
          ],
        ],
      ),
    );
  }
}
