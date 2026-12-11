import 'dart:ui' show DisplayFeature, DisplayFeatureState, DisplayFeatureType;

import 'package:flutter/widgets.dart';

import 'viewport_segments_stub.dart'
    if (dart.library.js_interop) 'viewport_segments_web.dart'
    as platform;

/// The browser's viewport segments — one rect per screen on a foldable
/// or dual-screen device (Viewport Segments API), in logical pixels. Empty
/// off the web, in a browser without the API, or on a single screen.
List<Rect> viewportSegments() => platform.viewportSegments();

/// Turns two viewport segments into the [DisplayFeature] between them —
/// what a native app gets from the OS but Flutter web never reports. A gap
/// between the segments is a hinge; touching segments are a fold, which
/// the browser only splits while it's bent. Anything but two segments →
/// none.
List<DisplayFeature> displayFeaturesFromSegments(List<Rect> segments) {
  if (segments.length != 2) return const [];
  final [a, b] = segments;
  final sideBySide =
      (a.top - b.top).abs() < 1 && (a.bottom - b.bottom).abs() < 1;
  final Rect bounds;
  if (sideBySide) {
    final (left, right) = a.left <= b.left ? (a, b) : (b, a);
    bounds = Rect.fromLTRB(left.right, left.top, right.left, left.bottom);
  } else {
    final (top, bottom) = a.top <= b.top ? (a, b) : (b, a);
    bounds = Rect.fromLTRB(top.left, top.bottom, top.right, bottom.top);
  }
  final hasGap = bounds.width > 0 && bounds.height > 0;
  return [
    DisplayFeature(
      bounds: bounds,
      type: hasGap ? DisplayFeatureType.hinge : DisplayFeatureType.fold,
      state: hasGap
          ? DisplayFeatureState.unknown
          : DisplayFeatureState.postureHalfOpened,
    ),
  ];
}

/// Adds the browser's hinge / fold to [MediaQueryData.displayFeatures] on
/// the web, so [AppLayout.verticalSeparator] (two-pane split, nav bar off
/// the hinge) works the same as in the native app. Returns [child] as is
/// wherever there's no split.
class WebDisplayFeatures extends StatelessWidget {
  const WebDisplayFeatures({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final features = _features(context);
    if (features.isEmpty) return child;
    return MediaQuery(
      data: MediaQuery.of(context).copyWith(displayFeatures: features),
      child: child,
    );
  }

  /// Re-read on every resize — folding or unfolding resizes the viewport.
  List<DisplayFeature> _features(BuildContext context) {
    MediaQuery.sizeOf(context);
    return displayFeaturesFromSegments(viewportSegments());
  }
}
