import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/theme/glass_theme.dart';
import '../../../shared/widgets/glass_card.dart';
import '../../../shared/widgets/glass_page_scaffold.dart';
import '../../exercise/data/breathing_voice.dart';
import '../../exercise/domain/breathing_preferences.dart';
import '../../exercise/presentation/exercise_providers.dart';
import '../../journal/presentation/journal_prompt_rows.dart';
import 'pause_voice.dart';
import 'widgets/body_check_practice.dart';
import 'widgets/grounding_practice.dart';
import 'widgets/pause_done_view.dart';
import 'widgets/three_breaths_practice.dart';

/// The pause practices, in picker order.
enum PausePractice { breaths, grounding, body }

/// /pause — a 1-minute reset: pick a practice, do it, come back. Nothing
/// is saved. See SPEC.md Mindful moments.
class PauseScreen extends ConsumerStatefulWidget {
  const PauseScreen({super.key});

  @override
  ConsumerState<PauseScreen> createState() => _PauseScreenState();
}

class _PauseScreenState extends ConsumerState<PauseScreen> {
  PausePractice? _practice;
  bool _finished = false;

  /// Read in [initState]: the screen silences it on the way out, when
  /// `ref` can no longer be used.
  late final BreathingVoice _voice;

  @override
  void initState() {
    super.initState();
    _voice = ref.read(breathingVoiceProvider);
  }

  @override
  void dispose() {
    _voice.stop();
    super.dispose();
  }

  void _start(PausePractice practice) => setState(() {
    _practice = practice;
    _finished = false;
  });

  void _finish() {
    setState(() => _finished = true);
    sayPauseCue(ref, PauseCue.welcomeBack);
  }

  /// Flips the shared "Voice guide" setting (breathing sessions use it too).
  void _toggleVoice(BreathingPreferences preferences) {
    final voiceEnabled = !preferences.voiceEnabled;
    if (!voiceEnabled) _voice.stop();
    ref
        .read(breathingPreferencesControllerProvider.notifier)
        .save(preferences.copyWith(voiceEnabled: voiceEnabled));
  }

  void _again() => setState(() {
    _practice = null;
    _finished = false;
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final preferences =
        ref.watch(breathingPreferencesControllerProvider).valueOrNull ??
        const BreathingPreferences();
    return GlassPageScaffold(
      title: Text(l10n.pauseTitle),
      actions: [
        IconButton(
          onPressed: () => _toggleVoice(preferences),
          tooltip: preferences.voiceEnabled
              ? l10n.pauseVoiceMute
              : l10n.pauseVoiceUnmute,
          icon: Icon(
            preferences.voiceEnabled
                ? Icons.volume_up_outlined
                : Icons.volume_off_outlined,
          ),
        ),
      ],
      body: AnimatedSwitcher(
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 300),
        child: _body(),
      ),
    );
  }

  Widget _body() {
    if (_finished) {
      return PauseDoneView(key: const ValueKey('done'), onAgain: _again);
    }
    return switch (_practice) {
      null => _PracticePicker(key: const ValueKey('picker'), onPick: _start),
      PausePractice.breaths => ThreeBreathsPractice(
        key: const ValueKey(PausePractice.breaths),
        onFinished: _finish,
      ),
      PausePractice.grounding => GroundingPractice(
        key: const ValueKey(PausePractice.grounding),
        onFinished: _finish,
      ),
      PausePractice.body => BodyCheckPractice(
        key: const ValueKey(PausePractice.body),
        onFinished: _finish,
      ),
    };
  }
}

class _PracticePicker extends StatelessWidget {
  const _PracticePicker({required this.onPick, super.key});

  final ValueChanged<PausePractice> onPick;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final glass = Theme.of(context).extension<GlassTheme>()!;
    final accent = glass.exerciseAccent;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
      children: [
        Text(
          l10n.pauseSubtitle,
          style: TextStyle(fontSize: 15, color: glass.textSecondary),
        ),
        const SizedBox(height: 20),
        GlassCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              PromptRow(
                icon: Icons.air_rounded,
                iconColor: accent,
                title: l10n.pauseBreathsTitle,
                subtitle: l10n.pauseBreathsSubtitle,
                pillLabel: l10n.homeMindfulBreathingAction,
                pillColor: accent,
                onTap: () => onPick(PausePractice.breaths),
              ),
              const PromptRowDivider(),
              PromptRow(
                icon: Icons.visibility_outlined,
                iconColor: glass.writeAccent,
                title: l10n.pauseGroundingTitle,
                subtitle: l10n.pauseGroundingSubtitle,
                pillLabel: l10n.pauseStartAction,
                pillColor: accent,
                onTap: () => onPick(PausePractice.grounding),
              ),
              const PromptRowDivider(),
              PromptRow(
                icon: Icons.self_improvement,
                iconColor: glass.habitAccent,
                title: l10n.pauseBodyTitle,
                subtitle: l10n.pauseBodySubtitle,
                pillLabel: l10n.pauseStartAction,
                pillColor: accent,
                onTap: () => onPick(PausePractice.body),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
