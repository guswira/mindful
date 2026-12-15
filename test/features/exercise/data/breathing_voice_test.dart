import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:mindful/features/exercise/data/breathing_voice.dart';
import 'package:mindful/features/exercise/domain/breathing_pattern.dart';

void main() {
  test('each step maps to its clip; both holds share one', () {
    expect(
      BreathingVoice.clipFor(BreathPhaseType.inhale, 'en'),
      'voice/en/inhale.mp3',
    );
    expect(
      BreathingVoice.clipFor(BreathPhaseType.holdEmpty, 'id'),
      'voice/id/hold.mp3',
    );
    // Any other language falls back to English, like the app's copy.
    expect(
      BreathingVoice.clipFor(BreathPhaseType.rest, 'fr'),
      'voice/en/rest.mp3',
    );
  });

  test('every clip the voice can ask for is in assets/', () {
    for (final locale in ['en', 'id']) {
      for (final type in BreathPhaseType.values) {
        final clip = BreathingVoice.clipFor(type, locale);
        expect(File('assets/$clip').existsSync(), isTrue, reason: clip);
      }
    }
  });
}
