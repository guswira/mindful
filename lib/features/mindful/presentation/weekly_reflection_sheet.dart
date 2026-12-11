import 'package:flutter/material.dart';

import '../../../core/constants/spacing.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/theme/glass_theme.dart';
import '../../../shared/widgets/glass_card.dart';
import '../../../shared/widgets/sheet_header.dart';
import '../../journal/presentation/journal_prompt_rows.dart';
import '../domain/weekly_reflection.dart';
import 'weekly_reflection_flow.dart';

/// The week's reflection: a summary, good moments, one gentle thing to try
/// and a question to sit with. Read-only; never stored.
class WeeklyReflectionSheet extends StatelessWidget {
  const WeeklyReflectionSheet({required this.reflection, super.key});

  final WeeklyReflection reflection;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final glass = Theme.of(context).extension<GlassTheme>()!;
    final heading = TextStyle(
      color: glass.aiAccent,
      fontSize: 13,
      fontWeight: FontWeight.w600,
    );
    const body = TextStyle(color: Colors.white, fontSize: 14, height: 1.45);
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          SheetHeader(
            title: l10n.reflectSheetTitle,
            onClose: () => Navigator.pop(context),
          ),
          Text(reflection.summary, style: body),
          if (reflection.highlights.isNotEmpty) ...[
            const SizedBox(height: Spacing.lg),
            Text(l10n.reflectHighlights, style: heading),
            const SizedBox(height: Spacing.sm),
            for (final highlight in reflection.highlights)
              Padding(
                padding: const EdgeInsets.only(bottom: Spacing.sm),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Icon(
                        Icons.wb_sunny_outlined,
                        size: 16,
                        color: glass.journalAccent,
                      ),
                    ),
                    const SizedBox(width: Spacing.sm),
                    Expanded(child: Text(highlight, style: body)),
                  ],
                ),
              ),
          ],
          if (reflection.suggestion.isNotEmpty) ...[
            const SizedBox(height: Spacing.md),
            Text(l10n.reflectSuggestion, style: heading),
            const SizedBox(height: Spacing.sm),
            Text(reflection.suggestion, style: body),
          ],
          if (reflection.question.isNotEmpty) ...[
            const SizedBox(height: Spacing.lg),
            GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.reflectQuestion, style: heading),
                  const SizedBox(height: Spacing.sm),
                  Text(
                    reflection.question,
                    style: body.copyWith(
                      fontStyle: FontStyle.italic,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: Spacing.md),
          Text(
            l10n.reflectDisclaimer,
            style: TextStyle(color: glass.textMuted, fontSize: 11),
          ),
        ],
      ),
    );
  }
}

/// "Reflect on my week" in its own card — the Mindfulness tab's opt-in
/// entry to [requestWeeklyReflection]. Nothing is sent until it's tapped.
class ReflectWeekCard extends StatelessWidget {
  const ReflectWeekCard({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final glass = Theme.of(context).extension<GlassTheme>()!;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, Spacing.md, 20, 0),
      child: GlassCard(
        padding: EdgeInsets.zero,
        child: PromptRow(
          icon: Icons.auto_stories_outlined,
          iconColor: glass.aiAccent,
          title: l10n.reflectWeekTitle,
          subtitle: l10n.reflectWeekSubtitle,
          pillLabel: l10n.reflectWeekAction,
          pillColor: glass.aiAccent,
          onTap: () => requestWeeklyReflection(context),
        ),
      ),
    );
  }
}
