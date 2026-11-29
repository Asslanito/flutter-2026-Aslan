import 'package:users_api_practice12/features/users/fake_user_repository.dart';
import 'package:users_api_practice12/features/users/user_repository.dart';
import 'package:users_api_practice12/features/users/user.dart';
import 'package:users_api_practice12/features/users/users_model.dart';

import 'dart:convert';

import 'user_fixture.dart';

class BrokenLatitude extends FakeUserRepository {
  @override
  Future<UsersResult> getAll() async {
    await Future<void>.value();
    final json = jsonDecode(
      userJson.replaceFirst('"-37.3159"', '-37.3159'),
    ) as Map<String, dynamic>;
    return (items: [User.fromJson(json)], fromCache: false);
  }
}

Future<void> main() async {
  await UsersModel(BrokenLatitude()).load();
}
