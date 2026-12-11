import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/glass_theme.dart';
import '../../domain/daily_intention.dart';
import '../intention_sheet.dart';
import '../mindful_labels.dart';
import '../mindful_providers.dart';

/// Today's word under Home's greeting — inviting one, showing it, asking
/// "Did you live it?" in the evening, then resting. See SPEC.md Mindful
/// moments.
class IntentionPill extends ConsumerWidget {
  const IntentionPill({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(todayIntentionProvider);
    // Nothing until loaded, so a set word never flashes the invite.
    if (!async.hasValue) {
      return const SizedBox.shrink();
    }
    final intention = async.value;
    final phase = intentionPhase(intention, DateTime.now());
    final l10n = context.l10n;
    final glass = Theme.of(context).extension<GlassTheme>()!;
    final (icon, label) = switch (phase) {
      IntentionPhase.unset => (Icons.flag_outlined, l10n.intentionPickTitle),
      IntentionPhase.set => (
        Icons.flag_rounded,
        l10n.intentionTodayPill(intention?.word ?? ''),
      ),
      IntentionPhase.reflect => (
        Icons.nightlight_outlined,
        l10n.intentionReflectPill(intention?.word ?? ''),
      ),
      IntentionPhase.done => (
        reflectionIcon(intention?.reflection ?? IntentionReflection.lived),
        intention?.word ?? '',
      ),
    };
    return Align(
      alignment: Alignment.centerLeft,
      child: _Pill(
        icon: icon,
        label: label,
        color: glass.journalAccent,
        filled: phase != IntentionPhase.unset,
        onTap: () => showIntentionSheet(
          context,
          reflect:
              phase == IntentionPhase.reflect || phase == IntentionPhase.done,
        ),
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({
    required this.icon,
    required this.label,
    required this.color,
    required this.filled,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color color;

  /// Tinted once a word is set; just an outline while inviting one.
  final bool filled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          decoration: BoxDecoration(
            color: filled ? color.withValues(alpha: 0.16) : null,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: color.withValues(alpha: 0.4), width: 0.5),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 16, color: color),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: color,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
