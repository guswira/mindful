import 'package:flutter/material.dart' show DateTimeRange;
import 'package:flutter_test/flutter_test.dart';

import 'package:mindful/features/money/domain/budget_settings.dart';
import 'package:mindful/features/money/domain/budget_type.dart';
import 'package:mindful/features/money/domain/entry_type.dart';
import 'package:mindful/features/money/domain/entry_visibility.dart';
import 'package:mindful/features/money/domain/money_entry.dart';
import 'package:mindful/features/money/presentation/money_advice_summary.dart';
import 'package:mindful/shared/models/sync_status.dart';

MoneyEntry _entry(
  String id,
  EntryType type,
  double amount,
  String category,
  DateTime date, {
  String? note,
  String userId = 'u1',
  BudgetType? budgetPeriod,
  EntryVisibility visibility = EntryVisibility.private,
}) => MoneyEntry(
  id: id,
  userId: userId,
  budgetPeriod: budgetPeriod,
  visibility: visibility,
  type: type,
  amount: amount,
  category: category,
  note: note,
  date: date,
  createdAt: date,
  updatedAt: date,
  syncStatus: SyncStatus.synced,
);

void main() {
  final entries = [
    _entry('1', EntryType.spending, 30, 'Food', DateTime(2026, 9, 2)),
    _entry(
      '2',
      EntryType.spending,
      50,
      'Transport',
      DateTime(2026, 9, 1),
      note: 'Taxi',
    ),
    _entry('3', EntryType.income, 1000, 'Salary', DateTime(2026, 8, 31)),
    _entry('4', EntryType.spending, 25, 'Food', DateTime(2026, 8, 30)),
  ];

  test('includes totals, per-category, per-month and recent entries', () {
    final summary = buildMoneyAdviceSummary(entries, 'USD');

    expect(summary, contains('Currency: USD'));
    expect(summary, contains('Total spending: 105.00'));
    expect(summary, contains('Total income: 1000.00'));
    expect(summary, contains('- Food: 55.00'));
    expect(summary, contains('- Salary: 1000.00'));
    expect(summary, contains('- 2026-08: 25.00 / 1000.00'));
    expect(summary, contains('- 2026-09: 80.00 / 0.00'));
    expect(
      summary,
      contains(
        '- 2026-09-01, spending, Transport, 50.00, everyday, note: Taxi',
      ),
    );
    expect(summary, isNot(contains('Linked partner')));
    expect(summary, isNot(contains('Budgets')));
  });

  test('names the period it covers', () {
    expect(
      buildMoneyAdviceSummary(entries, 'USD'),
      contains('Period: all time'),
    );
    expect(
      buildMoneyAdviceSummary(
        entries,
        'USD',
        range: DateTimeRange(
          start: DateTime(2026, 9, 1),
          end: DateTime(2026, 9, 2),
        ),
      ),
      contains('Period: 2026-09-01 to 2026-09-02'),
    );
  });

  test('sorts spending categories by amount, largest first', () {
    final summary = buildMoneyAdviceSummary(entries, 'USD');

    expect(
      summary.indexOf('- Food: 55.00'),
      lessThan(summary.indexOf('- Transport: 50.00')),
    );
  });

  test('caps individual entries at moneyAdviceMaxEntries', () {
    final many = [
      for (var i = 0; i < moneyAdviceMaxEntries + 10; i++)
        _entry('$i', EntryType.spending, 1, 'Food', DateTime(2026, 9, 1)),
    ];

    final summary = buildMoneyAdviceSummary(many, 'USD');

    expect(
      RegExp('spending, Food').allMatches(summary).length,
      moneyAdviceMaxEntries,
    );
    expect(
      summary,
      contains('Total spending: ${moneyAdviceMaxEntries + 10}.00'),
    );
  });

  test('splits spending by spending type and tags bills', () {
    final summary = buildMoneyAdviceSummary([
      ...entries,
      _entry(
        '5',
        EntryType.spending,
        800,
        'Bills',
        DateTime(2026, 9, 3),
        budgetPeriod: BudgetType.monthly,
      ),
    ], 'USD');

    expect(summary, contains('- everyday: 105.00'));
    expect(summary, contains('- monthly bill: 800.00'));
    expect(
      summary,
      contains('- 2026-09-03, spending, Bills, 800.00, monthly bill'),
    );
  });

  group('while linked', () {
    final mine = [
      _entry(
        '1',
        EntryType.spending,
        30,
        'Food',
        DateTime(2026, 9, 2),
        visibility: EntryVisibility.shared,
      ),
      _entry('2', EntryType.spending, 50, 'Transport', DateTime(2026, 9, 1)),
    ];
    final partner = [
      _entry(
        'p1',
        EntryType.spending,
        40,
        'Food',
        DateTime(2026, 9, 3),
        userId: 'u2',
        visibility: EntryVisibility.shared,
      ),
    ];

    test('adds shared / private / partner totals and partner rows', () {
      final summary = buildMoneyAdviceSummary(
        mine,
        'USD',
        partnerEntries: partner,
      );

      expect(
        summary,
        contains('Your spending shared with your partner: 30.00'),
      );
      expect(summary, contains('Your private spending: 50.00'));
      expect(summary, contains("Partner's shared spending: 40.00"));
      expect(
        summary,
        contains('Together (your spending + partner\'s shared): 120.00'),
      );
      expect(
        summary,
        contains('- 2026-09-03, spending, Food, 40.00, everyday, partner'),
      );
      expect(
        summary,
        contains('- 2026-09-02, spending, Food, 30.00, everyday, yours shared'),
      );
      expect(summary, contains('Total spending: 80.00'));
    });

    test('budgets count the partner\'s shared spending, bills by type', () {
      final summary = buildMoneyAdviceSummary(
        [
          ...mine,
          _entry(
            '3',
            EntryType.spending,
            500,
            'Bills',
            DateTime(2026, 9, 1),
            budgetPeriod: BudgetType.monthly,
          ),
        ],
        'USD',
        partnerEntries: partner,
        budgets: [
          for (final (type, amount) in [
            (BudgetType.daily, 20.0),
            (BudgetType.monthly, 1000.0),
          ])
            BudgetSettings(
              id: type.name,
              userId: 'u1',
              budgetType: type,
              amount: amount,
              currency: 'USD',
              updatedAt: DateTime(2026, 9),
            ),
        ],
      );

      expect(summary, contains('- daily: 20.00 / 120.00'));
      expect(summary, contains('- monthly: 1000.00 / 620.00'));
    });
  });
}
