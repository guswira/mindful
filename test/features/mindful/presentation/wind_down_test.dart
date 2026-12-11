import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mindful/core/theme/glass_theme.dart';
import 'package:mindful/features/mindful/domain/wind_down.dart';
import 'package:mindful/features/mindful/presentation/mindful_providers.dart';
import 'package:mindful/features/mindful/presentation/wind_down_screen.dart';

void main() {
  test('the next step is the first one not done', () {
    expect(
      nextWindDownStep((review: false, breathe: true, word: true)),
      WindDownStep.review,
    );
    expect(
      nextWindDownStep((review: true, breathe: false, word: false)),
      WindDownStep.breathe,
    );
    expect(
      nextWindDownStep((review: true, breathe: true, word: false)),
      WindDownStep.word,
    );
    expect(nextWindDownStep((review: true, breathe: true, word: true)), isNull);
  });

  test('wind-down is offered from 20:00', () {
    expect(isWindDownTime(DateTime(2026, 12, 11, 19, 59)), isFalse);
    expect(isWindDownTime(DateTime(2026, 12, 11, 20)), isTrue);
  });

  Widget app(WindDownProgress progress) => ProviderScope(
    overrides: [
      windDownProgressProvider.overrideWithValue(progress),
      tomorrowIntentionProvider.overrideWith((ref) async => null),
    ],
    child: MaterialApp(
      theme: ThemeData(extensions: [GlassTheme.dark()]),
      home: const WindDownScreen(),
    ),
  );

  testWidgets('ticks off done steps and offers Start on the next', (
    tester,
  ) async {
    await tester.pumpWidget(app((review: true, breathe: false, word: false)));
    await tester.pumpAndSettle();

    expect(find.text('Review today'), findsOneWidget);
    expect(find.byIcon(Icons.check_rounded), findsOneWidget);
    expect(find.text('Start'), findsOneWidget);
    expect(find.text('Sleep well.'), findsNothing);
  });

  testWidgets('says good night once all three are done', (tester) async {
    await tester.pumpWidget(app((review: true, breathe: true, word: true)));
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.check_rounded), findsNWidgets(3));
    expect(find.text('Start'), findsNothing);
    expect(find.text('Sleep well.'), findsOneWidget);
  });
}
