import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/admin/presentation/screens/admin_home_screen.dart';
import '../../features/admin/presentation/screens/admin_profile_screen.dart';
import '../../features/admin/presentation/widgets/admin_shell.dart';
import '../../features/admins/presentation/screens/admin_form_args.dart';
import '../../features/admins/presentation/screens/admin_form_screen.dart';
import '../../features/admins/presentation/screens/admins_screen.dart';
import '../../features/auth/domain/entities/user.dart';
import '../../features/auth/presentation/bloc/auth_bloc.dart';
import '../../features/auth/presentation/bloc/auth_state.dart';
import '../../features/auth/presentation/screens/forgot_password_screen.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/splash_screen.dart';
import '../../features/courts/domain/entities/court.dart';
import '../../features/courts/presentation/screens/court_block_form_screen.dart';
import '../../features/courts/presentation/screens/court_blocks_screen.dart';
import '../../features/courts/presentation/screens/court_form_screen.dart';
import '../../features/courts/presentation/screens/courts_screen.dart';
import '../../features/dev/presentation/screens/component_gallery_screen.dart';
import '../../features/family_groups/presentation/screens/family_group_picker_screen.dart';
import '../../features/family_groups/presentation/screens/family_group_screen.dart';
import '../../features/family_groups/presentation/screens/family_group_start_screen.dart';
import '../../features/member/presentation/screens/member_home_screen.dart';
import '../../features/member/presentation/screens/member_profile_screen.dart';
import '../../features/member/presentation/widgets/member_shell.dart';
import '../../features/member_payments/presentation/screens/member_payments_screen.dart';
import '../../features/member_reservations/presentation/screens/member_reservations_screen.dart';
import '../../features/member_reservations/presentation/screens/own_request_form_screen.dart';
import '../../features/member_reservations/presentation/screens/own_request_review_args.dart';
import '../../features/member_reservations/presentation/screens/own_request_review_screen.dart';
import '../../features/members/domain/entities/member.dart';
import '../../features/members/domain/entities/member_collection_filter.dart';
import '../../features/members/presentation/screens/member_form_screen.dart';
import '../../features/payments/domain/entities/payment_receipt.dart';
import '../../features/admin/presentation/screens/admin_members_screen.dart';
import '../../features/payments/presentation/screens/member_ledger_screen.dart';
import '../../features/payments/presentation/screens/payment_member_picker_screen.dart';
import '../../features/payments/presentation/screens/register_payment_screen.dart';
import '../../features/reports/presentation/screens/club_metrics_screen.dart';
import '../../features/reports/presentation/screens/payment_report_screen.dart';
import '../../features/courts/presentation/screens/court_block_review_args.dart';
import '../../features/courts/presentation/screens/court_block_review_screen.dart';
import '../../features/recurring_slots/presentation/screens/recurring_slot_confirmation_args.dart';
import '../../features/recurring_slots/presentation/screens/recurring_slot_confirmation_screen.dart';
import '../../features/recurring_slots/presentation/screens/recurring_slot_detail_args.dart';
import '../../features/recurring_slots/presentation/screens/recurring_slot_detail_screen.dart';
import '../../features/recurring_slots/presentation/screens/recurring_slot_form_screen.dart';
import '../../features/recurring_slots/presentation/screens/recurring_slots_screen.dart';
import '../../features/reservations/presentation/screens/agenda_screen.dart';
import '../../features/reservations/presentation/screens/reservation_confirmation_args.dart';
import '../../features/reservations/presentation/screens/reservation_confirmation_screen.dart';
import '../../features/reservations/presentation/screens/pending_reservations_screen.dart';
import '../../features/reservations/presentation/screens/reservation_form_screen.dart';
import '../config/app_features.dart';
import 'app_routes.dart';
import 'go_router_refresh_stream.dart';

class AppRouter {
  final AuthBloc authBloc;
  final AppFeatures features;

  AppRouter({required this.authBloc, required this.features});

  late final GoRouter router = GoRouter(
    initialLocation: AppRoutes.splash,
    refreshListenable: GoRouterRefreshStream(authBloc.stream),
    redirect: _redirect,
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: AppRoutes.loginForgotPassword,
        builder: (context, state) => const ForgotPasswordScreen(),
      ),
      ..._adminPushRoutes,
      ..._memberPushRoutes,
      _reportRoutes,
      _adminShellRoute,
      _memberShellRoute,
      if (kDebugMode)
        GoRoute(
          path: AppRoutes.devGallery,
          builder: (context, state) => const ComponentGalleryScreen(),
        ),
    ],
  );

  String? _redirect(BuildContext context, GoRouterState state) {
    final location = state.matchedLocation;
    if (AppRoutes.isDevRoute(location)) return null;

    return switch (authBloc.state) {
      AuthSessionUnknown() =>
        location == AppRoutes.splash ? null : AppRoutes.splash,
      AuthUnauthenticated() =>
        AppRoutes.isAuthRoute(location) ? null : AppRoutes.login,
      AuthAuthenticated(:final user) => _redirectForRole(user.role, location),
    };
  }

  static String? _redirectForRole(UserRole role, String location) {
    if (!role.usesAdminSurface) {
      return AppRoutes.isMemberSurface(location) ? null : AppRoutes.memberHome;
    }
    if (!AppRoutes.isAdminSurface(location)) return AppRoutes.adminHome;
    if (location.startsWith(AppRoutes.adminAdmins) && !role.canManageAdmins) {
      return AppRoutes.adminHome;
    }
    return null;
  }

  static final StatefulShellRoute _adminShellRoute =
      StatefulShellRoute.indexedStack(
    builder: (context, state, navigationShell) =>
        AdminShell(navigationShell: navigationShell),
    branches: [
      _branch(AppRoutes.adminHome, (context, state) => const AdminHomeScreen()),
      _branch(AppRoutes.adminMembers, _buildPaymentsScreen),
      _branch(AppRoutes.adminReservations, _buildAgendaScreen),
      _branch(
        AppRoutes.adminProfile,
        (context, state) => const AdminProfileScreen(),
      ),
    ],
  );

  static final StatefulShellRoute _memberShellRoute =
      StatefulShellRoute.indexedStack(
    builder: (context, state, navigationShell) =>
        MemberShell(navigationShell: navigationShell),
    branches: [
      _branch(AppRoutes.memberHome, (context, state) => const MemberHomeScreen()),
      _branch(
        AppRoutes.memberPayments,
        (context, state) => const MemberPaymentsScreen(),
      ),
      _branch(
        AppRoutes.memberReservations,
        (context, state) => const MemberReservationsScreen(),
      ),
      _branch(
        AppRoutes.memberProfile,
        (context, state) => const MemberProfileScreen(),
      ),
    ],
  );

  static Widget _buildPaymentsScreen(
      BuildContext context, GoRouterState state) {
    final query = state.uri.queryParameters;

    return AdminMembersScreen(
      filter: MemberCollectionFilter.fromQueryValue(
        query[AppRoutes.filterQueryParameter],
      ),
      showsFamilyGroups:
          query[AppRoutes.viewQueryParameter] == AppRoutes.familyGroupsView,
    );
  }

  static Widget _buildAgendaScreen(BuildContext context, GoRouterState state) {
    final day = state.uri.queryParameters[AppRoutes.dayQueryParameter];

    return AgendaScreen(requestedDay: DateTime.tryParse(day ?? ''));
  }

  static StatefulShellBranch _branch(
      String path, GoRouterWidgetBuilder builder) {
    return StatefulShellBranch(
      routes: [GoRoute(path: path, builder: builder)],
    );
  }

  GoRoute get _reportRoutes => GoRoute(
        path: AppRoutes.adminReports,
        builder: (context, state) => const ClubMetricsScreen(),
        routes: [
          GoRoute(
            path: 'receipts',
            redirect: (context, state) =>
                features.feeReceipts ? null : AppRoutes.adminReports,
            builder: (context, state) => const PaymentReportScreen(),
          ),
        ],
      );

  static final List<GoRoute> _memberPushRoutes = [
    GoRoute(
      path: AppRoutes.memberReservationRequest,
      builder: (context, state) => const OwnRequestFormScreen(),
    ),
    GoRoute(
      path: AppRoutes.memberReservationReview,
      redirect: (context, state) => state.extra is OwnRequestReviewArgs
          ? null
          : AppRoutes.memberReservations,
      builder: (context, state) =>
          OwnRequestReviewScreen(args: state.extra as OwnRequestReviewArgs),
    ),
  ];

  static final List<GoRoute> _adminPushRoutes = [
    GoRoute(
      path: AppRoutes.adminMemberCreation,
      builder: (context, state) => const MemberFormScreen(),
    ),
    GoRoute(
      path: AppRoutes.adminMemberEditionPattern,
      redirect: (context, state) =>
          state.extra is Member ? null : AppRoutes.adminMembers,
      builder: (context, state) =>
          MemberFormScreen(member: state.extra as Member),
    ),
    GoRoute(
      path: AppRoutes.adminPaymentMemberPicker,
      builder: (context, state) => const PaymentMemberPickerScreen(),
    ),
    GoRoute(
      path: AppRoutes.adminMemberLedgerPattern,
      redirect: _requireMemberId,
      builder: (context, state) => MemberLedgerScreen(
        memberId: _memberIdOf(state)!,
        receipt: state.extra is PaymentReceipt
            ? state.extra as PaymentReceipt
            : null,
      ),
    ),
    GoRoute(
      path: AppRoutes.adminPaymentRegistrationPattern,
      redirect: _requireMemberId,
      builder: (context, state) => RegisterPaymentScreen(
        memberId: _memberIdOf(state)!,
        startsForFamily: state.uri
                .queryParameters[AppRoutes.forFamilyQueryParameter] ==
            'true',
      ),
    ),
    GoRoute(
      path: AppRoutes.adminFamilyGroupCreationPattern,
      redirect: _requireMemberId,
      builder: (context, state) => FamilyGroupPickerScreen(
        mode: BuildGroupForMember(_memberIdOf(state)!),
      ),
    ),
    GoRoute(
      path: AppRoutes.adminFamilyGroupStart,
      builder: (context, state) => const FamilyGroupStartScreen(),
    ),
    GoRoute(
      path: AppRoutes.adminFamilyGroupPattern,
      redirect: _requireFamilyGroupId,
      builder: (context, state) =>
          FamilyGroupScreen(familyGroupId: _familyGroupIdOf(state)!),
    ),
    GoRoute(
      path: AppRoutes.adminFamilyGroupMemberPickerPattern,
      redirect: _requireFamilyGroupId,
      builder: (context, state) => FamilyGroupPickerScreen(
        mode: AddToFamilyGroup(_familyGroupIdOf(state)!),
      ),
    ),
    GoRoute(
      path: AppRoutes.adminCourts,
      builder: (context, state) => const CourtsScreen(),
    ),
    GoRoute(
      path: AppRoutes.adminCourtCreation,
      builder: (context, state) => const CourtFormScreen(),
    ),
    GoRoute(
      path: AppRoutes.adminCourtEditionPattern,
      redirect: _requireCourt,
      builder: (context, state) =>
          CourtFormScreen(court: state.extra as Court),
    ),
    GoRoute(
      path: AppRoutes.adminCourtBlocksPattern,
      redirect: _requireCourt,
      builder: (context, state) =>
          CourtBlocksScreen(court: state.extra as Court),
    ),
    GoRoute(
      path: AppRoutes.adminCourtBlockCreationPattern,
      redirect: _requireCourt,
      builder: (context, state) =>
          CourtBlockFormScreen(court: state.extra as Court),
    ),
    GoRoute(
      path: AppRoutes.adminCourtBlockReviewPattern,
      redirect: (context, state) =>
          state.extra is CourtBlockReviewArgs ? null : AppRoutes.adminCourts,
      builder: (context, state) => CourtBlockReviewScreen(
        args: state.extra as CourtBlockReviewArgs,
      ),
    ),
    GoRoute(
      path: AppRoutes.adminReservationCreation,
      builder: (context, state) => ReservationFormScreen(
        initialDay: state.extra is DateTime
            ? state.extra as DateTime
            : DateTime.now(),
      ),
    ),
    GoRoute(
      path: AppRoutes.adminReservationRequests,
      builder: (context, state) => const PendingReservationsScreen(),
    ),
    GoRoute(
      path: AppRoutes.adminReservationConfirmation,
      redirect: (context, state) => state.extra is ReservationConfirmationArgs
          ? null
          : AppRoutes.adminReservations,
      builder: (context, state) => ReservationConfirmationScreen(
        args: state.extra as ReservationConfirmationArgs,
      ),
    ),
    GoRoute(
      path: AppRoutes.adminRecurringSlots,
      builder: (context, state) => const RecurringSlotsScreen(),
    ),
    GoRoute(
      path: AppRoutes.adminRecurringSlotCreation,
      builder: (context, state) => const RecurringSlotFormScreen(),
    ),
    GoRoute(
      path: AppRoutes.adminRecurringSlotConfirmation,
      redirect: (context, state) => state.extra is RecurringSlotConfirmationArgs
          ? null
          : AppRoutes.adminRecurringSlots,
      builder: (context, state) => RecurringSlotConfirmationScreen(
        args: state.extra as RecurringSlotConfirmationArgs,
      ),
    ),
    GoRoute(
      path: AppRoutes.adminRecurringSlotDetail,
      redirect: (context, state) => state.extra is RecurringSlotDetailArgs
          ? null
          : AppRoutes.adminRecurringSlots,
      builder: (context, state) => RecurringSlotDetailScreen(
        args: state.extra as RecurringSlotDetailArgs,
      ),
    ),
    GoRoute(
      path: AppRoutes.adminAdmins,
      builder: (context, state) => const AdminsScreen(),
    ),
    GoRoute(
      path: AppRoutes.adminAdminCreation,
      redirect: _requireAdminFormArgs,
      builder: (context, state) =>
          AdminFormScreen(args: state.extra as AdminFormArgs),
    ),
    GoRoute(
      path: AppRoutes.adminAdminEditionPattern,
      redirect: _requireAdminFormArgs,
      builder: (context, state) =>
          AdminFormScreen(args: state.extra as AdminFormArgs),
    ),
  ];

  static int? _memberIdOf(GoRouterState state) => int.tryParse(
        state.pathParameters[AppRoutes.memberIdPathParameter] ?? '',
      );

  static String? _requireCourt(BuildContext context, GoRouterState state) =>
      state.extra is Court ? null : AppRoutes.adminCourts;

  static String? _requireAdminFormArgs(
    BuildContext context,
    GoRouterState state,
  ) =>
      state.extra is AdminFormArgs ? null : AppRoutes.adminAdmins;

  static int? _familyGroupIdOf(GoRouterState state) => int.tryParse(
        state.pathParameters[AppRoutes.familyGroupIdPathParameter] ?? '',
      );

  static String? _requireFamilyGroupId(
    BuildContext context,
    GoRouterState state,
  ) =>
      _familyGroupIdOf(state) == null ? AppRoutes.adminMembers : null;

  static String? _requireMemberId(
    BuildContext context,
    GoRouterState state,
  ) =>
      _memberIdOf(state) == null ? AppRoutes.adminMembers : null;
}
