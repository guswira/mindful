import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/theme/glass_theme.dart';
import '../../../shared/widgets/glass_bottom_sheet.dart';
import '../../../shared/widgets/glass_card.dart';
import '../../../shared/widgets/glass_page_scaffold.dart';
import '../../exercise/domain/breathing_exercise.dart';
import '../../exercise/presentation/exercise_providers.dart';
import '../../journal/data/journal_entries_controller.dart';
import '../../journal/domain/journal_entry.dart';
import '../../journal/presentation/add_journal_sheet.dart';
import '../domain/wind_down.dart';
import 'intention_sheet.dart';
import 'mindful_providers.dart';
import 'widgets/wind_down_step_row.dart';

/// Tonight's wind-down progress, read from the data itself: a review
/// entry today, a breathing session this evening, tomorrow's word.
final windDownProgressProvider = Provider<WindDownProgress>((ref) {
  final now = DateTime.now();
  bool today(DateTime date) {
    final local = date.toLocal();
    return local.year == now.year &&
        local.month == now.month &&
        local.day == now.day;
  }

  final entries = ref.watch(journalEntriesProvider).valueOrNull ?? const [];
  final sessions = ref.watch(breathingSessionsProvider).valueOrNull ?? const [];
  return (
    review: entries.any((e) => e.type == JournalType.review && today(e.date)),
    breathe: sessions.any(
      (s) => today(s.startedAt) && s.startedAt.toLocal().hour >= 17,
    ),
    word: ref.watch(tomorrowIntentionProvider).valueOrNull != null,
  );
});

/// /wind-down — close the day in three small steps: review today, breathe
/// 4-7-8, pick tomorrow's word. Each step ticks itself off from the data.
/// See SPEC.md Mindful moments.
class WindDownScreen extends ConsumerWidget {
  const WindDownScreen({super.key});

  Future<void> _open(
    BuildContext context,
    WidgetRef ref,
    WindDownStep step,
  ) async {
    switch (step) {
      case WindDownStep.review:
        await showGlassBottomSheet<void>(
          context: context,
          builder: (_) =>
              const AddJournalSheet(initialType: JournalType.review),
        );
      case WindDownStep.breathe:
        await context.push(
          '/exercise/breathing/${BreathingExercise.fourSevenEight.name}',
        );
        ref.invalidate(breathingSessionsProvider);
      case WindDownStep.word:
        await showGlassBottomSheet<void>(
          context: context,
          builder: (_) => const IntentionSheet(tomorrow: true),
        );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final glass = Theme.of(context).extension<GlassTheme>()!;
    final progress = ref.watch(windDownProgressProvider);
    final next = nextWindDownStep(progress);
    final tomorrowWord = ref.watch(tomorrowIntentionProvider).valueOrNull?.word;
    return GlassPageScaffold(
      title: Text(l10n.windDownTitle),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
        children: [
          Text(
            l10n.windDownIntro,
            style: TextStyle(fontSize: 15, color: glass.textSecondary),
          ),
          const SizedBox(height: 20),
          GlassCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                for (final step in WindDownStep.values)
                  WindDownStepRow(
                    step: step,
                    done: switch (step) {
                      WindDownStep.review => progress.review,
                      WindDownStep.breathe => progress.breathe,
                      WindDownStep.word => progress.word,
                    },
                    isNext: step == next,
                    detail: step == WindDownStep.word && tomorrowWord != null
                        ? l10n.windDownStepWordSet(tomorrowWord)
                        : null,
                    onTap: () => _open(context, ref, step),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 32),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 400),
            child: next == null ? const _GoodNight() : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }
}

class _GoodNight extends StatelessWidget {
  const _GoodNight();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final glass = Theme.of(context).extension<GlassTheme>()!;
    return Column(
      children: [
        Icon(Icons.bedtime_outlined, size: 48, color: glass.journalAccent),
        const SizedBox(height: 12),
        Text(
          l10n.windDownDoneTitle,
          style: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          l10n.windDownDoneBody,
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 14, color: glass.textSecondary),
        ),
      ],
    );
  }
}
