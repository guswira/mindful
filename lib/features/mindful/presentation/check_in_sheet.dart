import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/spacing.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/theme/glass_theme.dart';
import '../../../shared/widgets/glass_bottom_sheet.dart';
import '../../../shared/widgets/shake_widget.dart';
import '../../../shared/widgets/sheet_header.dart';
import '../../../shared/widgets/tinted_pill.dart';
import '../domain/inner_weather.dart';
import 'mindful_labels.dart';
import 'mindful_providers.dart';
import 'widgets/checkin_tag_chip.dart';
import 'widgets/weather_grid.dart';

/// Opens [CheckInSheet].
Future<void> showCheckInSheet(BuildContext context) => showGlassBottomSheet(
  context: context,
  builder: (_) => const CheckInSheet(),
);

/// "What's the weather inside?" — pick a weather, optionally what's
/// behind it and a note, then check in. See SPEC.md Mindful moments.
class CheckInSheet extends ConsumerStatefulWidget {
  const CheckInSheet({super.key});

  @override
  ConsumerState<CheckInSheet> createState() => _CheckInSheetState();
}

class _CheckInSheetState extends ConsumerState<CheckInSheet> {
  final _gridShake = GlobalKey<ShakeWidgetState>();
  final _note = TextEditingController();
  InnerWeather? _weather;
  final Set<CheckinTag> _tags = {};
  bool _saving = false;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  void _toggleTag(CheckinTag tag) =>
      setState(() => _tags.contains(tag) ? _tags.remove(tag) : _tags.add(tag));

  /// Saves, then closes — and opens the pause screen with [thenPause].
  Future<void> _save({bool thenPause = false}) async {
    final weather = _weather;
    if (weather == null) {
      _gridShake.currentState?.shake();
      return;
    }
    if (_saving) return;
    setState(() => _saving = true);
    final router = GoRouter.maybeOf(context);
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    await ref
        .read(moodCheckinsProvider.notifier)
        .checkIn(
          weather: weather,
          tags: [
            for (final tag in CheckinTag.values)
              if (_tags.contains(tag)) tag,
          ],
          note: _note.text,
        );
    if (!mounted) return;
    Navigator.pop(context);
    if (thenPause) {
      router?.push('/pause');
    } else {
      messenger.showSnackBar(SnackBar(content: Text(l10n.checkInSaved)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final glass = Theme.of(context).extension<GlassTheme>()!;
    final weather = _weather;
    final accent = weather == null
        ? glass.writeAccent
        : weatherColor(weather, glass);
    return SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SheetHeader(
            title: l10n.checkInTitle,
            onClose: () => Navigator.pop(context),
          ),
          const SizedBox(height: Spacing.sm),
          ShakeWidget(
            key: _gridShake,
            child: WeatherGrid(
              selected: weather,
              onSelected: (picked) => setState(() => _weather = picked),
            ),
          ),
          _Reply(weather: weather),
          if (weather != null && weather.suggestsPause)
            Padding(
              padding: const EdgeInsets.only(bottom: Spacing.md),
              child: TintedPill(
                label: l10n.checkInTryPause,
                icon: Icons.self_improvement,
                color: glass.exerciseAccent,
                onTap: () => _save(thenPause: true),
              ),
            ),
          Text(
            l10n.checkInBehindIt,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: glass.textSecondary,
            ),
          ),
          const SizedBox(height: Spacing.sm),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final tag in CheckinTag.values)
                CheckinTagChip(
                  label: checkinTagLabel(l10n, tag),
                  selected: _tags.contains(tag),
                  color: accent,
                  onTap: () => _toggleTag(tag),
                ),
            ],
          ),
          const SizedBox(height: Spacing.md),
          TextField(
            controller: _note,
            maxLines: 1,
            textInputAction: TextInputAction.done,
            style: const TextStyle(color: Colors.white, fontSize: 14),
            decoration: InputDecoration(
              hintText: l10n.checkInNoteHint,
              hintStyle: TextStyle(color: glass.textHint),
              border: InputBorder.none,
            ),
          ),
          const SizedBox(height: Spacing.md),
          SizedBox(
            width: double.infinity,
            child: TintedPill(
              label: l10n.checkInSave,
              color: accent,
              onTap: _save,
            ),
          ),
        ],
      ),
    );
  }
}

/// The kind line for the picked weather, fading in on every change.
class _Reply extends StatelessWidget {
  const _Reply({required this.weather});

  final InnerWeather? weather;

  @override
  Widget build(BuildContext context) {
    final glass = Theme.of(context).extension<GlassTheme>()!;
    final weather = this.weather;
    return AnimatedSwitcher(
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 250),
      child: weather == null
          ? const SizedBox(height: Spacing.md)
          : Padding(
              key: ValueKey(weather),
              padding: const EdgeInsets.symmetric(vertical: Spacing.md),
              child: Text(
                weatherReply(context.l10n, weather),
                style: TextStyle(
                  fontSize: 14,
                  fontStyle: FontStyle.italic,
                  color: weatherColor(weather, glass),
                ),
              ),
            ),
    );
  }
}
