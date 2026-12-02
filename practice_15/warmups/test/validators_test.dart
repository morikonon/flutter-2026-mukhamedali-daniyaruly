import 'package:flutter_test/flutter_test.dart';
import 'package:warmups/warmup3_form.dart';

void main() {
  test('email validator', () {
    expect(validateEmail('a@b.kz'), isNull);
    expect(validateEmail('no-at-sign'), isNotNull);
    expect(validateEmail(null), isNotNull);
  });

  test('password validator needs 8+ characters', () {
    expect(validatePassword('12345678'), isNull);
    expect(validatePassword('1234567'), isNotNull);
  });
}
