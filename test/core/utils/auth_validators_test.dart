import 'package:flutter_test/flutter_test.dart';
import 'package:tripmate/core/utils/auth_validators.dart';

void main() {
  group('AuthValidators', () {
    test('checks the sign-up name and phone formats', () {
      expect(AuthValidators.name('', enabled: true), 'Name is required');
      expect(AuthValidators.name('Alex', enabled: true), isNull);
      expect(
        AuthValidators.name('Alex Kim', enabled: true),
        'Type your name correctly',
      );
      expect(AuthValidators.phone('87000000000', enabled: true), isNull);
      expect(
        AuthValidators.phone('88000000000', enabled: true),
        'Type your phone number correctly',
      );
      expect(AuthValidators.phone('', enabled: false), isNull);
    });

    test('checks email, eight digit password and confirmation', () {
      expect(AuthValidators.email('alex@gmail.com'), isNull);
      expect(AuthValidators.email('alex@example.com'), isNotNull);
      expect(AuthValidators.password('12345678'), isNull);
      expect(AuthValidators.password('1234567'), isNotNull);
      expect(AuthValidators.confirmation('12345678', '12345678'), isNull);
      expect(
        AuthValidators.confirmation('12345679', '12345678'),
        'Passwords do not match',
      );
    });
  });
}
