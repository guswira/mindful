import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mindful/core/theme/glass_theme.dart';
import 'package:mindful/features/ai/presentation/widgets/ai_history.dart';
import 'package:mindful/shared/services/ai_request_log.dart';

import '../../mindful/mindful_fakes.dart';

void main() {
  late AiRequestLog log;

  setUp(() => log = AiRequestLog(openBox: () async => FakeBox()));

  Widget app(Widget child) => ProviderScope(
    overrides: [aiRequestLogProvider.overrideWithValue(log)],
    child: MaterialApp(
      theme: ThemeData(extensions: [GlassTheme.dark()]),
      home: Scaffold(body: child),
    ),
  );

  testWidgets('lists requests by day with how each ended', (tester) async {
    final now = DateTime.now().toUtc();
    await log.add(
      AiRequestRecord(
        id: 'scan',
        kind: AiRequestKind.foodScan,
        startedAt: now,
        duration: const Duration(milliseconds: 3200),
        outcome: AiRequestOutcome.success,
        model: 'gemini-3.8-flash',
        summary: 'Nasi goreng',
        calories: 620,
      ),
    );
    await log.add(
      AiRequestRecord(
        id: 'advice',
        kind: AiRequestKind.moneyAdvice,
        startedAt: now.subtract(const Duration(minutes: 1)),
        duration: const Duration(seconds: 30),
        outcome: AiRequestOutcome.failed,
        errorType: 'timeout',
      ),
    );

    await tester.pumpWidget(app(const AiHistoryView()));
    await tester.pumpAndSettle();

    expect(find.text('AI history'), findsOneWidget);
    expect(find.text('Today'), findsOneWidget);
    expect(find.text('Nasi goreng · 620 kcal'), findsOneWidget);
    expect(find.textContaining('gemini-3.8-flash'), findsOneWidget);
    expect(find.text('Money advice'), findsOneWidget);
    expect(find.text('Timed out'), findsOneWidget);

    await tester.tap(find.byTooltip('Clear history'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Clear history').last);
    await tester.pumpAndSettle();

    expect(find.text('Your AI requests will show here.'), findsOneWidget);
  });

  testWidgets('a money advice row reopens the advice', (tester) async {
    await log.add(
      AiRequestRecord(
        id: 'advice',
        kind: AiRequestKind.moneyAdvice,
        startedAt: DateTime.now().toUtc(),
        duration: const Duration(seconds: 8),
        outcome: AiRequestOutcome.success,
        summary: 'Mostly food.',
        result: const {
          'summary': 'Mostly food.',
          'spendingInsights': ['Food is 60% of spending'],
          'savingTips': ['Cook twice a week'],
        },
      ),
    );
    await tester.pumpWidget(app(const AiHistoryView()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Mostly food.'));
    await tester.pumpAndSettle();

    expect(find.text('Cook twice a week'), findsOneWidget);
  });

  testWidgets('the phone section stays hidden until the first request', (
    tester,
  ) async {
    await tester.pumpWidget(app(const AiHistorySection()));
    await tester.pumpAndSettle();
    expect(find.text('AI history'), findsNothing);
  });
}
