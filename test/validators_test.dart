import 'package:dhofar_services/core/validators.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Validators.email', () {
    test('rejects empty and malformed emails', () {
      expect(Validators.email(''), 'errRequired');
      expect(Validators.email('abc'), 'errEmail');
      expect(Validators.email('a@b'), 'errEmail');
    });
    test('accepts a valid email', () {
      expect(Validators.email('citizen@dm.gov.om'), isNull);
    });
  });

  group('Validators.password', () {
    test('needs 8+ chars with letters and numbers', () {
      expect(Validators.password('abc1'), 'errPasswordShort');
      expect(Validators.password('abcdefgh'), 'errPasswordWeak');
      expect(Validators.password('salalah2026'), isNull);
    });
  });

  group('Validators.description', () {
    test('enforces 10 to 500 characters', () {
      expect(Validators.description('short'), 'errDescriptionShort');
      expect(Validators.description('x' * 501), 'errDescriptionLong');
      expect(Validators.description('Street light is broken'), isNull);
    });
  });
}
