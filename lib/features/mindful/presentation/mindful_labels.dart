import 'package:flutter/material.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/theme/glass_theme.dart';
import '../domain/bell_schedule.dart';
import '../domain/daily_intention.dart';
import '../domain/inner_weather.dart';

/// The flat icon for [weather] — the only weather → icon map.
IconData weatherIcon(InnerWeather weather) => switch (weather) {
  InnerWeather.sunny => Icons.wb_sunny_outlined,
  InnerWeather.partlyCloudy => Icons.wb_twilight_outlined,
  InnerWeather.cloudy => Icons.cloud_outlined,
  InnerWeather.foggy => Icons.foggy,
  InnerWeather.rainy => Icons.umbrella_outlined,
  InnerWeather.stormy => Icons.thunderstorm_outlined,
};

/// [weather]'s color — the only weather → color map. See SPEC.md Mindful
/// moments.
Color weatherColor(InnerWeather weather, GlassTheme glass) => switch (weather) {
  InnerWeather.sunny => glass.journalAccent,
  InnerWeather.partlyCloudy => glass.writeAccent,
  InnerWeather.cloudy => glass.accentBlue,
  InnerWeather.foggy => glass.textSecondary,
  InnerWeather.rainy => glass.aiAccent,
  InnerWeather.stormy => glass.habitAccent,
};

/// [weather]'s one-word label ("Bright", "Tense").
String weatherLabel(AppLocalizations l10n, InnerWeather weather) =>
    switch (weather) {
      InnerWeather.sunny => l10n.weatherSunny,
      InnerWeather.partlyCloudy => l10n.weatherPartlyCloudy,
      InnerWeather.cloudy => l10n.weatherCloudy,
      InnerWeather.foggy => l10n.weatherFoggy,
      InnerWeather.rainy => l10n.weatherRainy,
      InnerWeather.stormy => l10n.weatherStormy,
    };

/// The kind line shown once [weather] is picked.
String weatherReply(AppLocalizations l10n, InnerWeather weather) =>
    switch (weather) {
      InnerWeather.sunny => l10n.weatherReplySunny,
      InnerWeather.partlyCloudy => l10n.weatherReplyPartlyCloudy,
      InnerWeather.cloudy => l10n.weatherReplyCloudy,
      InnerWeather.foggy => l10n.weatherReplyFoggy,
      InnerWeather.rainy => l10n.weatherReplyRainy,
      InnerWeather.stormy => l10n.weatherReplyStormy,
    };

/// [tag]'s label in the app language.
String checkinTagLabel(AppLocalizations l10n, CheckinTag tag) => switch (tag) {
  CheckinTag.sleep => l10n.checkinTagSleep,
  CheckinTag.work => l10n.checkinTagWork,
  CheckinTag.family => l10n.checkinTagFamily,
  CheckinTag.friends => l10n.checkinTagFriends,
  CheckinTag.health => l10n.checkinTagHealth,
  CheckinTag.food => l10n.checkinTagFood,
  CheckinTag.money => l10n.checkinTagMoney,
  CheckinTag.meTime => l10n.checkinTagMeTime,
};

/// The icon for [reflection] — the same sky as the weather: sun, dusk, moon.
IconData reflectionIcon(IntentionReflection reflection) => switch (reflection) {
  IntentionReflection.lived => Icons.wb_sunny_outlined,
  IntentionReflection.partly => Icons.wb_twilight_outlined,
  IntentionReflection.notToday => Icons.bedtime_outlined,
};

/// The answer's label ("Yes!", "A little", "Not today").
String reflectionLabel(AppLocalizations l10n, IntentionReflection reflection) =>
    switch (reflection) {
      IntentionReflection.lived => l10n.intentionLived,
      IntentionReflection.partly => l10n.intentionPartly,
      IntentionReflection.notToday => l10n.intentionNotToday,
    };

/// The kind line after answering.
String reflectionReply(AppLocalizations l10n, IntentionReflection reflection) =>
    switch (reflection) {
      IntentionReflection.lived => l10n.intentionReplyLived,
      IntentionReflection.partly => l10n.intentionReplyPartly,
      IntentionReflection.notToday => l10n.intentionReplyNotToday,
    };

/// The suggested words, in the app language.
List<String> intentionSuggestions(AppLocalizations l10n) =>
    l10n.intentionSuggestions.split('|');

/// A bell's notification body.
String bellPromptText(AppLocalizations l10n, BellPrompt prompt) =>
    switch (prompt) {
      BellPrompt.breaths => l10n.bellPromptBreaths,
      BellPrompt.hear => l10n.bellPromptHear,
      BellPrompt.shoulders => l10n.bellPromptShoulders,
      BellPrompt.feet => l10n.bellPromptFeet,
      BellPrompt.beauty => l10n.bellPromptBeauty,
      BellPrompt.checkIn => l10n.innerWeatherPrompt,
    };
