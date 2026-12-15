import 'package:flutter/material.dart';

import '../../core/constants/spacing.dart';

/// A tab's title (24 bold), with optional [actions] at the end.
///
/// One height whether or not there are actions, so on a two-pane screen
/// both columns start at the same spot on every tab.
class TabTitle extends StatelessWidget {
  const TabTitle(this.title, {this.actions = const [], super.key});

  final String title;
  final List<Widget> actions;

  /// Fits a [GlassIconButton] (38) so a title with buttons isn't taller.
  static const double height = 40;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          for (final (index, action) in actions.indexed) ...[
            if (index > 0) const SizedBox(width: Spacing.sm),
            action,
          ],
        ],
      ),
    );
  }
}
