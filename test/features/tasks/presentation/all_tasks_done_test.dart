import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mindful/core/theme/glass_theme.dart';
import 'package:mindful/features/tasks/presentation/all_tasks_done.dart';
import 'package:mindful/l10n/generated/app_localizations.dart';

void main() {
  testWidgets('keeps the Todo header and a way to add the next task', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: ThemeData(extensions: [GlassTheme.dark()]),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const Scaffold(body: AllTasksDone()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Todo'), findsOneWidget);
    expect(find.textContaining('All caught up'), findsOneWidget);
    expect(find.text('Add task'), findsOneWidget);
  });
}
