import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/layout.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/theme/glass_theme.dart';
import '../../../shared/widgets/blob_background.dart';
import '../../../shared/widgets/split_tab_layout.dart';
import '../../../shared/widgets/section_header.dart';
import '../../journal/presentation/gratitude_memory_card.dart';
import '../../money/presentation/widgets/remaining_budget_widget.dart';
import '../../plan/presentation/list_detail_layout.dart';
import '../../recap/presentation/widgets/monthly_recap_banner.dart';
import 'widgets/be_mindful_section.dart';
import 'widgets/greeting_header.dart';
import 'widgets/mindfulness_section.dart';
import 'widgets/today_todo_card.dart';
import 'widgets/unsynced_banner.dart';

/// Unified daily overview: greeting, budget, getting-started prompts,
/// today's todo (tasks then routines) and mindfulness prompts. See SPEC.md Home Screen.
///
/// On a tablet or in landscape a tapped task or routine opens in a detail
/// pane beside the overview — see [ListDetailLayout].
class HomeTab extends StatelessWidget {
  const HomeTab({super.key});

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
            child: ListDetailLayout(
              // Home has no bottom SafeArea, so 100 (not 88) clears the
              // nav bar.
              padding: SplitTabLayout.tabPadding.copyWith(bottom: 100),
              // Like every split tab's title: across both columns, so the
              // gear sits at the window's edge and the pane starts level
              // with the first card.
              header: (padding) =>
                  Padding(padding: padding, child: const GreetingHeader()),
              listBuilder: (padding) => _HomeList(
                padding: padding,
                showGreeting: !AppLayout.isTwoPane(context),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _HomeList extends StatelessWidget {
  const _HomeList({required this.padding, required this.showGreeting});

  final EdgeInsets padding;

  /// False on a two-pane screen, where the greeting spans both columns.
  final bool showGreeting;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: padding,
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              if (showGreeting) ...[
                const GreetingHeader(),
                const SizedBox(height: SplitTabLayout.headerGap),
              ],
              const UnsyncedBanner(),
              const MonthlyRecapHomeBanner(),
              const RemainingBudgetWidget(),
              const SizedBox(height: 24),
              const BeMindfulSection(),
              SectionHeader(
                title: l10n.homeSectionTodayTasks,
                actionLabel: l10n.commonViewAll,
                onAction: () => context.go('/home/tasks'),
              ),
              const TodayTodoCard(),
              const SizedBox(height: 24),
              SectionHeader(
                title: l10n.homeSectionMindfulness,
                actionLabel: l10n.commonViewAll,
                onAction: () => context.go('/home/journal'),
              ),
              const MindfulnessSection(),
              const GratitudeMemoryCard(padding: EdgeInsets.only(top: 16)),
            ]),
          ),
        ),
      ],
    );
  }
}
