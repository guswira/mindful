import 'package:flutter/material.dart';

import '../../../../core/constants/spacing.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/glass_theme.dart';
import '../../../../shared/widgets/tinted_pill.dart';

/// A pause practice laid out like a breathing session: the practice in the
/// middle and one pill at the bottom. Tapping the middle (or Start) begins
/// it; once [started], the middle does the practice's own [onTap] and the
/// pill reads Finish, ending early.
class PracticeFrame extends StatelessWidget {
  const PracticeFrame({
    required this.started,
    required this.onStart,
    required this.onFinish,
    required this.child,
    this.onTap,
    super.key,
  });

  final bool started;
  final VoidCallback onStart;
  final VoidCallback onFinish;

  /// The middle's tap once started (count a sense, skip a step); null when
  /// the practice runs on its own.
  final VoidCallback? onTap;

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final glass = Theme.of(context).extension<GlassTheme>()!;
    final l10n = context.l10n;
    return Column(
      children: [
        Expanded(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: started ? onTap : onStart,
            child: child,
          ),
        ),
        const SizedBox(height: Spacing.md),
        SizedBox(
          width: double.infinity,
          child: TintedPill(
            label: started ? l10n.breathingFinish : l10n.breathingStart,
            color: started ? Colors.white : glass.exerciseAccent,
            onTap: started ? onFinish : onStart,
          ),
        ),
      ],
    );
  }
}
