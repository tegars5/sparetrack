import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:sparetrack/core/constants/app_config.dart';

void main() {
  String buildFakeJwt(Map<String, dynamic> payload) {
    final header = base64Url.encode(utf8.encode('{"alg":"HS256","typ":"JWT"}'));
    final body = base64Url.encode(utf8.encode(jsonEncode(payload)));
    return '$header.$body.signature';
  }

  group('AppConfig.validate', () {
    test('rejects empty URL and key', () {
      const config = AppConfig(supabaseUrl: '', supabasePublishableKey: '');
      final errors = config.validate();
      expect(errors, hasLength(2));
      expect(config.isValid, isFalse);
    });

    test('rejects malformed URL', () {
      const config = AppConfig(
        supabaseUrl: 'not-a-url',
        supabasePublishableKey: 'sb_publishable_valid_key',
      );
      expect(config.isValid, isFalse);
      expect(config.validate().single, contains('SUPABASE_URL'));
    });

    test('rejects sb_secret_ key prefix', () {
      const config = AppConfig(
        supabaseUrl: 'https://example.supabase.co',
        supabasePublishableKey: 'sb_secret_forbidden',
      );
      expect(config.isValid, isFalse);
      expect(config.validate().single, contains('service_role'));
    });

    test('rejects JWT with role service_role', () {
      final jwt = buildFakeJwt({'role': 'service_role'});
      final config = AppConfig(
        supabaseUrl: 'https://example.supabase.co',
        supabasePublishableKey: jwt,
      );
      expect(config.isValid, isFalse);
    });

    test('accepts valid https URL and publishable key', () {
      const config = AppConfig(
        supabaseUrl: 'https://example.supabase.co',
        supabasePublishableKey: 'sb_publishable_valid_key',
      );
      expect(config.isValid, isTrue);
      expect(config.validate(), isEmpty);
    });

    test('accepts valid https URL and anon JWT key', () {
      final jwt = buildFakeJwt({'role': 'anon'});
      final config = AppConfig(
        supabaseUrl: 'https://example.supabase.co',
        supabasePublishableKey: jwt,
      );
      expect(config.isValid, isTrue);
    });
  });
}
