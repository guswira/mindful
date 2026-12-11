import 'dart:math';

/// How many bells a day the user can pick; 0 = off.
const List<int> bellCountChoices = [1, 3, 5];

/// The bell's daily window, local time.
const int bellStartHour = 9;
const int bellEndHour = 20;

/// Days scheduled ahead — reconciled on every app start.
const int bellDaysAhead = 7;

/// What a bell asks for. [checkIn] opens the inner-weather sheet; every
/// other prompt opens the pause screen.
enum BellPrompt { breaths, hear, shoulders, feet, beauty, checkIn }

/// One scheduled bell.
typedef Bell = ({DateTime at, BellPrompt prompt});

/// [count] bell times on [day] (its date only): the window split into
/// [count] equal slots and one random minute picked in each, so bells are
/// never bunched. Seeded by the date, so rescheduling never moves a bell.
List<Bell> bellsFor(DateTime day, int count) {
  if (count <= 0) {
    return const [];
  }
  final random = Random(day.year * 10000 + day.month * 100 + day.day);
  const windowMinutes = (bellEndHour - bellStartHour) * 60;
  final slotMinutes = windowMinutes ~/ count;
  return [
    for (var slot = 0; slot < count; slot++)
      (
        at: DateTime(
          day.year,
          day.month,
          day.day,
          bellStartHour,
          slot * slotMinutes + random.nextInt(slotMinutes),
        ),
        prompt:
            BellPrompt.values[(day.day + slot * 2) % BellPrompt.values.length],
      ),
  ];
}

/// Every bell from [now] (exclusive) through the next [bellDaysAhead] days.
List<Bell> upcomingBells(DateTime now, int count) => [
  for (var i = 0; i < bellDaysAhead; i++)
    for (final bell in bellsFor(
      DateTime(now.year, now.month, now.day + i),
      count,
    ))
      if (bell.at.isAfter(now)) bell,
];
