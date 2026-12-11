import 'package:flutter_test/flutter_test.dart';

import 'package:mindful/features/ai/domain/ai_history_merge.dart';
import 'package:mindful/features/ai/domain/food_scan.dart';
import 'package:mindful/shared/services/ai_request_log.dart';

AiRequestRecord _request(String id, DateTime at, String food) =>
    AiRequestRecord(
      id: id,
      kind: AiRequestKind.foodScan,
      startedAt: at,
      duration: const Duration(seconds: 3),
      outcome: AiRequestOutcome.success,
      summary: food,
    );

FoodScan _scan(String id, DateTime at, String food) =>
    FoodScan(id: id, userId: 'u1', scannedAt: at, foodName: food);

void main() {
  final t = DateTime.utc(2026, 12, 11, 12);

  test('a saved scan attaches to the request that produced it', () {
    final history = mergeAiHistory(
      [_request('r1', t, 'Soto')],
      [_scan('s1', t.add(const Duration(minutes: 2)), 'Soto')],
    );
    expect(history.records.map((r) => r.id), ['r1']);
    expect(history.scanFor['r1']?.id, 's1');
  });

  test('an unlogged scan becomes its own row, newest first', () {
    final history = mergeAiHistory(
      [_request('r1', t, 'Soto')],
      [
        _scan('old', t.subtract(const Duration(days: 30)), 'Rice'),
        // Same food but saved an hour later — a different meal.
        _scan('late', t.add(const Duration(hours: 1)), 'Soto'),
      ],
    );
    expect(history.records.map((r) => r.id), ['scan-late', 'r1', 'scan-old']);
    expect(history.records.last.duration, Duration.zero);
    expect(history.scanFor['scan-old']?.foodName, 'Rice');
    expect(history.scanFor.containsKey('r1'), isFalse);
  });
}
