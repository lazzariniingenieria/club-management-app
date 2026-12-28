import 'package:club_management_app/core/constants/app_strings.dart';
import 'package:club_management_app/core/di/injection_container.dart' as di;
import 'package:club_management_app/core/errors/exceptions.dart';
import 'package:club_management_app/core/router/app_router.dart';
import 'package:club_management_app/core/router/app_routes.dart';
import 'package:club_management_app/features/auth/domain/entities/user.dart';
import 'package:club_management_app/features/member_reservations/data/datasources/own_reservations_fake_data_source.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/app_test_harness.dart';

class RejectedMeanwhileSource extends OwnReservationsFakeDataSource {
  RejectedMeanwhileSource()
      : super(currentMemberId: () => 2, latency: Duration.zero);

  @override
  Future<void> cancelReservation(int reservationId) async =>
      throw ConflictException('was rejected');
}

void main() {
  final cancelButtons =
      find.widgetWithText(TextButton, AppStrings.reservationCancel);

  Future<void> openReservations(
    WidgetTester tester, [
    OwnReservationsFakeDataSource? source,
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
  }

  Future<void> tapAndSettle(WidgetTester tester, Finder finder) async {
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  testWidgets('a confirmed reservation is cancelled after confirming', (
    tester,
  ) async {
    await openReservations(tester);
    expect(cancelButtons, findsNWidgets(2));

    await tapAndSettle(tester, cancelButtons.first);
    expect(find.text(AppStrings.ownReservationCancelTitle), findsOneWidget);
    await tapAndSettle(tester, find.text(AppStrings.reservationCancelConfirm));

    expect(find.text(AppStrings.reservationCancelled), findsOneWidget);
    expect(find.text(AppStrings.ownReservationConfirmed), findsNothing);
    expect(find.text(AppStrings.ownReservationCancelled), findsOneWidget);
    expect(cancelButtons, findsOneWidget);
  });

  testWidgets('a pending request is cancelled as a request', (tester) async {
    await openReservations(tester);

    await tapAndSettle(tester, cancelButtons.last);
    expect(find.text(AppStrings.ownRequestCancelTitle), findsOneWidget);
    await tapAndSettle(tester, find.text(AppStrings.ownRequestCancelConfirm));

    expect(find.text(AppStrings.ownRequestCancelled), findsOneWidget);
    expect(find.text(AppStrings.ownReservationPending), findsNothing);
  });

  testWidgets('going back keeps the reservation', (tester) async {
    await openReservations(tester);

    await tapAndSettle(tester, cancelButtons.first);
    await tapAndSettle(tester, find.text(AppStrings.backAction));

    expect(find.text(AppStrings.ownReservationConfirmed), findsOneWidget);
    expect(cancelButtons, findsNWidgets(2));
  });

  testWidgets('a request the club had already rejected is explained', (
    tester,
  ) async {
    await openReservations(tester, RejectedMeanwhileSource());

    await tapAndSettle(tester, cancelButtons.last);
    await tapAndSettle(tester, find.text(AppStrings.ownRequestCancelConfirm));

    expect(find.text(AppStrings.ownReservationAlreadyResolved), findsOneWidget);
  });
}
