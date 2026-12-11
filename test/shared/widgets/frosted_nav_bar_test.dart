import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mindful/core/theme/glass_theme.dart';
import 'package:mindful/shared/widgets/frosted_nav_bar.dart';

void main() {
  Widget buildBar(int currentIndex, ValueChanged<int> onTabChanged) =>
      MaterialApp(
        theme: ThemeData(extensions: [GlassTheme.dark()]),
        home: Scaffold(
          body: Align(
            alignment: Alignment.bottomCenter,
            child: FrostedNavBar(
              currentIndex: currentIndex,
              onTabChanged: onTabChanged,
            ),
          ),
        ),
      );

  testWidgets('shows the 5 tab icons and the write button', (tester) async {
    await tester.pumpWidget(buildBar(0, (_) {}));

    expect(find.byIcon(Icons.home_outlined), findsOneWidget);
    expect(find.byIcon(Icons.checklist_outlined), findsOneWidget);
    expect(find.byIcon(Icons.calendar_month_outlined), findsNothing);
    expect(find.byIcon(Icons.menu_book_outlined), findsOneWidget);
    expect(find.byIcon(Icons.account_balance_wallet_outlined), findsOneWidget);
    expect(find.byIcon(Icons.auto_awesome_outlined), findsOneWidget);
    // Exercise lives inside the Mindfulness tab now.
    expect(find.byIcon(Icons.self_improvement_outlined), findsNothing);
    expect(find.byIcon(Icons.edit_outlined), findsOneWidget);
  });

  testWidgets('tapping a tab icon reports its index', (tester) async {
    int? tapped;
    await tester.pumpWidget(buildBar(0, (index) => tapped = index));

    await tester.tap(find.byIcon(Icons.checklist_outlined));
    await tester.pump();

    expect(tapped, 1);
  });

  testWidgets('tapping the money tab icon reports index 3', (tester) async {
    int? tapped;
    await tester.pumpWidget(buildBar(0, (index) => tapped = index));

    await tester.tap(find.byIcon(Icons.account_balance_wallet_outlined));
    await tester.pump();

    expect(tapped, 3);
  });

  testWidgets('tapping the AI tab icon reports index 4', (tester) async {
    int? tapped;
    await tester.pumpWidget(buildBar(0, (index) => tapped = index));

    await tester.tap(find.byIcon(Icons.auto_awesome_outlined));
    await tester.pump();

    expect(tapped, 4);
  });

  testWidgets('tapping the journal tab icon reports index 2', (tester) async {
    int? tapped;
    await tester.pumpWidget(buildBar(0, (index) => tapped = index));

    await tester.tap(find.byIcon(Icons.menu_book_outlined));
    await tester.pump();

    expect(tapped, 2);
  });

  testWidgets('the rail stands the island on end below the write button', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    int? tapped;
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(extensions: [GlassTheme.dark()]),
        home: Scaffold(
          body: Align(
            alignment: Alignment.centerLeft,
            child: FrostedRailNavBar(
              currentIndex: 0,
              onTabChanged: (index) => tapped = index,
            ),
          ),
        ),
      ),
    );

    final home = tester.getCenter(find.byIcon(Icons.home_outlined));
    final ai = tester.getCenter(find.byIcon(Icons.auto_awesome_outlined));
    final write = tester.getCenter(find.byIcon(Icons.edit_outlined));
    expect(ai.dx, home.dx);
    expect(ai.dy, greaterThan(home.dy));
    expect(write.dy, lessThan(home.dy));
    expect(home.dx, lessThan(84));

    await tester.tap(find.byIcon(Icons.auto_awesome_outlined));
    await tester.pump();
    expect(tapped, 4);
  });
}
