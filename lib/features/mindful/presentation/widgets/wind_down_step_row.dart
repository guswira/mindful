import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/glass_theme.dart';
import '../../../../shared/widgets/glass_card.dart';
import '../../../../shared/widgets/tinted_pill.dart';
import '../../../journal/presentation/journal_prompt_rows.dart';
import '../../domain/wind_down.dart';

/// One wind-down step: a number that becomes a check once done, its title
/// and why, and "Start" on the next step to do. Divided from the row above.
class WindDownStepRow extends StatelessWidget {
  const WindDownStepRow({
    required this.step,
    required this.done,
    required this.isNext,
    required this.onTap,
    this.detail,
    super.key,
  });

  final WindDownStep step;
  final bool done;
  final bool isNext;
  final VoidCallback onTap;

  /// Replaces the subtitle once there's something to show (tomorrow's word).
  final String? detail;

  (String, String) _copy(AppLocalizations l10n) => switch (step) {
    WindDownStep.review => (
      l10n.windDownStepReview,
      l10n.windDownStepReviewBody,
    ),
    WindDownStep.breathe => (
      l10n.windDownStepBreathe,
      l10n.windDownStepBreatheBody,
    ),
    WindDownStep.word => (l10n.windDownStepWord, l10n.windDownStepWordBody),
  };

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final glass = Theme.of(context).extension<GlassTheme>()!;
    final accent = glass.journalAccent;
    final (title, body) = _copy(l10n);
    return Column(
      children: [
        if (step.index > 0) const PromptRowDivider(),
        Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  _StepBadge(number: step.index + 1, done: done, color: accent),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: done ? glass.textSecondary : Colors.white,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          detail ?? body,
                          style: TextStyle(
                            fontSize: 12,
                            color: detail == null ? glass.textMuted : accent,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (isNext)
                    TintedPill(
                      label: l10n.windDownStart,
                      color: accent,
                      onTap: onTap,
                    ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _StepBadge extends StatelessWidget {
  const _StepBadge({
    required this.number,
    required this.done,
    required this.color,
  });

  final int number;
  final bool done;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      width: 32,
      height: 32,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: done ? color : color.withValues(alpha: 0.14),
      ),
      child: done
          ? const Icon(Icons.check_rounded, size: 18, color: Colors.black87)
          : Text(
              '$number',
              style: TextStyle(fontWeight: FontWeight.bold, color: color),
            ),
    );
  }
}

/// "Wind down" row for a glass card → /wind-down.
class WindDownRow extends StatelessWidget {
  const WindDownRow({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final glass = Theme.of(context).extension<GlassTheme>()!;
    return PromptRow(
      icon: Icons.bedtime_outlined,
      iconColor: glass.journalAccent,
      title: l10n.windDownTitle,
      subtitle: l10n.windDownSubtitle,
      pillLabel: l10n.windDownStart,
      pillColor: glass.journalAccent,
      onTap: () => context.push('/wind-down'),
    );
  }
}

/// [WindDownRow] in its own card, from [windDownHour] only — the
/// Mindfulness tab's evening invitation.
class WindDownCard extends StatelessWidget {
  const WindDownCard({super.key});

  @override
  Widget build(BuildContext context) {
    if (!isWindDownTime(DateTime.now())) {
      return const SizedBox.shrink();
    }
    return const Padding(
      padding: EdgeInsets.fromLTRB(20, 0, 20, 24),
      child: GlassCard(padding: EdgeInsets.zero, child: WindDownRow()),
    );
  }
}
