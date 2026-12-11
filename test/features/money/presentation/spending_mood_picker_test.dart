import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mindful/core/theme/glass_theme.dart';
import 'package:mindful/features/mindful/domain/inner_weather.dart';
import 'package:mindful/features/money/domain/spending_mood.dart';
import 'package:mindful/features/money/presentation/spending_mood_picker.dart';
import 'package:mindful/features/money/presentation/widgets/mindful_spending_summary.dart';

void main() {
  Widget app(Widget child) => MaterialApp(
    theme: ThemeData(extensions: [GlassTheme.dark()]),
    home: Scaffold(body: child),
  );

  testWidgets('picks and clears a need and a feeling', (tester) async {
    SpendingNeed? need;
    InnerWeather? weather;
    await tester.pumpWidget(
      app(
        StatefulBuilder(
          builder: (context, setState) => SpendingMoodPicker(
            need: need,
            weather: weather,
            onNeed: (value) => setState(() => need = value),
            onWeather: (value) => setState(() => weather = value),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Impulse'));
    await tester.tap(find.byTooltip('Tense'));
    await tester.pump();
    expect(need, SpendingNeed.impulse);
    expect(weather, InnerWeather.stormy);

    await tester.tap(find.text('Impulse'));
    await tester.pump();
    expect(need, isNull);
  });

  testWidgets('the recap summary shows totals and the impulse weather', (
    tester,
  ) async {
    await tester.pumpWidget(
      app(
        const MindfulSpendingSummary(
          mindful: (
            byNeed: {SpendingNeed.need: 100, SpendingNeed.impulse: 40},
            impulseWeather: InnerWeather.stormy,
          ),
        ),
      ),
    );

    expect(find.text('Mindful spending'), findsOneWidget);
    expect(find.text('Need'), findsOneWidget);
    expect(find.text('Impulse'), findsOneWidget);
    expect(find.text('Want'), findsNothing);
    expect(find.text('Impulse buys came most on Tense days.'), findsOneWidget);
  });
}
