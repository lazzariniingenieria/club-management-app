import 'package:club_management_app/core/constants/app_strings.dart';
import 'package:club_management_app/core/di/injection_container.dart' as di;
import 'package:club_management_app/core/errors/exceptions.dart';
import 'package:club_management_app/core/router/app_router.dart';
import 'package:club_management_app/core/router/app_routes.dart';
import 'package:club_management_app/features/auth/domain/entities/user.dart';
import 'package:club_management_app/features/club/data/datasources/club_fake_data_source.dart';
import 'package:club_management_app/features/member_reservations/data/datasources/own_reservations_remote_data_source.dart';
import 'package:club_management_app/features/member_reservations/data/models/court_availability_model.dart';
import 'package:club_management_app/features/member_reservations/data/models/own_reservation_model.dart';
import 'package:club_management_app/features/member_reservations/domain/entities/own_reservation_request.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/app_test_harness.dart';

class ScriptedOwnReservationsSource implements OwnReservationsRemoteDataSource {
  ScriptedOwnReservationsSource({this.failure});

  Exception? failure;
  int loads = 0;

  @override
  Future<List<OwnReservationModel>> fetchOwnReservations() async {
    loads++;
    final pending = failure;
    if (pending != null) {
      failure = null;
      throw pending;
    }

    return const [];
  }

  @override
  Future<List<CourtAvailabilityModel>> fetchAvailability(DateTime day) async =>
      const [];

  @override
  Future<void> requestReservation(OwnReservationRequest request) async {}

  @override
  Future<void> cancelReservation(int reservationId) async {}
}

void main() {
  Future<void> openReservations(
    WidgetTester tester,
    ScriptedOwnReservationsSource source, {
    bool courtsEnabled = true,
  }) async {
    await bootApp(
      tester,
      signedInAs: UserRole.member,
      clubSource: ClubFakeDataSource(
        latency: Duration.zero,
        courtsEnabled: courtsEnabled,
      ),
      ownReservationsSource: source,
    );
    di.sl<AppRouter>().router.go(AppRoutes.memberReservations);
    await tester.pumpAndSettle();
  }

  testWidgets('a club without courts says so and does not ask for them', (
    tester,
  ) async {
    final source = ScriptedOwnReservationsSource();

    await openReservations(tester, source, courtsEnabled: false);

    expect(find.text(AppStrings.ownReservationsWithoutCourts), findsOneWidget);
    expect(find.text(AppStrings.ownRequestAction), findsNothing);
    expect(source.loads, 0);
  });

  testWidgets('a member without reservations is told how to ask for one', (
    tester,
  ) async {
    await openReservations(tester, ScriptedOwnReservationsSource());

    expect(find.text(AppStrings.ownReservationsEmpty), findsOneWidget);
    expect(find.text(AppStrings.ownRequestAction), findsOneWidget);
  });

  testWidgets('reservations that fail offline are retried', (tester) async {
    final source = ScriptedOwnReservationsSource(
      failure: NetworkException('offline'),
    );

    await openReservations(tester, source);
    expect(find.text(AppStrings.ownReservationsOfflineTitle), findsOneWidget);

    await tester.tap(find.text(AppStrings.retryAction));
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.ownReservationsEmpty), findsOneWidget);
    expect(source.loads, 2);
  });

  testWidgets('a server error says so, with a retry', (tester) async {
    await openReservations(
      tester,
      ScriptedOwnReservationsSource(failure: ServerException('boom')),
    );

    expect(
      find.text(AppStrings.ownReservationsServerErrorTitle),
      findsOneWidget,
    );
    expect(find.text(AppStrings.retryAction), findsOneWidget);
  });
}
