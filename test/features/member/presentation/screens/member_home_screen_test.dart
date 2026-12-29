import 'package:club_management_app/core/constants/app_strings.dart';
import 'package:club_management_app/core/di/injection_container.dart' as di;
import 'package:club_management_app/core/errors/exceptions.dart';
import 'package:club_management_app/core/router/app_router.dart';
import 'package:club_management_app/core/router/app_routes.dart';
import 'package:club_management_app/features/auth/domain/entities/user.dart';
import 'package:club_management_app/features/club/data/datasources/club_fake_data_source.dart';
import 'package:club_management_app/features/member_payments/data/datasources/own_payments_remote_data_source.dart';
import 'package:club_management_app/features/member_payments/data/models/own_payments_model.dart';
import 'package:club_management_app/features/member_reservations/data/datasources/own_reservations_fake_data_source.dart';
import 'package:club_management_app/features/member_reservations/data/models/own_reservation_model.dart';
import 'package:club_management_app/features/member_reservations/presentation/screens/own_request_form_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/app_test_harness.dart';

class ScriptedPaymentsSource implements OwnPaymentsRemoteDataSource {
  ScriptedPaymentsSource({this.failedLoadsLeft = 0});

  int failedLoadsLeft;

  @override
  Future<OwnPaymentsModel> fetchOwnPayments() async {
    if (failedLoadsLeft > 0) {
      failedLoadsLeft--;
      throw NetworkException('offline');
    }

    return const OwnPaymentsModel(
      lastPaidMonth: null,
      unpaidMonths: [],
      payments: [],
    );
  }
}

class ScriptedReservationsSource extends OwnReservationsFakeDataSource {
  ScriptedReservationsSource({this.failedLoadsLeft = 0})
      : super(currentMemberId: () => 2, latency: Duration.zero);

  int failedLoadsLeft;
  int loads = 0;

  @override
  Future<List<OwnReservationModel>> fetchOwnReservations() async {
    loads++;
    if (failedLoadsLeft > 0) {
      failedLoadsLeft--;
      throw NetworkException('offline');
    }

    return super.fetchOwnReservations();
  }
}

void main() {
  const confirmedId = 1;
  final section = find.text(
    AppStrings.memberHomeReservationSection.toUpperCase(),
  );
  final nextCourt = find.text(OwnReservationsFakeDataSource.tennisCourt);

  String currentLocation() =>
      di.sl<AppRouter>().router.routerDelegate.currentConfiguration.uri.path;

  Future<void> openHome(
    WidgetTester tester, {
    int failedPayments = 0,
    ScriptedReservationsSource? reservations,
    bool courtsEnabled = true,
  }) async {
    await bootApp(
      tester,
      signedInAs: UserRole.member,
      clubSource: ClubFakeDataSource(
        latency: Duration.zero,
        courtsEnabled: courtsEnabled,
      ),
      ownPaymentsSource: ScriptedPaymentsSource(
        failedLoadsLeft: failedPayments,
      ),
      ownReservationsSource: reservations ?? ScriptedReservationsSource(),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('shows only the next confirmed slot, which opens the list', (
    tester,
  ) async {
    await openHome(tester);

    expect(nextCourt, findsOneWidget);
    expect(find.text(OwnReservationsFakeDataSource.padelCourt), findsNothing);

    await tester.tap(nextCourt);
    await tester.pumpAndSettle();
    expect(currentLocation(), AppRoutes.memberReservations);
  });

  testWidgets('a cancelled slot leaves the home, which still offers to ask', (
    tester,
  ) async {
    final source = ScriptedReservationsSource();
    await openHome(tester, reservations: source);
    await tester.runAsync(() => source.cancelReservation(confirmedId));

    await tester.fling(find.byType(ListView), const Offset(0, 400), 1000);
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.memberHomeNoReservation), findsOneWidget);

    await tester.tap(find.text(AppStrings.ownRequestAction));
    await tester.pumpAndSettle();
    expect(find.byType(OwnRequestFormScreen), findsOneWidget);
  });

  testWidgets('cancelling from the list updates the home by itself', (
    tester,
  ) async {
    await openHome(tester);
    await tester.tap(nextCourt);
    await tester.pumpAndSettle();
    await tester.tap(
      find.widgetWithText(TextButton, AppStrings.reservationCancel).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text(AppStrings.reservationCancelConfirm));
    await tester.pumpAndSettle();

    await tester.tap(find.text(AppStrings.memberTabHome));
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.memberHomeNoReservation), findsOneWidget);
  });

  testWidgets('a club without courts has no reservations section', (
    tester,
  ) async {
    await openHome(tester, courtsEnabled: false);

    expect(section, findsNothing);
    expect(find.text(AppStrings.ownRequestAction), findsNothing);
    expect(find.text(AppStrings.ownFeeUpToDate), findsOneWidget);
  });

  testWidgets('a fee that fails does not hide the next slot', (tester) async {
    await openHome(tester, failedPayments: 1);

    expect(find.text(AppStrings.ownPaymentsOfflineMessage), findsOneWidget);
    expect(nextCourt, findsOneWidget);
  });

  testWidgets('reservations that fail do not hide the fee', (tester) async {
    await openHome(
      tester,
      reservations: ScriptedReservationsSource(failedLoadsLeft: 1),
    );
    expect(find.text(AppStrings.ownFeeUpToDate), findsOneWidget);

    await tester.tap(find.text(AppStrings.retryAction));
    await tester.pumpAndSettle();

    expect(nextCourt, findsOneWidget);
  });

  testWidgets('when both fail there is one notice, and its retry loads both', (
    tester,
  ) async {
    await openHome(
      tester,
      failedPayments: 1,
      reservations: ScriptedReservationsSource(failedLoadsLeft: 1),
    );
    expect(find.text(AppStrings.retryAction), findsOneWidget);

    await tester.tap(find.text(AppStrings.retryAction));
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.ownFeeUpToDate), findsOneWidget);
    expect(nextCourt, findsOneWidget);
  });

  testWidgets('the reservations are read again when the app comes back', (
    tester,
  ) async {
    final source = ScriptedReservationsSource();
    await openHome(tester, reservations: source);
    expect(source.loads, 1);

    for (final state in const [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await tester.pumpAndSettle();

    expect(source.loads, 2);
  });
}
