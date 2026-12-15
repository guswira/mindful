import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/spacing.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/theme/glass_theme.dart';
import '../../../shared/widgets/blob_background.dart';
import '../../exercise/data/breathing_voice.dart';
import '../../exercise/domain/breathing_preferences.dart';
import '../../exercise/presentation/exercise_providers.dart';
import '../../exercise/presentation/widgets/session_top_bar.dart';
import 'pause_voice.dart';
import 'widgets/body_check_practice.dart';
import 'widgets/grounding_practice.dart';
import 'widgets/pause_done_view.dart';
import 'widgets/pause_practice_picker.dart';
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

  /// Back from a practice (or the done view) returns to the list; from
  /// the list it leaves — Home when there's nothing to pop (a deep link).
  void _back() {
    if (_practice != null || _finished) {
      _voice.stop();
      _again();
    } else if (context.canPop()) {
      context.pop();
    } else {
      context.go('/home/today');
    }
  }

  /// The top bar's title and subtitle: the practice while one is open.
  (String, String) _heading(AppLocalizations l10n) => switch (_practice) {
    _ when _finished => (l10n.pauseTitle, l10n.pauseSubtitle),
    null => (l10n.pauseTitle, l10n.pauseSubtitle),
    PausePractice.breaths => (
      l10n.pauseBreathsTitle,
      l10n.pauseBreathsSubtitle,
    ),
    PausePractice.grounding => (
      l10n.pauseGroundingTitle,
      l10n.pauseGroundingSubtitle,
    ),
    PausePractice.body => (l10n.pauseBodyTitle, l10n.pauseBodySubtitle),
  };

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final glass = Theme.of(context).extension<GlassTheme>()!;
    final preferences =
        ref.watch(breathingPreferencesControllerProvider).valueOrNull ??
        const BreathingPreferences();
    final (title, subtitle) = _heading(l10n);
    // Framed like a breathing session (SessionTopBar, the practice in the
    // middle, one pill at the bottom), so the two feel like one feature.
    return PopScope(
      canPop: _practice == null && !_finished,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back();
      },
      child: Scaffold(
        backgroundColor: glass.background,
        body: RepaintBoundary(
          child: BlobBackground(
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, Spacing.md),
                child: Column(
                  children: [
                    SessionTopBar(
                      title: title,
                      subtitle: subtitle,
                      onBack: _back,
                      onSound: () => _toggleVoice(preferences),
                      soundIcon: preferences.voiceEnabled
                          ? Icons.volume_up_outlined
                          : Icons.volume_off_outlined,
                      soundTooltip: preferences.voiceEnabled
                          ? l10n.pauseVoiceMute
                          : l10n.pauseVoiceUnmute,
                    ),
                    Expanded(
                      child: AnimatedSwitcher(
                        duration: MediaQuery.disableAnimationsOf(context)
                            ? Duration.zero
                            : const Duration(milliseconds: 300),
                        child: _body(),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _body() {
    if (_finished) {
      return PauseDoneView(key: const ValueKey('done'), onAgain: _again);
    }
    return switch (_practice) {
      null => PausePracticePicker(
        key: const ValueKey('picker'),
        onPick: _start,
      ),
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
