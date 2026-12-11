import 'package:flutter_test/flutter_test.dart';

import 'package:mindful/features/mindful/domain/inner_weather.dart';
import 'package:mindful/features/money/domain/entry_type.dart';
import 'package:mindful/features/money/domain/money_entry.dart';
import 'package:mindful/features/money/domain/spending_mood.dart';

MoneyEntry _entry(
  String id,
  double amount, {
  EntryType type = EntryType.spending,
}) => MoneyEntry(
  id: id,
  userId: 'u1',
  type: type,
  amount: amount,
  category: 'Food',
  date: DateTime(2026, 12, 1),
  createdAt: DateTime(2026, 12, 1),
  updatedAt: DateTime(2026, 12, 1),
);

SpendingMood _mood(String id, SpendingNeed? need, [InnerWeather? weather]) =>
    SpendingMood(
      entryId: id,
      userId: 'u1',
      need: need,
      weather: weather,
      updatedAt: DateTime.utc(2026, 12, 1),
    );

void main() {
  test('null when nothing is tagged', () {
    expect(mindfulSpending([_entry('a', 10)], const {}), isNull);
  });

  test('sums tagged spending per need, ignoring income', () {
    final result = mindfulSpending(
      [
        _entry('a', 10),
        _entry('b', 5),
        _entry('c', 7),
        _entry('i', 99, type: EntryType.income),
      ],
      {
        'a': _mood('a', SpendingNeed.need),
        'b': _mood('b', SpendingNeed.impulse),
        'c': _mood('c', SpendingNeed.impulse),
        'i': _mood('i', SpendingNeed.want),
      },
    );
    expect(result?.byNeed, {
      SpendingNeed.need: 10.0,
      SpendingNeed.impulse: 12.0,
    });
    expect(result?.impulseWeather, isNull);
  });

  test('names the weather of impulse buys once it repeats', () {
    final result = mindfulSpending(
      [_entry('a', 1), _entry('b', 1), _entry('c', 1)],
      {
        'a': _mood('a', SpendingNeed.impulse, InnerWeather.stormy),
        'b': _mood('b', SpendingNeed.impulse, InnerWeather.stormy),
        'c': _mood('c', SpendingNeed.impulse, InnerWeather.sunny),
      },
    );
    expect(result?.impulseWeather, InnerWeather.stormy);
  });

  test('json round-trips; an untagged mood is empty', () {
    final mood = _mood('a', SpendingNeed.want, InnerWeather.foggy);
    final back = SpendingMood.fromJson(mood.toJson());
    expect(back.need, SpendingNeed.want);
    expect(back.weather, InnerWeather.foggy);
    expect(_mood('x', null).isEmpty, isTrue);
  });
}
