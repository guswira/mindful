import 'dart:ui';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mindful/core/constants/layout.dart';
import 'package:mindful/shared/web/viewport_segments.dart';

void main() {
  group('displayFeaturesFromSegments', () {
    test('one segment or none → no feature', () {
      expect(displayFeaturesFromSegments(const []), isEmpty);
      expect(
        displayFeaturesFromSegments(const [Rect.fromLTWH(0, 0, 800, 600)]),
        isEmpty,
      );
    });

    test('side-by-side segments with a gap → vertical hinge between', () {
      final features = displayFeaturesFromSegments(const [
        Rect.fromLTWH(580, 0, 560, 700),
        Rect.fromLTWH(0, 0, 560, 700),
      ]);
      expect(features, hasLength(1));
      expect(features.single.type, DisplayFeatureType.hinge);
      expect(features.single.bounds, const Rect.fromLTRB(560, 0, 580, 700));
    });

    test('touching side-by-side segments → half-open fold', () {
      final feature = displayFeaturesFromSegments(const [
        Rect.fromLTWH(0, 0, 570, 700),
        Rect.fromLTWH(570, 0, 570, 700),
      ]).single;
      expect(feature.type, DisplayFeatureType.fold);
      expect(feature.state, DisplayFeatureState.postureHalfOpened);
      expect(feature.bounds, const Rect.fromLTRB(570, 0, 570, 700));
    });

    test('stacked segments → horizontal feature (not a vertical split)', () {
      final feature = displayFeaturesFromSegments(const [
        Rect.fromLTWH(0, 0, 700, 400),
        Rect.fromLTWH(0, 420, 700, 400),
      ]).single;
      expect(feature.bounds, const Rect.fromLTRB(0, 400, 700, 420));
    });
  });

  testWidgets('WebDisplayFeatures passes MediaQuery through with no split', (
    tester,
  ) async {
    Rect? separator;
    await tester.pumpWidget(
      WebDisplayFeatures(
        child: Builder(
          builder: (context) {
            separator = AppLayout.verticalSeparator(context);
            return const SizedBox();
          },
        ),
      ),
    );
    expect(separator, isNull);
  });
}
