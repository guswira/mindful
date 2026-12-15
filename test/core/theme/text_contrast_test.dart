import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mindful/core/theme/glass_theme.dart';

/// [color] text at 12px on the app background, or on a card's fill over it.
Widget _sample(Color color, {required double cardAlpha}) {
  final glass = GlassTheme.dark();
  return MaterialApp(
    home: ColoredBox(
      color: glass.background,
      child: Center(
        child: ColoredBox(
          color: Colors.white.withValues(alpha: cardAlpha),
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Text(
              'Sample',
              textDirection: TextDirection.ltr,
              style: TextStyle(fontSize: 12, color: color),
            ),
          ),
        ),
      ),
    ),
  );
}

void main() {
  final glass = GlassTheme.dark();
  final tokens = {
    'textSecondary': glass.textSecondary,
    'textMuted': glass.textMuted,
    'textHint': glass.textHint,
  };
  // The background, a card (6%) and a strong card (9%).
  for (final cardAlpha in [0.0, 0.06, 0.09]) {
    for (final MapEntry(:key, :value) in tokens.entries) {
      testWidgets('$key meets WCAG contrast on a ${cardAlpha * 100}% fill', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(_sample(value, cardAlpha: cardAlpha));
        await expectLater(tester, meetsGuideline(textContrastGuideline));
        handle.dispose();
      });
    }
  }
}
