import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../exercise/data/breathing_voice.dart';
import '../../exercise/domain/breathing_preferences.dart';
import '../../exercise/presentation/exercise_providers.dart';

/// Every spoken cue of the 1-minute pause, in the order the practices use
/// them. Each [clip] is made by tool/gen_voice_clips.py from the ARB words
/// the screen shows.
enum PauseCue {
  breatheIn('pause_breathe_in'),
  breatheOut('pause_breathe_out'),
  see('pause_see'),
  touch('pause_touch'),
  hear('pause_hear'),
  smell('pause_smell'),
  taste('pause_taste'),
  jaw('pause_jaw'),
  shoulders('pause_shoulders'),
  hands('pause_hands'),
  belly('pause_belly'),
  feet('pause_feet'),
  welcomeBack('pause_welcome_back');

  const PauseCue(this.clip);

  /// The clip's name under assets/voice/<lang>/.
  final String clip;

  /// The grounding practice's senses, in order.
  static const List<PauseCue> senses = [see, touch, hear, smell, taste];

  /// The body check's steps, in order.
  static const List<PauseCue> bodySteps = [jaw, shoulders, hands, belly, feet];
}

/// Says [cue] through the breathing voice, following the same "Voice
/// guide" setting and volume as a breathing session (on at 0.8 until the
/// preferences load).
void sayPauseCue(WidgetRef ref, PauseCue cue) {
  final preferences =
      ref.read(breathingPreferencesControllerProvider).valueOrNull ??
      const BreathingPreferences();
  if (!preferences.voiceEnabled) {
    return;
  }
  ref
      .read(breathingVoiceProvider)
      .say(cue.clip, volume: preferences.voiceVolume);
}
