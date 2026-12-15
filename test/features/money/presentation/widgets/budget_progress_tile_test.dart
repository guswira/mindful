import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mindful/core/theme/glass_theme.dart';
import 'package:mindful/features/money/domain/budget_settings.dart';
import 'package:mindful/features/money/presentation/widgets/budget_progress_tile.dart';
import 'package:mindful/l10n/generated/app_localizations.dart';

Widget _tile(double remaining) => MaterialApp(
  theme: ThemeData(extensions: [GlassTheme.dark()]),
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: Scaffold(
    body: BudgetProgressTile(
      label: 'Daily',
      settings: BudgetSettings(
        id: 'b1',
        userId: 'u1',
        updatedAt: DateTime(2026),
        amount: 100000,
      ),
      remaining: remaining,
      showTotal: true,
    ),
  ),
);

void main() {
  testWidgets('an untouched budget says so instead of repeating the amount', (
    tester,
  ) async {
    await tester.pumpWidget(_tile(100000));
    await tester.pumpAndSettle();

    expect(find.text('Nothing spent yet'), findsOneWidget);
    expect(find.text('of IDR 100,000'), findsNothing);
  });

  testWidgets('a used budget shows its total', (tester) async {
    await tester.pumpWidget(_tile(40000));
    await tester.pumpAndSettle();

    expect(find.text('of IDR 100,000'), findsOneWidget);
  });
}
