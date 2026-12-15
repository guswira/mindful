import 'package:flutter/material.dart';

import '../../../shared/widgets/detail_selection.dart';
import '../../../shared/widgets/split_tab_layout.dart';
import 'detail_pane.dart';

/// A tab's scrolling list, plus — on a tablet or in landscape
/// (AppLayout.isTwoPane, via [SplitTabLayout]) — a [DetailPane] beside it that tapped tasks
/// and routines open in, instead of a sheet or page. Used by the Home and
/// Tasks & Routines tabs.
class ListDetailLayout extends StatefulWidget {
  const ListDetailLayout({
    required this.listBuilder,
    this.padding = defaultPadding,
    this.header,
    super.key,
  });

  /// The list, given the padding to use: [padding] on its own, without the
  /// right edge when the pane sits beside it.
  final Widget Function(EdgeInsets padding) listBuilder;

  /// The tab's list padding. The pane gets the same top and bottom, so its
  /// card lines up with the list's first item and clears the nav bar too.
  final EdgeInsets padding;

  /// Two-pane only: spans the list and the pane, like every split tab's
  /// title (see [SplitTabLayout.header]). On a phone the list carries it.
  final Widget Function(EdgeInsets padding)? header;

  /// Every split tab's padding — 88 at the bottom clears the nav bar.
  static const EdgeInsets defaultPadding = SplitTabLayout.tabPadding;

  @override
  State<ListDetailLayout> createState() => _ListDetailLayoutState();
}

class _ListDetailLayoutState extends State<ListDetailLayout> {
  /// Kept while switching tabs (the shell keeps tabs alive) and while the
  /// window is narrowed or the device rotated, so going wide again brings
  /// the same item back.
  DetailSelection? _selection;

  void _select(DetailSelection selection) =>
      setState(() => _selection = selection);

  void _clear() => setState(() => _selection = null);

  @override
  Widget build(BuildContext context) {
    return SplitTabLayout(
      padding: widget.padding,
      single: widget.listBuilder,
      primary: _buildList,
      secondary: _buildPane,
      header: widget.header,
      // The list is what scrolls; the pane is a single card.
      navScrollFrom: SplitColumn.primary,
    );
  }

  /// The list, telling its rows to open items in the pane.
  Widget _buildList(EdgeInsets padding) => DetailSelectionScope(
    selected: _selection,
    onSelect: _select,
    child: widget.listBuilder(padding),
  );

  Widget _buildPane(EdgeInsets padding) => Padding(
    padding: padding,
    child: DetailPane(selection: _selection, onCleared: _clear),
  );
}
