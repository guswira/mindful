import 'package:intl/intl.dart';

import '../money_amount_format.dart';

/// The formatters the Money tab's entry list uses, built once per app
/// locale instead of once per row.
///
/// Keyed by [Intl.getCurrentLocale] — switching the app language changes
/// Intl.defaultLocale, so the next lookup builds a fresh set in it.
class MoneyListFormats {
  MoneyListFormats._(String locale)
    : amount = NumberFormat(moneyAmountPattern, locale),
      dayHeader = DateFormat('EEE, MMM d', locale),
      shortDate = DateFormat.MMMd(locale);

  static MoneyListFormats? _cached;
  static String? _cachedLocale;

  /// The set for the current Intl locale.
  static MoneyListFormats get current {
    final locale = Intl.getCurrentLocale();
    if (_cached case final cached? when _cachedLocale == locale) {
      return cached;
    }
    _cachedLocale = locale;
    return _cached = MoneyListFormats._(locale);
  }

  /// Amounts: "1,234" — see [moneyAmountPattern].
  final NumberFormat amount;

  /// Day headers: "Mon, Oct 26".
  final DateFormat dayHeader;

  /// An entry's date line: "Oct 26".
  final DateFormat shortDate;
}
