import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/theme/glass_theme.dart';
import '../../../shared/services/gemini_service.dart';
import '../../ai/domain/food_scan_exception.dart';
import '../../ai/presentation/food_scan_retry.dart';
import '../../mindful/domain/weekly_reflection.dart';
import '../../mindful/presentation/mindful_providers.dart';
import '../../mindful/presentation/widgets/checkin_tag_chip.dart';
import '../data/journal_entries_controller.dart';
import '../domain/journal_entry.dart';

/// "Suggest a prompt": on tap only, asks Gemini for three prompts fitting
/// the entry [type], today's weather and word, and the last few entries
/// ([buildPromptContext]); picking one hands it to [onSelected] (tap again
/// to drop it). Nothing is stored beyond the AI history.
class JournalPromptSuggestions extends ConsumerStatefulWidget {
  const JournalPromptSuggestions({
    required this.type,
    required this.selected,
    required this.onSelected,
    super.key,
  });

  final JournalType type;
  final String? selected;
  final ValueChanged<String?> onSelected;

  @override
  ConsumerState<JournalPromptSuggestions> createState() =>
      _JournalPromptSuggestionsState();
}

class _JournalPromptSuggestionsState
    extends ConsumerState<JournalPromptSuggestions> {
  List<String> _prompts = const [];
  bool _loading = false;

  Future<void> _suggest() async {
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    setState(() => _loading = true);
    final today = ref.read(todayCheckinsProvider);
    final promptContext = buildPromptContext(
      type: widget.type,
      recentEntries: ref.read(journalEntriesProvider).valueOrNull ?? const [],
      latestCheckin: today.isEmpty ? null : today.last,
      todayIntention: ref.read(todayIntentionProvider).valueOrNull,
    );
    try {
      final prompts = await ref
          .read(geminiServiceProvider)
          .suggestJournalPrompts(promptContext);
      if (!mounted) return;
      setState(() => _prompts = prompts);
    } on FoodScanException catch (error) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(l10n.journalPromptsFailed(foodScanMessage(error))),
        ),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final glass = Theme.of(context).extension<GlassTheme>()!;
    if (_prompts.isEmpty) {
      return Align(
        alignment: Alignment.centerLeft,
        child: TextButton.icon(
          onPressed: _loading ? null : _suggest,
          icon: _loading
              ? SizedBox.square(
                  dimension: 14,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: glass.aiAccent,
                  ),
                )
              : Icon(Icons.lightbulb_outline, size: 18, color: glass.aiAccent),
          label: Text(
            _loading
                ? l10n.journalSuggestingPrompts
                : l10n.journalSuggestPrompt,
            style: TextStyle(color: glass.aiAccent, fontSize: 13),
          ),
        ),
      );
    }
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final prompt in _prompts)
          CheckinTagChip(
            label: prompt,
            selected: prompt == widget.selected,
            color: glass.aiAccent,
            onTap: () =>
                widget.onSelected(prompt == widget.selected ? null : prompt),
          ),
      ],
    );
  }
}
