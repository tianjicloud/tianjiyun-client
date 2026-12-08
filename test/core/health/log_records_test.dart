import 'dart:convert';

import 'package:fl_clash/core/health/log_records.dart';
import 'package:fl_clash/l10n/l10n.dart';
import 'package:fl_clash/providers/health.dart';
import 'package:fl_clash/views/log_records.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/test_app.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('mergeLogRecords', () {
    test('dedupes by code and prefers the server record', () {
      final merged = mergeLogRecords(
        local: [
          LogRecord(
            code: 'A',
            platform: 'android',
            receivedAt: DateTime.utc(2026, 12, 1),
          ),
          LogRecord(
            code: 'B',
            platform: 'android',
            receivedAt: DateTime.utc(2026, 12, 2),
          ),
        ],
        remote: [
          LogRecord(
            code: 'A',
            platform: 'server',
            receivedAt: DateTime.utc(2026, 12, 3),
          ),
        ],
      );

      expect(merged.map((record) => record.code), ['A', 'B']);
      expect(merged.first.platform, 'server');
    });

    test('sorts newest first and keeps records without a time last', () {
      final merged = mergeLogRecords(
        local: const [
          LogRecord(code: 'notime'),
          LogRecord(code: 'old', receivedAt: null),
        ],
        remote: [
          LogRecord(code: 'new', receivedAt: DateTime.utc(2026, 12, 5)),
          LogRecord(code: 'mid', receivedAt: DateTime.utc(2026, 12, 4)),
        ],
      );

      expect(merged.first.code, 'new');
      expect(merged[1].code, 'mid');
    });
  });

  group('parseLogRecordsResponse', () {
    test('reads the items array and drops malformed records', () {
      final records = parseLogRecordsResponse(
        json.encode({
          'items': [
            {
              'code': 'ABC',
              'platform': 'android',
              'app_version': '1.2.3',
              'received_at': 1700000000,
            },
            {'no_code': true},
          ],
        }),
      );

      expect(records, hasLength(1));
      expect(records.single.code, 'ABC');
      expect(records.single.receivedAt, isNotNull);
    });

    test('an empty array is an empty list, not a failure', () {
      expect(parseLogRecordsResponse('{"items":[]}'), isEmpty);
    });
  });

  group('LogRecordsView', () {
    testWidgets('shows the empty message for an empty server list', (
      tester,
    ) async {
      final l10n = await AppLocalizations.load(const Locale('zh', 'CN'));
      await tester.pumpWidget(
        TestApp(
          locale: const Locale('zh', 'CN'),
          wrapInProviderScope: true,
          overrides: [
            logRecordsProvider.overrideWith(
              (ref) async =>
                  const LogRecordsData(items: [], remoteFailed: false),
            ),
          ],
          child: const LogRecordsView(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text(l10n.logRecordsEmpty), findsOneWidget);
    });

    testWidgets('offers a retry when fetching failed', (tester) async {
      final l10n = await AppLocalizations.load(const Locale('zh', 'CN'));
      await tester.pumpWidget(
        TestApp(
          locale: const Locale('zh', 'CN'),
          wrapInProviderScope: true,
          overrides: [
            logRecordsProvider.overrideWith(
              (ref) async =>
                  const LogRecordsData(items: [], remoteFailed: true),
            ),
          ],
          child: const LogRecordsView(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text(l10n.logRecordsUnavailable), findsOneWidget);
      expect(find.text(l10n.retry), findsOneWidget);
    });
  });
}
