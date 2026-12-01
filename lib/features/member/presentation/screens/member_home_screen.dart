import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/widgets/skeleton_box.dart';
import '../../../member_payments/presentation/cubit/own_payments_cubit.dart';
import '../../../member_payments/presentation/cubit/own_payments_state.dart';
import '../../../member_payments/presentation/widgets/own_fee_status_card.dart';
import '../../../member_payments/presentation/widgets/own_payments_unavailable_view.dart';
import '../widgets/member_shell.dart';

class MemberHomeScreen extends StatelessWidget {
  const MemberHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.memberHomeTitle)),
      body: BlocBuilder<OwnPaymentsCubit, OwnPaymentsState>(
        builder: (context, state) => switch (state) {
          OwnPaymentsFailure(:final isOffline) => OwnPaymentsUnavailableView(
              isOffline: isOffline,
              onRetry: context.read<OwnPaymentsCubit>().load,
            ),
          _ => _HomeContent(state: state),
        },
      ),
    );
  }
}

class _HomeContent extends StatelessWidget {
  final OwnPaymentsState state;

  const _HomeContent({required this.state});

  void _openPayments(BuildContext context) {
    StatefulNavigationShell.of(context).goBranch(MemberShell.paymentsBranch);
  }

  @override
  Widget build(BuildContext context) {
    final current = state;

    return RefreshIndicator(
      onRefresh: context.read<OwnPaymentsCubit>().load,
      child: ListView(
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
          if (current is OwnPaymentsReady)
            OwnFeeStatusCard(
              ownPayments: current.ownPayments,
              today: current.today,
              onOpen: () => _openPayments(context),
            )
          else
            const SkeletonBox(height: 92, borderRadius: AppRadius.lgAll),
        ],
      ),
    );
  }
}
