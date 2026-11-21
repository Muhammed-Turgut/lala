import 'package:flutter_test/flutter_test.dart';
import 'package:lala/core/validators/auth_input_validators.dart';

void main() {
  group('email', () {
    test('trims and normalizes email casing for sign-in', () {
      expect(
        AuthInputValidators.normalizeEmail('  Ali@Example.COM  '),
        'ali@example.com',
      );
    });

    test('accepts a valid address and rejects invalid addresses', () {
      final localPart = List.filled(62, 'a').join();
      final tooLongLocalPart = List.filled(63, 'a').join();
      final label = List.filled(63, 'b').join();
      final maxLengthEmail = '$localPart@$label.$label.$label';
      final tooLongEmail = '$tooLongLocalPart@$label.$label.$label';

      expect(AuthInputValidators.email('Ali.Example+1@example.com'), isNull);
      expect(maxLengthEmail.length, AuthInputValidators.maxEmailLength);
      expect(AuthInputValidators.email(maxLengthEmail), isNull);
      expect(AuthInputValidators.email(''), isNotNull);
      expect(AuthInputValidators.email('ali@@example.com'), isNotNull);
      expect(AuthInputValidators.email('ali@exa_mple.com'), isNotNull);
      expect(AuthInputValidators.email('ali@example.c'), isNotNull);
      expect(AuthInputValidators.email(tooLongEmail), isNotNull);
    });
  });

  group('password', () {
    test('enforces length without trimming intentional spaces', () {
      expect(AuthInputValidators.password(''), isNotNull);
      expect(AuthInputValidators.password('12345'), isNotNull);
      expect(AuthInputValidators.password(' 12345 '), isNull);
      expect(
        AuthInputValidators.password(List.filled(129, 'a').join()),
        isNotNull,
      );
    });
  });
}
