import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/spacing.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/glass_theme.dart';
import '../../../../shared/widgets/glass_card.dart';
import '../../../../shared/widgets/section_header.dart';
import '../../../journal/presentation/journal_prompt_rows.dart';
import '../check_in_sheet.dart';
import '../mindful_providers.dart';
import 'weather_forecast.dart';

/// Inner weather inside a glass card: "How's the weather inside?" until
/// the first check-in of the day, then "Today's forecast". Home's
/// Mindfulness card puts this on top.
class InnerWeatherRow extends ConsumerWidget {
  const InnerWeatherRow({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final today = ref.watch(todayCheckinsProvider);
    if (today.isEmpty) {
      return const _CheckInPromptRow();
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _Label(context.l10n.innerWeatherToday),
          const SizedBox(height: Spacing.xs),
          WeatherForecastStrip(
            checkins: today,
            onAdd: () => showCheckInSheet(context),
          ),
        ],
      ),
    );
  }
}

/// The Mindfulness tab's first section: today's forecast (or the prompt)
/// and this week's weather.
class InnerWeatherSection extends ConsumerWidget {
  const InnerWeatherSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final glass = Theme.of(context).extension<GlassTheme>()!;
    final week = ref.watch(weekWeatherProvider);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(
            title: l10n.innerWeatherTitle,
            titleColor: glass.writeAccent,
          ),
          GlassCard(
            padding: EdgeInsets.zero,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const InnerWeatherRow(),
                const PromptRowDivider(),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _Label(l10n.innerWeatherWeek),
                      const SizedBox(height: Spacing.sm),
                      WeekWeatherRow(days: week, today: DateTime.now()),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CheckInPromptRow extends StatelessWidget {
  const _CheckInPromptRow();

  @override
  Widget build(BuildContext context) {
    final glass = Theme.of(context).extension<GlassTheme>()!;
    final l10n = context.l10n;
    return PromptRow(
      icon: Icons.wb_twilight_outlined,
      iconColor: glass.writeAccent,
      title: l10n.innerWeatherPrompt,
      subtitle: l10n.innerWeatherPromptSubtitle,
      pillLabel: l10n.checkInSave,
      pillColor: glass.writeAccent,
      onTap: () => showCheckInSheet(context),
    );
  }
}

class _Label extends StatelessWidget {
  const _Label(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final glass = Theme.of(context).extension<GlassTheme>()!;
    return Text(
      text,
      style: TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: glass.textSecondary,
      ),
    );
  }
}
