import 'package:flutter_test/flutter_test.dart';
import 'package:warmup_form/validation.dart';

void main() {
  test('name requires meaningful characters', () {
    expect(validateName('  '), isNotNull);
    expect(validateName('Al'), isNull);
  });
  test('email requires a domain', () {
    expect(validateEmail('a@'), isNotNull);
    expect(validateEmail('a@example.org'), isNull);
  });
}
