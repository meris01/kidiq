import 'package:audioplayers/audioplayers.dart';

/// Central sound engine. `enabled` is kept in sync with
/// AppSettings.soundOn by the settings notifier.
///
/// A small round-robin pool of low-latency players lets overlapping
/// effects (combo dings) play without cutting each other off.
class AppSounds {
  AppSounds._();

  static bool enabled = true;

  static final _players = List.generate(
    4,
    (_) => AudioPlayer()..setPlayerMode(PlayerMode.lowLatency),
  );
  static int _next = 0;

  /// [rate] pitches the sample (0.5–2.0) — used for rising combo dings
  /// and the Simon pads.
  static Future<void> play(String name, {double rate = 1.0}) async {
    if (!enabled) return;
    final player = _players[_next = (_next + 1) % _players.length];
    try {
      await player.stop();
      await player.setPlaybackRate(rate.clamp(0.5, 2.0));
      await player.play(AssetSource('sounds/$name.wav'));
    } catch (_) {
      // Sound must never crash gameplay.
    }
  }

  static void click() => play('click');
  static void correct({int combo = 0}) =>
      play('correct', rate: 1.0 + (combo.clamp(0, 8)) * 0.05);
  static void wrong() => play('wrong');
  static void combo(int combo) =>
      play('combo', rate: 1.0 + (combo.clamp(0, 10)) * 0.08);
  static void pad(int index) =>
      play('pad', rate: const [0.8, 1.0, 1.25, 1.5][index % 4]);
  static void chest() => play('chest');
  static void fanfare() => play('fanfare');
  static void levelUp() => play('levelup');
}
