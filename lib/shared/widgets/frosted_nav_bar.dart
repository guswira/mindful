import 'dart:ui';

import 'package:flutter/material.dart';

import '../../core/constants/layout.dart';
import '../../core/theme/glass_style.dart';
import 'frosted_write_button.dart';
import 'nav_tabs.dart';

/// The frosted nav island (5 tabs: Home, Tasks & Routines, Mindfulness,
/// Money, AI) + write button — [GlassStyle.frosted]'s nav at the bottom
/// ([FrostedRailNavBar] is the same island on the leading edge). See
/// SPEC.md Floating Island Nav Bar → Frosted.
class FrostedNavBar extends StatelessWidget {
  const FrostedNavBar({
    required this.currentIndex,
    required this.onTabChanged,
    super.key,
  });

  final int currentIndex;
  final ValueChanged<int> onTabChanged;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 0, 14, 12),
        // Centered and capped on Mac/iPad rather than stretched across the
        // window; a phone is narrower than the cap.
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: AppLayout.maxNavWidth),
            child: Row(
              children: [
                Expanded(
                  child: _NavIsland(
                    currentIndex: currentIndex,
                    onTabChanged: onTabChanged,
                  ),
                ),
                const SizedBox(width: 10),
                FrostedWriteButton(tabIndex: currentIndex),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The navigation rail in the frosted style ([NavPlacement.rail] —
/// Android tablets, desktop-size Mac / browser windows): the write button
/// at the top of the leading edge, the island stood on end below it,
/// centered on the screen's height. [NavBarMetrics.railWidth] wide; the
/// shell pushes the content over by that much.
class FrostedRailNavBar extends StatelessWidget {
  const FrostedRailNavBar({
    required this.currentIndex,
    required this.onTabChanged,
    super.key,
  });

  final int currentIndex;
  final ValueChanged<int> onTabChanged;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      right: false,
      child: SizedBox(
        width: NavBarMetrics.railWidth,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 24),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Align(
                alignment: Alignment.topCenter,
                child: FrostedWriteButton(
                  tabIndex: currentIndex,
                  radialMenu: false,
                ),
              ),
              _NavIsland(
                currentIndex: currentIndex,
                onTabChanged: onTabChanged,
                direction: Axis.vertical,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavIsland extends StatelessWidget {
  const _NavIsland({
    required this.currentIndex,
    required this.onTabChanged,
    this.direction = Axis.horizontal,
  });

  final int currentIndex;
  final ValueChanged<int> onTabChanged;

  /// Along the bottom bar, or stood on end in the rail.
  final Axis direction;

  @override
  Widget build(BuildContext context) {
    final horizontal = direction == Axis.horizontal;
    final items = [
      for (final (index, tab) in navTabSpecs(context).indexed)
        _NavItem(
          icon: tab.icon,
          label: tab.label,
          active: currentIndex == index,
          activeColor: tab.accent,
          onTap: () => onTabChanged(index),
        ),
    ];
    return ClipRRect(
      borderRadius: BorderRadius.circular(28),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
        child: Container(
          padding: horizontal
              ? const EdgeInsets.symmetric(horizontal: 10, vertical: 11)
              : const EdgeInsets.symmetric(horizontal: 11, vertical: 10),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.09),
            borderRadius: BorderRadius.circular(28),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.18),
              width: 0.5,
            ),
          ),
          child: horizontal
              ? Row(children: [for (final item in items) Expanded(child: item)])
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (final item in items)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        child: item,
                      ),
                  ],
                ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.label,
    required this.active,
    required this.activeColor,
    required this.onTap,
  });

  final IconData icon;

  /// Screen-reader name for the tab — the island shows icons only.
  final String label;
  final bool active;
  final Color activeColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = active ? activeColor : Colors.white.withValues(alpha: 0.28);
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 20, color: color, semanticLabel: label),
          const SizedBox(height: 6),
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: active ? 16 : 4,
            height: 4,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(2),
              color: active ? activeColor : Colors.transparent,
            ),
          ),
        ],
      ),
    );
  }
}
