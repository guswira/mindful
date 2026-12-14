import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:mindful/features/ai/domain/food_scan_exception.dart';
import 'package:mindful/shared/services/ai_request_log.dart';
import 'package:mindful/shared/services/gemini_service.dart';

import '../../features/mindful/mindful_fakes.dart';

AiRequestRecord _record(String id, DateTime at) => AiRequestRecord(
  id: id,
  kind: AiRequestKind.foodScan,
  startedAt: at,
  duration: const Duration(milliseconds: 1500),
  outcome: AiRequestOutcome.success,
  model: 'gemini-x',
  summary: 'Nasi goreng',
  calories: 620,
);

http.Response _reply(String text) => http.Response(
  jsonEncode({
    'candidates': [
      {
        'content': {
          'role': 'model',
          'parts': [
            {'text': text},
          ],
        },
      },
    ],
    'usageMetadata': {'promptTokenCount': 1200, 'candidatesTokenCount': 80},
  }),
  200,
);

GenerativeModel _model(http.Response Function() respond) => GenerativeModel(
  model: 'm',
  apiKey: 'test',
  httpClient: MockClient((_) async => respond()),
);

void main() {
  group('AiRequestLog', () {
    late FakeBox box;
    late AiRequestLog log;

    setUp(() {
      box = FakeBox();
      log = AiRequestLog(openBox: () async => box);
    });

    test('keeps records newest first and tells listeners', () async {
      var changes = 0;
      log.changes.listen((_) => changes++);

      await log.add(_record('old', DateTime.utc(2026, 12, 1)));
      await log.add(_record('new', DateTime.utc(2026, 12, 2)));
      await Future<void>.delayed(Duration.zero);

      expect((await log.all()).map((r) => r.id), ['new', 'old']);
      expect(changes, 2);

      final restored = (await log.all()).first;
      expect(restored.calories, 620);
      expect(restored.duration, const Duration(milliseconds: 1500));
    });

    test('drops the oldest past the cap', () async {
      for (var i = 0; i < AiRequestLog.maxRecords + 3; i++) {
        await log.add(
          _record('r$i', DateTime.utc(2026).add(Duration(minutes: i))),
        );
      }
      final records = await log.all();
      expect(records, hasLength(AiRequestLog.maxRecords));
      expect(records.last.id, 'r3');
    });

    test('clear forgets everything', () async {
      await log.add(_record('a', DateTime.utc(2026)));
      await log.clear();
      expect(await log.all(), isEmpty);
    });
  });

  group('GeminiService records every request', () {
    late List<AiRequestRecord> records;

    setUp(() => records = []);

    GeminiService service(http.Response Function() respond) =>
        GeminiService.withModels(
          food: [_model(respond)],
          advice: [_model(respond)],
          modelNames: ['gemini-test'],
          onRecord: records.add,
        );

    test('a scan: food name, calories, model and tokens', () async {
      await service(
        () => _reply(
          '{"foodName":"Soto","calories":350,"protein":20,"carbs":30,'
          '"fat":10,"fiber":2,"confidence":"high","servingNote":"1 bowl",'
          '"healthNote":"ok","ingredients":["broth"]}',
        ),
      ).analyzeFood(Uint8List(0));

      final record = records.single;
      expect(record.kind, AiRequestKind.foodScan);
      expect(record.outcome, AiRequestOutcome.success);
      expect(record.summary, 'Soto');
      expect(record.calories, 350);
      expect(record.model, 'gemini-test');
      expect(record.promptTokens, 1200);
      expect(record.replyTokens, 80);
    });

    test('not food is an empty result', () async {
      expect(
        await service(() => _reply('null')).analyzeFood(Uint8List(0)),
        isNull,
      );
      expect(records.single.outcome, AiRequestOutcome.empty);
    });

    test('money advice keeps its full reply for the history', () async {
      final log = AiRequestLog(openBox: () async => FakeBox());
      final service = GeminiService.withModels(
        food: [_model(() => _reply('{}'))],
        advice: [
          _model(
            () => _reply(
              '{"summary":"Mostly food.","spendingInsights":["Food 60%"],'
              '"savingTips":["Cook twice a week"]}',
            ),
          ),
        ],
        onRecord: log.add,
      );
      await service.adviseOnMoney('data');
      await Future<void>.delayed(Duration.zero);

      // Through Hive's JSON, as the history reads it back.
      final stored = (await log.all()).single.result;
      expect(stored?['summary'], 'Mostly food.');
      expect(stored?['savingTips'], ['Cook twice a week']);
    });

    test('a scan keeps no reply — the scan itself is saved', () async {
      expect(
        await service(() => _reply('null')).analyzeFood(Uint8List(0)),
        isNull,
      );
      expect(records.single.result, isNull);
    });

    test('a failure is recorded with its type and still thrown', () async {
      await expectLater(
        service(() => _reply('not json')).adviseOnMoney('data'),
        throwsA(isA<FoodScanException>()),
      );
      expect(records.single.kind, AiRequestKind.moneyAdvice);
      expect(records.single.outcome, AiRequestOutcome.failed);
      expect(records.single.errorType, FoodScanErrorType.unknown.name);
    });
  });
}
