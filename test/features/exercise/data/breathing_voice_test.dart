import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:mindful/features/exercise/data/breathing_voice.dart';
import 'package:mindful/features/exercise/domain/breathing_pattern.dart';
import 'package:mindful/features/mindful/presentation/pause_voice.dart';

void main() {
  test('each step maps to its clip; both holds share one', () {
    expect(BreathingVoice.clipFor(BreathPhaseType.inhale), 'inhale');
    expect(BreathingVoice.clipFor(BreathPhaseType.holdEmpty), 'hold');
    expect(BreathingVoice.assetFor('hold', 'id'), 'voice/id/hold.mp3');
    // Any other language falls back to English, like the app's copy.
    expect(BreathingVoice.assetFor('rest', 'fr'), 'voice/en/rest.mp3');
  });

  test('every clip the app can ask for is in assets/, in both languages', () {
    final clips = {
      for (final type in BreathPhaseType.values) BreathingVoice.clipFor(type),
      ...PauseCue.values.map((cue) => cue.clip),
    };
    for (final locale in ['en', 'id']) {
      for (final clip in clips) {
        final asset = BreathingVoice.assetFor(clip, locale);
        expect(File('assets/$asset').existsSync(), isTrue, reason: asset);
      }
    }
  });
}
