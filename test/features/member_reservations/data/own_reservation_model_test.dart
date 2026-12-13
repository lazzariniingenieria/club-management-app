import 'package:club_management_app/features/courts/domain/entities/clock_time.dart';
import 'package:club_management_app/features/member_reservations/data/models/own_reservation_model.dart';
import 'package:club_management_app/features/member_reservations/domain/entities/own_reservation.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, dynamic> json({
  String status = 'CONFIRMED',
  String source = 'MEMBER',
}) =>
    {
      'id': 20,
      'courtId': 3,
      'courtName': 'Cancha de Pádel 1',
      'source': source,
      'date': '2026-12-09',
      'startTime': '18:00:00',
      'endTime': '19:30:00',
      'status': status,
    };

void main() {
  test('parses an own reservation', () {
    expect(
      OwnReservationModel.fromJson(json()),
      OwnReservationModel(
        id: 20,
        courtId: 3,
        courtName: 'Cancha de Pádel 1',
        date: DateTime(2026, 12, 9),
        startTime: const ClockTime(18, 0),
        endTime: const ClockTime(19, 30),
        status: OwnReservationStatus.confirmed,
      ),
    );
  });

  test('reads every status the API sends', () {
    expect(
      [
        for (final status in ['PENDING', 'CONFIRMED', 'REJECTED', 'CANCELLED'])
          OwnReservationModel.fromJson(json(status: status)).status,
      ],
      OwnReservationStatus.values,
    );
  });

  test('a date of a fixed slot is recurring', () {
    expect(
      OwnReservationModel.fromJson(json(source: 'RECURRING')).isRecurring,
      isTrue,
    );
    expect(OwnReservationModel.fromJson(json()).isRecurring, isFalse);
  });

  test('an unknown status breaks the contract', () {
    expect(
      () => OwnReservationModel.fromJson(json(status: 'EXPIRED')),
      throwsA(isA<TypeError>()),
    );
  });
}
