import 'package:club_management_app/core/constants/app_strings.dart';
import 'package:club_management_app/core/errors/exceptions.dart';
import 'package:club_management_app/features/auth/domain/entities/user.dart';
import 'package:club_management_app/features/courts/domain/entities/clock_time.dart';
import 'package:club_management_app/features/reservations/data/datasources/reservation_fake_data_source.dart';
import 'package:club_management_app/features/reservations/data/models/reservation_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/app_test_harness.dart';

class _TakenCourt extends ReservationFakeDataSource {
  _TakenCourt() : super(latency: Duration.zero);

  @override
  Future<void> approveReservation(int reservationId) =>
      Future.error(ConflictException('court already reserved'));
}

class _StartedRequest extends ReservationFakeDataSource {
  _StartedRequest() : super(latency: Duration.zero);

  @override
  Future<List<ReservationModel>> fetchPendingReservations() async {
    final today = DateTime.now();

    return [
      ReservationModel(
        id: ReservationFakeDataSource.seededPendingId,
        courtId: 1,
        memberId: ReservationFakeDataSource.seededPendingMemberId,
        date: DateTime(today.year, today.month, today.day - 1),
        startTime: const ClockTime(10, 0),
        endTime: const ClockTime(11, 0),
      ),
    ];
  }
}

void main() {
  late ReservationFakeDataSource reservations;

  Finder inDialog(String label) => find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text(label),
      );

  Future<void> openRequests(
    WidgetTester tester, {
    ReservationFakeDataSource? source,
  }) async {
    reservations = source ?? ReservationFakeDataSource(latency: Duration.zero);
    await bootApp(
      tester,
      signedInAs: UserRole.admin,
      reservationSource: reservations,
    );
    final review = find.text(AppStrings.reservationRequestsReview);
    await tester.ensureVisible(review);
    await tester.pumpAndSettle();
    await tester.tap(review);
    await tester.pumpAndSettle();
  }

  testWidgets('the home says how many requests are waiting', (tester) async {
    reservations = ReservationFakeDataSource(latency: Duration.zero);
    await bootApp(
      tester,
      signedInAs: UserRole.admin,
      reservationSource: reservations,
    );

    expect(find.text(AppStrings.reservationRequestsCount(2)), findsOneWidget);
  });

  testWidgets('lists the requests with the debt of who asked', (tester) async {
    await openRequests(tester);

    expect(find.text(AppStrings.reservationApprove), findsNWidgets(2));
    expect(find.text(AppStrings.reservationReject), findsNWidgets(2));
    expect(find.text(AppStrings.daysOverdueBadge(12)), findsOneWidget);
  });

  testWidgets('approving answers the request and tells so', (tester) async {
    await openRequests(tester);

    await tester.tap(find.text(AppStrings.reservationApprove).first);
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.reservationApproved), findsOneWidget);
    expect(find.text(AppStrings.reservationApprove), findsOneWidget);
    expect(await tester.runAsync(reservations.fetchPendingReservations),
        hasLength(1));
  });

  testWidgets('rejecting asks first and then answers the request',
      (tester) async {
    await openRequests(tester);

    await tester.tap(find.text(AppStrings.reservationReject).first);
    await tester.pumpAndSettle();
    expect(inDialog(AppStrings.backAction), findsOneWidget);
    await tester.tap(inDialog(AppStrings.reservationRejectConfirm));
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.reservationRejected), findsOneWidget);
    expect(find.text(AppStrings.reservationReject), findsOneWidget);
  });

  testWidgets('going back from the dialog keeps the request', (tester) async {
    await openRequests(tester);

    await tester.tap(find.text(AppStrings.reservationReject).first);
    await tester.pumpAndSettle();
    await tester.tap(inDialog(AppStrings.backAction));
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.reservationReject), findsNWidgets(2));
    expect(await tester.runAsync(reservations.fetchPendingReservations),
        hasLength(2));
  });

  testWidgets('answering the last request shows the empty state',
      (tester) async {
    await openRequests(tester);

    for (var left = 2; left > 0; left--) {
      await tester.tap(find.text(AppStrings.reservationApprove).first);
      await tester.pumpAndSettle();
    }

    expect(find.text(AppStrings.reservationRequestsEmptyTitle), findsOneWidget);
  });

  testWidgets('a court taken meanwhile leaves the request pending',
      (tester) async {
    await openRequests(tester, source: _TakenCourt());

    await tester.tap(find.text(AppStrings.reservationApprove).first);
    await tester.pumpAndSettle();

    expect(
      find.text(AppStrings.reservationRequestSlotUnavailable),
      findsOneWidget,
    );
    expect(find.text(AppStrings.reservationApprove), findsNWidgets(2));
  });

  testWidgets('a request whose time already started can only be rejected',
      (tester) async {
    await openRequests(tester, source: _StartedRequest());

    expect(find.text(AppStrings.reservationRequestStarted), findsOneWidget);
    expect(find.text(AppStrings.reservationApprove), findsNothing);
    expect(find.text(AppStrings.reservationReject), findsOneWidget);
  });
}
