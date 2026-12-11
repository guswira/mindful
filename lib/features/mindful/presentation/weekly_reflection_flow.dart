import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/theme/glass_theme.dart';
import '../../../shared/services/ai_activity.dart';
import '../../../shared/services/gemini_service.dart';
import '../../../shared/services/notification_service.dart';
import '../../../shared/widgets/glass_bottom_sheet.dart';
import '../../ai/domain/food_scan_exception.dart';
import '../../ai/presentation/food_scan_retry.dart';
import '../../exercise/data/breathing_session_repository.dart';
import '../../habits/data/habit_repository.dart';
import '../../journal/data/journal_repository.dart';
import '../data/mindful_repositories.dart';
import '../domain/daily_intention.dart';
import '../domain/weekly_reflection.dart';
import 'weekly_reflection_sheet.dart';

/// Whether a reflection is still running (maybe minutes into retries).
bool _inFlight = false;

/// Sends the last 7 days (journal, check-ins, words, routines, breathing —
/// [buildWeekSummary]) to Gemini only now, on the user's tap, and offers
/// the reflection the same non-blocking way as money advice: the AI
/// activity pill, progress notification 4004, retries per [runWithRetry],
/// a failure notification after a retry. Nothing is stored. See SPEC.md
/// Mindful moments, Weekly reflection.
Future<void> requestWeeklyReflection(BuildContext context) async {
  final messenger = ScaffoldMessenger.of(context);
  if (_inFlight) {
    messenger.showSnackBar(
      SnackBar(content: Text(context.l10n.reflectWeekInProgress)),
    );
    return;
  }
  _inFlight = true;
  try {
    await _run(
      container: ProviderScope.containerOf(context),
      navigator: Navigator.of(context, rootNavigator: true),
      messenger: messenger,
    );
  } finally {
    _inFlight = false;
  }
}

Future<String> _summary(ProviderContainer container, DateTime now) async {
  final journal = await container.read(journalRepositoryProvider.future);
  final checkins = await container.read(moodCheckinRepositoryProvider.future);
  final intentions = await container.read(
    dailyIntentionRepositoryProvider.future,
  );
  final habits = await container.read(habitRepositoryProvider.future);
  final breathing = await container.read(
    breathingSessionRepositoryProvider.future,
  );
  return buildWeekSummary(
    now: now,
    entries: journal.getAll(),
    checkins: checkins.getAll(),
    intentions: [
      for (var i = 0; i < 7; i++)
        ?intentions.get(dayKey(DateTime(now.year, now.month, now.day - i))),
    ],
    habits: habits.getHabits(),
    habitLogs: habits.getAllLogs(),
    sessions: breathing.getSessions(),
  );
}

Future<void> _run({
  required ProviderContainer container,
  required NavigatorState navigator,
  required ScaffoldMessengerState messenger,
}) async {
  final summary = await _summary(container, DateTime.now());
  if (summary.isEmpty) {
    messenger.showSnackBar(
      SnackBar(content: Text(currentL10n.reflectWeekEmpty)),
    );
    return;
  }
  if (!navigator.mounted) return;

  final activity = container.read(aiActivityProvider.notifier);
  final id = activity.start(AiActivityKind.weeklyReflection);
  final notifications = await container.read(
    notificationServiceProvider.future,
  );
  await notifications.showReflectionProgress(currentL10n.reflectWeekLoading);

  var retried = false;
  try {
    final reflection = await runWithRetry(
      attempt: () =>
          container.read(geminiServiceProvider).reflectOnWeek(summary),
      onRetry: (attemptNumber) async {
        retried = true;
        activity.retrying(id, attemptNumber, FoodScanRetryPolicy.maxAttempts);
        await notifications.showReflectionProgress(
          currentL10n.aiNotifRetryingBody(
            attemptNumber,
            FoodScanRetryPolicy.maxAttempts,
          ),
        );
      },
    );
    await notifications.cancelReflectionNotification();
    activity.ready(id, () => _show(navigator, reflection));
  } on FoodScanException catch (error) {
    final message = foodScanMessage(error);
    activity.finish(id);
    await notifications.cancelReflectionNotification();
    if (retried) {
      await notifications.showReflectionFailed(message);
    }
    final glass = navigator.mounted
        ? Theme.of(navigator.context).extension<GlassTheme>()
        : null;
    messenger.showSnackBar(
      SnackBar(content: Text(message), backgroundColor: glass?.moneySpending),
    );
  }
}

void _show(NavigatorState navigator, WeeklyReflection reflection) {
  if (!navigator.mounted) return;
  unawaited(
    showGlassBottomSheet<void>(
      context: navigator.context,
      builder: (_) => WeeklyReflectionSheet(reflection: reflection),
    ),
  );
}
