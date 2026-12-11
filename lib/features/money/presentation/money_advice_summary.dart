import 'package:flutter/material.dart' show DateTimeRange;

import '../domain/budget_settings.dart';
import '../domain/budget_type.dart';
import '../domain/entry_type.dart';
import '../domain/entry_visibility.dart';
import '../domain/money_entry.dart';

/// How many individual entries go into the prompt, newest first — the
/// per-category and per-month totals above them always cover everything,
/// so capping this only trims detail, and keeps a long history from
/// blowing up the prompt (a longer prompt is a slower reply).
const int moneyAdviceMaxEntries = 60;

/// Plain-text summary of the money [entries] for Gemini's advice prompt:
/// the period they cover ([range], null = all time), totals, spending and
/// income per category, spending per spending type (everyday vs bills),
/// per-month totals, then the most recent individual entries.
///
/// [partnerEntries] is the linked partner's shared spending in the same
/// range — null when not linked, which leaves every partner line out.
/// [budgets] are the budgets that are set (amount > 0), each with what
/// counts toward it in the period — the user's spending plus the partner's
/// shared, by the spending type rule ([spendingTowardBudget]), so the
/// numbers match the app's gauges.
///
/// Categories stay in their stored English names (they're data, not copy);
/// the localized prompt tells Gemini which language to answer in. Numbers
/// and dates are fixed-format rather than following the app locale, so
/// Gemini always reads the same unambiguous shape. The partner is only
/// ever "partner" — their name and email never leave the app.
String buildMoneyAdviceSummary(
  List<MoneyEntry> entries,
  String currency, {
  DateTimeRange? range,
  List<MoneyEntry>? partnerEntries,
  List<BudgetSettings> budgets = const [],
}) {
  final linked = partnerEntries != null;
  final partnerSpending = [
    for (final entry in partnerEntries ?? const <MoneyEntry>[])
      if (entry.type == EntryType.spending) entry,
  ];
  final spendingByCategory = <String, double>{};
  final incomeByCategory = <String, double>{};
  final spendingByType = <BudgetType, double>{};
  final byMonth = <String, (double, double)>{};
  var totalSpending = 0.0;
  var totalIncome = 0.0;
  var sharedSpending = 0.0;
  for (final entry in entries) {
    final key = _month(entry.date);
    final (spent, earned) = byMonth[key] ?? (0.0, 0.0);
    switch (entry.type) {
      case EntryType.spending:
        totalSpending += entry.amount;
        _add(spendingByCategory, entry.category, entry.amount);
        _add(spendingByType, _spendingType(entry), entry.amount);
        if (entry.visibility == EntryVisibility.shared) {
          sharedSpending += entry.amount;
        }
        byMonth[key] = (spent + entry.amount, earned);
      case EntryType.income:
        totalIncome += entry.amount;
        _add(incomeByCategory, entry.category, entry.amount);
        byMonth[key] = (spent, earned + entry.amount);
    }
  }
  final partnerByCategory = <String, double>{};
  var partnerTotal = 0.0;
  for (final entry in partnerSpending) {
    partnerTotal += entry.amount;
    _add(partnerByCategory, entry.category, entry.amount);
  }

  final months = byMonth.keys.toList()..sort();
  final recent = [...entries, ...partnerSpending]
    ..sort((a, b) => b.date.compareTo(a.date));
  final mine = entries.toSet();
  final towardBudgets = [...entries, ...partnerSpending];

  return [
    'Period: ${range == null ? 'all time' : '${_day(range.start)} to ${_day(range.end)}'}',
    if (range != null) 'Days in period: ${_days(range)}',
    'Currency: $currency',
    'Total spending: ${_amount(totalSpending)}',
    'Total income: ${_amount(totalIncome)}',
    '',
    'Spending by category:',
    _sortedTotals(spendingByCategory),
    '',
    'Income by category:',
    _sortedTotals(incomeByCategory),
    '',
    'Spending by spending type (a bill only counts toward budgets at least '
        'as long as it — a monthly bill skips the daily and weekly budgets):',
    for (final type in BudgetType.values)
      if (spendingByType[type] case final amount?)
        '- ${_spendingTypeLabel(type)}: ${_amount(amount)}',
    if (linked) ...[
      '',
      'Linked partner: yes. Shared spending shows to the partner and counts '
          'toward both people\'s budgets; private spending stays with its '
          'owner. Income is never shared.',
      'Your spending shared with your partner: ${_amount(sharedSpending)}',
      'Your private spending: ${_amount(totalSpending - sharedSpending)}',
      'Partner\'s shared spending: ${_amount(partnerTotal)}',
      'Together (your spending + partner\'s shared): '
          '${_amount(totalSpending + partnerTotal)}',
      if (partnerByCategory.isNotEmpty) ...[
        'Partner\'s shared spending by category:',
        _sortedTotals(partnerByCategory),
      ],
    ],
    if (budgets.isNotEmpty) ...[
      '',
      'Budgets (amount per budget period / spending counted toward it in '
          'this whole period${linked ? ', partner\'s shared included' : ''}):',
      for (final budget in budgets)
        '- ${budget.budgetType.name}: ${_amount(budget.amount)} / '
            '${_amount(spendingTowardBudget(towardBudgets, budget.budgetType))}',
    ],
    '',
    'Per month (spending / income):',
    for (final key in months)
      '- $key: ${_amount(byMonth[key]?.$1 ?? 0)} / '
          '${_amount(byMonth[key]?.$2 ?? 0)}',
    '',
    'Most recent entries (date, type, category, amount, then spending type'
        '${linked ? ', whose (yours shared / yours private / partner)' : ''}'
        ', note):',
    for (final entry in recent.take(moneyAdviceMaxEntries))
      _entryLine(entry, linked: linked, mine: mine.contains(entry)),
  ].join('\n');
}

String _entryLine(
  MoneyEntry entry, {
  required bool linked,
  required bool mine,
}) {
  final spending = entry.type == EntryType.spending;
  final whose = !mine
      ? 'partner'
      : entry.visibility == EntryVisibility.shared
      ? 'yours shared'
      : 'yours private';
  return [
    '- ${_day(entry.date)}',
    entry.type.name,
    entry.category,
    _amount(entry.amount),
    if (spending) _spendingTypeLabel(_spendingType(entry)),
    if (linked && spending) whose,
    if (entry.note case final note? when note.isNotEmpty) 'note: $note',
  ].join(', ');
}

/// Everyday spending has no [MoneyEntry.budgetPeriod]; it counts toward
/// every budget, like a daily one.
BudgetType _spendingType(MoneyEntry entry) =>
    entry.budgetPeriod ?? BudgetType.daily;

String _spendingTypeLabel(BudgetType type) => switch (type) {
  BudgetType.daily => 'everyday',
  BudgetType.weekly => 'weekly bill',
  BudgetType.monthly => 'monthly bill',
  BudgetType.yearly => 'yearly bill',
};

void _add<K>(Map<K, double> totals, K key, double amount) =>
    totals.update(key, (value) => value + amount, ifAbsent: () => amount);

String _sortedTotals(Map<String, double> totals) {
  final sorted = totals.entries.toList()
    ..sort((a, b) => b.value.compareTo(a.value));
  return [for (final e in sorted) '- ${e.key}: ${_amount(e.value)}'].join('\n');
}

/// Calendar days in [range], both ends included — counted on UTC dates so
/// a DST change or a time-of-day end can't shift it.
int _days(DateTimeRange range) {
  DateTime date(DateTime d) => DateTime.utc(d.year, d.month, d.day);
  return date(range.end).difference(date(range.start)).inDays + 1;
}

String _amount(double value) => value.toStringAsFixed(2);

String _month(DateTime date) =>
    '${date.year}-${date.month.toString().padLeft(2, '0')}';

String _day(DateTime date) =>
    '${_month(date)}-${date.day.toString().padLeft(2, '0')}';
