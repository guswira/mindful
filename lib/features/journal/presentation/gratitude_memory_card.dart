import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/theme/glass_theme.dart';
import '../../../shared/widgets/glass_card.dart';
import '../data/journal_entries_controller.dart';
import '../domain/gratitude_memory.dart';
import '../domain/journal_entry.dart';
import 'journal_labels.dart';
import 'journal_tab_list.dart';

/// Today's gratitude memory, picked by [pickGratitudeMemory].
final gratitudeMemoryProvider = Provider<GratitudeMemory?>(
  (ref) => pickGratitudeMemory(
    ref.watch(journalEntriesProvider).valueOrNull ?? const [],
    DateTime.now(),
  ),
);

/// "A good memory": a past gratitude entry resurfaced — a year or a month
/// ago today, else a random older one. Nothing when there's none. Tap →
/// the entry. See SPEC.md Mindfulness.
class GratitudeMemoryCard extends ConsumerWidget {
  const GratitudeMemoryCard({this.padding = EdgeInsets.zero, super.key});

  /// Around the card, so a missing memory leaves no gap.
  final EdgeInsets padding;

  String _when(AppLocalizations l10n, GratitudeMemory memory) =>
      switch (memory.kind) {
        GratitudeMemoryKind.yearAgo => l10n.gratitudeMemoryYearAgo,
        GratitudeMemoryKind.monthAgo => l10n.gratitudeMemoryMonthAgo,
        GratitudeMemoryKind.random => l10n.gratitudeMemoryFrom(
          DateFormat.yMMMd().format(memory.entry.date.toLocal()),
        ),
      };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final memory = ref.watch(gratitudeMemoryProvider);
    if (memory == null) {
      return const SizedBox.shrink();
    }
    final l10n = context.l10n;
    final glass = Theme.of(context).extension<GlassTheme>()!;
    final accent = glass.exerciseAccent;
    return Padding(
      padding: padding,
      child: GlassCard(
        padding: EdgeInsets.zero,
        child: InkWell(
          onTap: () => showJournalDetail(context, memory.entry),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      journalTypeIcon(JournalType.gratitude),
                      size: 18,
                      color: accent,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        l10n.gratitudeMemoryTitle,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: accent,
                        ),
                      ),
                    ),
                    Text(
                      _when(l10n, memory),
                      style: TextStyle(fontSize: 12, color: glass.textMuted),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  memory.entry.body.trim(),
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14,
                    fontStyle: FontStyle.italic,
                    color: Colors.white,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
