import 'package:flutter_test/flutter_test.dart';
import 'package:users_api_practice12/features/users/users_model.dart';
import 'package:users_api_practice12/core/api/api_exception.dart';

import '../../fakes/fake_user_repository.dart';

void main() {
  test('load exposes both users and clears loading', () async {
    final model = UsersModel(FakeUserRepository());
    await model.load();
    expect(model.items, hasLength(2));
    expect(model.loading, isFalse);
    expect(model.error, isNull);
  });
  test('load exposes NoConnection and clears loading', () async {
    final model = UsersModel(FakeUserRepository(fail: true));
    await model.load();
    expect(model.error, isA<NoConnectionException>());
    expect(model.loading, isFalse);
  });
}
