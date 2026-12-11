import 'package:flutter_test/flutter_test.dart';

import 'package:mindful/features/money/domain/entry_type.dart';
import 'package:mindful/features/money/domain/money_entry.dart';
import 'package:mindful/features/money/domain/money_list_items.dart';
import 'package:mindful/shared/models/sync_status.dart';

MoneyEntry _entry(
  String id,
  DateTime date, {
  EntryType type = EntryType.spending,
  double amount = 10,
  DateTime? createdAt,
}) => MoneyEntry(
  id: id,
  userId: 'u1',
  type: type,
  amount: amount,
  category: 'Food',
  date: date,
  createdAt: createdAt ?? date,
  updatedAt: date,
  syncStatus: SyncStatus.synced,
);

void main() {
  group('buildMoneyListItems', () {
    test('empty in → empty out', () {
      expect(buildMoneyListItems(const [], const []), isEmpty);
    });

    test('merges both lists newest first, a header per day', () {
      final items = buildMoneyListItems(
        [
          _entry('old', DateTime(2026, 11, 1)),
          _entry(
            'a',
            DateTime(2026, 11, 3),
            createdAt: DateTime(2026, 11, 3, 9),
          ),
        ],
        [
          _entry(
            'b',
            DateTime(2026, 11, 3),
            createdAt: DateTime(2026, 11, 3, 18),
          ),
        ],
      );

      String describe(MoneyListItem item) => switch (item) {
        MoneyDayHeaderItem(:final day) => 'H${day.day}',
        MoneyEntryItem(:final entry, :final lastOfDay) =>
          '${entry.id}${lastOfDay ? '.' : ''}',
      };
      expect(items.map(describe), ['H3', 'b', 'a.', 'H1', 'old.']);
    });

    test('day header totals spending and income separately', () {
      final day = DateTime(2026, 11, 3);
      final items = buildMoneyListItems([
        _entry('a', day, amount: 23),
        _entry('b', DateTime(2026, 11, 3, 20), amount: 115),
        _entry('c', day, type: EntryType.income, amount: 50),
      ], const []);

      final header = items.first as MoneyDayHeaderItem;
      expect(header.day, day);
      expect(header.spent, 138);
      expect(header.earned, 50);
      expect(items.whereType<MoneyDayHeaderItem>(), hasLength(1));
    });
  });
}
