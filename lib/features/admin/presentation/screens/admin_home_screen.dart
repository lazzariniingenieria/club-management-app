import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/widgets/inline_error_card.dart';
import '../../../../shared/widgets/skeleton_box.dart';
import '../../../members/domain/entities/member_collection_filter.dart';
import '../../../reservations/presentation/cubit/pending_reservations_cubit.dart';
import '../../../reservations/presentation/cubit/upcoming_reservations_cubit.dart';
import '../../../reservations/presentation/widgets/pending_reservations_card.dart';
import '../../../reservations/presentation/widgets/upcoming_reservations_card.dart';
import '../../domain/entities/admin_summary.dart';
import '../cubit/admin_home_cubit.dart';
import '../cubit/admin_home_state.dart';
import '../widgets/admin_scaffold.dart';
import '../widgets/quick_access_card.dart';
import '../widgets/reports_access_card.dart';
import '../widgets/summary_count_card.dart';

class AdminHomeScreen extends StatelessWidget {
  const AdminHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<AdminHomeCubit>(
          create: (_) => sl<AdminHomeCubit>()..load(),
        ),
        BlocProvider<UpcomingReservationsCubit>(
          create: (_) => sl<UpcomingReservationsCubit>()..load(),
        ),
        BlocProvider<PendingReservationsCubit>(
          create: (_) => sl<PendingReservationsCubit>()..load(),
        ),
      ],
      child: const AdminScaffold(
        title: AppStrings.adminHomeTitle,
        showsRoleBadge: true,
        body: _ReloadOnReturn(child: _AdminHomeBody()),
      ),
    );
  }
}

class _ReloadOnReturn extends StatefulWidget {
  final Widget child;

  const _ReloadOnReturn({required this.child});

  @override
  State<_ReloadOnReturn> createState() => _ReloadOnReturnState();
}

class _ReloadOnReturnState extends State<_ReloadOnReturn> {
  GoRouterDelegate? _routerDelegate;
  bool _homeWasShown = true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _routerDelegate?.removeListener(_onRouteChanged);
    _routerDelegate = GoRouter.maybeOf(context)?.routerDelegate;
    _routerDelegate?.addListener(_onRouteChanged);
  }

  @override
  void dispose() {
    _routerDelegate?.removeListener(_onRouteChanged);
    super.dispose();
  }

  void _onRouteChanged() {
    final homeIsShown = _isShowingHome();
    if (homeIsShown && !_homeWasShown && mounted) _reloadHome(context);
    _homeWasShown = homeIsShown;
  }

  bool _isShowingHome() {
    final matches = _routerDelegate!.currentConfiguration;
    return matches.isNotEmpty &&
        matches.last.matchedLocation == AppRoutes.adminHome;
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

Future<void> _reloadHome(BuildContext context) async {
  await Future.wait([
    context.read<AdminHomeCubit>().load(),
    context.read<UpcomingReservationsCubit>().load(),
    context.read<PendingReservationsCubit>().load(),
  ]);
}

Future<void> _refreshHome(BuildContext context) async {
  await Future.wait([
    context.read<AdminHomeCubit>().load(),
    context.read<UpcomingReservationsCubit>().refresh(),
    context.read<PendingReservationsCubit>().refresh(),
  ]);
}

class _AdminHomeBody extends StatelessWidget {
  const _AdminHomeBody();

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: () => _refreshHome(context),
      child: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        physics: const AlwaysScrollableScrollPhysics(),
        children: const [
          _SectionTitle(AppStrings.adminHomeSummaryTitle),
          SizedBox(height: AppSpacing.md),
          _SummarySection(),
          SizedBox(height: AppSpacing.md),
          _ReportsAccess(),
          SizedBox(height: AppSpacing.xl),
          _SectionTitle(AppStrings.adminHomeQuickAccessTitle),
          SizedBox(height: AppSpacing.md),
          _QuickAccessRow(),
          _PendingReservations(),
          _UpcomingReservations(),
        ],
      ),
    );
  }
}

class _ReportsAccess extends StatelessWidget {
  const _ReportsAccess();

  @override
  Widget build(BuildContext context) {
    return ReportsAccessCard(
      onTap: () => context.push(AppRoutes.adminReports),
    );
  }
}

class _PendingReservations extends StatelessWidget {
  const _PendingReservations();

  @override
  Widget build(BuildContext context) {
    return PendingReservationsCard(
      onReview: () => context.push(AppRoutes.adminReservationRequests),
    );
  }
}

class _UpcomingReservations extends StatelessWidget {
  const _UpcomingReservations();

  @override
  Widget build(BuildContext context) {
    return UpcomingReservationsCard(
      onOpenAgenda: () => context.go(AppRoutes.adminReservations),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;

  const _SectionTitle(this.title);

  @override
  Widget build(BuildContext context) {
    return Text(title.toUpperCase(), style: AppTextStyles.sectionLabel);
  }
}

class _SummarySection extends StatelessWidget {
  const _SummarySection();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AdminHomeCubit, AdminHomeState>(
      builder: (context, state) => switch (state) {
        AdminHomeLoading() => const _SummarySkeleton(),
        AdminHomeReady(:final summary) => _SummaryCards(summary: summary),
        AdminHomeFailure(:final message) => InlineErrorCard(
            title: AppStrings.adminHomeSummaryErrorTitle,
            message: message,
            onRetry: () => context.read<AdminHomeCubit>().load(),
          ),
      },
    );
  }
}

class _SummaryCards extends StatelessWidget {
  final AdminSummary summary;

  const _SummaryCards({required this.summary});

  void _openMembers(BuildContext context, MemberCollectionFilter filter) =>
      context.go(AppRoutes.adminMembersWithFilter(filter));

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SummaryCountCard(
          label: AppStrings.adminHomeTotalMembers,
          count: summary.activeMembers,
          variant: SummaryCardVariant.activeMembers,
          onTap: () => _openMembers(context, MemberCollectionFilter.all),
        ),
        const SizedBox(height: AppSpacing.md),
        SummaryCountCard(
          label: AppStrings.adminHomeOverdueMembers,
          count: summary.overdueMembers,
          variant: SummaryCardVariant.overdueMembers,
          onTap: () => _openMembers(context, MemberCollectionFilter.overdue),
        ),
      ],
    );
  }
}

class _SummarySkeleton extends StatelessWidget {
  const _SummarySkeleton();

  static const double _cardHeight = 84;

  @override
  Widget build(BuildContext context) {
    return const Column(
      children: [
        SkeletonBox(height: _cardHeight, borderRadius: AppRadius.lgAll),
        SizedBox(height: AppSpacing.md),
        SkeletonBox(height: _cardHeight, borderRadius: AppRadius.lgAll),
      ],
    );
  }
}

class _QuickAccessRow extends StatelessWidget {
  const _QuickAccessRow();

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: QuickAccessCard(
              label: AppStrings.adminHomeNewMemberAccess,
              variant: QuickAccessVariant.newMember,
              onTap: () => context.push(AppRoutes.adminMemberCreation),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: QuickAccessCard(
              label: AppStrings.adminHomeRegisterPaymentAccess,
              variant: QuickAccessVariant.registerPayment,
              onTap: () => context.push(AppRoutes.adminPaymentMemberPicker),
            ),
          ),
        ],
      ),
    );
  }
}
