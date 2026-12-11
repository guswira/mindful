import 'package:intl/intl.dart';

/// [DateFormat]s shared across rebuilds and list rows, rebuilt only when
/// the app locale changes.
///
/// Keyed by [Intl.getCurrentLocale]: switching the app language sets
/// Intl.defaultLocale, so the next lookup drops the old set and builds
/// formatters in the new language. Not plain `static final`s for that
/// reason.
abstract final class LocaleDateFormats {
  static String? _locale;
  static final Map<String, DateFormat> _cache = {};

  /// Time of day: "5:08 PM".
  static DateFormat get jm => _get('jm', DateFormat.jm);

  /// Medium date: "Oct 26, 2026".
  static DateFormat get yMMMd => _get('yMMMd', DateFormat.yMMMd);

  /// A formatter for an explicit [pattern], e.g. `'EEE, MMM d'`.
  static DateFormat pattern(String pattern) =>
      _get('pattern:$pattern', (locale) => DateFormat(pattern, locale));

  static DateFormat _get(String key, DateFormat Function(String) build) {
    final locale = Intl.getCurrentLocale();
    if (locale != _locale) {
      _cache.clear();
      _locale = locale;
    }
    return _cache.putIfAbsent(key, () => build(locale));
  }
}
