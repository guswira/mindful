import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/glass_theme.dart';
import '../pause_voice.dart';
import 'practice_frame.dart';

/// Body check: jaw → shoulders → hands → belly → feet, [stepDuration]
/// each with a progress ring; tap to move on sooner.
class BodyCheckPractice extends ConsumerStatefulWidget {
  const BodyCheckPractice({required this.onFinished, super.key});

  final VoidCallback onFinished;

  static const Duration stepDuration = Duration(seconds: 8);
  static const int steps = 5;

  @override
  ConsumerState<BodyCheckPractice> createState() => _BodyCheckPracticeState();
}

class _BodyCheckPracticeState extends ConsumerState<BodyCheckPractice>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: BodyCheckPractice.stepDuration,
  )..addStatusListener(_onStatus);

  bool _started = false;
  int _step = 0;

  void _start() {
    if (_started) return;
    setState(() => _started = true);
    _controller.forward();
    sayPauseCue(ref, PauseCue.bodySteps.first);
  }

  void _finishEarly() {
    _controller.stop();
    widget.onFinished();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed) {
      _next();
    }
  }

  void _next() {
    if (_step == BodyCheckPractice.steps - 1) {
      _controller.stop();
      widget.onFinished();
      return;
    }
    setState(() => _step++);
    _controller.forward(from: 0);
    sayPauseCue(ref, PauseCue.bodySteps[_step]);
  }

  (IconData, String) _cue(AppLocalizations l10n) => switch (_step) {
    0 => (Icons.sentiment_satisfied_outlined, l10n.pauseBodyJaw),
    1 => (Icons.accessibility_new_rounded, l10n.pauseBodyShoulders),
    2 => (Icons.back_hand_outlined, l10n.pauseBodyHands),
    3 => (Icons.spa_outlined, l10n.pauseBodyBelly),
    _ => (Icons.directions_walk_rounded, l10n.pauseBodyFeet),
  };

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final glass = Theme.of(context).extension<GlassTheme>()!;
    final color = glass.exerciseAccent;
    final (icon, text) = _cue(l10n);
    return PracticeFrame(
      started: _started,
      onStart: _start,
      onTap: _next,
      onFinish: _finishEarly,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox.square(
            dimension: 160,
            child: Stack(
              fit: StackFit.expand,
              children: [
                RepaintBoundary(
                  child: AnimatedBuilder(
                    animation: _controller,
                    builder: (context, _) => CircularProgressIndicator(
                      value: _controller.value,
                      strokeWidth: 3,
                      color: color,
                      backgroundColor: glass.cardBorder,
                    ),
                  ),
                ),
                Icon(icon, size: 56, color: color),
              ],
            ),
          ),
          const SizedBox(height: 32),
          AnimatedSwitcher(
            duration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : const Duration(milliseconds: 300),
            child: Text(
              text,
              key: ValueKey(_step),
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            _started ? l10n.pauseTapToSkip : l10n.pauseTapToStart,
            style: TextStyle(fontSize: 13, color: glass.textMuted),
          ),
        ],
      ),
    );
  }
}
