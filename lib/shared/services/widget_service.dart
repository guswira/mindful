import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:home_widget/home_widget.dart';
import 'package:intl/intl.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../features/habits/data/habit_repository.dart';
import '../../features/habits/domain/habit.dart';
import '../../features/habits/domain/habit_log.dart';
import '../../features/journal/data/journal_repository.dart';
import '../../features/money/data/money_repository.dart';
import '../../features/money/domain/budget_type.dart';
import '../../core/l10n/l10n.dart';
import '../../core/platform/platform_features.dart';
import '../../features/tasks/data/task_repository.dart';

part 'widget_service.g.dart';

/// Native widget identifiers. See SPEC.md Home and Lock Screen Widgets.
class WidgetProviderNames {
  const WidgetProviderNames._();

  // `home_widget` resolves Android widgets by fully-qualified class name
  // only (no relative-package form), so this must stay in sync with
  // android/app/build.gradle.kts's applicationId and the `package`
  // declared in the widgets/ provider classes.
  static const String _androidPackage = 'com.guswira.mindful.widgets';
  static const String mediumAndroidQualified =
      '$_androidPackage.MindfulMediumWidget';
  static const String smallAndroidQualified =
      '$_androidPackage.MindfulSmallWidget';
  static const String monoAndroidQualified =
      '$_androidPackage.MindfulMonoWidget';
  static const String budgetAndroidQualified =
      '$_androidPackage.MindfulBudgetWidget';

  // iOS widgets are looked up by the `kind` given to their WidgetKit
  // `StaticConfiguration`/`AppIntentConfiguration`, not a class name — must
  // match ios/MindfulWidgets/*.swift.
  static const String iOSMediumWidget = 'MindfulMediumWidget';
  static const String iOSSmallWidget = 'MindfulSmallWidget';
  static const String iOSLockScreenWidget = 'MindfulLockScreenWidget';
  static const String iOSRoutineLockScreenWidget =
      'MindfulRoutineLockScreenWidget';

  /// Shared with the widget extension (both targets' entitlements). Without
  /// it every iOS `saveWidgetData` call fails.
  static const String iOSAppGroupId = 'group.com.guswira.mindful.widget';
}

/// Collects today's home/lock screen widget data and pushes it to the
/// native side via `home_widget`. See SPEC.md Home and Lock Screen
/// Widgets.
class WidgetService {
  WidgetService({
    required JournalRepository journalRepository,
    required HabitRepository habitRepository,
    required TaskRepository taskRepository,
    required MoneyRepository moneyRepository,
    DateTime Function() now = DateTime.now,
  }) : _journalRepository = journalRepository,
       _habitRepository = habitRepository,
       _taskRepository = taskRepository,
       _moneyRepository = moneyRepository,
       _now = now;

  final JournalRepository _journalRepository;
  final HabitRepository _habitRepository;
  final TaskRepository _taskRepository;
  final MoneyRepository _moneyRepository;
  final DateTime Function() _now;

  /// Recomputes today's widget data from the local cache and asks the
  /// native widgets to redraw. Called on app open and after any journal,
  /// habit, task, money entry or budget write — see SPEC.md.
  Future<void> updateWidgetData() async {
    // No home screen widgets off phones (home_widget is iOS/Android only).
    if (!isPhonePlatform) {
      return;
    }
    final today = _dateOnly(_now());

    final habits = _habitRepository.getTodayHabits();
    final logs = _habitRepository.getTodayLogs();
    final tasks = _taskRepository.getDueToday();
    final logsByHabitId = {for (final log in logs) log.habitId: log};

    final habitsDone = logs.length;
    final habitsTotal = habits.length;
    final tasksDone = tasks.where((task) => task.isCompleted).length;
    final tasksTotal = tasks.length;

    final habitsJson = jsonEncode([
      for (final habit in habits) _habitJson(habit, logsByHabitId[habit.id]),
    ]);
    final tasksJson = jsonEncode([
      for (final task in tasks)
        {'id': task.id, 'name': task.name, 'isCompleted': task.isCompleted},
    ]);

    await Future.wait([
      HomeWidget.saveWidgetData<String>('habits', habitsJson),
      HomeWidget.saveWidgetData<String>('tasks', tasksJson),
      HomeWidget.saveWidgetData<int>('habitsDone', habitsDone),
      HomeWidget.saveWidgetData<int>('habitsTotal', habitsTotal),
      // Lets the iOS lock screen widget tell yesterday's completion states
      // apart after midnight, before the app has refreshed them.
      HomeWidget.saveWidgetData<String>('habitsDate', widgetDateKey(today)),
      HomeWidget.saveWidgetData<int>('tasksDone', tasksDone),
      HomeWidget.saveWidgetData<int>('tasksTotal', tasksTotal),
      HomeWidget.saveWidgetData<int>('journalStreak', _journalStreak(today)),
      HomeWidget.saveWidgetData<String>(
        'date',
        DateFormat('EEEE, MMM d').format(_now()),
      ),
      HomeWidget.saveWidgetData<String>(
        'smallWidgetMode',
        await _getSmallWidgetMode(),
      ),
      ..._saveLabels(
        habitsDone: habitsDone,
        habitsTotal: habitsTotal,
        tasksDone: tasksDone,
        tasksTotal: tasksTotal,
      ),
      ...await _saveTodaySpending(today),
    ]);

    // Each platform's `home_widget` plugin errors if asked to update a
    // widget it doesn't recognize (an Android class name on iOS, or a
    // missing `ios` name on Android), so only the matching platform's
    // widgets are asked to redraw.
    if (isNativeAndroid) {
      await HomeWidget.updateWidget(
        qualifiedAndroidName: WidgetProviderNames.mediumAndroidQualified,
      );
      await HomeWidget.updateWidget(
        qualifiedAndroidName: WidgetProviderNames.smallAndroidQualified,
      );
      await HomeWidget.updateWidget(
        qualifiedAndroidName: WidgetProviderNames.monoAndroidQualified,
      );
      await HomeWidget.updateWidget(
        qualifiedAndroidName: WidgetProviderNames.budgetAndroidQualified,
      );
    } else if (isNativeIOS) {
      for (final kind in const [
        WidgetProviderNames.iOSMediumWidget,
        WidgetProviderNames.iOSSmallWidget,
        WidgetProviderNames.iOSLockScreenWidget,
        WidgetProviderNames.iOSRoutineLockScreenWidget,
      ]) {
        await HomeWidget.updateWidget(iOSName: kind);
      }
    }
  }

  /// Native widgets can't read the ARB files, so their copy is pushed in
  /// the app's current language — which may differ from the device's.
  /// Native code falls back to English if a label is missing.
  List<Future<bool?>> _saveLabels({
    required int habitsDone,
    required int habitsTotal,
    required int tasksDone,
    required int tasksTotal,
  }) {
    final l10n = currentL10n;
    return [
      for (final (key, value) in [
        ('labelTasks', l10n.widgetLabelTasks),
        ('labelHabits', l10n.widgetLabelHabits),
        ('labelShowMe', l10n.widgetLabelShowMe),
        ('labelChooseTasks', l10n.widgetChooseTasks),
        ('labelChooseHabits', l10n.widgetChooseHabits),
        ('labelHabitsCount', l10n.widgetDoneCount(habitsDone, habitsTotal)),
        ('labelTasksCount', l10n.widgetDoneCount(tasksDone, tasksTotal)),
        (
          'labelHabitsRemaining',
          l10n.widgetRemaining(habitsTotal - habitsDone),
        ),
        ('labelTasksRemaining', l10n.widgetRemaining(tasksTotal - tasksDone)),
        ('labelRoutineDone', l10n.widgetRoutineDone),
        ('labelRoutinesAllDone', l10n.widgetRoutinesAllDone),
        ('labelNoRoutines', l10n.widgetNoRoutines),
        ('labelDoneCountFormat', _doneCountTemplate(l10n.widgetDoneCount)),
        ('labelRemainingFormat', _remainingTemplate(l10n.widgetRemaining)),
      ])
        HomeWidget.saveWidgetData<String>(key, value),
    ];
  }

  /// The today's spending widget's data, already formatted (the native
  /// side can't format in the app locale): what was spent today (every own
  /// spending entry, bills included — like the Money tab's day total), and
  /// the share of the daily budget used when one is set (getRemaining, so a
  /// partner's shared spending counts and bills skip it). `spendingDate`
  /// lets it read 0 after midnight, before the app is opened again.
  Future<List<Future<bool?>>> _saveTodaySpending(DateTime today) async {
    final l10n = currentL10n;
    final currency = await _moneyRepository.getCurrency();
    final spent = _moneyRepository.getTotalSpending(
      range: BudgetType.daily.rangeEndingToday(_now()),
    );
    final daily = _moneyRepository.getBudgetSettings(BudgetType.daily);
    final hasDaily = daily != null && daily.amount > 0;
    final used = hasDaily
        ? ((daily.amount - _moneyRepository.getRemaining(BudgetType.daily)) /
                  daily.amount)
              .clamp(0.0, 1.0)
        : 0.0;
    return [
      HomeWidget.saveWidgetData<String>(
        'todaySpending',
        '$currency ${NumberFormat('#,##0').format(spent)}',
      ),
      HomeWidget.saveWidgetData<String>('spendingCurrency', currency),
      HomeWidget.saveWidgetData<String>('spendingDate', widgetDateKey(today)),
      HomeWidget.saveWidgetData<bool>('dailyBudgetSet', hasDaily),
      HomeWidget.saveWidgetData<int>('dailyUsedPercent', (used * 100).round()),
      HomeWidget.saveWidgetData<String>(
        'labelTodaySpending',
        l10n.widgetTodaySpending,
      ),
      HomeWidget.saveWidgetData<String>(
        'labelAddSpending',
        l10n.writeAddSpending,
      ),
    ];
  }

  // Stand-in numbers no real count reaches, swapped for tokens below.
  static const int _doneToken = 987654301;
  static const int _totalToken = 987654302;

  /// [message] with `{done}`/`{total}` in place of the numbers, so the iOS
  /// widgets can redraw counts that a lock screen tap has changed since.
  static String _doneCountTemplate(String Function(int, int) message) =>
      message(_doneToken, _totalToken)
          .replaceAll('$_doneToken', '{done}')
          .replaceAll('$_totalToken', '{total}');

  /// [message] with `{count}` in place of the number — see
  /// [_doneCountTemplate].
  static String _remainingTemplate(String Function(int) message) =>
      message(_doneToken).replaceAll('$_doneToken', '{count}');

  Map<String, dynamic> _habitJson(Habit habit, HabitLog? todayLog) => {
    'id': habit.id,
    'name': habit.name,
    'icon': habit.icon,
    'color': habit.color,
    'actions': [for (final action in habit.actions) action.label],
    'isCompleted': todayLog != null,
    'completedAction': todayLog?.completedActionId,
    // iOS widget intents only know actions by label (see `actions`).
    'completedActionLabel': _actionLabel(habit, todayLog?.completedActionId),
  };

  static String? _actionLabel(Habit habit, String? actionId) {
    for (final action in habit.actions) {
      if (action.id == actionId) {
        return action.label;
      }
    }
    return null;
  }

  /// The small widget's chosen list ('tasks' or 'habits'), defaulting to
  /// 'tasks' until the user picks one from its chooser.
  Future<String> _getSmallWidgetMode() async {
    final mode = await HomeWidget.getWidgetData<String>('smallWidgetMode');
    return mode == 'habits' ? 'habits' : 'tasks';
  }

  /// Saves the small widget's chosen list and immediately redraws it.
  Future<void> saveSmallWidgetMode(String mode) async {
    await HomeWidget.saveWidgetData<String>('smallWidgetMode', mode);
    await updateWidgetData();
  }

  /// Consecutive days up to and including [today] with at least one
  /// journal entry.
  int _journalStreak(DateTime today) {
    final entryDates = {
      for (final entry in _journalRepository.getAll()) _dateOnly(entry.date),
    };
    var streak = 0;
    var cursor = today;
    while (entryDates.contains(cursor)) {
      streak++;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return streak;
  }

  static DateTime _dateOnly(DateTime date) =>
      DateTime(date.year, date.month, date.day);
}

/// `yyyy-MM-dd` in ASCII digits whatever the app locale — the format the
/// iOS widget extension writes and compares.
String widgetDateKey(DateTime date) =>
    '${date.year.toString().padLeft(4, '0')}-'
    '${date.month.toString().padLeft(2, '0')}-'
    '${date.day.toString().padLeft(2, '0')}';

/// The app-wide [WidgetService], backed by the journal/habit/task/money
/// repositories.
@Riverpod(keepAlive: true)
Future<WidgetService> widgetService(Ref ref) async {
  final journalRepository = await ref.watch(journalRepositoryProvider.future);
  final habitRepository = await ref.watch(habitRepositoryProvider.future);
  final taskRepository = await ref.watch(taskRepositoryProvider.future);
  final moneyRepository = await ref.watch(moneyRepositoryProvider.future);
  return WidgetService(
    journalRepository: journalRepository,
    habitRepository: habitRepository,
    taskRepository: taskRepository,
    moneyRepository: moneyRepository,
  );
}

/// Refreshes the home/lock screen widgets, swallowing any failure (e.g. no
/// widget pinned yet) — the write that triggered this call should still
/// count as successful either way. Shared by every write path that must
/// keep the widgets current: [WidgetService.updateWidgetData] callers
/// listed in SPEC.md Home and Lock Screen Widgets.
///
/// Takes `() => ref.read(widgetServiceProvider.future)` rather than a
/// `Ref`/`WidgetRef` itself, so it works the same from a [Notifier] and
/// from a `ConsumerState`.
Future<void> refreshWidgetsBestEffort(
  Future<WidgetService> Function() readWidgetService,
) async {
  try {
    final widgetService = await readWidgetService();
    await widgetService.updateWidgetData();
  } catch (error) {
    // Best-effort — see doc comment.
    debugPrint('Widget refresh failed: $error');
  }
}
