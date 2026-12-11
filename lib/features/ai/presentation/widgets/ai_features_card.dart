import 'package:flutter/material.dart';

import '../../../../core/constants/spacing.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/glass_theme.dart';
import '../../../../shared/widgets/glass_bottom_sheet.dart';
import '../../../../shared/widgets/glass_card.dart';
import '../../../journal/presentation/add_journal_sheet.dart';
import '../../../journal/presentation/journal_prompt_rows.dart';
import '../../../mindful/presentation/weekly_reflection_flow.dart';
import '../../../money/presentation/money_advice_flow.dart';

/// "More with AI": every AI feature besides the food checker, one row each
/// — money advice for this month, the weekly reflection, journal prompts
/// (opens the journal sheet, where "Suggest a prompt" lives). Each sends
/// only when tapped. See SPEC.md AI Lab.
class AiFeaturesCard extends StatelessWidget {
  const AiFeaturesCard({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final glass = Theme.of(context).extension<GlassTheme>()!;
    final accent = glass.aiAccent;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.aiFeaturesTitle,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: Spacing.md - 4),
        GlassCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              PromptRow(
                icon: Icons.account_balance_wallet_outlined,
                iconColor: glass.moneyAccent,
                title: l10n.aiHistoryMoneyAdvice,
                subtitle: l10n.aiFeatureAdviceSubtitle,
                pillLabel: l10n.aiFeatureAdviceAction,
                pillColor: accent,
                onTap: () => requestMoneyAdvice(context, month: DateTime.now()),
              ),
              const PromptRowDivider(),
              PromptRow(
                icon: Icons.auto_stories_outlined,
                iconColor: glass.journalAccent,
                title: l10n.reflectWeekTitle,
                subtitle: l10n.reflectWeekSubtitle,
                pillLabel: l10n.reflectWeekAction,
                pillColor: accent,
                onTap: () => requestWeeklyReflection(context),
              ),
              const PromptRowDivider(),
              PromptRow(
                icon: Icons.lightbulb_outline,
                iconColor: glass.exerciseAccent,
                title: l10n.aiHistoryPrompts,
                subtitle: l10n.aiFeaturePromptsSubtitle,
                pillLabel: l10n.aiFeaturePromptsAction,
                pillColor: accent,
                onTap: () => showGlassBottomSheet<void>(
                  context: context,
                  builder: (_) => const AddJournalSheet(),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
