import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/layout.dart';
import '../../../core/constants/spacing.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/theme/glass_theme.dart';
import '../../../shared/widgets/blob_background.dart';
import '../../../shared/widgets/split_tab_layout.dart';
import '../../../shared/widgets/tab_title.dart';
import '../../exercise/presentation/exercise_providers.dart';
import '../../exercise/presentation/widgets/breathing_section.dart';
import '../../exercise/presentation/widgets/exercise_stats_row.dart';
import '../../mindful/presentation/weekly_reflection_sheet.dart';
import '../../mindful/presentation/widgets/inner_weather_section.dart';
import '../../mindful/presentation/widgets/wind_down_step_row.dart';
import 'gratitude_memory_card.dart';
import 'journal_history_view.dart';
import 'journal_today_section.dart';

/// The Mindfulness tab (`/home/journal`): inner weather, today's journal
/// entries, then the breathing exercises, each headed by a link to its full by-date
/// view. See SPEC.md Mindfulness Tab.
///
/// Two columns where there's room ([SplitTabLayout]): today's journal and
/// every breathing exercise (+ stats) on the left, the journal history
/// inline on the right.
class JournalTab extends StatelessWidget {
  const JournalTab({super.key});

  /// [SplitTabLayout.tabPadding]'s top and bottom; the sections pad
  /// themselves sideways (by the same 20), which also makes the gap.
  static final EdgeInsets _padding = SplitTabLayout.tabPadding.copyWith(
    left: 0,
    right: 0,
  );

  @override
  Widget build(BuildContext context) {
    final glass = Theme.of(context).extension<GlassTheme>()!;
    return Scaffold(
      backgroundColor: glass.background,
      body: RepaintBoundary(
        child: BlobBackground(
          maxContentWidth: AppLayout.listDetailMaxWidth(context),
          child: SafeArea(
            bottom: false,
            child: SplitTabLayout(
              padding: _padding,
              gap: 0,
              header: (padding) => Padding(
                padding: padding.copyWith(
                  left: SplitTabLayout.paneGap,
                  right: SplitTabLayout.paneGap,
                ),
                child: TabTitle(context.l10n.mindfulnessTabTitle),
              ),
              single: (padding) => ListView(
                padding: padding,
                children: const [
                  _Title(),
                  WindDownCard(),
                  InnerWeatherSection(),
                  SizedBox(height: Spacing.lg),
                  JournalTodaySection(),
                  GratitudeMemoryCard(
                    padding: EdgeInsets.fromLTRB(20, Spacing.md, 20, 0),
                  ),
                  ReflectWeekCard(),
                  SizedBox(height: Spacing.lg),
                  BreathingSection(),
                ],
              ),
              primary: (padding) => ListView(
                padding: padding,
                children: const [
                  WindDownCard(),
                  InnerWeatherSection(),
                  SizedBox(height: Spacing.lg),
                  JournalTodaySection(wide: true),
                  GratitudeMemoryCard(
                    padding: EdgeInsets.fromLTRB(20, Spacing.md, 20, 0),
                  ),
                  ReflectWeekCard(),
                  SizedBox(height: Spacing.lg),
                  BreathingSection(showAll: true),
                  SizedBox(height: Spacing.sm),
                  _BreathingStats(),
                ],
              ),
              // The left sections' own right padding is the gap.
              secondary: (padding) => JournalHistoryView(
                padding: padding.copyWith(right: SplitTabLayout.paneGap),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Title extends StatelessWidget {
  const _Title();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        SplitTabLayout.paneGap,
        0,
        SplitTabLayout.paneGap,
        SplitTabLayout.headerGap,
      ),
      child: TabTitle(context.l10n.mindfulnessTabTitle),
    );
  }
}

/// All-time sessions, time spent and streak under the exercises — the
/// two-column tab has room for what's otherwise on the activity page.
class _BreathingStats extends ConsumerWidget {
  const _BreathingStats();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stats = ref.watch(exerciseStatsProvider).valueOrNull;
    if (stats == null) {
      return const SizedBox.shrink();
    }
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: ExerciseStatsRow(stats: stats),
    );
  }
}
