import 'package:flutter_test/flutter_test.dart';
import 'package:users_api_practice12/features/users/user.dart';

import 'dart:convert';

import '../../fixtures/user_fixture.dart';

void main() {
  Map<String, dynamic> sample() => jsonDecode(userJson) as Map<String, dynamic>;
  test('user 1 has a nested city and a double latitude', () {
    final user = User.fromJson(sample());
    expect(user.name, 'Leanne Graham');
    expect(user.address.city, 'Gwenborough');
    expect(user.address.geo.lat, -37.3159);
  });
  test('string id violates the contract', () {
    expect(
      () => User.fromJson({...sample(), 'id': '1'}),
      throwsA(isA<TypeError>()),
    );
  });
  test('numeric latitude violates the wire contract', () {
    expect(
      () => Geo.fromJson({'lat': -37.3159, 'lng': '81.1496'}),
      throwsA(isA<TypeError>()),
    );
  });
}
