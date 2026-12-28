import 'package:club_management_app/core/constants/app_strings.dart';
import 'package:club_management_app/core/di/injection_container.dart' as di;
import 'package:club_management_app/core/errors/exceptions.dart';
import 'package:club_management_app/core/router/app_router.dart';
import 'package:club_management_app/core/router/app_routes.dart';
import 'package:club_management_app/features/auth/domain/entities/user.dart';
import 'package:club_management_app/features/courts/presentation/widgets/court_date_field.dart';
import 'package:club_management_app/features/member_reservations/data/datasources/own_reservations_fake_data_source.dart';
import 'package:club_management_app/features/member_reservations/data/models/court_availability_model.dart';
import 'package:club_management_app/features/member_reservations/domain/entities/own_reservation_request.dart';
import 'package:club_management_app/shared/widgets/app_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/app_test_harness.dart';

class ScriptedRequestSource extends OwnReservationsFakeDataSource {
  ScriptedRequestSource({this.requestFailure, this.availabilityFailure})
      : super(currentMemberId: () => 2, latency: Duration.zero);

  final Exception? requestFailure;
  Exception? availabilityFailure;

  @override
  Future<List<CourtAvailabilityModel>> fetchAvailability(DateTime day) async {
    final failure = availabilityFailure;
    if (failure != null) {
      availabilityFailure = null;
      throw failure;
    }

    return super.fetchAvailability(day);
  }

  @override
  Future<void> requestReservation(OwnReservationRequest request) async {
    final failure = requestFailure;
    if (failure != null) throw failure;

    return super.requestReservation(request);
  }
}

void main() {
  final today = DateUtils.dateOnly(DateTime.now());

  String currentLocation() =>
      di.sl<AppRouter>().router.routerDelegate.currentConfiguration.uri.path;

  Future<void> openForm(
    WidgetTester tester, [
    ScriptedRequestSource? source,
  ]) async {
    tester.view.physicalSize = const Size(1200, 3600);
    addTearDown(tester.view.resetPhysicalSize);
    await bootApp(
      tester,
      signedInAs: UserRole.member,
      ownReservationsSource: source,
    );
    di.sl<AppRouter>().router.go(AppRoutes.memberReservations);
    await tester.pumpAndSettle();
    await tester.tap(find.text(AppStrings.ownRequestAction));
    await tester.pumpAndSettle();
  }

  Future<void> chooseDay(WidgetTester tester, int daysAhead) async {
    final field = tester.widget<CourtDateField>(find.byType(CourtDateField));
    field.onChanged(DateTime(today.year, today.month, today.day + daysAhead));
    await tester.pumpAndSettle();
  }

  Future<void> chooseCourt(WidgetTester tester, String name) async {
    await tester.tap(find.byType(DropdownButtonFormField<int>).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text(name).last);
    await tester.pumpAndSettle();
  }

  Future<void> reviewTennisAt(WidgetTester tester, String time) async {
    await chooseDay(tester, 1);
    await chooseCourt(tester, OwnReservationsFakeDataSource.tennisCourt);
    await tester.tap(find.widgetWithText(ChoiceChip, time));
    await tester.pumpAndSettle();
    await tester.tap(find.text(AppStrings.reservationFormContinue));
    await tester.pumpAndSettle();
  }

  bool isEnabled(WidgetTester tester, String label) =>
      tester
          .widget<ChoiceChip>(find.widgetWithText(ChoiceChip, label))
          .onSelected !=
      null;

  testWidgets('a member asks for a slot and sees it pending', (tester) async {
    await openForm(tester);
    await reviewTennisAt(tester, '10:00');

    expect(find.text(AppStrings.ownRequestNeedsApproval), findsOneWidget);
    await tester.tap(find.text(AppStrings.ownRequestSend));
    await tester.pumpAndSettle();

    expect(currentLocation(), AppRoutes.memberReservations);
    expect(find.text(AppStrings.ownRequestSent), findsOneWidget);
    expect(find.text(AppStrings.ownReservationPending), findsNWidgets(2));
  });

  testWidgets('taken and already requested slots are shown but not offered', (
    tester,
  ) async {
    await openForm(tester);
    await chooseDay(tester, 1);
    await chooseCourt(tester, OwnReservationsFakeDataSource.tennisCourt);
    expect(isEnabled(tester, '19:00 · ${AppStrings.slotReserved}'), isFalse);

    await chooseDay(tester, 3);
    await chooseCourt(tester, OwnReservationsFakeDataSource.padelCourt);
    expect(isEnabled(tester, '18:00 · ${AppStrings.slotRequested}'), isFalse);
  });

  testWidgets('the day goes from today to thirty days ahead', (tester) async {
    await openForm(tester);

    final field = tester.widget<CourtDateField>(find.byType(CourtDateField));

    expect(field.firstDay, today);
    expect(field.lastDay, DateTime(today.year, today.month, today.day + 30));
  });

  testWidgets('a slot taken meanwhile is explained and cannot be resent', (
    tester,
  ) async {
    await openForm(
      tester,
      ScriptedRequestSource(requestFailure: ConflictException('taken')),
    );
    await reviewTennisAt(tester, '10:00');

    await tester.tap(find.text(AppStrings.ownRequestSend));
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.reservationSlotTaken), findsOneWidget);
    final send = tester.widget<AppButton>(
      find.widgetWithText(AppButton, AppStrings.ownRequestSend),
    );
    expect(send.onPressed, isNull);
  });

  testWidgets('hours that fail to load are retried', (tester) async {
    await openForm(
      tester,
      ScriptedRequestSource(availabilityFailure: NetworkException('offline')),
    );
    expect(find.text(AppStrings.ownRequestErrorTitle), findsOneWidget);

    await tester.tap(find.text(AppStrings.retryAction));
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.ownRequestErrorTitle), findsNothing);
    expect(find.text(AppStrings.reservationFormContinue), findsOneWidget);
  });
}
