import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/glass_theme.dart';
import '../../../../shared/services/ai_request_log.dart';
import '../../../../shared/widgets/glass_bottom_sheet.dart';
import '../../../../shared/widgets/glass_card.dart';
import '../../../../shared/widgets/section_header.dart';
import '../../../journal/presentation/journal_prompt_rows.dart';
import '../../../mindful/domain/weekly_reflection.dart';
import '../../../mindful/presentation/weekly_reflection_sheet.dart';
import '../../../money/domain/money_advice.dart';
import '../../../money/presentation/money_advice_sheet.dart';
import '../../domain/ai_history_merge.dart';
import 'ai_history_row.dart';
import 'recent_scans_section.dart';

/// Rows shown on the phone's AI tab before "View all".
const int aiHistoryPreviewCount = 3;

/// [records] (newest first) with a day label before each new day —
/// "Today", "Yesterday", else the date.
List<Object> aiHistoryItems(
  List<AiRequestRecord> records,
  DateTime now,
  AppLocalizations l10n,
) {
  final today = DateTime(now.year, now.month, now.day);
  final items = <Object>[];
  DateTime? lastDay;
  for (final record in records) {
    final local = record.startedAt.toLocal();
    final day = DateTime(local.year, local.month, local.day);
    if (day != lastDay) {
      final daysAgo = today.difference(day).inDays;
      items.add(switch (daysAgo) {
        0 => l10n.commonToday,
        1 => l10n.commonYesterday,
        _ => DateFormat.yMMMEd().format(day),
      });
      lastDay = day;
    }
    items.add(record);
  }
  return items;
}

Future<void> _confirmClear(BuildContext context, WidgetRef ref) async {
  final l10n = context.l10n;
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(l10n.aiHistoryClearTitle),
      content: Text(l10n.aiHistoryClearBody),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, false),
          child: Text(l10n.commonCancel),
        ),
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, true),
          child: Text(l10n.aiHistoryClear),
        ),
      ],
    ),
  );
  if (confirmed == true) {
    await ref.read(aiRequestLogProvider).clear();
  }
}

/// Reopens a stored reply read-only — the same sheet it first showed in.
/// A reply that no longer parses (an older app version's) opens nothing.
void _openResult(
  BuildContext context,
  AiRequestKind kind,
  Map<String, dynamic> result,
) {
  final Widget? sheet;
  try {
    sheet = switch (kind) {
      AiRequestKind.moneyAdvice => MoneyAdviceSheet(
        advice: MoneyAdvice.fromJson(result),
      ),
      AiRequestKind.weeklyReflection => WeeklyReflectionSheet(
        reflection: WeeklyReflection.fromJson(result),
      ),
      AiRequestKind.foodScan || AiRequestKind.journalPrompts => null,
    };
  } catch (error) {
    debugPrint('Unreadable stored AI reply: $error');
    return;
  }
  if (sheet case final open?) {
    showGlassBottomSheet<void>(context: context, builder: (_) => open);
  }
}

/// Every AI request, grouped by day, newest first, with "Clear" — the AI
/// tab's right column on big screens, and the "View all" sheet on phones.
/// See SPEC.md AI history.
class AiHistoryView extends ConsumerWidget {
  const AiHistoryView({this.padding = EdgeInsets.zero, super.key});

  final EdgeInsets padding;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final glass = Theme.of(context).extension<GlassTheme>()!;
    final logged = ref.watch(aiRequestHistoryProvider).valueOrNull ?? const [];
    final history = mergeAiHistory(
      logged,
      ref.watch(historyScansProvider).valueOrNull ?? const [],
    );
    final records = history.records;
    final items = aiHistoryItems(records, DateTime.now(), l10n);
    return ListView.builder(
      padding: padding,
      itemCount: items.length + 1,
      itemBuilder: (context, index) {
        if (index == 0) {
          return _Header(
            // Clears the log only — saved scans stay (they're the scans).
            onClear: logged.isEmpty ? null : () => _confirmClear(context, ref),
            empty: records.isEmpty,
          );
        }
        return switch (items[index - 1]) {
          final String day => Padding(
            padding: const EdgeInsets.fromLTRB(4, 16, 4, 8),
            child: Text(
              day,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: glass.aiAccent,
              ),
            ),
          ),
          final AiRequestRecord record => Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: GlassCard(
              padding: EdgeInsets.zero,
              child: AiHistoryRow(
                record: record,
                onTap: switch ((history.scanFor[record.id], record.result)) {
                  (final scan?, _) => () => showSavedScan(context, scan),
                  (null, final result?) => () => _openResult(
                    context,
                    record.kind,
                    result,
                  ),
                  _ => null,
                },
              ),
            ),
          ),
          _ => const SizedBox.shrink(),
        };
      },
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.onClear, required this.empty});

  final VoidCallback? onClear;
  final bool empty;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final glass = Theme.of(context).extension<GlassTheme>()!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                l10n.aiHistoryTitle,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            if (onClear != null)
              IconButton(
                onPressed: onClear,
                tooltip: l10n.aiHistoryClear,
                icon: Icon(Icons.delete_outline, color: glass.textMuted),
              ),
          ],
        ),
        Text(
          empty ? l10n.aiHistoryEmpty : l10n.aiHistoryNote,
          style: TextStyle(fontSize: 12, color: glass.textMuted),
        ),
      ],
    );
  }
}

/// The phone AI tab's history: the latest few requests and "View all" →
/// [AiHistoryView] in a sheet. Nothing until the first request.
class AiHistorySection extends ConsumerWidget {
  const AiHistorySection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final records = ref.watch(aiRequestHistoryProvider).valueOrNull ?? const [];
    if (records.isEmpty) {
      return const SizedBox.shrink();
    }
    final latest = records.take(aiHistoryPreviewCount).toList();
    return Padding(
      padding: const EdgeInsets.only(top: 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(
            title: l10n.aiHistoryTitle,
            actionLabel: l10n.commonViewAll,
            onAction: () => showGlassBottomSheet<void>(
              context: context,
              builder: (_) =>
                  const SizedBox(height: 560, child: AiHistoryView()),
            ),
          ),
          GlassCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                for (final (index, record) in latest.indexed) ...[
                  if (index > 0) const PromptRowDivider(),
                  AiHistoryRow(
                    record: record,
                    onTap: switch (record.result) {
                      final result? => () => _openResult(
                        context,
                        record.kind,
                        result,
                      ),
                      null => null,
                    },
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
