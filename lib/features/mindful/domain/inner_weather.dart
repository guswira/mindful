/// How someone feels right now, as weather — easier to name than a mood
/// and never "wrong". See SPEC.md Mindful moments.
enum InnerWeather {
  sunny('sunny'),
  partlyCloudy('partly_cloudy'),
  cloudy('cloudy'),
  foggy('foggy'),
  rainy('rainy'),
  stormy('stormy');

  const InnerWeather(this.json);

  /// The value stored in `mood_checkins.weather`.
  final String json;

  /// Heavier weather, where the check-in sheet offers a 1-minute pause.
  bool get suggestsPause => this == foggy || this == rainy || this == stormy;

  /// Null for an unknown value (a newer app version's weather), so one
  /// odd row is skipped instead of breaking the list.
  static InnerWeather? fromJson(String? value) {
    for (final weather in values) {
      if (weather.json == value) {
        return weather;
      }
    }
    return null;
  }
}

/// What's behind a check-in. Stored in English (its [json]), labelled at
/// display.
enum CheckinTag {
  sleep('sleep'),
  work('work'),
  family('family'),
  friends('friends'),
  health('health'),
  food('food'),
  money('money'),
  meTime('me_time');

  const CheckinTag(this.json);

  /// The value stored in `mood_checkins.tags`.
  final String json;

  /// Null for an unknown value, which is then dropped.
  static CheckinTag? fromJson(String value) {
    for (final tag in values) {
      if (tag.json == value) {
        return tag;
      }
    }
    return null;
  }
}
