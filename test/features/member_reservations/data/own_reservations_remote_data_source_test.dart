import 'package:club_management_app/core/errors/exceptions.dart';
import 'package:club_management_app/core/logging/app_logger.dart';
import 'package:club_management_app/core/network/api_client.dart';
import 'package:club_management_app/core/session/session_expiry_notifier.dart';
import 'package:club_management_app/features/member_reservations/data/datasources/own_reservations_remote_data_source.dart';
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
