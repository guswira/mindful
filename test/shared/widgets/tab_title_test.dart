import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mindful/shared/widgets/tab_title.dart';

Widget _app(Widget child) => MaterialApp(
  home: Scaffold(body: Align(alignment: Alignment.topLeft, child: child)),
);

void main() {
  testWidgets('is the same height with or without actions', (tester) async {
    await tester.pumpWidget(_app(const TabTitle('Money')));
    final plain = tester.getSize(find.byType(TabTitle)).height;

    await tester.pumpWidget(
      _app(
        TabTitle(
          'Money',
          actions: [IconButton(onPressed: () {}, icon: const Icon(Icons.add))],
        ),
      ),
    );
    final withActions = tester.getSize(find.byType(TabTitle)).height;

    expect(plain, TabTitle.height);
    expect(withActions, TabTitle.height);
    expect(find.byIcon(Icons.add), findsOneWidget);
  });
}
