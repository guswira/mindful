import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mindful/core/theme/glass_theme.dart';
import 'package:mindful/features/mindful/presentation/widgets/practice_frame.dart';
import 'package:mindful/l10n/generated/app_localizations.dart';

void main() {
  testWidgets('the middle starts it, then does the practice tap', (
    tester,
  ) async {
    var started = false;
    var taps = 0;
    var finished = false;
    Widget frame() => MaterialApp(
      theme: ThemeData(extensions: [GlassTheme.dark()]),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: PracticeFrame(
          started: started,
          onStart: () => started = true,
          onTap: () => taps++,
          onFinish: () => finished = true,
          child: const Center(child: Text('middle')),
        ),
      ),
    );

    await tester.pumpWidget(frame());
    await tester.pumpAndSettle();
    expect(find.text('Start'), findsOneWidget);
    await tester.tap(find.text('middle'));
    expect(started, isTrue);
    expect(taps, 0);

    await tester.pumpWidget(frame());
    await tester.pumpAndSettle();
    await tester.tap(find.text('middle'));
    expect(taps, 1);
    await tester.tap(find.text('Finish'));
    expect(finished, isTrue);
  });
}
