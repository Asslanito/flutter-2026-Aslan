import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:screen_club/core/api_client.dart';
import 'package:screen_club/core/errors.dart';

import 'features/catalogue.dart';
import 'features/destinations.dart';
import 'features/profile.dart';
import 'features/flow.dart';
import 'features/programme.dart';

void main() {
  destinationTests();
  flowTests();
  catalogueTests();
  programmeTests();
  profileTests();
  for (final (status, error) in [
    (401, isA<Unauthorized401>()),
    (404, isA<NotFound404>()),
    (503, isA<Server5xx>()),
    (400, isA<BadResponse>()),
  ]) {
    test('HTTP $status reaches a typed failure', () async {
      var expired = false;
      final api = ApiClient(
        MockClient((_) async => http.Response('error', status)),
        'https://test.invalid',
        () async {
          expired = true;
        },
      );
      await expectLater(api.request('GET', 'items'), throwsA(error));
      expect(expired, status == 401);
    });
  }
}
