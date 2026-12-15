import 'package:flutter/material.dart';

/// A routine row: [leading] icon, [name] and its action [pills].
///
/// Up to [inlinePillLimit] pills sit beside the name; more wrap onto lines
/// under it, so a routine with many actions never squeezes its name away
/// (and every action stays one tap from the list).
class RoutineRowLayout extends StatelessWidget {
  const RoutineRowLayout({
    required this.leading,
    required this.leadingGap,
    required this.name,
    required this.pills,
    super.key,
  });

  /// The most pills shown on the name's line.
  static const inlinePillLimit = 2;

  static const _pillGap = 6.0;

  final Widget leading;
  final double leadingGap;
  final Widget name;
  final List<Widget> pills;

  @override
  Widget build(BuildContext context) {
    if (pills.length <= inlinePillLimit) {
      return Row(
        children: [
          leading,
          SizedBox(width: leadingGap),
          Expanded(child: name),
          for (final pill in pills)
            Padding(
              padding: const EdgeInsets.only(left: _pillGap),
              child: pill,
            ),
        ],
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        leading,
        SizedBox(width: leadingGap),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              name,
              const SizedBox(height: _pillGap),
              Wrap(spacing: _pillGap, runSpacing: _pillGap, children: pills),
            ],
          ),
        ),
      ],
    );
  }
}
