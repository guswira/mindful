import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:mindful/core/l10n/date_symbols_subset.dart';
import 'package:mindful/shared/formatting/locale_date_formats.dart';

void main() {
  setUpAll(initializeAppDateFormatting);
  tearDown(() => Intl.defaultLocale = null);

  test('reuses a formatter while the locale stays the same', () {
    Intl.defaultLocale = 'en';
    expect(identical(LocaleDateFormats.jm, LocaleDateFormats.jm), isTrue);
  });

  test('follows a runtime locale switch', () {
    Intl.defaultLocale = 'en';
    final english = LocaleDateFormats.pattern('MMMM');
    Intl.defaultLocale = 'id';
    final bahasa = LocaleDateFormats.pattern('MMMM');
    expect(english.locale, 'en');
    expect(bahasa.locale, 'id');
    expect(bahasa.format(DateTime(2026, 5)), 'Mei');
  });
}
