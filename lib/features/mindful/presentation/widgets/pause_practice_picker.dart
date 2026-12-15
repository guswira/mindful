import 'package:flutter/material.dart';

import '../../../../core/constants/spacing.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/glass_theme.dart';
import '../../../../shared/widgets/glass_card.dart';
import '../../../journal/presentation/journal_prompt_rows.dart';
import '../pause_screen.dart' show PausePractice;

/// The pause's practices as one card of PromptRows, all in the pause's
/// accent.
class PausePracticePicker extends StatelessWidget {
  const PausePracticePicker({required this.onPick, super.key});

  final ValueChanged<PausePractice> onPick;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final glass = Theme.of(context).extension<GlassTheme>()!;
    final accent = glass.exerciseAccent;
    return ListView(
      padding: const EdgeInsets.only(top: Spacing.lg),
      children: [
        GlassCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              PromptRow(
                icon: Icons.air_rounded,
                iconColor: accent,
                title: l10n.pauseBreathsTitle,
                subtitle: l10n.pauseBreathsSubtitle,
                pillLabel: l10n.homeMindfulBreathingAction,
                pillColor: accent,
                onTap: () => onPick(PausePractice.breaths),
              ),
              const PromptRowDivider(),
              PromptRow(
                icon: Icons.visibility_outlined,
                iconColor: glass.writeAccent,
                title: l10n.pauseGroundingTitle,
                subtitle: l10n.pauseGroundingSubtitle,
                pillLabel: l10n.pauseStartAction,
                pillColor: accent,
                onTap: () => onPick(PausePractice.grounding),
              ),
              const PromptRowDivider(),
              PromptRow(
                icon: Icons.self_improvement,
                iconColor: glass.habitAccent,
                title: l10n.pauseBodyTitle,
                subtitle: l10n.pauseBodySubtitle,
                pillLabel: l10n.pauseStartAction,
                pillColor: accent,
                onTap: () => onPick(PausePractice.body),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
