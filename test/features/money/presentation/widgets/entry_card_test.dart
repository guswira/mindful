import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mindful/core/theme/glass_theme.dart';
import 'package:mindful/features/money/domain/entry_type.dart';
import 'package:mindful/features/money/domain/entry_visibility.dart';
import 'package:mindful/features/money/domain/money_entry.dart';
import 'package:mindful/features/money/presentation/widgets/entry_card.dart';
import 'package:mindful/l10n/generated/app_localizations.dart';
import 'package:mindful/shared/models/sync_status.dart';

MoneyEntry _entry({
  String? note,
  EntryVisibility visibility = EntryVisibility.private,
}) => MoneyEntry(
  id: 'm1',
  userId: 'u1',
  type: EntryType.spending,
  amount: 12,
  category: 'Food',
  note: note,
  visibility: visibility,
  date: DateTime(2026, 11, 2),
  createdAt: DateTime(2026, 11, 2),
  updatedAt: DateTime(2026, 11, 2),
  syncStatus: SyncStatus.synced,
);

Widget _app(MoneyEntry entry, {bool partnerLinked = false}) => MaterialApp(
  theme: ThemeData(extensions: [GlassTheme.dark()]),
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: Scaffold(
    body: EntryCard(entry: entry, partnerLinked: partnerLinked),
  ),
);

/// The font weight of the Text showing [text].
FontWeight? _weightOf(WidgetTester tester, String text) =>
    tester.widget<Text>(find.text(text)).style?.fontWeight;

void main() {
  testWidgets('a note leads, with the category under it', (tester) async {
    await tester.pumpWidget(_app(_entry(note: 'Lunch with Ayu')));

    expect(_weightOf(tester, 'Lunch with Ayu'), FontWeight.bold);
    expect(find.text('Food'), findsOneWidget);
    expect(_weightOf(tester, 'Food'), isNot(FontWeight.bold));
  });

  testWidgets('without a note the category leads alone', (tester) async {
    await tester.pumpWidget(_app(_entry(note: '  ')));

    expect(_weightOf(tester, 'Food'), FontWeight.bold);
  });

  testWidgets('no date on the row — the day header above already says it', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        _entry(note: 'Lunch', visibility: EntryVisibility.shared),
        partnerLinked: true,
      ),
    );

    expect(find.text('Food · Shared'), findsOneWidget);
    expect(find.textContaining('Nov 2'), findsNothing);
  });
}
