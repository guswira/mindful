import 'package:flutter/material.dart';

import '../../../core/constants/spacing.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/theme/glass_theme.dart';
import '../../mindful/domain/inner_weather.dart';
import '../../mindful/presentation/mindful_labels.dart';
import '../../mindful/presentation/widgets/checkin_tag_chip.dart';
import '../domain/spending_mood.dart';

/// [need]'s label ("Need", "Want", "Impulse").
String spendingNeedLabel(AppLocalizations l10n, SpendingNeed need) =>
    switch (need) {
      SpendingNeed.need => l10n.moneyNeedNeed,
      SpendingNeed.want => l10n.moneyNeedWant,
      SpendingNeed.impulse => l10n.moneyNeedImpulse,
    };

/// Optional "Need or want?" chips and a "How did you feel?" weather row
/// for a spending entry. Tapping the picked one again clears it. See
/// SPEC.md Money, Mindful spending.
class SpendingMoodPicker extends StatelessWidget {
  const SpendingMoodPicker({
    required this.need,
    required this.weather,
    required this.onNeed,
    required this.onWeather,
    super.key,
  });

  final SpendingNeed? need;
  final InnerWeather? weather;
  final ValueChanged<SpendingNeed?> onNeed;
  final ValueChanged<InnerWeather?> onWeather;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final glass = Theme.of(context).extension<GlassTheme>()!;
    final heading = TextStyle(color: glass.textHint, fontSize: 12);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.moneyNeedHeading, style: heading),
        const SizedBox(height: Spacing.sm),
        Wrap(
          spacing: 8,
          children: [
            for (final option in SpendingNeed.values)
              CheckinTagChip(
                label: spendingNeedLabel(l10n, option),
                selected: need == option,
                color: glass.moneySpending,
                onTap: () => onNeed(need == option ? null : option),
              ),
          ],
        ),
        const SizedBox(height: Spacing.md),
        Text(l10n.moneyFeelingHeading, style: heading),
        const SizedBox(height: Spacing.xs),
        Row(
          children: [
            for (final option in InnerWeather.values)
              Expanded(
                child: _WeatherToggle(
                  weather: option,
                  selected: weather == option,
                  dimmed: weather != null && weather != option,
                  onTap: () => onWeather(weather == option ? null : option),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _WeatherToggle extends StatelessWidget {
  const _WeatherToggle({
    required this.weather,
    required this.selected,
    required this.dimmed,
    required this.onTap,
  });

  final InnerWeather weather;
  final bool selected;
  final bool dimmed;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final glass = Theme.of(context).extension<GlassTheme>()!;
    final color = weatherColor(weather, glass);
    final shown = dimmed ? color.withValues(alpha: 0.4) : color;
    // Labelled: the icons alone don't say which feeling they mean.
    return Semantics(
      button: true,
      selected: selected,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: Spacing.xs + 2),
          decoration: BoxDecoration(
            color: selected ? color.withValues(alpha: 0.2) : null,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            children: [
              Icon(weatherIcon(weather), color: shown),
              const SizedBox(height: 2),
              Text(
                weatherLabel(context.l10n, weather),
                // Two lines: some names run long in Bahasa ("Campur aduk").
                maxLines: 2,
                textAlign: TextAlign.center,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 10, color: shown),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
