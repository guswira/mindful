import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/l10n/l10n.dart';
import '../domain/breathing_pattern.dart';

part 'breathing_voice.g.dart';

/// Speaks each breathing step (and the 1-minute pause's cues) aloud by
/// playing a pre-recorded clip in the app language —
/// assets/voice/<en|id>/<clip>.mp3, made with Gemini TTS by
/// tool/gen_voice_clips.py from the words in the ARB files.
/// Every device sounds the same, unlike the platform TTS this replaced.
///
/// Best-effort like [AmbiencePlayer]: a playback failure is logged and the
/// session carries on in silence.
class BreathingVoice {
  BreathingVoice({AudioPlayer Function()? createPlayer})
    : _createPlayer = createPlayer ?? AudioPlayer.new;

  final AudioPlayer Function() _createPlayer;
  AudioPlayer? _player;

  /// The clip name saying [type]'s word (both holds share one).
  static String clipFor(BreathPhaseType type) => switch (type) {
    BreathPhaseType.inhale => 'inhale',
    BreathPhaseType.hold || BreathPhaseType.holdEmpty => 'hold',
    BreathPhaseType.exhale => 'exhale',
    BreathPhaseType.rest => 'rest',
  };

  /// Clip [name]'s asset in [localeName]'s language (else English),
  /// relative to assets/.
  @visibleForTesting
  static String assetFor(String name, String localeName) =>
      'voice/${localeName == 'id' ? 'id' : 'en'}/$name.mp3';

  /// Says [type]'s word at [volume] (0–1).
  Future<void> speak(BreathPhaseType type, {required double volume}) =>
      say(clipFor(type), volume: volume);

  /// Plays clip [name] (see tool/gen_voice_clips.py) at [volume] (0–1),
  /// cutting off the previous one so a fast pattern never queues up stale
  /// words.
  Future<void> say(String name, {required double volume}) async {
    try {
      final player = _player ??= await _newPlayer();
      await player.stop();
      await player.play(
        AssetSource(assetFor(name, currentL10n.localeName)),
        volume: volume,
      );
    } catch (error) {
      debugPrint('Breathing voice unavailable: $error');
    }
  }

  Future<void> stop() async {
    try {
      await _player?.stop();
    } catch (error) {
      debugPrint('Breathing voice stop failed: $error');
    }
  }

  /// Mixes with the ambience (and the user's own music) instead of taking
  /// exclusive audio focus and pausing it.
  Future<AudioPlayer> _newPlayer() async {
    final player = _createPlayer();
    await player.setAudioContext(
      AudioContextConfig(focus: AudioContextConfigFocus.mixWithOthers).build(),
    );
    await player.setReleaseMode(ReleaseMode.stop);
    return player;
  }
}

/// The app-wide [BreathingVoice].
@Riverpod(keepAlive: true)
BreathingVoice breathingVoice(Ref ref) => BreathingVoice();
