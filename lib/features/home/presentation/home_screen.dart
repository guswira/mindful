import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart' as lg;

import '../../../core/constants/layout.dart';
import '../../../core/theme/glass_style.dart';
import '../../../core/theme/glass_style_scope.dart';
import '../../../shared/widgets/adaptive_nav_bars.dart';
import '../../../shared/widgets/floating_nav_bar.dart';
import '../../../shared/widgets/frosted_nav_bar.dart';
import '../../../shared/widgets/nav_placement.dart';
import '../../../shared/widgets/nav_tabs.dart';

/// Shell for the /home/today, /home/tasks (tasks & routines),
/// /home/journal (journal & exercise), /home/money and /home/ai branches,
/// in that order, with the nav overlaid in the user's [GlassStyle] where
/// the device puts it ([navPlacementOf]): bottom on phones, a rail on the
/// leading edge on Android tablets and desktop-size Mac / browser windows,
/// and — liquid glass only — the top bar on iPad and the vertical bar
/// strip on iPhone Duo (frosted keeps its bottom island there). See
/// SPEC.md Navigation and Floating Island Nav Bar sections.
class HomeScreen extends StatefulWidget {
  const HomeScreen({required this.navigationShell, super.key});

  final StatefulNavigationShell navigationShell;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _minimize = lg.GlassTabBarMinimizeController();

  @override
  void dispose() {
    _minimize.dispose();
    super.dispose();
  }

  void _goBranch(int index) {
    // Each tab owns its own scroll view, so a new tab starts expanded.
    _minimize.expand();
    widget.navigationShell.goBranch(index);
  }

  /// Feeds the tab's own (outermost, vertical) list to the minimize
  /// controller — the shell can't reach each tab's ScrollController.
  bool _onScroll(ScrollNotification notification) {
    if (notification.depth == 0) {
      _minimize.handleNotification(notification);
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final liquid = GlassStyleScope.of(context) == GlassStyle.liquid;
    final devicePlacement = navPlacementOf(context);
    // The iPad top bar and the iPhone Duo strip are liquid glass's; frosted
    // keeps its bottom island there, and stands it on end for the rail.
    final placement = liquid || devicePlacement == NavPlacement.rail
        ? devicePlacement
        : NavPlacement.bottom;
    final rail = placement == NavPlacement.rail;
    final ltr = Directionality.of(context) == TextDirection.ltr;
    // Minimizing on scroll is the iPhone liquid tab bar's behavior;
    // Android, Mac and the frosted island stay expanded.
    _minimize.behavior =
        liquid && Theme.of(context).platform == TargetPlatform.iOS
        ? lg.GlassBarMinimizeBehavior.onScrollDown
        : lg.GlassBarMinimizeBehavior.never;
    final shell = widget.navigationShell;
    return Scaffold(
      body: Stack(
        children: [
          // Same widgets around the shell in every placement, so resizing
          // across one (an iPad Split View drag) keeps every tab's state.
          NotificationListener<ScrollNotification>(
            onNotification: _onScroll,
            child: _ContentInset(
              inset: EdgeInsets.only(
                top: placement == NavPlacement.top
                    ? NavBarMetrics.topBarExtent
                    : 0,
                left: rail && ltr ? NavBarMetrics.railWidth : 0,
                right: rail && !ltr ? NavBarMetrics.railWidth : 0,
              ),
              child: shell,
            ),
          ),
          switch (placement) {
            NavPlacement.bottom => Positioned(
              bottom: 0,
              left: _navLeftInset(context),
              right: 0,
              child: liquid
                  ? FloatingNavBar(
                      currentIndex: shell.currentIndex,
                      onTabChanged: _goBranch,
                      minimizeController: _minimize,
                    )
                  : FrostedNavBar(
                      currentIndex: shell.currentIndex,
                      onTabChanged: _goBranch,
                    ),
            ),
            NavPlacement.top => Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: TopNavBar(
                currentIndex: shell.currentIndex,
                onTabChanged: _goBranch,
              ),
            ),
            NavPlacement.rail => Positioned.fill(
              child: liquid
                  ? RailNavBar(
                      currentIndex: shell.currentIndex,
                      onTabChanged: _goBranch,
                    )
                  : Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: FrostedRailNavBar(
                        currentIndex: shell.currentIndex,
                        onTabChanged: _goBranch,
                      ),
                    ),
            ),
            NavPlacement.verticalStrip => Positioned.fill(
              child: StripNavBar(
                currentIndex: shell.currentIndex,
                onTabChanged: _goBranch,
              ),
            ),
          },
        ],
      ),
    );
  }

  /// On a screen split by a hinge / half-open fold the nav bar sits on the
  /// right half, rather than being cut in two by the split.
  double _navLeftInset(BuildContext context) =>
      AppLayout.verticalSeparator(context)?.right ?? 0;
}

/// Pushes the tabs' content in by [inset] — down below [TopNavBar] on
/// iPad, over beside the rail. Every tab insets itself with a SafeArea, so
/// growing the padding is enough.
///
/// With nothing to add (the bottom bar and the Duo strip, whose space the
/// system already reserves) it returns [child] as is, so it never depends
/// on the ambient [MediaQuery] — which would rebuild it on every keyboard
/// frame. The shell keeps its state either way: go_router keys it with a
/// GlobalKey.
class _ContentInset extends StatelessWidget {
  const _ContentInset({required this.inset, required this.child});

  final EdgeInsets inset;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (inset == EdgeInsets.zero) return child;
    final media = MediaQuery.of(context);
    return MediaQuery(
      data: media.copyWith(padding: media.padding + inset),
      child: child,
    );
  }
}
