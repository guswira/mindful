import 'package:flutter/material.dart';

import '../../../../core/theme/glass_theme.dart';

/// A toggleable tag pill, tinted [color] while [selected].
class CheckinTagChip extends StatelessWidget {
  const CheckinTagChip({
    required this.label,
    required this.selected,
    required this.color,
    this.onTap,
    super.key,
  });

  final String label;
  final bool selected;
  final Color color;

  /// Null = display only (the detail sheet).
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final glass = Theme.of(context).extension<GlassTheme>()!;
    return Semantics(
      button: onTap != null,
      selected: selected,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          decoration: BoxDecoration(
            color: selected ? color.withValues(alpha: 0.2) : glass.cardColor,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: selected ? color.withValues(alpha: 0.5) : glass.cardBorder,
              width: 0.5,
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              color: selected ? Colors.white : glass.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}
