import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/glass_theme.dart';
import '../pause_voice.dart';
import 'practice_frame.dart';

/// 5-4-3-2-1 grounding: one sense at a time, N empty dots; every tap
/// anywhere fills one with a pop, and a full row slides in the next sense.
class GroundingPractice extends ConsumerStatefulWidget {
  const GroundingPractice({required this.onFinished, super.key});

  final VoidCallback onFinished;

  /// Things to notice per sense, in order: see, touch, hear, smell, taste.
  static const List<int> counts = [5, 4, 3, 2, 1];

  @override
  ConsumerState<GroundingPractice> createState() => _GroundingPracticeState();
}

class _GroundingPracticeState extends ConsumerState<GroundingPractice> {
  bool _started = false;
  int _sense = 0;
  int _noticed = 0;

  void _start() {
    if (_started) return;
    setState(() => _started = true);
    sayPauseCue(ref, PauseCue.senses.first);
  }

  void _notice() {
    final needed = GroundingPractice.counts[_sense];
    // Taps during the beat before the next sense don't count.
    if (_noticed >= needed) return;
    setState(() => _noticed++);
    if (_noticed < needed) return;
    if (_sense == GroundingPractice.counts.length - 1) {
      widget.onFinished();
      return;
    }
    // A beat on the full row before the next sense slides in.
    Future<void>.delayed(const Duration(milliseconds: 350), () {
      if (!mounted) return;
      setState(() {
        _sense++;
        _noticed = 0;
      });
      sayPauseCue(ref, PauseCue.senses[_sense]);
    });
  }

  String _senseText(AppLocalizations l10n) => switch (_sense) {
    0 => l10n.pauseSenseSee,
    1 => l10n.pauseSenseTouch,
    2 => l10n.pauseSenseHear,
    3 => l10n.pauseSenseSmell,
    _ => l10n.pauseSenseTaste,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final glass = Theme.of(context).extension<GlassTheme>()!;
    final color = glass.exerciseAccent;
    final animate = !MediaQuery.disableAnimationsOf(context);
    return PracticeFrame(
      started: _started,
      onStart: _start,
      onTap: _notice,
      onFinish: widget.onFinished,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        child: Column(
          children: [
            _SegmentBar(current: _sense, color: color),
            const Spacer(),
            AnimatedSwitcher(
              duration: animate
                  ? const Duration(milliseconds: 350)
                  : Duration.zero,
              transitionBuilder: (child, animation) => SlideTransition(
                position: Tween(
                  begin: const Offset(0.3, 0),
                  end: Offset.zero,
                ).animate(animation),
                child: FadeTransition(opacity: animation, child: child),
              ),
              child: Column(
                key: ValueKey(_sense),
                children: [
                  Text(
                    _senseText(l10n),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 28),
                  _NoticeDots(
                    total: GroundingPractice.counts[_sense],
                    filled: _noticed,
                    color: color,
                    animate: animate,
                  ),
                ],
              ),
            ),
            const Spacer(),
            Text(
              _started ? l10n.pauseGroundingTap : l10n.pauseTapToStart,
              style: TextStyle(fontSize: 13, color: glass.textMuted),
            ),
          ],
        ),
      ),
    );
  }
}

class _SegmentBar extends StatelessWidget {
  const _SegmentBar({required this.current, required this.color});

  final int current;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final glass = Theme.of(context).extension<GlassTheme>()!;
    return Row(
      children: [
        for (var i = 0; i < GroundingPractice.counts.length; i++)
          Expanded(
            child: Container(
              height: 3,
              margin: const EdgeInsets.symmetric(horizontal: 2),
              decoration: BoxDecoration(
                color: i <= current ? color : glass.cardBorder,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
      ],
    );
  }
}

class _NoticeDots extends StatelessWidget {
  const _NoticeDots({
    required this.total,
    required this.filled,
    required this.color,
    required this.animate,
  });

  final int total;
  final int filled;
  final Color color;
  final bool animate;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 0; i < total; i++)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: AnimatedScale(
              // Pops past full size as it fills, then settles.
              scale: i < filled ? 1 : 0.8,
              duration: animate
                  ? const Duration(milliseconds: 400)
                  : Duration.zero,
              curve: Curves.elasticOut,
              child: Container(
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: i < filled ? color : Colors.transparent,
                  border: Border.all(color: color.withValues(alpha: 0.6)),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
