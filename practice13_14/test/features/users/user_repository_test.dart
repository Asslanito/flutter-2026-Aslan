import 'package:flutter_test/flutter_test.dart';
import 'package:users_api_practice12/features/users/http_user_repository.dart';
import 'package:users_api_practice12/features/users/users_cache.dart';
import 'package:users_api_practice12/core/api/api_client.dart';
import 'package:users_api_practice12/core/api/api_exception.dart';
import 'package:users_api_practice12/core/storage/secure_store.dart';

import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import '../../fixtures/user_fixture.dart';

class MemoryStore extends Fake implements SecureStore {
  @override
  Future<String?> readToken() async => null;
}

void main() {
  HttpUserRepository repo(MockClientHandler handler) => HttpUserRepository.live(
    ApiClient(MockClient(handler), MemoryStore()),
    UsersCache(),
  );
  for (final pair in [
    (404, isA<NotFoundException>()),
    (500, isA<ServerException>()),
  ]) {
    test('maps HTTP ${pair.$1}', () async {
      final repository = repo((_) async => http.Response('{}', pair.$1));
      await expectLater(repository.getById(99), throwsA(pair.$2));
    });
  }
  test('maps socket failure', () async {
    await expectLater(
      repo((_) async => throw const SocketException('down')).getById(1),
      throwsA(isA<NoConnectionException>()),
    );
  });
  test('reports the field when latitude is numeric', () async {
    final repository = repo(
      (_) async =>
          http.Response(userJson.replaceFirst('"-37.3159"', '-37.3159'), 200),
    );
    await expectLater(
      repository.getById(1),
      throwsA(
        isA<BadResponseException>().having(
          (e) => e.detail,
          'field',
          'users: lat is not a String',
        ),
      ),
    );
  });
}
