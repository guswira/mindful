import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/glass_theme.dart';
import '../../../../shared/services/ai_request_log.dart';
import '../../domain/food_scan_exception.dart';

/// [kind]'s label ("Food scan", "Money advice").
String aiRequestKindLabel(AppLocalizations l10n, AiRequestKind kind) =>
    switch (kind) {
      AiRequestKind.foodScan => l10n.aiHistoryFoodScan,
      AiRequestKind.moneyAdvice => l10n.aiHistoryMoneyAdvice,
      AiRequestKind.weeklyReflection => l10n.aiHistoryReflection,
      AiRequestKind.journalPrompts => l10n.aiHistoryPrompts,
    };

IconData _kindIcon(AiRequestKind kind) => switch (kind) {
  AiRequestKind.foodScan => Icons.restaurant_outlined,
  AiRequestKind.moneyAdvice => Icons.account_balance_wallet_outlined,
  AiRequestKind.weeklyReflection => Icons.auto_stories_outlined,
  AiRequestKind.journalPrompts => Icons.lightbulb_outline,
};

/// Why a failed request failed, in a word or two.
String _failureLabel(AppLocalizations l10n, String? errorType) =>
    switch (FoodScanErrorType.values.asNameMap()[errorType]) {
      FoodScanErrorType.timeout => l10n.aiHistoryTimeout,
      FoodScanErrorType.networkError => l10n.aiHistoryOffline,
      FoodScanErrorType.busy => l10n.aiHistoryBusy,
      FoodScanErrorType.apiError => l10n.aiHistoryApiError,
      FoodScanErrorType.notFood => l10n.aiHistoryNoResult,
      _ => l10n.aiHistoryFailed,
    };

/// One AI request: what it was for and what came back, when and how long
/// it took, which model answered and the tokens used, and how it ended.
class AiHistoryRow extends StatelessWidget {
  const AiHistoryRow({required this.record, this.onTap, super.key});

  final AiRequestRecord record;

  /// Opens what came back (a saved scan); null = not tappable.
  final VoidCallback? onTap;

  String _title(AppLocalizations l10n) {
    final summary = record.summary;
    final calories = record.calories;
    if (summary == null || summary.isEmpty) {
      return aiRequestKindLabel(l10n, record.kind);
    }
    return calories == null ? summary : l10n.aiHistoryKcal(summary, calories);
  }

  String _details(AppLocalizations l10n) {
    final seconds = record.duration.inMilliseconds / 1000;
    final parts = [
      DateFormat.jm().format(record.startedAt.toLocal()),
      // Zero for a saved scan whose request wasn't logged.
      if (record.duration > Duration.zero)
        l10n.aiHistorySeconds(seconds.toStringAsFixed(1)),
      ?record.model,
      if (record.promptTokens != null && record.replyTokens != null)
        l10n.aiHistoryTokens(record.promptTokens!, record.replyTokens!),
    ];
    return parts.join(' · ');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final glass = Theme.of(context).extension<GlassTheme>()!;
    final (statusIcon, statusColor, statusLabel) = switch (record.outcome) {
      AiRequestOutcome.success => (
        Icons.check_circle_outline,
        glass.moneyAccent,
        l10n.aiHistorySuccess,
      ),
      AiRequestOutcome.empty => (
        Icons.remove_circle_outline,
        glass.textMuted,
        l10n.aiHistoryNoResult,
      ),
      AiRequestOutcome.failed => (
        Icons.error_outline,
        glass.moneySpending,
        _failureLabel(l10n, record.errorType),
      ),
    };
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 36,
              height: 36,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: glass.aiAccent.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                _kindIcon(record.kind),
                size: 18,
                color: glass.aiAccent,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _title(l10n),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    _details(l10n),
                    style: TextStyle(fontSize: 11, color: glass.textMuted),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Tooltip(
              message: statusLabel,
              child: Column(
                children: [
                  Icon(statusIcon, size: 18, color: statusColor),
                  const SizedBox(height: 2),
                  Text(
                    statusLabel,
                    style: TextStyle(fontSize: 10, color: statusColor),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
