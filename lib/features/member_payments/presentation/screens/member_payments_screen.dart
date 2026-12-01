import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/widgets/skeleton_box.dart';
import '../../domain/entities/own_payment.dart';
import '../cubit/own_payments_cubit.dart';
import '../cubit/own_payments_state.dart';
import '../widgets/own_fee_status_card.dart';
import '../widgets/own_payment_detail_sheet.dart';
import '../widgets/own_payment_tile.dart';
import '../widgets/own_payments_unavailable_view.dart';

class MemberPaymentsScreen extends StatelessWidget {
  const MemberPaymentsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.memberPaymentsTitle)),
      body: BlocBuilder<OwnPaymentsCubit, OwnPaymentsState>(
        builder: (context, state) => switch (state) {
          OwnPaymentsLoading() => const _PaymentsSkeleton(),
          OwnPaymentsFailure(:final isOffline) => OwnPaymentsUnavailableView(
              isOffline: isOffline,
              onRetry: context.read<OwnPaymentsCubit>().load,
            ),
          OwnPaymentsReady() => _PaymentsContent(state: state),
        },
      ),
    );
  }
}

class _PaymentsContent extends StatelessWidget {
  final OwnPaymentsReady state;

  const _PaymentsContent({required this.state});

  @override
  Widget build(BuildContext context) {
    final payments = state.ownPayments.payments;

    return RefreshIndicator(
      onRefresh: context.read<OwnPaymentsCubit>().load,
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            sliver: SliverMainAxisGroup(
              slivers: [
                SliverToBoxAdapter(child: _PaymentsSummary(state: state)),
                if (payments.isEmpty)
                  const SliverToBoxAdapter(child: _EmptyHistory())
                else
                  _HistoryList(payments: payments),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PaymentsSummary extends StatelessWidget {
  final OwnPaymentsReady state;

  const _PaymentsSummary({required this.state});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        OwnFeeStatusCard(ownPayments: state.ownPayments, today: state.today),
        const SizedBox(height: AppSpacing.xl),
        Semantics(
          header: true,
          child: Text(
            AppStrings.ledgerHistoryTitle.toUpperCase(),
            style: AppTextStyles.sectionLabel,
          ),
        ),
        const SizedBox(height: AppSpacing.md),
      ],
    );
  }
}

class _HistoryList extends StatelessWidget {
  final List<OwnPayment> payments;

  const _HistoryList({required this.payments});

  @override
  Widget build(BuildContext context) {
    return SliverList.separated(
      itemCount: payments.length,
      separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.sm),
      itemBuilder: (context, index) => OwnPaymentTile(
        payment: payments[index],
        onOpen: () => OwnPaymentDetailSheet.show(context, payments[index]),
      ),
    );
  }
}

class _EmptyHistory extends StatelessWidget {
  const _EmptyHistory();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xl),
      child: Text(
        AppStrings.ownPaymentsEmpty,
        textAlign: TextAlign.center,
        style: AppTextStyles.bodyLargeMuted,
      ),
    );
  }
}

class _PaymentsSkeleton extends StatelessWidget {
  const _PaymentsSkeleton();

  static const int _placeholderRows = 4;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SkeletonBox(height: 92, borderRadius: AppRadius.lgAll),
          const SizedBox(height: AppSpacing.xl),
          const SkeletonBox(height: 16, width: 180),
          const SizedBox(height: AppSpacing.md),
          for (var row = 0; row < _placeholderRows; row++) ...[
            const SkeletonBox(height: 72),
            const SizedBox(height: AppSpacing.sm),
          ],
        ],
      ),
    );
  }
}
