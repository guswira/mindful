import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mindful/core/theme/glass_theme.dart';
import 'package:mindful/features/auth/domain/auth_state.dart';
import 'package:mindful/features/mindful/data/mindful_repositories.dart';
import 'package:mindful/features/mindful/domain/daily_intention.dart';
import 'package:mindful/features/mindful/presentation/intention_sheet.dart';
import 'package:mindful/features/mindful/presentation/widgets/intention_pill.dart';
import 'package:mindful/features/mindful/presentation/widgets/intention_reflect_view.dart';

import '../mindful_fakes.dart';

void main() {
  late FakeMindfulDatasource datasource;
  late DailyIntentionRepository repository;

  setUp(() {
    datasource = FakeMindfulDatasource();
    repository = DailyIntentionRepository(
      box: FakeBox(),
      datasource: datasource,
    );
  });

  Widget app() => ProviderScope(
    overrides: [
      dailyIntentionRepositoryProvider.overrideWith((ref) async => repository),
      currentUserIdProvider.overrideWithValue('u1'),
    ],
    child: MaterialApp(
      theme: ThemeData(extensions: [GlassTheme.dark()]),
      home: const Scaffold(body: Center(child: IntentionPill())),
    ),
  );

  String today() => dayKey(DateTime.now());

  Future<void> tapVisible(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  testWidgets('no word yet invites one; a picked chip becomes the word', (
    tester,
  ) async {
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Pick a word for today'));
    await tester.pumpAndSettle();
    expect(find.byType(IntentionSheet), findsOneWidget);

    // Setting nothing keeps the sheet open.
    await tapVisible(tester, find.text('Set word'));
    expect(find.byType(IntentionSheet), findsOneWidget);

    await tester.tap(find.text('Calm'));
    await tester.pumpAndSettle();
    expect(find.text('Calm'), findsNWidgets(2)); // chip + big preview

    await tapVisible(tester, find.text('Set word'));

    expect(find.byType(IntentionSheet), findsNothing);
    expect(repository.get(today())?.word, 'Calm');
    // "Today's word · Calm", or the evening question — either names it.
    expect(find.textContaining('Calm'), findsOneWidget);
  });

  testWidgets('Surprise me picks a suggestion', (tester) async {
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pick a word for today'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Surprise me'));
    await tester.pumpAndSettle();

    final preview = tester.widget<IntentionWordPreview>(
      find.byType(IntentionWordPreview),
    );
    expect(
      'Patient|Present|Kind|Brave|Gentle|Focused|Curious|Grateful|Calm|'
              'Playful|Honest|Steady'
          .split('|'),
      contains(preview.word),
    );
  });

  testWidgets('a reflected day shows the answer and replies kindly', (
    tester,
  ) async {
    final brave = DailyIntention(
      userId: 'u1',
      day: today(),
      word: 'Brave',
      updatedAt: DateTime.now().toUtc(),
      reflection: IntentionReflection.partly,
    );
    await repository.save(brave);
    // Synced, so the controller's refresh finds it remotely too.
    datasource.remoteIntentions = [brave];
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();

    expect(find.text('Brave'), findsOneWidget);
    expect(find.byIcon(Icons.wb_twilight_outlined), findsOneWidget);

    await tester.tap(find.text('Brave'));
    await tester.pumpAndSettle();
    expect(find.byType(IntentionReflectView), findsOneWidget);
    expect(find.text('A little counts.'), findsOneWidget);

    await tester.tap(find.text('Yes!'));
    await tester.pumpAndSettle();

    expect(repository.get(today())?.reflection, IntentionReflection.lived);
    expect(find.text('Lovely. Keep it close tomorrow too.'), findsOneWidget);
  });
}
