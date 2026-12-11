import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:mocktail/mocktail.dart';

import 'package:mindful/core/theme/glass_theme.dart';
import 'package:mindful/features/money/data/money_repository.dart';
import 'package:mindful/features/money/domain/budget_settings.dart';
import 'package:mindful/features/money/domain/budget_type.dart';
import 'package:mindful/features/money/domain/entry_type.dart';
import 'package:mindful/features/money/domain/money_entry.dart';
import 'package:mindful/features/money/presentation/money_tab.dart';
import 'package:mindful/features/money/presentation/widgets/entry_card.dart';
import 'package:mindful/shared/models/sync_status.dart';

class _MockBox extends Mock implements Box<dynamic> {}

void main() {
  late _MockBox entriesBox;
  late _MockBox settingsBox;

  setUp(() {
    entriesBox = _MockBox();
    settingsBox = _MockBox();
    when(() => entriesBox.values).thenReturn(const <dynamic>[]);
    when(() => settingsBox.get('settings_monthly')).thenReturn(null);
    when(() => settingsBox.get('settings_daily')).thenReturn(null);
  });

  Widget buildTab() => ProviderScope(
    overrides: [
      moneyRepositoryProvider.overrideWith(
        (ref) async =>
            MoneyRepository(entriesBox: entriesBox, settingsBox: settingsBox),
      ),
    ],
    child: MaterialApp(
      theme: ThemeData(extensions: [GlassTheme.dark()]),
      home: const MoneyTab(),
    ),
  );

  /// Pumps the tab in a [size] window — a phone in portrait (one column)
  /// unless a test asks for a wide one.
  Future<void> pumpTab(
    WidgetTester tester, {
    Size size = const Size(390, 844),
  }) async {
    tester.view.physicalSize = size * tester.view.devicePixelRatio;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(buildTab());
  }

  testWidgets('no budget or entries yet shows both intros', (tester) async {
    await pumpTab(tester);
    await tester.pumpAndSettle();

    expect(find.text('Set a budget'), findsOneWidget);
    expect(find.text('Set budget'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Record your spending'), 200);
    expect(find.text('Record spending'), findsOneWidget);
    // Nothing to filter yet, so the period pills stay hidden.
    expect(find.text('This Week'), findsNothing);
  });

  testWidgets(
    'only a monthly budget set shows it plus a link to set the rest',
    (tester) async {
      final settings = BudgetSettings(
        id: 'b1',
        userId: 'u1',
        budgetType: BudgetType.monthly,
        amount: 1000,
        currency: 'USD',
        updatedAt: DateTime(2026, 1, 1),
      );
      when(
        () => settingsBox.get('settings_monthly'),
      ).thenReturn(settings.toJson());

      await pumpTab(tester);
      await tester.pumpAndSettle();

      expect(find.text('Monthly'), findsOneWidget);
      expect(find.text('Daily · Weekly · Yearly'), findsOneWidget);
      // One gear for the whole card, not one per budget.
      expect(find.byIcon(Icons.settings_outlined), findsOneWidget);
    },
  );

  testWidgets('both budgets set shows two gauge cards', (tester) async {
    final monthly = BudgetSettings(
      id: 'b1',
      userId: 'u1',
      budgetType: BudgetType.monthly,
      amount: 1000,
      currency: 'USD',
      updatedAt: DateTime(2026, 1, 1),
    );
    final daily = BudgetSettings(
      id: 'b2',
      userId: 'u1',
      budgetType: BudgetType.daily,
      amount: 50,
      currency: 'USD',
      updatedAt: DateTime(2026, 1, 1),
    );
    when(
      () => settingsBox.get('settings_monthly'),
    ).thenReturn(monthly.toJson());
    when(() => settingsBox.get('settings_daily')).thenReturn(daily.toJson());

    await pumpTab(tester);
    await tester.pumpAndSettle();

    expect(find.text('Monthly'), findsOneWidget);
    expect(find.text('Daily'), findsOneWidget);
    expect(find.textContaining('of USD 1,000'), findsOneWidget);
    expect(find.textContaining('of USD 50'), findsOneWidget);
    expect(find.byIcon(Icons.settings_outlined), findsOneWidget);
  });

  testWidgets('a yearly budget gets its own gauge', (tester) async {
    final yearly = BudgetSettings(
      id: 'b3',
      userId: 'u1',
      budgetType: BudgetType.yearly,
      amount: 12000,
      currency: 'USD',
      updatedAt: DateTime(2026, 1, 1),
    );
    when(() => settingsBox.get('settings_yearly')).thenReturn(yearly.toJson());

    await pumpTab(tester);
    await tester.pumpAndSettle();

    expect(find.text('Yearly'), findsOneWidget);
    expect(find.textContaining('of USD 12,000'), findsOneWidget);
    expect(find.text('Daily · Weekly · Monthly'), findsOneWidget);
  });

  testWidgets('more than two budgets collapse behind "Show more"', (
    tester,
  ) async {
    BudgetSettings budget(BudgetType type, double amount) => BudgetSettings(
      id: type.name,
      userId: 'u1',
      budgetType: type,
      amount: amount,
      currency: 'USD',
      updatedAt: DateTime(2026, 1, 1),
    );
    for (final (type, amount) in [
      (BudgetType.daily, 50.0),
      (BudgetType.weekly, 300.0),
      (BudgetType.monthly, 1000.0),
      (BudgetType.yearly, 12000.0),
    ]) {
      when(
        () => settingsBox.get('settings_${type.name}'),
      ).thenReturn(budget(type, amount).toJson());
    }

    await pumpTab(tester);
    await tester.pumpAndSettle();

    expect(find.text('Daily'), findsOneWidget);
    expect(find.text('Weekly'), findsOneWidget);
    expect(find.text('Monthly'), findsNothing);
    expect(find.text('Yearly'), findsNothing);

    await tester.tap(find.text('Show 2 more'));
    await tester.pumpAndSettle();
    expect(find.text('Monthly'), findsOneWidget);
    expect(find.text('Yearly'), findsOneWidget);

    await tester.tap(find.text('Show less'));
    await tester.pumpAndSettle();
    expect(find.text('Yearly'), findsNothing);
  });

  testWidgets('each day header shows what was spent and earned that day', (
    tester,
  ) async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    MoneyEntry entry(String id, EntryType type, double amount) => MoneyEntry(
      id: id,
      userId: 'u1',
      type: type,
      amount: amount,
      category: type == EntryType.spending ? 'Food' : 'Salary',
      date: today,
      createdAt: today,
      updatedAt: today,
      syncStatus: SyncStatus.synced,
    );
    when(() => entriesBox.values).thenReturn([
      entry('a', EntryType.spending, 23).toJson(),
      entry('b', EntryType.spending, 115).toJson(),
      entry('c', EntryType.income, 50).toJson(),
    ]);

    await pumpTab(tester);
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('-138'), 200);

    expect(find.text('-138'), findsOneWidget);
    // The day's income total matches its one entry's amount.
    expect(find.text('+50'), findsNWidgets(2));
    // The day's spending total lines up with the entry amounts under it.
    expect(
      tester.getTopRight(find.text('-138')).dx,
      tester.getTopRight(find.text('-115')).dx,
    );
  });

  testWidgets('builds only the entry cards on screen', (tester) async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    when(() => entriesBox.values).thenReturn([
      for (var i = 0; i < 200; i++)
        MoneyEntry(
          id: 'e$i',
          userId: 'u1',
          type: EntryType.spending,
          amount: 1,
          category: 'Food',
          date: today,
          createdAt: today.add(Duration(seconds: i)),
          updatedAt: today,
          syncStatus: SyncStatus.synced,
        ).toJson(),
    ]);

    await pumpTab(tester);
    await tester.pumpAndSettle();

    expect(find.byType(EntryCard, skipOffstage: false), findsWidgets);
    expect(
      find.byType(EntryCard, skipOffstage: false).evaluate().length,
      lessThan(200),
    );
  });

  testWidgets('loading never flashes a spinner or the budget intro', (
    tester,
  ) async {
    final today = DateUtils.dateOnly(DateTime.now());
    final settings = BudgetSettings(
      id: 'b1',
      userId: 'u1',
      budgetType: BudgetType.monthly,
      amount: 1000,
      currency: 'USD',
      updatedAt: DateTime(2026, 1, 1),
    );
    when(
      () => settingsBox.get('settings_monthly'),
    ).thenReturn(settings.toJson());
    when(() => entriesBox.values).thenReturn([
      MoneyEntry(
        id: 'a',
        userId: 'u1',
        type: EntryType.spending,
        amount: 23,
        category: 'Food',
        date: today,
        createdAt: today,
        updatedAt: today,
        syncStatus: SyncStatus.synced,
      ).toJson(),
    ]);

    await pumpTab(tester);
    // First frame, before the cache has answered.
    expect(find.text('Set a budget'), findsNothing);
    expect(find.byType(CircularProgressIndicator), findsNothing);
    await tester.pumpAndSettle();
    expect(find.text('Monthly'), findsOneWidget);

    // A new period's entries load while the current rows stay up.
    await tester.scrollUntilVisible(find.text('All'), 200);
    await tester.tap(find.text('All'));
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.byType(EntryCard), findsOneWidget);
    await tester.pumpAndSettle();
    expect(find.byType(EntryCard), findsOneWidget);
  });

  testWidgets('a wide window shows every budget, with the entries beside', (
    tester,
  ) async {
    for (final type in BudgetType.values) {
      when(() => settingsBox.get('settings_${type.name}')).thenReturn(
        BudgetSettings(
          id: type.name,
          userId: 'u1',
          budgetType: type,
          amount: 100,
          currency: 'USD',
          updatedAt: DateTime(2026, 1, 1),
        ).toJson(),
      );
    }

    await pumpTab(tester, size: const Size(1280, 800));
    await tester.pumpAndSettle();

    for (final label in ['Daily', 'Weekly', 'Monthly', 'Yearly']) {
      expect(find.text(label), findsOneWidget);
    }
    expect(find.text('Show 2 more'), findsNothing);
    // Budgets on the left, the entries column (its intro here) right.
    final budget = tester.getTopLeft(find.text('Daily'));
    final entries = tester.getTopLeft(find.text('Record your spending'));
    expect(entries.dx, greaterThan(budget.dx + 300));
  });
}
