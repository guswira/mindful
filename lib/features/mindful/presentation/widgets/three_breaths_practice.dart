import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/glass_theme.dart';
import '../pause_voice.dart';
import 'practice_frame.dart';

/// Three slow breaths: a soft disc grows for [inhale] ("Breathe in") and
/// shrinks for [exhale] ("Breathe out"); a dot fills per breath. Starts on
/// a tap (the disc or Start — see [PracticeFrame]) so it never catches
/// someone mid-thought.
class ThreeBreathsPractice extends ConsumerStatefulWidget {
  const ThreeBreathsPractice({required this.onFinished, super.key});

  final VoidCallback onFinished;

  static const Duration inhale = Duration(seconds: 4);
  static const Duration exhale = Duration(seconds: 6);
  static const int breaths = 3;

  @override
  ConsumerState<ThreeBreathsPractice> createState() =>
      _ThreeBreathsPracticeState();
}

class _ThreeBreathsPracticeState extends ConsumerState<ThreeBreathsPractice>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: ThreeBreathsPractice.inhale,
    reverseDuration: ThreeBreathsPractice.exhale,
  )..addStatusListener(_onStatus);

  bool _started = false;
  int _done = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _start() {
    if (_started) return;
    setState(() => _started = true);
    _controller.forward();
    sayPauseCue(ref, PauseCue.breatheIn);
  }

  void _finishEarly() {
    _controller.stop();
    widget.onFinished();
  }

  void _onStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed) {
      _controller.reverse();
      sayPauseCue(ref, PauseCue.breatheOut);
    } else if (status == AnimationStatus.dismissed && _started) {
      setState(() => _done++);
      if (_done >= ThreeBreathsPractice.breaths) {
        widget.onFinished();
      } else {
        _controller.forward();
        sayPauseCue(ref, PauseCue.breatheIn);
      }
    }
  }

  String _cue(AppLocalizations l10n) {
    if (!_started) return l10n.pauseTapToStart;
    return _controller.status == AnimationStatus.reverse
        ? l10n.pauseBreatheOut
        : l10n.pauseBreatheIn;
  }

  @override
  Widget build(BuildContext context) {
    final glass = Theme.of(context).extension<GlassTheme>()!;
    final color = glass.exerciseAccent;
    return PracticeFrame(
      started: _started,
      onStart: _start,
      onFinish: _finishEarly,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          RepaintBoundary(
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, _) => _Disc(
                // 45% at rest → full at the top of the breath.
                scale:
                    0.45 + 0.55 * Curves.easeInOut.transform(_controller.value),
                color: color,
                label: _cue(context.l10n),
              ),
            ),
          ),
          const SizedBox(height: 32),
          _BreathDots(done: _done, color: color),
        ],
      ),
    );
  }
}

class _Disc extends StatelessWidget {
  const _Disc({required this.scale, required this.color, required this.label});

  final double scale;
  final Color color;
  final String label;

  static const double size = 240;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Transform.scale(
            scale: scale,
            child: DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    color.withValues(alpha: 0.55),
                    color.withValues(alpha: 0.12),
                  ],
                ),
              ),
              child: const SizedBox.expand(),
            ),
          ),
          Text(
            label,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}

class _BreathDots extends StatelessWidget {
  const _BreathDots({required this.done, required this.color});

  final int done;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final glass = Theme.of(context).extension<GlassTheme>()!;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 0; i < ThreeBreathsPractice.breaths; i++)
          AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            margin: const EdgeInsets.symmetric(horizontal: 6),
            width: 12,
            height: 12,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: i < done ? color : glass.cardColor,
              border: Border.all(color: color.withValues(alpha: 0.5)),
            ),
          ),
      ],
    );
  }
}
