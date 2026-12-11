import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/glass_theme.dart';
import '../../domain/mood_checkin.dart';
import '../../domain/weather_summary.dart';
import '../check_in_detail_sheet.dart';
import '../mindful_labels.dart';

/// "Today's forecast": today's check-ins left → right, each its weather
/// icon over the time — like a weather app's hourly strip — then a "+"
/// to check in again. Tap one for its detail.
class WeatherForecastStrip extends StatelessWidget {
  const WeatherForecastStrip({
    required this.checkins,
    required this.onAdd,
    super.key,
  });

  /// Oldest first.
  final List<MoodCheckin> checkins;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final glass = Theme.of(context).extension<GlassTheme>()!;
    return SizedBox(
      height: 64,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: checkins.length + 1,
        separatorBuilder: (_, _) => const SizedBox(width: 6),
        itemBuilder: (context, index) => index == checkins.length
            ? _AddChip(onTap: onAdd, color: glass.writeAccent)
            : _ForecastItem(checkin: checkins[index]),
      ),
    );
  }
}

class _ForecastItem extends StatelessWidget {
  const _ForecastItem({required this.checkin});

  final MoodCheckin checkin;

  @override
  Widget build(BuildContext context) {
    final glass = Theme.of(context).extension<GlassTheme>()!;
    final l10n = context.l10n;
    final time = DateFormat.jm().format(checkin.checkedAt.toLocal());
    final color = weatherColor(checkin.weather, glass);
    return Semantics(
      button: true,
      label: l10n.innerWeatherAt(weatherLabel(l10n, checkin.weather), time),
      excludeSemantics: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => showCheckInDetail(context, checkin),
        child: SizedBox(
          width: 58,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(weatherIcon(checkin.weather), size: 26, color: color),
              const SizedBox(height: 6),
              Text(
                time,
                maxLines: 1,
                style: TextStyle(fontSize: 11, color: glass.textSecondary),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AddChip extends StatelessWidget {
  const _AddChip({required this.onTap, required this.color});

  final VoidCallback onTap;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: IconButton(
        onPressed: onTap,
        tooltip: context.l10n.innerWeatherAgain,
        icon: Icon(Icons.add_rounded, color: color),
        style: IconButton.styleFrom(
          backgroundColor: color.withValues(alpha: 0.14),
        ),
      ),
    );
  }
}

/// "This week": Mon–Sun, each day's dominant weather icon, a faint dot for
/// none, today ringed.
class WeekWeatherRow extends StatelessWidget {
  const WeekWeatherRow({required this.days, required this.today, super.key});

  final List<DayWeather> days;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final glass = Theme.of(context).extension<GlassTheme>()!;
    final l10n = context.l10n;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        for (final (:day, :weather) in days)
          Semantics(
            label:
                '${DateFormat.EEEE().format(day)}: '
                '${weather == null ? l10n.innerWeatherNone : weatherLabel(l10n, weather)}',
            excludeSemantics: true,
            child: Column(
              children: [
                Text(
                  DateFormat.E().format(day),
                  style: TextStyle(fontSize: 11, color: glass.textMuted),
                ),
                const SizedBox(height: 6),
                Container(
                  width: 34,
                  height: 34,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: _isSameDay(day, today)
                        ? Border.all(color: glass.textSecondary, width: 1)
                        : null,
                  ),
                  child: weather == null
                      ? Container(
                          width: 5,
                          height: 5,
                          decoration: BoxDecoration(
                            color: glass.textHint,
                            shape: BoxShape.circle,
                          ),
                        )
                      : Icon(
                          weatherIcon(weather),
                          size: 20,
                          color: weatherColor(weather, glass),
                        ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  static bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
}
