import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mindful/core/theme/glass_theme.dart';
import 'package:mindful/features/exercise/domain/exercise_stats.dart';
import 'package:mindful/features/exercise/presentation/widgets/exercise_stats_row.dart';
import 'package:mindful/l10n/generated/app_localizations.dart';

Widget _row(ExerciseStats stats) => MaterialApp(
  theme: ThemeData(extensions: [GlassTheme.dark()]),
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: Scaffold(body: ExerciseStatsRow(stats: stats)),
);

void main() {
  testWidgets('a broken streak reads "Fresh start", never 0', (tester) async {
    await tester.pumpWidget(_row(ExerciseStats.empty));
    await tester.pumpAndSettle();

    expect(find.text('Fresh start'), findsOneWidget);
    // Only the session count is 0.
    expect(find.text('0'), findsOneWidget);
  });

  testWidgets('a running streak shows its day count', (tester) async {
    await tester.pumpWidget(
      _row(
        const ExerciseStats(
          totalSessions: 3,
          totalTime: Duration(minutes: 5),
          currentStreak: 3,
          byDay: {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Fresh start'), findsNothing);
    expect(find.text('3'), findsNWidgets(2));
  });
}
