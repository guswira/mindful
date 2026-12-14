import 'package:flutter/material.dart';

import '../../../../core/constants/spacing.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/platform/platform_features.dart';
import '../../../../core/theme/glass_theme.dart';
import '../../../../shared/widgets/glass_bottom_sheet.dart';
import '../../../../shared/widgets/glass_card.dart';
import '../../../journal/presentation/add_journal_sheet.dart';
import '../../../journal/presentation/journal_prompt_rows.dart';
import '../../../mindful/presentation/weekly_reflection_flow.dart';
import '../../../money/presentation/money_advice_flow.dart';

/// "AI features": every AI feature as one row of a single list — food
/// calorie check, money advice for this month, the weekly reflection and
/// journal prompts (opens the journal sheet, where "Suggest a prompt"
/// lives). Each sends only when tapped. See SPEC.md AI Lab.
class AiFeaturesCard extends StatelessWidget {
  const AiFeaturesCard({
    required this.onOpenCamera,
    required this.onPickFromGallery,
    super.key,
  });

  final VoidCallback onOpenCamera;
  final VoidCallback onPickFromGallery;

  /// Phones choose camera or gallery; elsewhere there's only the gallery.
  Future<void> _scanFood(BuildContext context) async {
    if (!isPhonePlatform) {
      onPickFromGallery();
      return;
    }
    final l10n = context.l10n;
    final useCamera = await showModalBottomSheet<bool>(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: Text(l10n.journalPhotoCamera),
              onTap: () => Navigator.pop(sheetContext, true),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: Text(l10n.aiChooseFromGallery),
              onTap: () => Navigator.pop(sheetContext, false),
            ),
          ],
        ),
      ),
    );
    if (useCamera == null) return;
    useCamera ? onOpenCamera() : onPickFromGallery();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final glass = Theme.of(context).extension<GlassTheme>()!;
    final accent = glass.aiAccent;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.aiFeaturesTitle,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: Spacing.md - 4),
        GlassCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              PromptRow(
                icon: Icons.photo_camera_outlined,
                iconColor: accent,
                title: l10n.aiFoodCheckerTitle,
                subtitle: l10n.aiFeatureScanSubtitle,
                pillLabel: l10n.aiFeatureScanAction,
                pillColor: accent,
                onTap: () => _scanFood(context),
              ),
              const PromptRowDivider(),
              PromptRow(
                icon: Icons.account_balance_wallet_outlined,
                iconColor: glass.moneyAccent,
                title: l10n.aiHistoryMoneyAdvice,
                subtitle: l10n.aiFeatureAdviceSubtitle,
                pillLabel: l10n.aiFeatureAdviceAction,
                pillColor: accent,
                onTap: () => requestMoneyAdvice(context, month: DateTime.now()),
              ),
              const PromptRowDivider(),
              PromptRow(
                icon: Icons.auto_stories_outlined,
                iconColor: glass.journalAccent,
                title: l10n.reflectWeekTitle,
                subtitle: l10n.reflectWeekSubtitle,
                pillLabel: l10n.reflectWeekAction,
                pillColor: accent,
                onTap: () => requestWeeklyReflection(context),
              ),
              const PromptRowDivider(),
              PromptRow(
                icon: Icons.lightbulb_outline,
                iconColor: glass.exerciseAccent,
                title: l10n.aiHistoryPrompts,
                subtitle: l10n.aiFeaturePromptsSubtitle,
                pillLabel: l10n.aiFeaturePromptsAction,
                pillColor: accent,
                onTap: () => showGlassBottomSheet<void>(
                  context: context,
                  builder: (_) => const AddJournalSheet(),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
