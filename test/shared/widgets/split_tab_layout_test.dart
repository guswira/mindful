import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mindful/shared/widgets/split_tab_layout.dart';

void main() {
  /// Notifications from depth-0 scrolls that reach above the layout, the
  /// way HomeScreen's tab-bar minimize listens for them.
  late List<ScrollNotification> reached;

  Future<void> pump(WidgetTester tester, Size size) async {
    reached = [];
    tester.view.physicalSize = size * tester.view.devicePixelRatio;
    addTearDown(tester.view.reset);
    Widget list(String label) => ListView(
      key: ValueKey(label),
      children: [
        for (var i = 0; i < 40; i++)
          SizedBox(height: 60, child: Text('$label $i')),
      ],
    );
    await tester.pumpWidget(
      MaterialApp(
        home: NotificationListener<ScrollNotification>(
          onNotification: (notification) {
            reached.add(notification);
            return false;
          },
          child: SplitTabLayout(
            single: (_) => list('single'),
            primary: (_) => list('primary'),
            secondary: (_) => list('secondary'),
            header: (_) => const Text('Header'),
          ),
        ),
      ),
    );
  }

  testWidgets('a phone gets the single column', (tester) async {
    await pump(tester, const Size(390, 844));

    expect(find.text('single 0'), findsOneWidget);
    expect(find.text('primary 0'), findsNothing);
    expect(find.text('Header'), findsNothing);
  });

  testWidgets('a wide window gets the header and both columns side by side', (
    tester,
  ) async {
    await pump(tester, const Size(1280, 800));

    expect(find.text('single 0'), findsNothing);
    expect(find.text('Header'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('secondary 0')).dx,
      greaterThan(tester.getTopLeft(find.text('primary 0')).dx),
    );
  });

  testWidgets('every tab splits 3 : 2 with the same gap', (tester) async {
    await pump(tester, const Size(1280, 800));

    final primary = tester.getRect(find.byKey(const ValueKey('primary')));
    final secondary = tester.getRect(find.byKey(const ValueKey('secondary')));
    expect(secondary.left - primary.right, SplitTabLayout.paneGap);
    expect(primary.width / secondary.width, closeTo(3 / 2, 0.01));
  });

  testWidgets('only the secondary column feeds the nav its scrolling', (
    tester,
  ) async {
    await pump(tester, const Size(1280, 800));

    await tester.drag(
      find.byKey(const ValueKey('primary')),
      const Offset(0, -300),
    );
    await tester.pumpAndSettle();
    expect(reached, isEmpty);

    await tester.drag(
      find.byKey(const ValueKey('secondary')),
      const Offset(0, -300),
    );
    await tester.pumpAndSettle();
    expect(reached, isNotEmpty);
  });
}
