import '../../features/members/domain/entities/member_collection_filter.dart';

abstract final class AppRoutes {
  static const String splash = '/';
  static const String login = '/login';
  static const String loginForgotPassword = '/login/forgot';

  static const String adminHome = '/admin';
  static const String adminMembers = '/admin/members';
  static const String adminProfile = '/admin/profile';
  static const String adminReservations = '/admin/reservations';
  static const String adminReservationCreation = '/admin/reservations/new';
  static const String adminReservationRequests = '/admin/reservations/requests';
  static const String adminReservationConfirmation =
      '/admin/reservations/new/confirm';
  static const String adminRecurringSlots = '/admin/reservations/recurring';
  static const String adminRecurringSlotCreation =
      '/admin/reservations/recurring/new';
  static const String adminRecurringSlotConfirmation =
      '/admin/reservations/recurring/new/confirm';
  static const String adminRecurringSlotDetail =
      '/admin/reservations/recurring/detail';
  static const String adminCourts = '/admin/courts';
  static const String adminCourtCreation = '/admin/courts/new';
  static const String adminCourtEditionPattern = '/admin/courts/:courtId/edit';
  static const String adminCourtBlocksPattern = '/admin/courts/:courtId/blocks';
  static const String adminCourtBlockCreationPattern =
      '/admin/courts/:courtId/blocks/new';
  static const String adminCourtBlockReviewPattern =
      '/admin/courts/:courtId/blocks/new/review';
  static const String adminAdmins = '/admin/admins';
  static const String adminAdminCreation = '/admin/admins/new';
  static const String adminAdminEditionPattern = '/admin/admins/:adminId/edit';

  static const String adminMemberCreation = '/admin/members/new';
  static const String adminMemberEditionPattern =
      '/admin/members/:memberId/edit';
  static const String adminMemberLedgerPattern =
      '/admin/members/:memberId/payments';
  static const String adminPaymentRegistrationPattern =
      '/admin/members/:memberId/payments/new';
  static const String adminPaymentMemberPicker = '/admin/payments/new';
  static const String adminReports = '/admin/reports';
  static const String adminFeeReceipts = '/admin/reports/receipts';
  static const String adminFamilyGroupCreationPattern =
      '/admin/members/:memberId/family-group/new';
  static const String adminFamilyGroupStart = '/admin/family-groups/new';
  static const String adminFamilyGroupPattern =
      '/admin/family-groups/:familyGroupId';
  static const String adminFamilyGroupMemberPickerPattern =
      '/admin/family-groups/:familyGroupId/add';

  static const String memberIdPathParameter = 'memberId';
  static const String familyGroupIdPathParameter = 'familyGroupId';

  static const String memberHome = '/home';
  static const String memberPayments = '/payments';
  static const String memberReservations = '/reservations';
  static const String memberReservationRequest = '/reservations/new';
  static const String memberReservationReview = '/reservations/new/confirm';
  static const String memberProfile = '/profile';

  static const String devGallery = '/dev/gallery';

  static const String filterQueryParameter = 'filter';
  static const String viewQueryParameter = 'view';
  static const String familyGroupsView = 'groups';
  static const String forFamilyQueryParameter = 'family';
  static const String dayQueryParameter = 'day';

  static const String adminFamilyGroups =
      '$adminMembers?$viewQueryParameter=$familyGroupsView';

  static String adminMembersWithFilter(MemberCollectionFilter filter) =>
      '$adminMembers?$filterQueryParameter=${filter.queryValue}';

  static String adminMemberEdition(int memberId) =>
      '/admin/members/$memberId/edit';

  static String adminMemberLedger(int memberId) =>
      '/admin/members/$memberId/payments';

  static String adminPaymentRegistration(int memberId) =>
      '${adminMemberLedger(memberId)}/new';

  static String adminFamilyPaymentRegistration(int memberId) =>
      '${adminPaymentRegistration(memberId)}?$forFamilyQueryParameter=true';

  static String adminAdminEdition(int adminId) =>
      '/admin/admins/$adminId/edit';

  static String adminReservationsOn(DateTime day) =>
      '$adminReservations?$dayQueryParameter=${_isoDay(day)}';

  static String _isoDay(DateTime day) {
    final month = day.month.toString().padLeft(2, '0');
    final dayOfMonth = day.day.toString().padLeft(2, '0');

    return '${day.year}-$month-$dayOfMonth';
  }

  static String adminCourtEdition(int courtId) =>
      '/admin/courts/$courtId/edit';

  static String adminCourtBlocks(int courtId) =>
      '/admin/courts/$courtId/blocks';

  static String adminCourtBlockCreation(int courtId) =>
      '${adminCourtBlocks(courtId)}/new';

  static String adminCourtBlockReview(int courtId) =>
      '${adminCourtBlockCreation(courtId)}/review';

  static String adminFamilyGroupCreation(int memberId) =>
      '/admin/members/$memberId/family-group/new';

  static String adminFamilyGroup(int familyGroupId) =>
      '/admin/family-groups/$familyGroupId';

  static String adminFamilyGroupMemberPicker(int familyGroupId) =>
      '${adminFamilyGroup(familyGroupId)}/add';

  static bool isAuthRoute(String location) =>
      location == login || location == loginForgotPassword;

  static bool isAdminSurface(String location) => location.startsWith(adminHome);

  static bool isMemberSurface(String location) => const [
        memberHome,
        memberPayments,
        memberReservations,
        memberReservationRequest,
        memberReservationReview,
        memberProfile,
      ].contains(location);

  static bool isDevRoute(String location) => location.startsWith('/dev');
}
