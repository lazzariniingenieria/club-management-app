import 'package:club_management_app/core/errors/exceptions.dart';
import 'package:club_management_app/core/logging/app_logger.dart';
import 'package:club_management_app/core/network/api_client.dart';
import 'package:club_management_app/core/session/session_expiry_notifier.dart';
import 'package:club_management_app/features/member_profile/data/datasources/own_profile_remote_data_source.dart';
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

  OwnProfileRemoteDataSourceImpl dataSourceWith(Responder responder) {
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

    return OwnProfileRemoteDataSourceImpl(apiClient, SilentLogger());
  }

  test('reads the own profile from /me', () async {
    final dataSource = dataSourceWith(
      (_, __) => jsonResponse(200, {
        'memberId': 34,
        'firstName': 'María',
        'lastName': 'Álvarez',
        'dni': '30111222',
        'familyGroupId': null,
        'familyGroupName': null,
        'familyMembers': <dynamic>[],
      }),
    );

    final profile = await dataSource.fetchOwnProfile();

    expect(adapter.requests.single.path, '/me');
    expect(adapter.requests.single.method, 'GET');
    expect(profile.fullName, 'María Álvarez');
  });

  test('a body that breaks the contract is a server error', () async {
    final dataSource = dataSourceWith(
      (_, __) => jsonResponse(200, {'memberId': 34}),
    );

    await expectLater(
      dataSource.fetchOwnProfile(),
      throwsA(isA<ServerException>()),
    );
  });
}
