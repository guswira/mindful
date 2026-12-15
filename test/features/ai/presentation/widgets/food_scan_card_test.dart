import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mindful/core/theme/glass_theme.dart';
import 'package:mindful/features/ai/domain/food_scan.dart';
import 'package:mindful/features/ai/presentation/widgets/food_scan_card.dart';
import 'package:mindful/l10n/generated/app_localizations.dart';
import 'package:mindful/shared/formatting/locale_date_formats.dart';

void main() {
  testWidgets('shows the scan time in local time, not UTC', (tester) async {
    // Supabase returns timestamptz as UTC.
    final scannedAt = DateTime.utc(2026, 9, 23, 16);
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(extensions: [GlassTheme.dark()]),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: FoodScanCard(
            scan: FoodScan(
              id: 's1',
              userId: 'u1',
              scannedAt: scannedAt,
              foodName: 'Coffee',
              calories: 120,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final expected = LocaleDateFormats.pattern(
      'EEE, MMM d · h:mm a',
    ).format(scannedAt.toLocal());
    expect(find.text(expected), findsOneWidget);
  });
}
