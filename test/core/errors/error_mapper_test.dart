import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:vegham_delivery/core/errors/app_failure.dart';
import 'package:vegham_delivery/core/errors/error_mapper.dart';

void main() {
  group('mapError', () {
    test('RLS / guard violations become PermissionFailure', () {
      final failure = mapError(
        const PostgrestException(message: 'new row violates row-level security policy', code: '42501'),
      );
      expect(failure, isA<PermissionFailure>());
    });

    test('guard trigger message is surfaced', () {
      final failure = mapError(
        const PostgrestException(message: 'Only an admin can change the approval status of a shop', code: '42501'),
      );
      expect(failure.message, contains('approval status'));
    });

    test('duplicate shop registration has a friendly message', () {
      final failure = mapError(
        const PostgrestException(
          message: 'duplicate key value violates unique constraint "shops_owner_id_key"',
          code: '23505',
        ),
      );
      expect(failure, isA<ValidationFailure>());
      expect(failure.message, 'You have already registered a shop.');
    });

    test('CHECK violations become ValidationFailure', () {
      expect(mapError(const PostgrestException(message: 'check', code: '23514')), isA<ValidationFailure>());
    });

    test('no row from .single() becomes NotFoundFailure', () {
      expect(mapError(const PostgrestException(message: 'none', code: 'PGRST116')), isA<NotFoundFailure>());
    });

    test('bad credentials become AuthFailure with a safe message', () {
      final failure = mapError(const AuthException('Invalid login credentials', code: 'invalid_credentials'));
      expect(failure, isA<AuthFailure>());
      expect(failure.message, 'Incorrect email or password.');
    });

    test('oversized upload becomes StorageFailure', () {
      final failure = mapError(const StorageException('Payload too large', statusCode: '413'));
      expect(failure, isA<StorageFailure>());
    });

    test('network-ish errors become NetworkFailure', () {
      expect(mapError(TimeoutException('slow')), isA<NetworkFailure>());
      expect(mapError(Exception('SocketException: Failed host lookup')), isA<NetworkFailure>());
    });

    test('AppFailure passes through untouched', () {
      const original = ValidationFailure('x');
      expect(mapError(original), same(original));
    });

    test('anything else becomes UnknownFailure', () {
      expect(mapError(StateError('boom')), isA<UnknownFailure>());
    });
  });

  test('guard converts thrown errors', () async {
    await expectLater(
      guard<void>(() async => throw const PostgrestException(message: 'x', code: '42501')),
      throwsA(isA<PermissionFailure>()),
    );
  });
}
