import 'dart:js_interop';
import 'dart:js_interop_unsafe';
import 'dart:ui' show Rect;

/// Reads `window.viewport.segments` (Viewport Segments API), falling back
/// to the older draft's `visualViewport.segments`. CSS pixels are Flutter
/// web's logical pixels, so the rects are used as is.
List<Rect> viewportSegments() {
  final segments =
      _segmentsOf('viewport') ?? _segmentsOf('visualViewport') ?? const [];
  return [
    for (final s in segments)
      Rect.fromLTWH(
        _num(s, 'x'),
        _num(s, 'y'),
        _num(s, 'width'),
        _num(s, 'height'),
      ),
  ];
}

List<JSObject>? _segmentsOf(String viewportName) {
  final viewport = globalContext[viewportName];
  if (viewport == null || !viewport.isA<JSObject>()) return null;
  final segments = (viewport as JSObject)['segments'];
  if (segments == null || !segments.isA<JSArray>()) return null;
  return (segments as JSArray<JSObject>).toDart;
}

double _num(JSObject rect, String name) =>
    (rect[name] as JSNumber?)?.toDartDouble ?? 0;
