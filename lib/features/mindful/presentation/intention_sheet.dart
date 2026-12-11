import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/spacing.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/theme/glass_theme.dart';
import '../../../shared/widgets/glass_bottom_sheet.dart';
import '../../../shared/widgets/glass_icon_button.dart';
import '../../../shared/widgets/shake_widget.dart';
import '../../../shared/widgets/sheet_header.dart';
import '../../../shared/widgets/tinted_pill.dart';
import '../domain/daily_intention.dart';
import 'mindful_labels.dart';
import 'mindful_providers.dart';
import 'widgets/checkin_tag_chip.dart';
import 'widgets/intention_reflect_view.dart';

/// Opens the today's-word sheet — on "Did you live it?" when [reflect].
Future<void> showIntentionSheet(BuildContext context, {bool reflect = false}) =>
    showGlassBottomSheet(
      context: context,
      builder: (_) =>
          reflect ? const IntentionReflectView() : const IntentionSheet(),
    );

/// "Pick a word for today": the word big, a dice, suggestions and a field
/// for your own. See SPEC.md Mindful moments.
class IntentionSheet extends ConsumerStatefulWidget {
  const IntentionSheet({this.tomorrow = false, super.key});

  /// Picks tomorrow's word instead (wind-down).
  final bool tomorrow;

  @override
  ConsumerState<IntentionSheet> createState() => _IntentionSheetState();
}

class _IntentionSheetState extends ConsumerState<IntentionSheet> {
  final _previewShake = GlobalKey<ShakeWidgetState>();
  final _own = TextEditingController();
  final _random = Random();
  late String _word =
      (widget.tomorrow
              ? ref.read(tomorrowIntentionProvider).valueOrNull
              : ref.read(todayIntentionProvider).valueOrNull)
          ?.word ??
      '';

  @override
  void dispose() {
    _own.dispose();
    super.dispose();
  }

  void _pick(String word) {
    _own.clear();
    setState(() => _word = word);
  }

  void _surprise() {
    final options = [
      for (final word in intentionSuggestions(context.l10n))
        if (word != _word) word,
    ];
    _pick(options[_random.nextInt(options.length)]);
  }

  Future<void> _save() async {
    final word = _word.trim();
    if (word.isEmpty) {
      _previewShake.currentState?.shake();
      return;
    }
    final controller = ref.read(todayIntentionProvider.notifier);
    await (widget.tomorrow
        ? controller.setTomorrowWord(word)
        : controller.setWord(word));
    if (!mounted) return;
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final glass = Theme.of(context).extension<GlassTheme>()!;
    return SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SheetHeader(
            title: widget.tomorrow
                ? l10n.intentionPickTomorrowTitle
                : l10n.intentionPickTitle,
            onClose: () => Navigator.pop(context),
          ),
          Row(
            children: [
              Expanded(
                child: ShakeWidget(
                  key: _previewShake,
                  child: IntentionWordPreview(word: _word.trim()),
                ),
              ),
              GlassIconButton(
                icon: Icons.casino_outlined,
                iconColor: glass.journalAccent,
                tooltip: l10n.intentionSurprise,
                onTap: _surprise,
              ),
            ],
          ),
          const SizedBox(height: Spacing.md),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final word in intentionSuggestions(l10n))
                CheckinTagChip(
                  label: word,
                  selected: word == _word,
                  color: glass.journalAccent,
                  onTap: () => _pick(word),
                ),
            ],
          ),
          TextField(
            controller: _own,
            maxLength: DailyIntention.maxLength,
            textInputAction: TextInputAction.done,
            onChanged: (text) => setState(() => _word = text),
            onSubmitted: (_) => _save(),
            style: const TextStyle(color: Colors.white, fontSize: 14),
            decoration: InputDecoration(
              hintText: l10n.intentionOwnHint,
              hintStyle: TextStyle(color: glass.textHint),
              counterText: '',
              border: InputBorder.none,
            ),
          ),
          const SizedBox(height: Spacing.sm),
          SizedBox(
            width: double.infinity,
            child: TintedPill(
              label: l10n.intentionSet,
              color: glass.journalAccent,
              onTap: _save,
            ),
          ),
        ],
      ),
    );
  }
}

/// The word, big, popping in (scale + fade) whenever it changes; a faint
/// ellipsis while there's none.
class IntentionWordPreview extends StatelessWidget {
  const IntentionWordPreview({required this.word, super.key});

  final String word;

  @override
  Widget build(BuildContext context) {
    final glass = Theme.of(context).extension<GlassTheme>()!;
    return AnimatedSwitcher(
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 250),
      transitionBuilder: (child, animation) => FadeTransition(
        opacity: animation,
        child: ScaleTransition(
          scale: Tween(begin: 0.8, end: 1.0).animate(
            CurvedAnimation(parent: animation, curve: Curves.easeOutBack),
          ),
          child: child,
        ),
      ),
      child: Align(
        key: ValueKey(word),
        alignment: Alignment.centerLeft,
        child: Text(
          word.isEmpty ? '…' : word,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.bold,
            color: word.isEmpty ? glass.textHint : glass.journalAccent,
          ),
        ),
      ),
    );
  }
}
