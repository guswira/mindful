import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/l10n.dart';
import '../../../shared/services/notification_service.dart';
import '../../settings/data/settings_repository.dart';
import '../domain/bell_schedule.dart';
import 'mindful_labels.dart';

// Hand-written — see SPEC.md Code generation.

/// Mindful bells a day (0 = off). Building it re-schedules the next 7 days
/// — read on every start (router.dart) and refreshed on language change.
class MindfulBellController extends AsyncNotifier<int> {
  @override
  Future<int> build() async {
    final count = await ref
        .watch(settingsRepositoryProvider)
        .readMindfulBellCount();
    await _schedule(count);
    return count;
  }

  /// Saves [count] bells a day (0 = off) and re-schedules.
  Future<void> select(int count) async {
    await ref.read(settingsRepositoryProvider).writeMindfulBellCount(count);
    state = AsyncData(count);
    await _schedule(count);
  }

  Future<void> _schedule(int count) async {
    if (kIsWeb) {
      return;
    }
    try {
      final service = await ref.read(notificationServiceProvider.future);
      final l10n = currentL10n;
      await service.scheduleMindfulBells([
        for (final bell in upcomingBells(DateTime.now(), count))
          (
            at: bell.at,
            title: l10n.notifMindfulBellTitle,
            body: bellPromptText(l10n, bell.prompt),
            payload: bell.prompt == BellPrompt.checkIn
                ? NotificationService.checkInPayload
                : NotificationService.pausePayload,
          ),
      ]);
    } catch (error) {
      debugPrint('Mindful bell scheduling failed: $error');
    }
  }
}

/// The mindful bell setting.
final mindfulBellProvider = AsyncNotifierProvider<MindfulBellController, int>(
  MindfulBellController.new,
);
