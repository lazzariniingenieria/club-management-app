import 'package:club_management_app/core/errors/exceptions.dart';
import 'package:club_management_app/core/logging/app_logger.dart';
import 'package:club_management_app/core/network/api_client.dart';
import 'package:club_management_app/core/session/session_expiry_notifier.dart';
import 'package:club_management_app/features/courts/domain/entities/clock_time.dart';
import 'package:club_management_app/features/member_reservations/data/datasources/own_reservations_remote_data_source.dart';
import 'package:club_management_app/features/member_reservations/data/models/court_availability_model.dart';
import 'package:club_management_app/features/member_reservations/domain/entities/court_availability.dart';
import 'package:club_management_app/features/member_reservations/domain/entities/own_reservation_request.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/in_memory_secure_storage.dart';
import '../../../helpers/scripted_http_adapter.dart';

class SilentLogger implements AppLogger {
  @override
  void info(String message, {String? context}) {}

  @override
  void warning(String message, {String? context}) {}

  @override
  void error(String message,
      {String? context, Object? cause, StackTrace? stackTrace}) {}
}

void main() {
  late ScriptedHttpAdapter adapter;

  OwnReservationsRemoteDataSourceImpl dataSourceWith(Responder responder) {
    final dio = Dio();
    final apiClient = ApiClient(
      dio: dio,
      refreshClient: Dio(),
      secureStorage: InMemorySecureStorage(),
      sessionExpiryNotifier: SessionExpiryNotifier(),
      logger: SilentLogger(),
      baseUrl: 'https://api.test/api',
    );
    adapter = ScriptedHttpAdapter(responder);
    dio.httpClientAdapter = adapter;

    return OwnReservationsRemoteDataSourceImpl(apiClient, SilentLogger());
  }

  test('reads the own reservations of the member', () async {
    final dataSource = dataSourceWith(
      (_, __) => jsonListResponse(200, [
        {
          'id': 20,
          'courtId': 3,
          'courtName': 'Cancha de Pádel 1',
          'source': 'MEMBER',
          'date': '2026-12-09',
          'startTime': '18:00:00',
          'endTime': '19:00:00',
          'status': 'PENDING',
        },
      ]),
    );

    final reservations = await dataSource.fetchOwnReservations();

    expect(adapter.requests.single.path, '/me/reservations');
    expect(reservations.single.id, 20);
  });

  test('reads the availability of a day', () async {
    final dataSource = dataSourceWith(
      (_, __) => jsonListResponse(200, [
        {
          'courtId': 3,
          'name': 'Cancha de Pádel 1',
          'type': null,
          'openingTime': '08:00:00',
          'closingTime': '23:00:00',
          'occupiedSlots': [
            {'startTime': '10:00:00', 'endTime': '12:00:00'},
          ],
        },
      ]),
    );

    final courts = await dataSource.fetchAvailability(DateTime(2027, 1, 5));

    expect(
      adapter.requests.single.path,
      '/me/courts/availability?date=2027-01-05',
    );
    expect(courts, const [
      CourtAvailabilityModel(
        courtId: 3,
        courtName: 'Cancha de Pádel 1',
        openingTime: ClockTime(8, 0),
        closingTime: ClockTime(23, 0),
        occupiedSlots: [OccupiedSlot(ClockTime(10, 0), ClockTime(12, 0))],
      ),
    ]);
  });

  final request = OwnReservationRequest(
    courtId: 3,
    date: DateTime(2027, 1, 5),
    startTime: const ClockTime(18, 0),
    endTime: const ClockTime(19, 30),
  );

  test('sends a request for the signed-in member', () async {
    final dataSource = dataSourceWith((_, __) => jsonResponse(201));

    await dataSource.requestReservation(request);

    final sent = adapter.requests.single;
    expect((sent.method, sent.path), ('POST', '/me/reservations'));
    expect(sent.data, {
      'courtId': 3,
      'date': '2027-01-05',
      'startTime': '18:00',
      'endTime': '19:30',
    });
  });

  test('cancels an own reservation', () async {
    final dataSource = dataSourceWith((_, __) => jsonResponse(200));

    await dataSource.cancelReservation(20);

    final sent = adapter.requests.single;
    expect((sent.method, sent.path), ('PATCH', '/me/reservations/20/cancel'));
  });

  test('a slot that was taken is a conflict', () async {
    final dataSource = dataSourceWith((_, __) => jsonResponse(409));

    await expectLater(
      dataSource.requestReservation(request),
      throwsA(isA<ConflictException>()),
    );
  });

  test('a status the app does not know is a server error', () async {
    final dataSource = dataSourceWith(
      (_, __) => jsonListResponse(200, [
        {
          'id': 20,
          'courtId': 3,
          'courtName': 'Cancha de Pádel 1',
          'source': 'MEMBER',
          'date': '2026-12-09',
          'startTime': '18:00:00',
          'endTime': '19:00:00',
          'status': 'EXPIRED',
        },
      ]),
    );

    await expectLater(
      dataSource.fetchOwnReservations(),
      throwsA(isA<ServerException>()),
    );
  });
}
