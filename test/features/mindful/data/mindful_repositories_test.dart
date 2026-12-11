import 'dart:async';

import 'package:flutter_test/flutter_test.dart';

import 'package:mindful/features/mindful/data/mindful_repositories.dart';
import 'package:mindful/features/mindful/domain/daily_intention.dart';
import 'package:mindful/shared/models/sync_status.dart';

import '../mindful_fakes.dart';

void main() {
  late FakeMindfulDatasource datasource;

  setUp(() => datasource = FakeMindfulDatasource());

  group('MoodCheckinRepository', () {
    late MoodCheckinRepository repository;

    setUp(() {
      repository = MoodCheckinRepository(
        box: FakeBox(),
        datasource: datasource,
      );
    });

    test('a failed save stays cached as pending and is retried', () async {
      datasource.failing = true;
      await repository.save(testCheckin(id: 'a', at: DateTime(2026, 12, 7)));
      expect(repository.getAll().single.syncStatus, SyncStatus.pending);

      datasource.failing = false;
      await repository.retryPending();

      expect(repository.getAll().single.syncStatus, SyncStatus.synced);
      expect(datasource.savedCheckins.single.id, 'a');
    });

    test('refresh replaces the cache but keeps unsynced check-ins', () async {
      datasource.failing = true;
      await repository.save(
        testCheckin(id: 'local', at: DateTime(2026, 12, 8)),
      );
      datasource
        ..failing = false
        ..remoteCheckins = [
          testCheckin(id: 'remote', at: DateTime(2026, 12, 7)),
        ];

      await repository.refresh();

      expect(repository.getAll().map((c) => c.id), ['local', 'remote']);
    });

    test('a check-in saved while a refresh is fetching survives it', () async {
      final gate = Completer<void>();
      datasource.fetchGate = gate.future;
      final refreshing = repository.refresh();

      await repository.save(testCheckin(id: 'new', at: DateTime.now()));
      gate.complete();
      await refreshing;

      expect(repository.getAll().map((c) => c.id), ['new']);
    });

    test('delete fails without changing the cache when offline', () async {
      await repository.save(testCheckin(id: 'a', at: DateTime(2026, 12, 7)));
      datasource.failing = true;

      await expectLater(repository.delete('a'), throwsException);
      expect(repository.getAll(), hasLength(1));

      datasource.failing = false;
      await repository.delete('a');
      expect(repository.getAll(), isEmpty);
      expect(datasource.deletedCheckins, ['a']);
    });
  });

  group('DailyIntentionRepository', () {
    late DailyIntentionRepository repository;
    DailyIntention intention(String day, String word) => DailyIntention(
      userId: 'u1',
      day: day,
      word: word,
      updatedAt: DateTime.utc(2026, 12, 11),
    );

    setUp(() {
      repository = DailyIntentionRepository(
        box: FakeBox(),
        datasource: datasource,
      );
    });

    test('one word per day — saving again replaces it', () async {
      await repository.save(intention('2026-12-11', 'Calm'));
      await repository.save(intention('2026-12-11', 'Brave'));
      expect(repository.get('2026-12-11')?.word, 'Brave');
      expect(repository.get('2026-12-10'), isNull);
    });

    test('an unsynced local day wins over the remote copy', () async {
      datasource.failing = true;
      await repository.save(intention('2026-12-11', 'Local'));
      datasource
        ..failing = false
        ..remoteIntentions = [
          intention('2026-12-11', 'Remote'),
          intention('2026-12-10', 'Yesterday'),
        ];

      await repository.refresh();

      expect(repository.get('2026-12-11')?.word, 'Local');
      expect(repository.get('2026-12-10')?.word, 'Yesterday');

      await repository.retryPending();
      expect(datasource.savedIntentions.single.word, 'Local');
      expect(repository.get('2026-12-11')?.syncStatus, SyncStatus.synced);
    });
  });
}
