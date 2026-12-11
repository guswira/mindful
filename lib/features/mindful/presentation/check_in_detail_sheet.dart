import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/constants/spacing.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/theme/glass_theme.dart';
import '../../../shared/widgets/glass_bottom_sheet.dart';
import '../../../shared/widgets/sheet_header.dart';
import '../../../shared/widgets/tinted_pill.dart';
import '../domain/mood_checkin.dart';
import 'mindful_labels.dart';
import 'mindful_providers.dart';
import 'widgets/checkin_tag_chip.dart';

/// Opens [CheckInDetailSheet] for [checkin].
Future<void> showCheckInDetail(BuildContext context, MoodCheckin checkin) =>
    showGlassBottomSheet(
      context: context,
      builder: (_) => CheckInDetailSheet(checkin: checkin),
    );

/// One check-in: weather, time, tags, note — and Delete.
class CheckInDetailSheet extends ConsumerWidget {
  const CheckInDetailSheet({required this.checkin, super.key});

  final MoodCheckin checkin;

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.checkInDeleteTitle),
        content: Text(l10n.checkInDeleteBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(l10n.commonCancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(l10n.commonDelete),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref.read(moodCheckinsProvider.notifier).delete(checkin);
      if (!context.mounted) return;
      Navigator.pop(context);
    } catch (error) {
      debugPrint('Check-in delete failed: $error');
      messenger.showSnackBar(SnackBar(content: Text(l10n.checkInDeleteError)));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final glass = Theme.of(context).extension<GlassTheme>()!;
    final color = weatherColor(checkin.weather, glass);
    final note = checkin.note;
    return SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SheetHeader(
            title: DateFormat.MMMEd().add_jm().format(
              checkin.checkedAt.toLocal(),
            ),
            onClose: () => Navigator.pop(context),
          ),
          Row(
            children: [
              Icon(weatherIcon(checkin.weather), size: 40, color: color),
              const SizedBox(width: Spacing.md),
              Text(
                weatherLabel(l10n, checkin.weather),
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ],
          ),
          if (checkin.tags.isNotEmpty) ...[
            const SizedBox(height: Spacing.md),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final tag in checkin.tags)
                  CheckinTagChip(
                    label: checkinTagLabel(l10n, tag),
                    selected: true,
                    color: color,
                  ),
              ],
            ),
          ],
          if (note != null) ...[
            const SizedBox(height: Spacing.md),
            Text(note, style: const TextStyle(color: Colors.white)),
          ],
          const SizedBox(height: Spacing.lg),
          SizedBox(
            width: double.infinity,
            child: TintedPill(
              label: l10n.commonDelete,
              icon: Icons.delete_outline,
              color: glass.moneySpending,
              onTap: () => _delete(context, ref),
            ),
          ),
        ],
      ),
    );
  }
}
