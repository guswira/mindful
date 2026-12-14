import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_ce/hive.dart';

/// What an AI request was for.
enum AiRequestKind { foodScan, moneyAdvice, weeklyReflection, journalPrompts }

/// How an AI request ended.
enum AiRequestOutcome {
  /// Gemini answered and the reply was used.
  success,

  /// Gemini answered "nothing here" (a photo that isn't food).
  empty,

  /// Timed out, offline, busy, refused or unreadable.
  failed,
}

/// One request to Gemini — every attempt, retries included. Hand-written
/// (SPEC.md Code generation); stored as JSON in Hive.
class AiRequestRecord {
  const AiRequestRecord({
    required this.id,
    required this.kind,
    required this.startedAt,
    required this.duration,
    required this.outcome,
    this.model,
    this.modelsTried = 1,
    this.promptTokens,
    this.replyTokens,
    this.errorType,
    this.summary,
    this.calories,
    this.result,
  });

  /// Reads a stored record; throws on an unknown kind or outcome.
  factory AiRequestRecord.fromJson(Map<String, dynamic> json) =>
      AiRequestRecord(
        id: json['id'] as String,
        kind: AiRequestKind.values.byName(json['kind'] as String),
        startedAt: DateTime.parse(json['started_at'] as String),
        duration: Duration(milliseconds: json['duration_ms'] as int),
        outcome: AiRequestOutcome.values.byName(json['outcome'] as String),
        model: json['model'] as String?,
        modelsTried: json['models_tried'] as int? ?? 1,
        promptTokens: json['prompt_tokens'] as int?,
        replyTokens: json['reply_tokens'] as int?,
        errorType: json['error_type'] as String?,
        summary: json['summary'] as String?,
        calories: json['calories'] as int?,
        result: (json['result'] as Map?)?.cast<String, dynamic>(),
      );

  final String id;
  final AiRequestKind kind;

  /// UTC.
  final DateTime startedAt;
  final Duration duration;
  final AiRequestOutcome outcome;

  /// The model that answered (or the last one asked, on failure).
  final String? model;

  /// Models asked — more than 1 when a busy or retired one was skipped.
  final int modelsTried;
  final int? promptTokens;
  final int? replyTokens;

  /// `FoodScanErrorType` name of a failure.
  final String? errorType;

  /// A short what-came-back: the food's name, the advice's opening line.
  final String? summary;

  /// A food scan's estimate.
  final int? calories;

  /// The full reply, for reopening it from the history — money advice and
  /// weekly reflections only (a scan is saved separately, prompts are
  /// used on the spot). Device-local, like the rest of the log.
  final Map<String, dynamic>? result;

  /// The stored shape.
  Map<String, dynamic> toJson() => {
    'id': id,
    'kind': kind.name,
    'started_at': startedAt.toUtc().toIso8601String(),
    'duration_ms': duration.inMilliseconds,
    'outcome': outcome.name,
    'model': model,
    'models_tried': modelsTried,
    'prompt_tokens': promptTokens,
    'reply_tokens': replyTokens,
    'error_type': errorType,
    'summary': summary,
    'calories': calories,
    'result': result,
  };
}

/// Every AI request this account made on this device, newest first, in
/// Hive box [boxName] (an account box — cleared on sign-out; not synced or
/// backed up). Keeps the newest [maxRecords]. See SPEC.md AI history.
class AiRequestLog {
  AiRequestLog({Future<Box<dynamic>> Function()? openBox})
    : _openBox = openBox ?? (() => Hive.openBox<dynamic>(boxName));

  static const String boxName = 'ai_requests';

  /// Older records are dropped past this many.
  static const int maxRecords = 200;

  final Future<Box<dynamic>> Function() _openBox;
  Future<Box<dynamic>>? _box;
  final _changes = StreamController<void>.broadcast();

  /// Fires after every add or clear.
  Stream<void> get changes => _changes.stream;

  Future<Box<dynamic>> get _opened => _box ??= _openBox();

  /// Stores [record]; never throws — logging must not break a request.
  Future<void> add(AiRequestRecord record) async {
    try {
      final box = await _opened;
      await box.put(record.id, record.toJson());
      final records = _read(box);
      for (final old in records.skip(maxRecords)) {
        await box.delete(old.id);
      }
      _changes.add(null);
    } catch (error) {
      debugPrint('AI request log failed: $error');
    }
  }

  /// Every stored record, newest first.
  Future<List<AiRequestRecord>> all() async => _read(await _opened);

  /// Forgets every record.
  Future<void> clear() async {
    await (await _opened).clear();
    _changes.add(null);
  }

  static List<AiRequestRecord> _read(Box<dynamic> box) {
    final records = <AiRequestRecord>[];
    for (final value in box.values) {
      try {
        records.add(
          AiRequestRecord.fromJson(
            jsonDecode(jsonEncode(value)) as Map<String, dynamic>,
          ),
        );
      } catch (error) {
        debugPrint('Skipping unreadable AI request record: $error');
      }
    }
    records.sort((a, b) => b.startedAt.compareTo(a.startedAt));
    return records;
  }
}

// Hand-written providers — see SPEC.md Code generation.

/// The app-wide [AiRequestLog]; opens its box on first use.
final aiRequestLogProvider = Provider<AiRequestLog>((ref) => AiRequestLog());

/// Every AI request, newest first — updates as requests are made.
final aiRequestHistoryProvider =
    StreamProvider.autoDispose<List<AiRequestRecord>>((ref) async* {
      final log = ref.watch(aiRequestLogProvider);
      yield await log.all();
      await for (final _ in log.changes) {
        yield await log.all();
      }
    });
