import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/theme/app_navigation_bar_theme.dart';
import '../../../member_payments/presentation/cubit/own_payments_cubit.dart';
import '../../../member_reservations/presentation/cubit/own_reservations_cubit.dart';

class MemberShell extends StatelessWidget {
  final StatefulNavigationShell navigationShell;

  const MemberShell({super.key, required this.navigationShell});

  static const int homeBranch = 0;
  static const int paymentsBranch = 1;
  static const int reservationsBranch = 2;

  static const List<NavigationDestination> destinations = [
    NavigationDestination(
      icon: Icon(Icons.home_outlined),
      selectedIcon: Icon(Icons.home_rounded),
      label: AppStrings.memberTabHome,
    ),
    NavigationDestination(
      icon: Icon(Icons.receipt_long_outlined),
      selectedIcon: Icon(Icons.receipt_long_rounded),
      label: AppStrings.memberTabPayments,
    ),
    NavigationDestination(
      icon: Icon(Icons.event_note_outlined),
      selectedIcon: Icon(Icons.event_note_rounded),
      label: AppStrings.memberTabReservations,
    ),
    NavigationDestination(
      icon: Icon(Icons.person_outline_rounded),
      selectedIcon: Icon(Icons.person_rounded),
      label: AppStrings.memberTabProfile,
    ),
  ];

  bool get _isOnHome => navigationShell.currentIndex == homeBranch;

  void _returnHomeInsteadOfLeaving(bool didPop, Object? _) {
    if (!didPop) navigationShell.goBranch(homeBranch);
  }

  void _onDestinationSelected(int branch) {
    navigationShell.goBranch(
      branch,
      initialLocation: branch == navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<OwnPaymentsCubit>(
          create: (_) => sl<OwnPaymentsCubit>()..load(),
        ),
        BlocProvider<OwnReservationsCubit>(
          create: (_) => sl<OwnReservationsCubit>()..load(),
        ),
      ],
      child: _ReloadOnResume(
        child: PopScope(
          canPop: _isOnHome,
          onPopInvokedWithResult: _returnHomeInsteadOfLeaving,
          child: Scaffold(
            body: navigationShell,
            bottomNavigationBar: NavigationBarTheme(
              data: AppNavigationBarTheme.data,
              child: NavigationBar(
                selectedIndex: navigationShell.currentIndex,
                onDestinationSelected: _onDestinationSelected,
                destinations: destinations,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ReloadOnResume extends StatefulWidget {
  final Widget child;

  const _ReloadOnResume({required this.child});

  @override
  State<_ReloadOnResume> createState() => _ReloadOnResumeState();
}

class _ReloadOnResumeState extends State<_ReloadOnResume> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: _reload);
  }

  void _reload() {
    context.read<OwnPaymentsCubit>().load();
    context.read<OwnReservationsCubit>().load();
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
