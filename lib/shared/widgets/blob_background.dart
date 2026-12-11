import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart' as lg;

import '../../core/constants/layout.dart';
import '../../core/theme/glass_style.dart';
import '../../core/theme/glass_style_scope.dart';
import '../../core/theme/glass_theme.dart';
import 'app_background_scope.dart';

/// The 3-blob soft-glow background layer used behind content on every main
/// screen — the "wallpaper" the liquid glass cards and bars refract.
///
/// With a custom photo set in Settings (via [AppBackgroundScope]) the photo
/// fills the screen under a background-colored scrim, and the blobs and
/// glass content sit on top as usual — so cards and text stay legible on
/// any photo, bright or busy.
///
/// [child] sits in a backdrop group matching the [GlassStyle] — a
/// [lg.GlassBackdropGroup] for liquid glass (like SwiftUI's
/// `GlassEffectContainer`), a [BackdropGroup] for frosted — so every glass
/// surface on the screen shares one backdrop read instead of each card
/// copying the screen. Cheaper, and Android's renderer used to draw some
/// cards see-through for a frame while a list of separately-read cards
/// scrolled.
class BlobBackground extends StatelessWidget {
  const BlobBackground({
    required this.child,
    this.maxContentWidth = AppLayout.maxContentWidth,
    super.key,
  });

  final Widget child;

  /// How wide [child] may get on a big screen — wider for list + detail
  /// layouts ([AppLayout.maxTwoPaneWidth]).
  final double maxContentWidth;

  @override
  Widget build(BuildContext context) {
    final imagePath = AppBackgroundScope.imagePathOf(context);
    final separator = AppLayout.verticalSeparator(context);
    // Capped so content doesn't stretch across a Mac/iPad window, while
    // the photo and blobs above still fill it.
    final content = Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxContentWidth),
        child: switch (GlassStyleScope.of(context)) {
          GlassStyle.liquid => lg.GlassBackdropGroup(child: child),
          GlassStyle.frosted => BackdropGroup(child: child),
        },
      ),
    );
    return Stack(
      children: [
        if (imagePath != null)
          Positioned.fill(child: _CustomPhoto(path: imagePath)),
        const Positioned.fill(child: IgnorePointer(child: _Blobs())),
        // On a screen split by a hinge / half-open fold, a capped (single
        // column) screen moves onto the left half rather than straddling
        // the split; an uncapped one (list + detail) lines up with it
        // itself. Every BlobBackground fills the screen, so the
        // separator's screen x is also x here.
        if (separator != null && maxContentWidth.isFinite)
          Positioned(
            left: 0,
            top: 0,
            bottom: 0,
            width: separator.left,
            child: content,
          )
        else
          content,
      ],
    );
  }
}

/// How much of the theme background color covers a custom photo.
const double customBackgroundScrimOpacity = 0.55;

class _CustomPhoto extends StatelessWidget {
  const _CustomPhoto({required this.path});

  final String path;

  @override
  Widget build(BuildContext context) {
    final scrim =
        Theme.of(context).extension<GlassTheme>()?.background ??
        const Color(0xFF0A1628);
    return IgnorePointer(
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image(
            image: _screenSized(context, backgroundImageProvider(path)),
            fit: BoxFit.cover,
            gaplessPlayback: true,
            // The file can vanish (cleared app data, restored backup) —
            // fall back to the plain background rather than an error box.
            errorBuilder: (context, error, stackTrace) =>
                const SizedBox.shrink(),
          ),
          ColoredBox(
            color: scrim.withValues(alpha: customBackgroundScrimOpacity),
          ),
        ],
      ),
    );
  }
}

/// Decodes the photo at about screen size instead of its full resolution
/// (a 12 MP photo is ~48 MB decoded). It sits under a 55% scrim and glass,
/// so more than 2x pixels per point isn't visible.
ImageProvider _screenSized(BuildContext context, ImageProvider image) {
  final size = MediaQuery.sizeOf(context);
  final scale = math.min(MediaQuery.devicePixelRatioOf(context), 2.0);
  // Both sides set to the screen's longer side with `fit`: the photo keeps
  // its aspect ratio and is never decoded bigger than it'd be shown.
  final side = (math.max(size.width, size.height) * scale).round();
  return ResizeImage(
    image,
    width: side,
    height: side,
    policy: ResizeImagePolicy.fit,
    allowUpscaling: false,
  );
}

class _Blobs extends StatelessWidget {
  const _Blobs();

  @override
  Widget build(BuildContext context) {
    // Its own layer: scrolling content above never re-records the blobs.
    return const RepaintBoundary(
      child: Stack(
        children: [
          Positioned(
            top: -40 - _Blob.spread,
            right: -30 - _Blob.spread,
            child: _Blob(size: 200, color: Color(0xFF14E6AA), opacity: 0.18),
          ),
          Positioned(
            bottom: 200 - _Blob.spread,
            left: -40 - _Blob.spread,
            child: _Blob(size: 160, color: Color(0xFF378ADD), opacity: 0.18),
          ),
          Positioned(
            top: 280 - _Blob.spread,
            right: 20 - _Blob.spread,
            child: _Blob(size: 120, color: Color(0xFF9E9E9E), opacity: 0.12),
          ),
        ],
      ),
    );
  }
}

/// A [size] circle blurred by [blurSigma] — drawn as a radial gradient with
/// the blurred disc's falloff instead of a live `ImageFilter.blur`. Impeller
/// has no raster cache, so three sigma-60 blurs used to run on every frame
/// of every screen (each scroll frame included); a gradient is one draw.
class _Blob extends StatelessWidget {
  const _Blob({required this.size, required this.color, required this.opacity});

  /// The blur the gradient reproduces.
  static const double blurSigma = 60;

  /// How far the blur reaches past the circle's edge (3 sigma — beyond
  /// that it's < 1% of the peak).
  static const double spread = 3 * blurSigma;

  /// A disc of radius r blurred by sigma, sampled at [_stops] of r + 3
  /// sigma and normalized to its center. Nearly the same for every radius
  /// here (60–100), so one curve serves all three blobs.
  static const List<double> _falloff = [1, .88, .59, .29, .10, .027, .004, 0];
  static const List<double> _stops = [0, .15, .3, .45, .6, .75, .9, 1];

  final double size;
  final Color color;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    final radius = size / 2;
    // Center of a blurred disc: 1 - e^(-r²/2σ²) of the original color.
    final peak =
        opacity *
        (1 - math.exp(-radius * radius / (2 * blurSigma * blurSigma)));
    final extent = size + 2 * spread;
    return SizedBox.square(
      dimension: extent,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            colors: [
              for (final f in _falloff) color.withValues(alpha: peak * f),
            ],
            stops: _stops,
          ),
        ),
      ),
    );
  }
}
