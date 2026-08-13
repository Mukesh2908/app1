import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

/// Short feedback cues played as answers are graded.
abstract class SoundService {
  /// Builds the right implementation for the platform, ready to play.
  ///
  /// `audioplayers` has no working global event channel under Flutter web and
  /// throws while a player is being constructed, so the web build runs silent
  /// rather than logging an error on every launch.
  static Future<SoundService> forPlatform({
    required ValueGetter<bool> isEnabled,
  }) async {
    if (kIsWeb) return const SilentSoundService();

    final service = AudioPlayersSoundService(isEnabled: isEnabled);
    await service.warmUp();
    return service;
  }

  /// Plays the confirmation cue.
  void correct();

  /// Plays the miss cue.
  void wrong();

  /// Releases any underlying players.
  Future<void> dispose();
}

/// The default used by engines constructed without audio, and by tests.
class SilentSoundService implements SoundService {
  const SilentSoundService();

  @override
  void correct() {}

  @override
  void wrong() {}

  @override
  Future<void> dispose() async {}
}

/// Plays the cues through `audioplayers`.
///
/// Each cue owns a player set to [PlayerMode.lowLatency] and is restarted from
/// the beginning on every call, so rapid-fire answers in a blitz or a Game Lab
/// round stay responsive instead of queueing up.
class AudioPlayersSoundService implements SoundService {
  AudioPlayersSoundService({required this.isEnabled});

  static const String correctAsset = 'sounds/correct.wav';
  static const String wrongAsset = 'sounds/wrong.wav';

  /// Consulted on every cue so the settings toggle takes effect immediately.
  final ValueGetter<bool> isEnabled;

  // Built in warmUp rather than as field initialisers, so a platform without a
  // working audio plugin fails inside the guard instead of during startup.
  AudioPlayer? _correctPlayer;
  AudioPlayer? _wrongPlayer;

  bool get isReady => _correctPlayer != null && _wrongPlayer != null;

  /// Loads both cues so the first answer does not wait on disk.
  ///
  /// Never throws: audio is a nicety, and a device that cannot play it should
  /// still be able to drill.
  Future<void> warmUp() async {
    if (isReady) return;
    try {
      final correctPlayer = AudioPlayer(playerId: 'sfx-correct');
      final wrongPlayer = AudioPlayer(playerId: 'sfx-wrong');

      await correctPlayer.setPlayerMode(PlayerMode.lowLatency);
      await wrongPlayer.setPlayerMode(PlayerMode.lowLatency);
      await correctPlayer.setReleaseMode(ReleaseMode.stop);
      await wrongPlayer.setReleaseMode(ReleaseMode.stop);
      await correctPlayer.setSource(AssetSource(correctAsset));
      await wrongPlayer.setSource(AssetSource(wrongAsset));

      _correctPlayer = correctPlayer;
      _wrongPlayer = wrongPlayer;
    } catch (error) {
      debugPrint('SoundService: audio unavailable ($error)');
    }
  }

  @override
  void correct() => _play(_correctPlayer);

  @override
  void wrong() => _play(_wrongPlayer);

  void _play(AudioPlayer? player) {
    if (player == null || !isEnabled()) return;
    // Fire and forget, restarted from the top: a cue must never block grading,
    // and rapid answers should retrigger rather than queue.
    player
        .seek(Duration.zero)
        .then((_) => player.resume())
        .catchError((Object error) {
      debugPrint('SoundService: playback failed ($error)');
    });
  }

  @override
  Future<void> dispose() async {
    await _correctPlayer?.dispose();
    await _wrongPlayer?.dispose();
    _correctPlayer = null;
    _wrongPlayer = null;
  }
}
