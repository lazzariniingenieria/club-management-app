import 'package:club_management_app/core/constants/app_strings.dart';
import 'package:club_management_app/features/courts/domain/entities/clock_time.dart';
import 'package:club_management_app/features/member_reservations/domain/entities/own_reservation.dart';
import 'package:club_management_app/features/member_reservations/presentation/widgets/own_reservation_tile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final now = DateTime(2026, 12, 9, 18, 30);

  OwnReservation at(
    int hour,
    OwnReservationStatus status, {
    bool isRecurring = false,
  }) =>
      OwnReservation(
        id: 20,
        courtId: 3,
        courtName: 'Cancha de Pádel 1',
        isRecurring: isRecurring,
        date: DateTime(2026, 12, 9),
        startTime: ClockTime(hour, 0),
        endTime: ClockTime(hour + 1, 0),
        status: status,
      );

  Future<void> pumpTile(WidgetTester tester, OwnReservation reservation) {
    return tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: OwnReservationTile(reservation: reservation, now: now),
        ),
      ),
    );
  }

  final labels = {
    OwnReservationStatus.pending: AppStrings.ownReservationPending,
    OwnReservationStatus.confirmed: AppStrings.ownReservationConfirmed,
    OwnReservationStatus.rejected: AppStrings.ownReservationRejected,
    OwnReservationStatus.cancelled: AppStrings.ownReservationCancelled,
  };

  for (final MapEntry(key: status, value: label) in labels.entries) {
    testWidgets('an upcoming ${status.name} reservation says $label',
        (tester) async {
      await pumpTile(tester, at(20, status));

      expect(find.text('Cancha de Pádel 1'), findsOneWidget);
      expect(find.text(label), findsOneWidget);
    });
  }

  testWidgets('a pending one whose start passed has no answer',
      (tester) async {
    await pumpTile(tester, at(18, OwnReservationStatus.pending));

    expect(find.text(AppStrings.ownReservationUnanswered), findsOneWidget);
    expect(find.text(AppStrings.ownReservationPending), findsNothing);
  });

  testWidgets('a confirmed one that already started stays confirmed',
      (tester) async {
    await pumpTile(tester, at(18, OwnReservationStatus.confirmed));

    expect(find.text(AppStrings.ownReservationConfirmed), findsOneWidget);
  });

  testWidgets('a date of a fixed slot says so', (tester) async {
    await pumpTile(
      tester,
      at(20, OwnReservationStatus.confirmed, isRecurring: true),
    );

    expect(find.text(AppStrings.ownReservationRecurring), findsOneWidget);
  });
}
