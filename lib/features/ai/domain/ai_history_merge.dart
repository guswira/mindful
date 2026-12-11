import '../../../shared/services/ai_request_log.dart';
import 'food_scan.dart';

/// How long after a scan request its saved scan can be — the result sheet
/// waits for the user to tap Save.
const Duration scanSaveWindow = Duration(minutes: 30);

/// The AI history with saved food scans folded in, newest first: a scan
/// that matches a logged request (same food, saved within
/// [scanSaveWindow]) is attached to it; one that doesn't — saved before
/// the log existed, or on another device — becomes its own row.
typedef AiHistory = ({
  List<AiRequestRecord> records,
  Map<String, FoodScan> scanFor,
});

/// Merges [records] (the request log) with [scans] (saved food scans).
AiHistory mergeAiHistory(List<AiRequestRecord> records, List<FoodScan> scans) {
  final scanFor = <String, FoodScan>{};
  final merged = [...records];
  for (final scan in scans) {
    final scannedAt = scan.scannedAt.toUtc();
    AiRequestRecord? match;
    for (final record in records) {
      if (record.kind == AiRequestKind.foodScan &&
          record.outcome == AiRequestOutcome.success &&
          !scanFor.containsKey(record.id) &&
          record.summary == scan.foodName &&
          !scannedAt.isBefore(record.startedAt) &&
          scannedAt.difference(record.startedAt) <= scanSaveWindow) {
        match = record;
        break;
      }
    }
    if (match != null) {
      scanFor[match.id] = scan;
      continue;
    }
    final row = AiRequestRecord(
      id: 'scan-${scan.id}',
      kind: AiRequestKind.foodScan,
      startedAt: scannedAt,
      // Unknown — the request wasn't logged; the row shows no duration.
      duration: Duration.zero,
      outcome: AiRequestOutcome.success,
      summary: scan.foodName,
      calories: scan.calories,
    );
    merged.add(row);
    scanFor[row.id] = scan;
  }
  merged.sort((a, b) => b.startedAt.compareTo(a.startedAt));
  return (records: merged, scanFor: scanFor);
}
