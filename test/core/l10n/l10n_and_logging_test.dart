import 'package:avenor/core/domain/app_failure.dart';
import 'package:avenor/core/domain/ui_effect.dart';
import 'package:avenor/core/l10n/app_localizations_en.dart';
import 'package:avenor/core/l10n/app_localizations_id.dart';
import 'package:avenor/core/l10n/failure_messages.dart';
import 'package:avenor/core/services/app_logger.dart';
import 'package:avenor/core/services/crash_reporter.dart';
import 'package:avenor/core/utils/formatters.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() {
  group('l10n & formatters (M0-09)', () {
    test('FailureMessages maps failures in en and id with short Ref', () {
      final en = AppLocalizationsEn();
      final id = AppLocalizationsId();

      const serverErr = ServerFailure('01937c00-0000-7000-8000-1234567F3A');
      expect(FailureMessages.fromFailure(serverErr, en), contains('67F3A'));
      expect(FailureMessages.fromFailure(serverErr, id), contains('67F3A'));
      expect(
        FailureMessages.fromMessageKey(MessageKey.inspectionSubmitted, id),
        'Inspeksi dikirim',
      );
    });

    test('AvenorFormatters formats dates and numbers by locale', () async {
      await initializeDateFormatting('id');
      await initializeDateFormatting('en');
      final dt = DateTime.utc(2026, 12, 1, 14, 5);

      expect(AvenorFormatters.formatTime(dt, 'en'), isNotEmpty);
      expect(AvenorFormatters.formatDate(dt, 'id'), isNotEmpty);
      expect(AvenorFormatters.formatNumber(1250, 'en'), '1,250');
    });
  });

  group('AppLogger & CrashReporter (M0-10)', () {
    test('redacts tokens, passwords, emails, and bearer headers', () {
      final lines = <String>[];
      final logger = AppLogger(variant: 'fieldDev', sink: lines.add);

      logger.info('auth_attempt', {
        'authorization': 'Bearer super.secret.jwt',
        'email': 'inspector1@avenor.test',
        'password': 'Password123',
        'note': 'Contact user@example.com with Bearer abc.def.ghi',
      });

      final logged = lines.single;
      expect(logged, contains('[REDACTED]'));
      expect(logged, contains('[REDACTED_EMAIL]'));
      expect(logged, isNot(contains('super.secret.jwt')));
      expect(logged, isNot(contains('Password123')));
      expect(logged, isNot(contains('inspector1@avenor.test')));
      expect(logged, isNot(contains('abc.def.ghi')));
    });

    test('CrashReporter tags variant on recorded errors', () {
      final lines = <String>[];
      final logger = AppLogger(variant: 'adminStaging', sink: lines.add);
      final reporter = LoggingCrashReporter(
        variant: 'adminStaging',
        logger: logger,
      );

      reporter.recordError(StateError('boom'), StackTrace.empty, fatal: true);
      expect(lines.single, contains('"variant":"adminStaging"'));
      expect(lines.single, contains('"fatal":true'));
    });
  });
}
