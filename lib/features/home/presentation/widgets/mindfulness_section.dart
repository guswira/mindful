import 'package:flutter/material.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/glass_theme.dart';
import '../../../../shared/widgets/glass_card.dart';
import '../../../exercise/presentation/breathing_picker_sheet.dart';
import '../../../journal/presentation/journal_prompt_rows.dart';
import '../../../mindful/presentation/widgets/inner_weather_section.dart';
import '../../../mindful/domain/wind_down.dart';
import '../../../mindful/presentation/widgets/pause_row.dart';
import '../../../mindful/presentation/widgets/wind_down_step_row.dart';

/// Mindfulness glass card: inner weather, write today's plan, review
/// today (both open the quick journal sheet on the matching journal type),
/// pick a breathing exercise, or take a 1-minute pause. See SPEC.md Home.
class MindfulnessSection extends StatelessWidget {
  const MindfulnessSection({super.key});

  @override
  Widget build(BuildContext context) {
    final glass = Theme.of(context).extension<GlassTheme>()!;
    final l10n = context.l10n;
    return GlassCard(
      padding: EdgeInsets.zero,
      // One accent for the card's actions; the icons tell the rows apart.
      child: PromptRowAccent(
        color: glass.journalAccent,
        child: Column(
          children: [
            if (isWindDownTime(DateTime.now())) ...[
              const WindDownRow(),
              const PromptRowDivider(),
            ],
            const InnerWeatherRow(),
            const PromptRowDivider(),
            const JournalPromptRows(),
            const PromptRowDivider(),
            PromptRow(
              icon: Icons.air_rounded,
              iconColor: glass.exerciseAccent,
              title: l10n.homeMindfulBreathingTitle,
              subtitle: l10n.homeMindfulBreathingSubtitle,
              pillLabel: l10n.homeMindfulBreathingAction,
              pillColor: glass.exerciseAccent,
              onTap: () => pickBreathingExercise(context),
            ),
            const PromptRowDivider(),
            const PauseRow(),
          ],
        ),
      ),
    );
  }
}
