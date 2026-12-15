import 'package:flutter/material.dart';

import '../../core/constants/layout.dart';
import '../../core/constants/spacing.dart';

/// Which column of a [SplitTabLayout] feeds the shell its scroll
/// notifications — the iPhone tab bar minimizes on the tab's depth-0
/// scrolls, and two scroll views side by side would fight over it.
enum SplitColumn { primary, secondary }

/// A tab that is one scrolling column on a phone and two columns side by
/// side where [AppLayout.isTwoPane] — a tablet, a Mac or browser window, a
/// phone in landscape, or a screen split by a hinge (one column per
/// screen, nothing under the separator). Each column scrolls on its own.
///
/// The tab's content stays in one place: [single] is today's phone
/// column, [primary] / [secondary] the same parts split in two. Each
/// builder gets the padding to use; a two-pane [header] spans both
/// columns above them, which then start at the top with no padding of
/// their own.
class SplitTabLayout extends StatelessWidget {
  const SplitTabLayout({
    required this.single,
    required this.primary,
    required this.secondary,
    this.header,
    this.padding = EdgeInsets.zero,
    this.gap = paneGap,
    this.navScrollFrom = SplitColumn.secondary,
    super.key,
  });

  /// The phone layout: everything in one column.
  final Widget Function(EdgeInsets padding) single;

  /// The left column (the start one).
  final Widget Function(EdgeInsets padding) primary;

  /// The right column.
  final Widget Function(EdgeInsets padding) secondary;

  /// Shown above both columns in two-pane only (the phone column carries
  /// its own header).
  final Widget Function(EdgeInsets padding)? header;

  /// The tab's padding, split between the columns side by side: the
  /// primary loses its right edge and the secondary its left, with [gap]
  /// between them.
  final EdgeInsets padding;

  /// Every tab splits the same way, so switching tabs never moves the
  /// columns: [primaryFlex] : [secondaryFlex], [paneGap] apart.
  static const int primaryFlex = 3;
  static const int secondaryFlex = 2;

  /// Between the columns — the same as a tab's side padding.
  static const double paneGap = 20;

  /// A tab's padding: [paneGap] at the sides, 20 on top and 88 at the
  /// bottom to clear the nav bar.
  static const EdgeInsets tabPadding = EdgeInsets.fromLTRB(
    paneGap,
    20,
    paneGap,
    88,
  );

  /// Space under a two-pane [header] before the columns start.
  static const double headerGap = Spacing.md;

  /// Usually [paneGap]; a tab whose sections pad themselves passes 0.
  final double gap;

  /// The column whose scrolling minimizes the tab bar; the other one's
  /// scroll notifications stop at the column.
  final SplitColumn navScrollFrom;

  @override
  Widget build(BuildContext context) {
    if (!AppLayout.isTwoPane(context)) {
      return single(padding);
    }
    final separator = AppLayout.verticalSeparator(context);
    final header = this.header;
    final columnPadding = header == null ? padding : padding.copyWith(top: 0);
    final columns = separator == null
        ? _sideBySide(columnPadding)
        : LayoutBuilder(
            builder: (context, constraints) => _aroundSeparator(
              context,
              constraints,
              separator,
              columnPadding,
            ),
          );
    if (header == null) {
      return columns;
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        header(padding.copyWith(bottom: headerGap)),
        Expanded(child: columns),
      ],
    );
  }

  Widget _column(SplitColumn column, Widget child) => column == navScrollFrom
      ? child
      : NotificationListener<ScrollNotification>(
          onNotification: (_) => true,
          child: child,
        );

  /// One continuous screen, split [primaryFlex] : [secondaryFlex].
  Widget _sideBySide(EdgeInsets padding) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Expanded(
        flex: primaryFlex,
        child: _column(
          SplitColumn.primary,
          primary(padding.copyWith(right: 0)),
        ),
      ),
      SizedBox(width: gap),
      Expanded(
        flex: secondaryFlex,
        child: _column(
          SplitColumn.secondary,
          secondary(padding.copyWith(left: 0)),
        ),
      ),
    ],
  );

  /// A screen split by a hinge or half-open fold: the primary column fills
  /// the left screen and the secondary the right.
  ///
  /// [separator] is in screen coordinates; the layout spans the window
  /// (AppLayout.listDetailMaxWidth) and any safe-area inset is symmetric,
  /// so its left edge sits half the leftover width in.
  Widget _aroundSeparator(
    BuildContext context,
    BoxConstraints constraints,
    Rect separator,
    EdgeInsets padding,
  ) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final left = (screenWidth - constraints.maxWidth) / 2;
    final primaryWidth = (separator.left - left).clamp(
      0.0,
      constraints.maxWidth,
    );
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: primaryWidth,
          child: _column(SplitColumn.primary, primary(padding)),
        ),
        SizedBox(width: separator.width),
        Expanded(child: _column(SplitColumn.secondary, secondary(padding))),
      ],
    );
  }
}
