import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/glass_theme.dart';
import '../../../journal/presentation/journal_prompt_rows.dart';

/// "1-minute pause" row for a glass card → /pause.
class PauseRow extends StatelessWidget {
  const PauseRow({super.key});

  @override
  Widget build(BuildContext context) {
    final glass = Theme.of(context).extension<GlassTheme>()!;
    final l10n = context.l10n;
    return PromptRow(
      icon: Icons.self_improvement,
      iconColor: glass.exerciseAccent,
      title: l10n.homeMindfulPauseTitle,
      subtitle: l10n.homeMindfulPauseSubtitle,
      pillLabel: l10n.homeMindfulPauseAction,
      pillColor: glass.exerciseAccent,
      onTap: () => context.push('/pause'),
    );
  }
}
