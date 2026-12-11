import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mindful/core/theme/app_theme.dart';
import 'package:mindful/features/ai/data/food_scan_repository.dart';
import 'package:mindful/features/ai/domain/food_scan.dart';
import 'package:mindful/features/ai/presentation/ai_tab.dart';
import 'package:mindful/features/ai/presentation/widgets/ai_history.dart';
import 'package:mindful/features/ai/presentation/widgets/recent_scans_section.dart';

final _scan = FoodScan(
  id: 's1',
  userId: 'u1',
  scannedAt: DateTime(2026, 1, 1, 12),
  foodName: 'Fried Rice',
  calories: 550,
);

/// The lab column is lazy; below-the-fold sections need scrolling to.
Future<void> _scrollTo(WidgetTester tester, Finder finder) => tester
    .scrollUntilVisible(finder, 200, scrollable: find.byType(Scrollable).first);

/// A portrait phone — one column.
void _usePhone(WidgetTester tester) {
  tester.view
    ..physicalSize = const Size(390, 844)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

void main() {
  Widget buildTab({List<FoodScan> scans = const []}) => ProviderScope(
    overrides: [
      recentScansProvider.overrideWith((ref) async => scans),
      historyScansProvider.overrideWith((ref) async => scans),
    ],
    child: MaterialApp(theme: AppTheme.dark, home: const AITab()),
  );

  testWidgets('lists every AI feature', (tester) async {
    await tester.pumpWidget(buildTab());
    await tester.pumpAndSettle();

    expect(find.text('Experimental AI Features'), findsOneWidget);
    expect(find.text('Food Calorie Checker'), findsOneWidget);
    expect(find.text('Check food calories'), findsOneWidget);
    await _scrollTo(tester, find.text('Journal prompts'));
    expect(find.text('More with AI'), findsOneWidget);
    expect(find.text('Money advice'), findsOneWidget);
    expect(find.text('Reflect on my week'), findsOneWidget);
  });

  testWidgets('phone: no scans yet shows the empty-state message', (
    tester,
  ) async {
    _usePhone(tester);
    await tester.pumpWidget(buildTab());
    await tester.pumpAndSettle();
    await _scrollTo(
      tester,
      find.text('No scans yet. Try scanning your next meal!'),
    );

    expect(
      find.text('No scans yet. Try scanning your next meal!'),
      findsOneWidget,
    );
  });

  testWidgets('phone: a FoodScanCard per recent scan', (tester) async {
    _usePhone(tester);
    await tester.pumpWidget(buildTab(scans: [_scan]));
    await tester.pumpAndSettle();
    await _scrollTo(tester, find.text('Fried Rice'));

    expect(find.text('Fried Rice'), findsOneWidget);
    expect(find.text('550'), findsOneWidget);
  });

  testWidgets('two-pane: features left, all history (scans too) right', (
    tester,
  ) async {
    // 800×600 test window: wide and landscape, so two columns.
    await tester.pumpWidget(buildTab(scans: [_scan]));
    await tester.pumpAndSettle();

    expect(find.byType(AiHistoryView), findsOneWidget);
    expect(find.byType(RecentScansSection), findsNothing);
    expect(
      tester.getTopLeft(find.byType(AiHistoryView)).dx,
      greaterThan(tester.getTopLeft(find.text('Food Calorie Checker')).dx),
    );
    // The scan predates the request log, so it's its own history row.
    expect(find.text('Fried Rice · 550 kcal'), findsOneWidget);
  });
}
