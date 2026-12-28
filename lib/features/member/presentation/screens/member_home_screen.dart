import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/widgets/inline_error_card.dart';
import '../../../../shared/widgets/skeleton_box.dart';
import '../../../member_payments/presentation/cubit/own_payments_cubit.dart';
import '../../../member_payments/presentation/cubit/own_payments_state.dart';
import '../../../member_payments/presentation/widgets/own_fee_status_card.dart';
import '../../../member_payments/presentation/widgets/own_payments_unavailable_view.dart';
import '../../../member_reservations/presentation/cubit/own_reservations_cubit.dart';
import '../../../member_reservations/presentation/cubit/own_reservations_state.dart';
import '../../../member_reservations/presentation/widgets/next_reservation_section.dart';
import '../widgets/member_shell.dart';

class MemberHomeScreen extends StatelessWidget {
  const MemberHomeScreen({super.key});

  static Future<void> _loadAll(BuildContext context) => Future.wait([
        context.read<OwnPaymentsCubit>().load(),
        context.read<OwnReservationsCubit>().load(),
      ]);

  @override
  Widget build(BuildContext context) {
    final payments = context.watch<OwnPaymentsCubit>().state;
    final reservations = context.watch<OwnReservationsCubit>().state;
    final nothingLoaded = payments is OwnPaymentsFailure &&
        reservations is OwnReservationsFailure;

    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.memberHomeTitle)),
      body: nothingLoaded
          ? OwnPaymentsUnavailableView(
              isOffline: payments.isOffline,
              onRetry: () => _loadAll(context),
            )
          : RefreshIndicator(
              onRefresh: () => _loadAll(context),
              child: _HomeContent(
                payments: payments,
                reservations: reservations,
              ),
            ),
    );
  }
}

class _HomeContent extends StatelessWidget {
  final OwnPaymentsState payments;
  final OwnReservationsState reservations;

  const _HomeContent({required this.payments, required this.reservations});

  void _openBranch(BuildContext context, int branch) =>
      StatefulNavigationShell.of(context).goBranch(branch);

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(AppSpacing.lg),
      children: [
        Semantics(
          header: true,
          child: Text(
            AppStrings.memberHomeFeeSection.toUpperCase(),
            style: AppTextStyles.sectionLabel,
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        _FeeStatus(
          state: payments,
          onOpen: () => _openBranch(context, MemberShell.paymentsBranch),
        ),
        NextReservationSection(
          state: reservations,
          onOpen: () => _openBranch(context, MemberShell.reservationsBranch),
          onRequest: () => context.push(AppRoutes.memberReservationRequest),
          onRetry: context.read<OwnReservationsCubit>().load,
        ),
      ],
    );
  }
}

class _FeeStatus extends StatelessWidget {
  final OwnPaymentsState state;
  final VoidCallback onOpen;

  const _FeeStatus({required this.state, required this.onOpen});

  @override
  Widget build(BuildContext context) {
    return switch (state) {
      OwnPaymentsLoading() =>
        const SkeletonBox(height: 92, borderRadius: AppRadius.lgAll),
      OwnPaymentsReady(:final ownPayments) =>
        OwnFeeStatusCard(ownPayments: ownPayments, onOpen: onOpen),
      OwnPaymentsFailure(:final isOffline) => InlineErrorCard(
          title: isOffline
              ? AppStrings.ownPaymentsOfflineTitle
              : AppStrings.ownPaymentsServerErrorTitle,
          message: isOffline
              ? AppStrings.ownPaymentsOfflineMessage
              : AppStrings.ownPaymentsServerErrorMessage,
          onRetry: context.read<OwnPaymentsCubit>().load,
        ),
    };
  }
}
