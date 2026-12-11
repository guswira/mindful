import 'package:flutter/material.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/glass_theme.dart';
import '../../domain/inner_weather.dart';
import '../mindful_labels.dart';

/// The six weathers as a 3×2 grid of tiles. The picked one fills with its
/// color and bounces; the rest dim.
class WeatherGrid extends StatelessWidget {
  const WeatherGrid({
    required this.selected,
    required this.onSelected,
    super.key,
  });

  final InnerWeather? selected;
  final ValueChanged<InnerWeather> onSelected;

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: 3,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 10,
      crossAxisSpacing: 10,
      childAspectRatio: 1.15,
      children: [
        for (final weather in InnerWeather.values)
          _WeatherTile(
            weather: weather,
            selected: selected == weather,
            dimmed: selected != null && selected != weather,
            onTap: () => onSelected(weather),
          ),
      ],
    );
  }
}

class _WeatherTile extends StatelessWidget {
  const _WeatherTile({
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
    final animate = !MediaQuery.disableAnimationsOf(context);
    final duration = animate
        ? const Duration(milliseconds: 220)
        : Duration.zero;
    return Semantics(
      button: true,
      selected: selected,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedOpacity(
          opacity: dimmed ? 0.45 : 1,
          duration: duration,
          child: AnimatedContainer(
            duration: duration,
            decoration: BoxDecoration(
              color: selected ? color.withValues(alpha: 0.22) : glass.cardColor,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: selected
                    ? color.withValues(alpha: 0.6)
                    : glass.cardBorder,
                width: selected ? 1 : 0.5,
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                AnimatedScale(
                  scale: selected ? 1.15 : 1,
                  duration: animate
                      ? const Duration(milliseconds: 500)
                      : Duration.zero,
                  curve: Curves.elasticOut,
                  child: Icon(weatherIcon(weather), size: 32, color: color),
                ),
                const SizedBox(height: 6),
                Text(
                  weatherLabel(context.l10n, weather),
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
