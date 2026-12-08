import 'package:flutter_test/flutter_test.dart';
import 'package:mangatracker/features/auth/views/google_auth_origin.dart';

void main() {
  final api = Uri.parse('https://api.bladeburu.com/auth/google');

  group('isTrustedGoogleAuthOrigin', () {
    test('accepts the API origin', () {
      expect(isTrustedGoogleAuthOrigin('https://api.bladeburu.com', api), isTrue);
    });

    test('accepts an explicit default port', () {
      expect(
        isTrustedGoogleAuthOrigin('https://api.bladeburu.com:443', api),
        isTrue,
      );
    });

    test('rejects another site', () {
      expect(isTrustedGoogleAuthOrigin('https://evil.example', api), isFalse);
    });

    test('rejects a look-alike subdomain', () {
      expect(
        isTrustedGoogleAuthOrigin('https://api.bladeburu.com.evil.example', api),
        isFalse,
      );
    });

    test('rejects plain http and other ports', () {
      expect(isTrustedGoogleAuthOrigin('http://api.bladeburu.com', api), isFalse);
      expect(
        isTrustedGoogleAuthOrigin('https://api.bladeburu.com:8443', api),
        isFalse,
      );
    });

    test('rejects missing, opaque and malformed origins', () {
      expect(isTrustedGoogleAuthOrigin(null, api), isFalse);
      expect(isTrustedGoogleAuthOrigin('', api), isFalse);
      expect(isTrustedGoogleAuthOrigin('null', api), isFalse);
      expect(isTrustedGoogleAuthOrigin('::not a url', api), isFalse);
    });

    test('works with a local development API', () {
      final local = Uri.parse('http://localhost:3001/auth/google');
      expect(isTrustedGoogleAuthOrigin('http://localhost:3001', local), isTrue);
      expect(isTrustedGoogleAuthOrigin('http://localhost:3000', local), isFalse);
    });
  });
}
