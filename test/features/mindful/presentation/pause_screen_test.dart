import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mindful/core/theme/glass_theme.dart';
import 'package:mindful/features/exercise/data/breathing_preferences_repository.dart';
import 'package:mindful/features/exercise/data/breathing_voice.dart';
import 'package:mindful/features/exercise/domain/breathing_preferences.dart';
import 'package:mindful/features/mindful/presentation/pause_voice.dart';
import 'package:mindful/features/mindful/presentation/pause_screen.dart';
import 'package:mindful/features/mindful/presentation/widgets/body_check_practice.dart';
import 'package:mindful/features/mindful/presentation/widgets/grounding_practice.dart';
import 'package:mindful/features/mindful/presentation/widgets/pause_done_view.dart';
import 'package:mindful/features/mindful/presentation/widgets/three_breaths_practice.dart';

import '../../exercise/exercise_fakes.dart';

void main() {
  late FakeVoice voice;
  late FakePreferencesRepository preferences;

  setUp(() {
    voice = FakeVoice();
    preferences = FakePreferencesRepository(const BreathingPreferences());
  });

  Future<void> open(WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          breathingVoiceProvider.overrideWithValue(voice),
          breathingPreferencesRepositoryProvider.overrideWithValue(preferences),
        ],
        child: MaterialApp(
          theme: ThemeData(extensions: [GlassTheme.dark()]),
          home: const PauseScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('offers three practices', (tester) async {
    await open(tester);

    expect(find.text('Three breaths'), findsOneWidget);
    expect(find.text('5-4-3-2-1'), findsOneWidget);
    expect(find.text('Body check'), findsOneWidget);
  });

  testWidgets('5-4-3-2-1 fills a dot per tap, one sense at a time', (
    tester,
  ) async {
    await open(tester);
    await tester.tap(find.text('5-4-3-2-1'));
    await tester.pumpAndSettle();

    expect(find.text('5 things you can see'), findsOneWidget);
    // Waits for Start, like every practice and the breathing session.
    expect(voice.said, isEmpty);
    await tester.tap(find.text('Start'));
    await tester.pump();
    for (var i = 0; i < 5; i++) {
      await tester.tap(find.byType(GroundingPractice));
      await tester.pump();
    }
    // Extra taps during the beat before the next sense don't count.
    await tester.tap(find.byType(GroundingPractice));
    await tester.pumpAndSettle();
    expect(find.text('4 things you can touch'), findsOneWidget);

    for (final count in [4, 3, 2, 1]) {
      for (var i = 0; i < count; i++) {
        await tester.tap(find.byType(GroundingPractice));
        await tester.pump();
      }
      await tester.pumpAndSettle();
    }

    expect(find.byType(PauseDoneView), findsOneWidget);
    expect(find.text('Welcome back.'), findsOneWidget);
    // Each sense is spoken as it appears, then the welcome back.
    expect(voice.said, [
      for (final cue in [...PauseCue.senses, PauseCue.welcomeBack]) cue.clip,
    ]);
  });

  testWidgets('three breaths wait for a tap, then run about 30s', (
    tester,
  ) async {
    await open(tester);
    await tester.tap(find.text('Three breaths'));
    await tester.pumpAndSettle();

    expect(find.text('Tap to start'), findsOneWidget);
    await tester.tap(find.byType(ThreeBreathsPractice));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Breathe in'), findsOneWidget);
    await tester.pump(const Duration(seconds: 4));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Breathe out'), findsOneWidget);
    expect(voice.said, ['pause_breathe_in', 'pause_breathe_out']);

    await tester.pump(const Duration(seconds: 26));
    await tester.pumpAndSettle();
    expect(find.byType(PauseDoneView), findsOneWidget);
  });

  testWidgets('body check moves on with a tap and ends at the feet', (
    tester,
  ) async {
    await open(tester);
    await tester.tap(find.text('Body check'));
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('Soften your jaw'), findsOneWidget);
    expect(find.text('Tap to start'), findsOneWidget);
    // Tapping the middle starts it.
    await tester.tap(find.byType(BodyCheckPractice));
    await tester.pump(const Duration(milliseconds: 400));
    for (var i = 0; i < 4; i++) {
      await tester.tapAt(tester.getCenter(find.text('Tap to move on')));
      await tester.pump(const Duration(milliseconds: 400));
    }
    expect(find.text('Feel your feet, heavy and warm'), findsOneWidget);

    await tester.pump(const Duration(seconds: 8));
    await tester.pumpAndSettle();
    expect(find.text('Welcome back.'), findsOneWidget);

    await tester.tap(find.text('Another one'));
    await tester.pumpAndSettle();
    expect(find.text('Three breaths'), findsOneWidget);
  });

  testWidgets('the speaker button mutes the voice, shared with breathing', (
    tester,
  ) async {
    await open(tester);

    await tester.tap(find.byTooltip('Mute voice'));
    await tester.pumpAndSettle();
    expect(preferences.stored.voiceEnabled, isFalse);
    expect(find.byTooltip('Turn voice on'), findsOneWidget);

    await tester.tap(find.text('Body check'));
    await tester.pump(const Duration(milliseconds: 400));
    expect(voice.said, isEmpty);
  });

  testWidgets('Finish ends a practice early, Back returns to the list', (
    tester,
  ) async {
    await open(tester);
    await tester.tap(find.text('Three breaths'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Start'));
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.text('Finish'));
    await tester.pumpAndSettle();
    expect(find.text('Welcome back.'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pumpAndSettle();
    expect(find.text('Three breaths'), findsOneWidget);
  });
}
