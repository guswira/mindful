import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mindful/core/theme/glass_theme.dart';
import 'package:mindful/features/mindful/presentation/mindful_bell_controller.dart';
import 'package:mindful/features/settings/data/journal_reminders_controller.dart';
import 'package:mindful/features/settings/presentation/settings_screen.dart';

class _FakeJournalReminders extends JournalReminders {
  _FakeJournalReminders(this._initial);

  JournalReminderState _initial;
  final morningCalls = <bool>[];
  final eveningCalls = <bool>[];

  @override
  Future<JournalReminderState> build() async => _initial;

  @override
  Future<void> setMorningEnabled(bool enabled) async {
    morningCalls.add(enabled);
    _initial = (morning: enabled, evening: _initial.evening);
    state = AsyncData(_initial);
  }

  @override
  Future<void> setEveningEnabled(bool enabled) async {
    eveningCalls.add(enabled);
    _initial = (morning: _initial.morning, evening: enabled);
    state = AsyncData(_initial);
  }
}

class _FakeMindfulBell extends MindfulBellController {
  final calls = <int>[];

  @override
  Future<int> build() async => 0;

  @override
  Future<void> select(int count) async {
    calls.add(count);
    state = AsyncData(count);
  }
}

void main() {
  late _FakeJournalReminders reminders;
  late _FakeMindfulBell bell;

  setUp(() {
    reminders = _FakeJournalReminders((morning: true, evening: false));
    bell = _FakeMindfulBell();
  });

  Widget buildScreen() => ProviderScope(
    overrides: [
      journalRemindersProvider.overrideWith(() => reminders),
      mindfulBellProvider.overrideWith(() => bell),
    ],
    child: MaterialApp(
      theme: ThemeData(extensions: [GlassTheme.dark()]),
      home: const SettingsScreen(),
    ),
  );

  testWidgets('shows and toggles the morning and evening reminder switches', (
    tester,
  ) async {
    await tester.pumpWidget(buildScreen());
    await tester.pumpAndSettle();

    final switches = tester
        .widgetList<SwitchListTile>(find.byType(SwitchListTile))
        .toList();
    // Morning, evening, mindful bell.
    expect(switches, hasLength(3));
    expect(switches[0].value, isTrue);
    expect(switches[1].value, isFalse);

    await tester.tap(find.byType(SwitchListTile).at(1));
    await tester.pumpAndSettle();

    expect(reminders.eveningCalls, [true]);
    expect(
      tester.widget<SwitchListTile>(find.byType(SwitchListTile).at(1)).value,
      isTrue,
    );
  });

  testWidgets('turning the mindful bell on starts at 3 a day, then picks', (
    tester,
  ) async {
    await tester.pumpWidget(buildScreen());
    await tester.pumpAndSettle();

    expect(find.text('A gentle pause a few times a day'), findsOneWidget);
    expect(find.byType(ChoiceChip), findsNothing);

    await tester.tap(find.text('Mindful bell'));
    await tester.pumpAndSettle();

    expect(bell.calls, [3]);
    expect(find.text('3× a day, between 9:00 and 20:00'), findsOneWidget);
    expect(find.byType(ChoiceChip), findsNWidgets(3));

    await tester.tap(find.text('5× a day'));
    await tester.pumpAndSettle();

    expect(bell.calls, [3, 5]);
  });
}
