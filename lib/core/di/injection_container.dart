import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';

import '../../features/admin/data/datasources/admin_summary_fake_data_source.dart';
import '../../features/admin/data/datasources/admin_summary_remote_data_source.dart';
import '../../features/admin/data/repositories/admin_summary_repository_impl.dart';
import '../../features/admin/domain/repositories/admin_summary_repository.dart';
import '../../features/admin/domain/usecases/load_admin_summary_use_case.dart';
import '../../features/admin/presentation/cubit/admin_family_groups_cubit.dart';
import '../../features/admin/presentation/cubit/admin_home_cubit.dart';
import '../../features/admin/presentation/cubit/admin_profile_cubit.dart';
import '../../features/admin/presentation/cubit/courts_enabled_cubit.dart';
import '../../features/admins/data/datasources/admin_fake_data_source.dart';
import '../../features/admins/data/datasources/fake_user_account_store.dart';
import '../../features/admins/data/datasources/admin_remote_data_source.dart';
import '../../features/admins/data/repositories/admin_repository_impl.dart';
import '../../features/admins/domain/repositories/admin_repository.dart';
import '../../features/admins/domain/usecases/load_admins_use_case.dart';
import '../../features/admins/domain/usecases/change_own_password_use_case.dart';
import '../../features/admins/domain/usecases/reset_admin_password_use_case.dart';
import '../../features/admins/domain/usecases/save_admin_use_case.dart';
import '../../features/admins/domain/usecases/set_admin_active_use_case.dart';
import '../../features/admins/domain/usecases/watch_admin_changes_use_case.dart';
import '../../features/admins/presentation/cubit/admin_form_cubit.dart';
import '../../features/admins/presentation/cubit/admins_cubit.dart';
import '../../features/auth/data/datasources/auth_fake_data_source.dart';
import '../../features/auth/data/datasources/auth_local_data_source.dart';
import '../../features/auth/data/datasources/auth_remote_data_source.dart';
import '../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/auth/domain/usecases/login_with_credentials_use_case.dart';
import '../../features/auth/domain/usecases/logout_use_case.dart';
import '../../features/auth/domain/usecases/restore_session_use_case.dart';
import '../../features/auth/presentation/bloc/auth_bloc.dart';
import '../../features/auth/presentation/bloc/auth_state.dart';
import '../../features/auth/presentation/cubit/login_cubit.dart';
import '../../features/club/data/datasources/club_fake_data_source.dart';
import '../../features/club/data/datasources/club_remote_data_source.dart';
import '../../features/club/data/repositories/club_repository_impl.dart';
import '../../features/club/domain/repositories/club_repository.dart';
import '../../features/club/domain/usecases/load_club_use_case.dart';
import '../../features/club/domain/usecases/update_monthly_fee_use_case.dart';
import '../../features/courts/data/datasources/court_block_fake_data_source.dart';
import '../../features/courts/data/datasources/court_block_remote_data_source.dart';
import '../../features/courts/data/datasources/court_fake_data_source.dart';
import '../../features/courts/data/datasources/court_remote_data_source.dart';
import '../../features/courts/data/repositories/court_block_repository_impl.dart';
import '../../features/courts/data/repositories/court_repository_impl.dart';
import '../../features/courts/domain/repositories/court_block_repository.dart';
import '../../features/courts/domain/repositories/court_repository.dart';
import '../../features/courts/domain/usecases/create_court_block_use_case.dart';
import '../../features/courts/domain/usecases/load_court_blocks_use_case.dart';
import '../../features/courts/domain/usecases/load_courts_use_case.dart';
import '../../features/courts/domain/usecases/remove_court_block_use_case.dart';
import '../../features/courts/domain/usecases/save_court_use_case.dart';
import '../../features/courts/domain/usecases/set_court_active_use_case.dart';
import '../../features/courts/domain/usecases/watch_court_block_changes_use_case.dart';
import '../../features/courts/domain/usecases/watch_court_changes_use_case.dart';
import '../../features/courts/presentation/cubit/court_block_form_cubit.dart';
import '../../features/courts/presentation/cubit/court_blocks_cubit.dart';
import '../../features/courts/presentation/cubit/court_form_cubit.dart';
import '../../features/courts/presentation/cubit/courts_cubit.dart';
import '../../features/family_groups/data/datasources/family_group_fake_data_source.dart';
import '../../features/family_groups/data/datasources/family_group_remote_data_source.dart';
import '../../features/family_groups/data/repositories/family_group_repository_impl.dart';
import '../../features/family_groups/domain/repositories/family_group_repository.dart';
import '../../features/family_groups/domain/usecases/build_family_group_use_case.dart';
import '../../features/family_groups/domain/usecases/delete_family_group_use_case.dart';
import '../../features/family_groups/domain/usecases/join_family_group_use_case.dart';
import '../../features/family_groups/domain/usecases/leave_family_group_use_case.dart';
import '../../features/family_groups/domain/usecases/load_family_group_candidates_use_case.dart';
import '../../features/family_groups/domain/usecases/load_family_group_detail_use_case.dart';
import '../../features/family_groups/domain/usecases/load_family_group_use_case.dart';
import '../../features/family_groups/domain/usecases/rename_family_group_use_case.dart';
import '../../features/family_groups/domain/usecases/watch_family_group_changes_use_case.dart';
import '../../features/family_groups/presentation/cubit/family_group_builder_cubit.dart';
import '../../features/family_groups/presentation/cubit/family_group_cubit.dart';
import '../../features/family_groups/presentation/cubit/family_group_name_cubit.dart';
import '../../features/family_groups/presentation/cubit/family_group_picker_cubit.dart';
import '../../features/member/presentation/cubit/member_profile_cubit.dart';
import '../../features/member_accounts/data/datasources/member_account_fake_data_source.dart';
import '../../features/member_accounts/data/datasources/member_account_remote_data_source.dart';
import '../../features/member_accounts/data/repositories/member_account_repository_impl.dart';
import '../../features/member_accounts/domain/repositories/member_account_repository.dart';
import '../../features/member_accounts/domain/usecases/create_member_account_use_case.dart';
import '../../features/member_accounts/domain/usecases/load_member_account_use_case.dart';
import '../../features/member_accounts/domain/usecases/promote_member_to_admin_use_case.dart';
import '../../features/member_accounts/domain/usecases/reset_member_account_password_use_case.dart';
import '../../features/member_accounts/presentation/cubit/member_account_cubit.dart';
import '../../features/member_profile/data/datasources/own_profile_fake_data_source.dart';
import '../../features/member_profile/data/datasources/own_profile_remote_data_source.dart';
import '../../features/member_profile/data/repositories/own_profile_repository_impl.dart';
import '../../features/member_profile/domain/repositories/own_profile_repository.dart';
import '../../features/member_profile/domain/usecases/load_own_profile_use_case.dart';
import '../../features/member_payments/data/datasources/own_payments_fake_data_source.dart';
import '../../features/member_payments/data/datasources/own_payments_remote_data_source.dart';
import '../../features/member_payments/data/repositories/own_payments_repository_impl.dart';
import '../../features/member_payments/domain/repositories/own_payments_repository.dart';
import '../../features/member_payments/domain/usecases/load_own_payments_use_case.dart';
import '../../features/member_payments/presentation/cubit/own_payments_cubit.dart';
import '../../features/member_reservations/data/datasources/own_reservations_fake_data_source.dart';
import '../../features/member_reservations/data/datasources/own_reservations_remote_data_source.dart';
import '../../features/member_reservations/data/repositories/own_reservations_repository_impl.dart';
import '../../features/member_reservations/domain/repositories/own_reservations_repository.dart';
import '../../features/member_reservations/domain/usecases/cancel_own_reservation_use_case.dart';
import '../../features/member_reservations/domain/usecases/load_own_reservations_use_case.dart';
import '../../features/member_reservations/domain/usecases/load_request_day_use_case.dart';
import '../../features/member_reservations/domain/usecases/request_own_reservation_use_case.dart';
import '../../features/member_reservations/domain/usecases/watch_own_reservation_changes_use_case.dart';
import '../../features/member_reservations/presentation/cubit/own_reservations_cubit.dart';
import '../../features/member_reservations/presentation/cubit/request_day_cubit.dart';
import '../../features/member_reservations/presentation/cubit/send_request_cubit.dart';
import '../../features/members/data/datasources/member_fake_data_source.dart';
import '../../features/members/data/datasources/member_remote_data_source.dart';
import '../../features/members/data/repositories/member_repository_impl.dart';
import '../../features/members/domain/repositories/member_repository.dart';
import '../../features/members/domain/usecases/create_member_use_case.dart';
import '../../features/members/domain/usecases/load_member_use_case.dart';
import '../../features/members/domain/usecases/load_members_use_case.dart';
import '../../features/members/domain/usecases/set_member_active_use_case.dart';
import '../../features/members/domain/usecases/update_member_use_case.dart';
import '../../features/members/domain/usecases/watch_roster_changes_use_case.dart';
import '../../features/members/presentation/cubit/member_form_cubit.dart';
import '../../features/payments/data/datasources/payment_fake_data_source.dart';
import '../../features/payments/data/datasources/payment_remote_data_source.dart';
import '../../features/payments/data/repositories/payment_repository_impl.dart';
import '../../features/payments/domain/repositories/payment_repository.dart';
import '../../features/payments/domain/usecases/load_family_payment_status_use_case.dart';
import '../../features/payments/domain/usecases/load_member_ledger_use_case.dart';
import '../../features/payments/domain/usecases/register_family_payment_use_case.dart';
import '../../features/payments/domain/usecases/register_payment_use_case.dart';
import '../../features/payments/domain/usecases/void_payment_use_case.dart';
import '../../features/payments/domain/usecases/watch_payment_changes_use_case.dart';
import '../../features/payments/presentation/cubit/member_roster_cubit.dart';
import '../../features/payments/presentation/cubit/member_ledger_cubit.dart';
import '../../features/payments/presentation/cubit/register_payment_cubit.dart';
import '../../features/reports/data/datasources/payment_report_fake_data_source.dart';
import '../../features/reports/data/datasources/payment_report_remote_data_source.dart';
import '../../features/reports/data/repositories/payment_report_repository_impl.dart';
import '../../features/reports/domain/repositories/payment_report_repository.dart';
import '../../features/reports/domain/usecases/download_fee_receipts_use_case.dart';
import '../../features/reports/domain/usecases/load_club_metrics_use_case.dart';
import '../../features/reports/presentation/cubit/club_metrics_cubit.dart';
import '../../features/reports/presentation/cubit/payment_report_cubit.dart';
import '../../features/reports/presentation/export/report_file_exporter.dart';
import '../../features/courts/presentation/cubit/court_block_review_cubit.dart';
import '../../features/courts/presentation/screens/court_block_review_args.dart';
import '../../features/recurring_slots/data/datasources/recurring_slot_fake_data_source.dart';
import '../../features/recurring_slots/data/datasources/recurring_slot_remote_data_source.dart';
import '../../features/recurring_slots/data/repositories/recurring_slot_repository_impl.dart';
import '../../features/recurring_slots/domain/repositories/recurring_slot_repository.dart';
import '../../features/recurring_slots/domain/usecases/create_recurring_slot_use_case.dart';
import '../../features/recurring_slots/domain/usecases/deactivate_recurring_slot_use_case.dart';
import '../../features/recurring_slots/domain/usecases/load_recurring_slot_overview_use_case.dart';
import '../../features/recurring_slots/domain/usecases/renew_recurring_slot_use_case.dart';
import '../../features/recurring_slots/domain/usecases/watch_recurring_slot_changes_use_case.dart';
import '../../features/recurring_slots/presentation/cubit/recurring_slot_submit_cubit.dart';
import '../../features/recurring_slots/presentation/cubit/recurring_slots_cubit.dart';
import '../../features/reservations/data/datasources/reservation_fake_data_source.dart';
import '../../features/reservations/data/datasources/reservation_remote_data_source.dart';
import '../../features/reservations/data/repositories/reservation_repository_impl.dart';
import '../../features/reservations/domain/repositories/reservation_repository.dart';
import '../../features/reservations/domain/usecases/approve_reservation_use_case.dart';
import '../../features/reservations/domain/usecases/cancel_reservation_use_case.dart';
import '../../features/reservations/domain/usecases/create_reservation_use_case.dart';
import '../../features/reservations/domain/usecases/load_day_agenda_use_case.dart';
import '../../features/reservations/domain/usecases/load_pending_reservations_use_case.dart';
import '../../features/reservations/domain/usecases/load_upcoming_reservations_use_case.dart';
import '../../features/reservations/domain/usecases/preview_court_block_use_case.dart';
import '../../features/reservations/domain/usecases/reject_reservation_use_case.dart';
import '../../features/reservations/domain/usecases/watch_reservation_changes_use_case.dart';
import '../../features/reservations/presentation/cubit/agenda_cubit.dart';
import '../../features/reservations/presentation/cubit/pending_reservations_cubit.dart';
import '../../features/reservations/presentation/cubit/reservation_confirm_cubit.dart';
import '../../features/reservations/presentation/cubit/reservation_form_cubit.dart';
import '../../features/reservations/presentation/cubit/upcoming_reservations_cubit.dart';
import '../config/app_environment.dart';
import '../config/app_features.dart';
import '../logging/app_logger.dart';
import '../network/api_client.dart';
import '../router/app_router.dart';
import '../session/session_expiry_notifier.dart';
import '../storage/secure_storage_service.dart';

final sl = GetIt.instance;

Future<void> init() async {
  _registerCore();
  _registerAuthDataSources();
  _registerAuthDomain();
  _registerAdminDataSources();
  _registerAdminDomain();
  _registerMemberDataSources();
  _registerMemberDomain();
  _registerPaymentDataSources();
  _registerPaymentDomain();
  _registerFamilyGroups();
  _registerClub();
  _registerAdmins();
  _registerMemberAccounts();
  _registerOwnProfile();
  _registerOwnPayments();
  _registerOwnReservations();
  _registerCourts();
  _registerCourtBlocks();
  _registerReservations();
  _registerRecurringSlots();
  _registerReports();
  _registerPresentation();
}

void _registerCore() {
  sl.registerLazySingleton<AppLogger>(() => const DeveloperLogger());
  sl.registerLazySingleton<SessionExpiryNotifier>(SessionExpiryNotifier.new);

  sl.registerLazySingleton<FlutterSecureStorage>(
    () => const FlutterSecureStorage(),
  );
  sl.registerLazySingleton<SecureStorageService>(
    () => SecureStorageServiceImpl(sl()),
  );

  sl.registerLazySingleton<ApiClient>(
    () => ApiClient(
      dio: Dio(),
      refreshClient: Dio(),
      secureStorage: sl(),
      sessionExpiryNotifier: sl(),
      logger: sl(),
    ),
  );
}

void _registerAuthDataSources() {
  sl.registerLazySingleton<AuthLocalDataSource>(
    () => AuthLocalDataSourceImpl(sl()),
  );

  sl.registerLazySingleton<AuthRemoteDataSource>(
    () => AppEnvironment.usesFakeDataSources
        ? AuthFakeDataSource()
        : AuthRemoteDataSourceImpl(sl(), sl()),
  );
}

void _registerAuthDomain() {
  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(
      remoteDataSource: sl(),
      localDataSource: sl(),
      logger: sl(),
    ),
  );

  sl.registerLazySingleton(() => LoginWithCredentialsUseCase(sl()));
  sl.registerLazySingleton(() => RestoreSessionUseCase(sl()));
  sl.registerLazySingleton(() => LogoutUseCase(sl()));
}

void _registerAdminDataSources() {
  sl.registerLazySingleton<AdminSummaryRemoteDataSource>(
    () => AppEnvironment.usesFakeDataSources
        ? AdminSummaryFakeDataSource()
        : AdminSummaryRemoteDataSourceImpl(sl(), sl()),
  );
}

void _registerAdminDomain() {
  sl.registerLazySingleton<AdminSummaryRepository>(
    () => AdminSummaryRepositoryImpl(remoteDataSource: sl(), logger: sl()),
  );

  sl.registerLazySingleton(() => LoadAdminSummaryUseCase(sl()));
}

void _registerMemberDataSources() {
  sl.registerLazySingleton<MemberRemoteDataSource>(
    () => AppEnvironment.usesFakeDataSources
        ? MemberFakeDataSource(
            onDeactivated: _cancelFakeReservationsOfMember,
            accounts: _fakeAccounts(),
          )
        : MemberRemoteDataSourceImpl(sl(), sl()),
  );
}

void _registerMemberDomain() {
  sl.registerLazySingleton<MemberRepository>(
    () => MemberRepositoryImpl(remoteDataSource: sl(), logger: sl()),
  );

  sl.registerLazySingleton(() => LoadMembersUseCase(sl()));
  sl.registerLazySingleton(() => LoadMemberUseCase(sl()));
  sl.registerLazySingleton(() => CreateMemberUseCase(sl()));
  sl.registerLazySingleton(() => UpdateMemberUseCase(sl()));
  sl.registerLazySingleton(() => SetMemberActiveUseCase(sl()));
  sl.registerLazySingleton(() => WatchRosterChangesUseCase(sl()));
}

void _registerPaymentDataSources() {
  sl.registerLazySingleton<PaymentRemoteDataSource>(
    () => AppEnvironment.usesFakeDataSources
        ? _fakePaymentDataSource()
        : PaymentRemoteDataSourceImpl(sl(), sl()),
  );
}

PaymentFakeDataSource _fakePaymentDataSource() {
  final members = sl<MemberRemoteDataSource>();

  return PaymentFakeDataSource(
    members: members,
    onDelinquencyChanged:
        members is MemberFakeDataSource ? members.setDaysOverdue : null,
  );
}

void _registerPaymentDomain() {
  sl.registerLazySingleton<PaymentRepository>(
    () => PaymentRepositoryImpl(remoteDataSource: sl(), logger: sl()),
  );

  sl.registerLazySingleton(
    () => LoadMemberLedgerUseCase(payments: sl(), club: sl()),
  );
  sl.registerLazySingleton(() => RegisterPaymentUseCase(sl()));
  sl.registerLazySingleton(() => LoadFamilyPaymentStatusUseCase(sl()));
  sl.registerLazySingleton(() => RegisterFamilyPaymentUseCase(sl()));
  sl.registerLazySingleton(() => VoidPaymentUseCase(sl()));
  sl.registerLazySingleton(() => WatchPaymentChangesUseCase(sl()));
}

void _registerFamilyGroups() {
  sl.registerLazySingleton<FamilyGroupRemoteDataSource>(
    () => AppEnvironment.usesFakeDataSources
        ? FamilyGroupFakeDataSource(members: sl())
        : FamilyGroupRemoteDataSourceImpl(sl(), sl()),
  );
  sl.registerLazySingleton<FamilyGroupRepository>(
    () => FamilyGroupRepositoryImpl(remoteDataSource: sl(), logger: sl()),
  );

  sl.registerLazySingleton(() => LoadFamilyGroupUseCase(sl()));
  sl.registerLazySingleton(
    () => LoadFamilyGroupDetailUseCase(groups: sl(), members: sl()),
  );
  sl.registerLazySingleton(
    () => LoadFamilyGroupCandidatesUseCase(groups: sl(), members: sl()),
  );
  sl.registerLazySingleton(
    () => BuildFamilyGroupUseCase(groups: sl(), members: sl()),
  );
  sl.registerLazySingleton(() => RenameFamilyGroupUseCase(sl()));
  sl.registerLazySingleton(() => JoinFamilyGroupUseCase(sl()));
  sl.registerLazySingleton(() => LeaveFamilyGroupUseCase(sl()));
  sl.registerLazySingleton(
    () => DeleteFamilyGroupUseCase(groups: sl(), members: sl()),
  );
  sl.registerLazySingleton(() => WatchFamilyGroupChangesUseCase(sl()));

  sl.registerFactory(
    () => FamilyGroupNameCubit(loadGroup: sl(), watchChanges: sl()),
  );
  sl.registerFactory(
    () => FamilyGroupCubit(
      loadDetail: sl(),
      rename: sl(),
      leave: sl(),
      delete: sl(),
      watchRosterChanges: sl(),
      watchGroupChanges: sl(),
    ),
  );
  sl.registerFactory(() => FamilyGroupPickerCubit(sl()));
  sl.registerFactory(
    () => FamilyGroupBuilderCubit(buildGroup: sl(), joinGroup: sl()),
  );
}

void _registerClub() {
  sl.registerLazySingleton<ClubRemoteDataSource>(
    () => AppEnvironment.usesFakeDataSources
        ? ClubFakeDataSource()
        : ClubRemoteDataSourceImpl(sl(), sl()),
  );
  sl.registerLazySingleton<ClubRepository>(
    () => ClubRepositoryImpl(remoteDataSource: sl(), logger: sl()),
  );

  sl.registerLazySingleton(() => LoadClubUseCase(sl()));
  sl.registerLazySingleton(() => UpdateMonthlyFeeUseCase(sl()));
}

void _registerAdmins() {
  sl.registerLazySingleton<AdminRemoteDataSource>(
    () => AppEnvironment.usesFakeDataSources
        ? AdminFakeDataSource()
        : AdminRemoteDataSourceImpl(sl(), sl()),
  );
  sl.registerLazySingleton<AdminRepository>(
    () => AdminRepositoryImpl(remoteDataSource: sl(), logger: sl()),
  );

  sl.registerLazySingleton(() => ResetAdminPasswordUseCase(sl()));
  sl.registerLazySingleton(() => ChangeOwnPasswordUseCase(sl()));
  sl.registerLazySingleton(
    () => LoadAdminsUseCase(admins: sl(), members: sl()),
  );
  sl.registerLazySingleton(() => SaveAdminUseCase(sl()));
  sl.registerLazySingleton(() => SetAdminActiveUseCase(sl()));
  sl.registerLazySingleton(() => WatchAdminChangesUseCase(sl()));

  sl.registerFactory(
    () => AdminsCubit(
      loadAdmins: sl(),
      setAdminActive: sl(),
      watchChanges: sl(),
    ),
  );
  sl.registerFactory(
    () => AdminFormCubit(
      saveAdmin: sl(),
      setAdminActive: sl(),
      resetPassword: sl(),
    ),
  );
}

void _registerMemberAccounts() {
  sl.registerLazySingleton<MemberAccountRemoteDataSource>(
    () => AppEnvironment.usesFakeDataSources
        ? MemberAccountFakeDataSource(
            members: sl(),
            club: sl(),
            accounts: _fakeAccounts(),
          )
        : MemberAccountRemoteDataSourceImpl(sl(), sl()),
  );
  sl.registerLazySingleton<MemberAccountRepository>(
    () => MemberAccountRepositoryImpl(remoteDataSource: sl(), logger: sl()),
  );

  sl.registerLazySingleton(() => LoadMemberAccountUseCase(sl()));
  sl.registerLazySingleton(() => CreateMemberAccountUseCase(sl()));
  sl.registerLazySingleton(() => ResetMemberAccountPasswordUseCase(sl()));
  sl.registerLazySingleton(
    () => PromoteMemberToAdminUseCase(admins: sl(), accounts: sl()),
  );

  sl.registerFactory(
    () => MemberAccountCubit(
      loadClub: sl(),
      loadAccount: sl(),
      createAccount: sl(),
      resetPassword: sl(),
      promoteToAdmin: sl(),
    ),
  );
}

void _registerOwnProfile() {
  sl.registerLazySingleton<OwnProfileRemoteDataSource>(
    () => AppEnvironment.usesFakeDataSources
        ? OwnProfileFakeDataSource(
            members: sl(),
            familyGroups: sl(),
            currentMemberId: _signedInMemberId,
          )
        : OwnProfileRemoteDataSourceImpl(sl(), sl()),
  );
  sl.registerLazySingleton<OwnProfileRepository>(
    () => OwnProfileRepositoryImpl(remoteDataSource: sl(), logger: sl()),
  );
  sl.registerLazySingleton(() => LoadOwnProfileUseCase(sl()));
}

void _registerOwnPayments() {
  sl.registerLazySingleton<OwnPaymentsRemoteDataSource>(
    () => AppEnvironment.usesFakeDataSources
        ? OwnPaymentsFakeDataSource(
            payments: sl(),
            currentMemberId: _signedInMemberId,
          )
        : OwnPaymentsRemoteDataSourceImpl(sl(), sl()),
  );
  sl.registerLazySingleton<OwnPaymentsRepository>(
    () => OwnPaymentsRepositoryImpl(remoteDataSource: sl(), logger: sl()),
  );
  sl.registerLazySingleton(() => LoadOwnPaymentsUseCase(sl()));
  sl.registerFactory(() => OwnPaymentsCubit(loadOwnPayments: sl()));
}

void _registerOwnReservations() {
  sl.registerLazySingleton<OwnReservationsRemoteDataSource>(
    () => AppEnvironment.usesFakeDataSources
        ? OwnReservationsFakeDataSource(currentMemberId: _signedInMemberId)
        : OwnReservationsRemoteDataSourceImpl(sl(), sl()),
  );
  sl.registerLazySingleton<OwnReservationsRepository>(
    () => OwnReservationsRepositoryImpl(remoteDataSource: sl(), logger: sl()),
  );
  sl.registerLazySingleton(() => LoadOwnReservationsUseCase(sl()));
  sl.registerFactory(
    () => OwnReservationsCubit(
      loadClub: sl(),
      loadOwnReservations: sl(),
      cancelReservation: sl(),
      watchChanges: sl(),
    ),
  );
  sl.registerLazySingleton(() => CancelOwnReservationUseCase(sl()));
  sl.registerLazySingleton(() => WatchOwnReservationChangesUseCase(sl()));
  sl.registerLazySingleton(() => LoadRequestDayUseCase(sl()));
  sl.registerLazySingleton(() => RequestOwnReservationUseCase(sl()));
  sl.registerFactory(
    () => RequestDayCubit(loadRequestDay: sl(), watchChanges: sl()),
  );
  sl.registerFactory(() => SendRequestCubit(sl()));
}

int? _signedInMemberId() {
  final state = sl<AuthBloc>().state;

  return state is AuthAuthenticated ? state.user.memberId : null;
}

FakeUserAccountStore _fakeAccounts() {
  final admins = sl<AdminRemoteDataSource>();

  return admins is AdminFakeDataSource
      ? admins.accounts
      : FakeUserAccountStore();
}

void _registerCourts() {
  sl.registerLazySingleton<CourtRemoteDataSource>(
    () => AppEnvironment.usesFakeDataSources
        ? CourtFakeDataSource(onDeactivated: _cancelFakeReservationsOf)
        : CourtRemoteDataSourceImpl(sl(), sl()),
  );
  sl.registerLazySingleton<CourtRepository>(
    () => CourtRepositoryImpl(remoteDataSource: sl(), logger: sl()),
  );

  sl.registerLazySingleton(() => LoadCourtsUseCase(sl()));
  sl.registerLazySingleton(() => SaveCourtUseCase(sl()));
  sl.registerLazySingleton(() => SetCourtActiveUseCase(sl()));
  sl.registerLazySingleton(() => WatchCourtChangesUseCase(sl()));

  sl.registerFactory(
    () => CourtsCubit(
      loadCourts: sl(),
      setCourtActive: sl(),
      watchChanges: sl(),
    ),
  );
  sl.registerFactory(
    () => CourtFormCubit(saveCourt: sl(), setCourtActive: sl()),
  );
}

void _cancelFakeReservationsOf(int courtId) {
  final reservations = sl<ReservationRemoteDataSource>();
  if (reservations is ReservationFakeDataSource) {
    reservations.cancelUpcomingOf(courtId);
  }
}

void _cancelFakeReservationsOfMember(int memberId) {
  final reservations = sl<ReservationRemoteDataSource>();
  if (reservations is ReservationFakeDataSource) {
    reservations.cancelUpcomingOfMember(memberId);
  }
}

void _registerCourtBlocks() {
  sl.registerLazySingleton<CourtBlockRemoteDataSource>(
    () => AppEnvironment.usesFakeDataSources
        ? CourtBlockFakeDataSource(reservations: _fakeReservations())
        : CourtBlockRemoteDataSourceImpl(sl(), sl()),
  );
  sl.registerLazySingleton<CourtBlockRepository>(
    () => CourtBlockRepositoryImpl(remoteDataSource: sl(), logger: sl()),
  );

  sl.registerLazySingleton(() => LoadCourtBlocksUseCase(sl()));
  sl.registerLazySingleton(() => CreateCourtBlockUseCase(sl()));
  sl.registerLazySingleton(() => RemoveCourtBlockUseCase(sl()));
  sl.registerLazySingleton(() => WatchCourtBlockChangesUseCase(sl()));

  sl.registerFactory(
    () => CourtBlocksCubit(
      loadBlocks: sl(),
      removeBlock: sl(),
      watchChanges: sl(),
    ),
  );
  sl.registerFactory(
    () => CourtBlockFormCubit(createBlock: sl(), previewBlock: sl()),
  );
  sl.registerFactoryParam<CourtBlockReviewCubit, CourtBlockReviewArgs, void>(
    (args, _) => CourtBlockReviewCubit(
      createBlock: sl(),
      previewBlock: sl(),
      impact: args.impact,
      hasChanged: args.hasChanged,
    ),
  );
}

void _registerReservations() {
  sl.registerLazySingleton<ReservationRemoteDataSource>(
    () => AppEnvironment.usesFakeDataSources
        ? ReservationFakeDataSource()
        : ReservationRemoteDataSourceImpl(sl(), sl()),
  );
  sl.registerLazySingleton<ReservationRepository>(
    () => ReservationRepositoryImpl(
      remoteDataSource: sl(),
      logger: sl(),
      relatedChanges: [
        sl<RecurringSlotRepository>().recurringSlotChanges,
        sl<CourtBlockRepository>().blockChanges,
      ],
    ),
  );

  sl.registerLazySingleton(
    () => LoadDayAgendaUseCase(
      courts: sl(),
      blocks: sl(),
      reservations: sl(),
      members: sl(),
    ),
  );
  sl.registerLazySingleton(
    () => LoadUpcomingReservationsUseCase(
      courts: sl(),
      reservations: sl(),
      members: sl(),
    ),
  );
  sl.registerLazySingleton(
    () => LoadPendingReservationsUseCase(
      courts: sl(),
      reservations: sl(),
      members: sl(),
    ),
  );
  sl.registerLazySingleton(() => ApproveReservationUseCase(sl()));
  sl.registerLazySingleton(() => RejectReservationUseCase(sl()));
  sl.registerLazySingleton(() => CreateReservationUseCase(sl()));
  sl.registerLazySingleton(
    () => PreviewCourtBlockUseCase(reservations: sl(), members: sl()),
  );
  sl.registerLazySingleton(() => CancelReservationUseCase(sl()));
  sl.registerLazySingleton(() => WatchReservationChangesUseCase(sl()));

  sl.registerFactory(() => CourtsEnabledCubit(sl()));
  sl.registerFactory(
    () => AgendaCubit(
      loadAgenda: sl(),
      cancelReservation: sl(),
      watchReservations: sl(),
      watchCourts: sl(),
      watchRoster: sl(),
    ),
  );
  sl.registerFactory(
    () => ReservationFormCubit(
      loadAgenda: sl(),
      watchReservations: sl(),
      watchRoster: sl(),
    ),
  );
  sl.registerFactory(() => ReservationConfirmCubit(sl()));
  sl.registerFactory(
    () => UpcomingReservationsCubit(
      loadClub: sl(),
      loadUpcoming: sl(),
      watchReservations: sl(),
      watchRoster: sl(),
    ),
  );
  sl.registerFactory(
    () => PendingReservationsCubit(
      loadClub: sl(),
      loadPending: sl(),
      approveReservation: sl(),
      rejectReservation: sl(),
      watchReservations: sl(),
      watchRoster: sl(),
    ),
  );
}

void _registerRecurringSlots() {
  sl.registerLazySingleton<RecurringSlotRemoteDataSource>(
    () => AppEnvironment.usesFakeDataSources
        ? RecurringSlotFakeDataSource(reservations: _fakeReservations())
        : RecurringSlotRemoteDataSourceImpl(sl(), sl()),
  );
  sl.registerLazySingleton<RecurringSlotRepository>(
    () => RecurringSlotRepositoryImpl(remoteDataSource: sl(), logger: sl()),
  );

  sl.registerLazySingleton(
    () => LoadRecurringSlotOverviewUseCase(
      recurringSlots: sl(),
      courts: sl(),
      members: sl(),
    ),
  );
  sl.registerLazySingleton(() => CreateRecurringSlotUseCase(sl()));
  sl.registerLazySingleton(() => RenewRecurringSlotUseCase(sl()));
  sl.registerLazySingleton(() => DeactivateRecurringSlotUseCase(sl()));
  sl.registerLazySingleton(() => WatchRecurringSlotChangesUseCase(sl()));

  sl.registerFactory(
    () => RecurringSlotsCubit(
      loadOverview: sl(),
      watchRecurringSlots: sl(),
      watchCourts: sl(),
      watchRoster: sl(),
    ),
  );
  sl.registerFactory(
    () => RecurringSlotSubmitCubit(
      create: sl(),
      renew: sl(),
      deactivate: sl(),
    ),
  );
}

ReservationFakeDataSource? _fakeReservations() {
  final reservations = sl<ReservationRemoteDataSource>();

  return reservations is ReservationFakeDataSource ? reservations : null;
}

void _registerReports() {
  sl.registerLazySingleton<PaymentReportRemoteDataSource>(
    () => AppEnvironment.usesFakeDataSources
        ? PaymentReportFakeDataSource()
        : PaymentReportRemoteDataSourceImpl(sl(), sl()),
  );
  sl.registerLazySingleton<PaymentReportRepository>(
    () => PaymentReportRepositoryImpl(remoteDataSource: sl(), logger: sl()),
  );
  sl.registerLazySingleton(() => DownloadFeeReceiptsUseCase(sl()));
  sl.registerLazySingleton(
    () => LoadClubMetricsUseCase(payments: sl(), members: sl()),
  );
  sl.registerLazySingleton<ReportFileExporter>(
    () => const PrintingReportFileExporter(),
  );

  sl.registerFactory(
    () => ClubMetricsCubit(
      loadMetrics: sl(),
      watchRosterChanges: sl(),
      watchPaymentChanges: sl(),
    ),
  );
  sl.registerFactory(
    () => PaymentReportCubit(
      downloadReceipts: sl(),
      exporter: sl(),
      logger: sl(),
    ),
  );
}

void _registerPresentation() {
  sl.registerLazySingleton<AuthBloc>(
    () => AuthBloc(
      restoreSession: sl(),
      logout: sl(),
      sessionExpiryNotifier: sl(),
    ),
  );

  sl.registerLazySingleton(AppFeatures.fromEnvironment);
  sl.registerLazySingleton<AppRouter>(
    () => AppRouter(authBloc: sl(), features: sl()),
  );

  sl.registerFactory(() => LoginCubit(sl()));
  sl.registerFactory(() => AdminHomeCubit(sl()));
  sl.registerFactory(
    () => AdminProfileCubit(
      loadClub: sl(),
      loadMember: sl(),
      updateMonthlyFee: sl(),
      changeOwnPassword: sl(),
    ),
  );
  sl.registerFactory(
    () => MemberProfileCubit(loadOwnProfile: sl(), changeOwnPassword: sl()),
  );
  sl.registerFactory(
    () => MemberRosterCubit(
      loadMembers: sl(),
      watchRosterChanges: sl(),
      watchPaymentChanges: sl(),
    ),
  );
  sl.registerFactory(
    () => AdminFamilyGroupsCubit(
      loadGroups: sl(),
      watchRosterChanges: sl(),
      watchGroupChanges: sl(),
      watchPaymentChanges: sl(),
    ),
  );
  sl.registerFactory(
    () => MemberLedgerCubit(
      loadLedger: sl(),
      voidPayment: sl(),
      watchRosterChanges: sl(),
      watchPaymentChanges: sl(),
    ),
  );
  sl.registerFactory(
    () => RegisterPaymentCubit(
      loadLedger: sl(),
      registerPayment: sl(),
      loadFamilyStatus: sl(),
      registerFamilyPayment: sl(),
    ),
  );
  sl.registerFactory(
    () => MemberFormCubit(
      createMember: sl(),
      updateMember: sl(),
      setMemberActive: sl(),
    ),
  );
}
