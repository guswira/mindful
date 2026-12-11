import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';

import 'package:mindful/features/mindful/data/supabase_mindful_datasource.dart';
import 'package:mindful/features/mindful/domain/daily_intention.dart';
import 'package:mindful/features/mindful/domain/inner_weather.dart';
import 'package:mindful/features/mindful/domain/mood_checkin.dart';

/// An in-memory Hive box — only the members the repositories use.
class FakeBox extends Fake implements Box<dynamic> {
  final Map<dynamic, dynamic> data = {};

  @override
  Iterable<dynamic> get values => data.values;

  @override
  Iterable<dynamic> get keys => data.keys;

  @override
  dynamic get(dynamic key, {dynamic defaultValue}) => data[key] ?? defaultValue;

  @override
  Future<void> put(dynamic key, dynamic value) async => data[key] = value;

  @override
  Future<void> delete(dynamic key) async => data.remove(key);

  @override
  Future<int> clear() async {
    final count = data.length;
    data.clear();
    return count;
  }
}

/// Records writes; every call throws while [failing].
class FakeMindfulDatasource extends Fake implements SupabaseMindfulDatasource {
  List<MoodCheckin> remoteCheckins = [];
  List<DailyIntention> remoteIntentions = [];
  bool failing = false;

  /// When set, fetches wait for it — to save mid-refresh.
  Future<void>? fetchGate;
  final List<MoodCheckin> savedCheckins = [];
  final List<String> deletedCheckins = [];
  final List<DailyIntention> savedIntentions = [];

  void _check() {
    if (failing) throw Exception('offline');
  }

  @override
  Future<List<MoodCheckin>> getCheckins() async {
    _check();
    await fetchGate;
    return remoteCheckins;
  }

  @override
  Future<void> saveCheckin(MoodCheckin checkin) async {
    _check();
    savedCheckins.add(checkin);
  }

  @override
  Future<void> deleteCheckin(String id) async {
    _check();
    deletedCheckins.add(id);
  }

  @override
  Future<List<DailyIntention>> getIntentions() async {
    _check();
    return remoteIntentions;
  }

  @override
  Future<void> saveIntention(DailyIntention intention) async {
    _check();
    savedIntentions.add(intention);
  }
}

/// A check-in of [weather] at [at] (local time).
MoodCheckin testCheckin({
  required String id,
  required DateTime at,
  InnerWeather weather = InnerWeather.sunny,
}) => MoodCheckin(
  id: id,
  userId: 'u1',
  weather: weather,
  checkedAt: at.toUtc(),
  createdAt: at.toUtc(),
);
