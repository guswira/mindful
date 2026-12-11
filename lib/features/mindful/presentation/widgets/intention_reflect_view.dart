import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/spacing.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/glass_theme.dart';
import '../../../../shared/widgets/sheet_header.dart';
import '../../../../shared/widgets/tinted_pill.dart';
import '../../domain/daily_intention.dart';
import '../intention_sheet.dart';
import '../mindful_labels.dart';
import '../mindful_providers.dart';

/// "Did you live it?" — three answers for today's word; the picked one
/// lights up with a kind reply. "Change word" swaps to [IntentionSheet].
class IntentionReflectView extends ConsumerWidget {
  const IntentionReflectView({super.key});

  /// The sheet's own context is gone once popped, so the next sheet opens
  /// from the navigator's.
  void _changeWord(BuildContext context) {
    final navigator = Navigator.of(context)..pop();
    showIntentionSheet(navigator.context);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final glass = Theme.of(context).extension<GlassTheme>()!;
    final intention = ref.watch(todayIntentionProvider).valueOrNull;
    final answer = intention?.reflection;
    return SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SheetHeader(
            title: l10n.intentionReflectTitle,
            onClose: () => Navigator.pop(context),
          ),
          IntentionWordPreview(word: intention?.word ?? ''),
          const SizedBox(height: Spacing.md),
          Row(
            children: [
              for (final reflection in IntentionReflection.values)
                Expanded(
                  child: _AnswerTile(
                    reflection: reflection,
                    selected: answer == reflection,
                    onTap: () => ref
                        .read(todayIntentionProvider.notifier)
                        .reflect(reflection),
                  ),
                ),
            ],
          ),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 250),
            child: answer == null
                ? const SizedBox(height: Spacing.lg)
                : Padding(
                    key: ValueKey(answer),
                    padding: const EdgeInsets.symmetric(vertical: Spacing.md),
                    child: Text(
                      reflectionReply(l10n, answer),
                      style: TextStyle(
                        fontSize: 14,
                        fontStyle: FontStyle.italic,
                        color: glass.journalAccent,
                      ),
                    ),
                  ),
          ),
          Row(
            children: [
              TextButton(
                onPressed: () => _changeWord(context),
                child: Text(
                  l10n.intentionChange,
                  style: TextStyle(color: glass.textSecondary),
                ),
              ),
              const Spacer(),
              if (answer != null)
                TintedPill(
                  label: l10n.commonDone,
                  color: glass.journalAccent,
                  onTap: () => Navigator.pop(context),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _AnswerTile extends StatelessWidget {
  const _AnswerTile({
    required this.reflection,
    required this.selected,
    required this.onTap,
  });

  final IntentionReflection reflection;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final glass = Theme.of(context).extension<GlassTheme>()!;
    final color = glass.journalAccent;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Spacing.xs),
      child: Semantics(
        button: true,
        selected: selected,
        child: GestureDetector(
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(vertical: Spacing.md),
            decoration: BoxDecoration(
              color: selected ? color.withValues(alpha: 0.2) : glass.cardColor,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: selected
                    ? color.withValues(alpha: 0.6)
                    : glass.cardBorder,
                width: selected ? 1 : 0.5,
              ),
            ),
            child: Column(
              children: [
                AnimatedScale(
                  scale: selected ? 1.2 : 1,
                  duration: MediaQuery.disableAnimationsOf(context)
                      ? Duration.zero
                      : const Duration(milliseconds: 500),
                  curve: Curves.elasticOut,
                  child: Icon(reflectionIcon(reflection), color: color),
                ),
                const SizedBox(height: 6),
                Text(
                  reflectionLabel(context.l10n, reflection),
                  style: const TextStyle(fontSize: 13, color: Colors.white),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
