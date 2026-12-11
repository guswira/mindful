import 'entry_type.dart';
import 'money_entry.dart';

/// One row of the Money tab's flat entry list — a day header or an entry.
/// Flat so the list can build lazily (SliverList.builder), one row at a
/// time.
sealed class MoneyListItem {
  const MoneyListItem();
}

/// A day's header, with what was spent and earned that day — every entry,
/// bills included.
final class MoneyDayHeaderItem extends MoneyListItem {
  const MoneyDayHeaderItem({
    required this.day,
    required this.spent,
    required this.earned,
  });

  /// The calendar day (midnight, local).
  final DateTime day;
  final double spent;
  final double earned;
}

/// One entry under its day's header.
final class MoneyEntryItem extends MoneyListItem {
  const MoneyEntryItem({required this.entry, required this.lastOfDay});

  final MoneyEntry entry;

  /// Whether it closes its day's group — it gets the extra gap below.
  final bool lastOfDay;
}

/// Merges [mine] and [theirs], sorts newest first (by date, then by when
/// it was recorded) and flattens them into day headers followed by that
/// day's entries.
List<MoneyListItem> buildMoneyListItems(
  List<MoneyEntry> mine,
  List<MoneyEntry> theirs,
) {
  final sorted = [...mine, ...theirs]..sort(_newestFirst);
  final items = <MoneyListItem>[];
  var start = 0;
  while (start < sorted.length) {
    final day = _dayOf(sorted[start].date);
    var end = start;
    var spent = 0.0;
    var earned = 0.0;
    while (end < sorted.length && _dayOf(sorted[end].date) == day) {
      final entry = sorted[end];
      switch (entry.type) {
        case EntryType.spending:
          spent += entry.amount;
        case EntryType.income:
          earned += entry.amount;
      }
      end++;
    }
    items.add(MoneyDayHeaderItem(day: day, spent: spent, earned: earned));
    for (var i = start; i < end; i++) {
      items.add(MoneyEntryItem(entry: sorted[i], lastOfDay: i == end - 1));
    }
    start = end;
  }
  return items;
}

DateTime _dayOf(DateTime date) => DateTime(date.year, date.month, date.day);

int _newestFirst(MoneyEntry a, MoneyEntry b) {
  final byDate = b.date.compareTo(a.date);
  return byDate != 0 ? byDate : b.createdAt.compareTo(a.createdAt);
}
