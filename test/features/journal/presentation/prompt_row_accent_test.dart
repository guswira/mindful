import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mindful/core/theme/glass_theme.dart';
import 'package:mindful/features/journal/presentation/journal_prompt_rows.dart';
import 'package:mindful/shared/widgets/tinted_pill.dart';

Widget _row({Color? cardAccent}) {
  final row = PromptRow(
    icon: Icons.air_rounded,
    iconColor: Colors.pink,
    title: 'Breathing',
    subtitle: 'Slow down',
    pillLabel: 'Breathe',
    pillColor: Colors.pink,
    onTap: () {},
  );
  return MaterialApp(
    theme: ThemeData(extensions: [GlassTheme.dark()]),
    home: Scaffold(
      body: cardAccent == null
          ? row
          : PromptRowAccent(color: cardAccent, child: row),
    ),
  );
}

void main() {
  testWidgets('a row keeps its own pill color on its own', (tester) async {
    await tester.pumpWidget(_row());

    expect(
      tester.widget<TintedPill>(find.byType(TintedPill)).color,
      Colors.pink,
    );
  });

  testWidgets("inside a PromptRowAccent the pill takes the card's color", (
    tester,
  ) async {
    await tester.pumpWidget(_row(cardAccent: Colors.amber));

    expect(
      tester.widget<TintedPill>(find.byType(TintedPill)).color,
      Colors.amber,
    );
    final icon = tester.widget<Icon>(find.byIcon(Icons.air_rounded));
    expect(icon.color, Colors.pink);
  });
}
