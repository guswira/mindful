/// From this hour Home offers "Wind down".
const int windDownHour = 20;

/// Whether it's late enough to offer the wind-down at [now].
bool isWindDownTime(DateTime now) => now.hour >= windDownHour;

/// The wind-down steps, in order.
enum WindDownStep { review, breathe, word }

/// What's already done tonight.
typedef WindDownProgress = ({bool review, bool breathe, bool word});

/// The first step not yet done, or null when all are.
WindDownStep? nextWindDownStep(WindDownProgress progress) => switch (progress) {
  (review: false, breathe: _, word: _) => WindDownStep.review,
  (review: true, breathe: false, word: _) => WindDownStep.breathe,
  (review: true, breathe: true, word: false) => WindDownStep.word,
  _ => null,
};
