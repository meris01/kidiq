// Generates the app's sound effects as small WAV files.
// Run from the project root:  dart tool/gen_sounds.dart
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

const rate = 22050;

List<double> tone(
  double freq,
  int ms, {
  double vol = 0.6,
  int harmonics = 1,
}) {
  final n = rate * ms ~/ 1000;
  final attack = rate * 5 ~/ 1000;
  return List.generate(n, (i) {
    final t = i / rate;
    var s = 0.0;
    for (var h = 1; h <= harmonics; h++) {
      s += sin(2 * pi * freq * h * t) / h;
    }
    var env = i < attack ? i / attack : 1.0;
    final rel = i / n;
    env *= 1 - rel * rel; // quadratic decay
    return s * vol * env / (harmonics > 1 ? 1.5 : 1);
  });
}

List<double> sweep(double f0, double f1, int ms, {double vol = 0.5}) {
  final n = rate * ms ~/ 1000;
  var phase = 0.0;
  return List.generate(n, (i) {
    final f = f0 + (f1 - f0) * i / n;
    phase += 2 * pi * f / rate;
    return sin(phase) * vol * (1 - (i / n) * 0.4);
  });
}

List<double> concat(List<List<double>> parts) =>
    [for (final p in parts) ...p];

void writeWav(String path, List<double> samples) {
  final n = samples.length;
  final data = ByteData(44 + n * 2);
  void str(int o, String s) {
    for (var i = 0; i < s.length; i++) {
      data.setUint8(o + i, s.codeUnitAt(i));
    }
  }

  str(0, 'RIFF');
  data.setUint32(4, 36 + n * 2, Endian.little);
  str(8, 'WAVE');
  str(12, 'fmt ');
  data.setUint32(16, 16, Endian.little);
  data.setUint16(20, 1, Endian.little);
  data.setUint16(22, 1, Endian.little);
  data.setUint32(24, rate, Endian.little);
  data.setUint32(28, rate * 2, Endian.little);
  data.setUint16(32, 2, Endian.little);
  data.setUint16(34, 16, Endian.little);
  str(36, 'data');
  data.setUint32(40, n * 2, Endian.little);
  for (var i = 0; i < n; i++) {
    data.setInt16(
        44 + i * 2, (samples[i].clamp(-1.0, 1.0) * 32767).round(), Endian.little);
  }
  File(path).writeAsBytesSync(data.buffer.asUint8List());
  stdout.writeln('wrote $path (${(44 + n * 2) ~/ 1024} KB)');
}

void main() {
  Directory('assets/sounds').createSync(recursive: true);

  // Soft UI tick for button presses.
  writeWav('assets/sounds/click.wav', tone(1400, 35, vol: 0.18));

  // Correct answer: happy two-note ding (E5 → A5).
  writeWav('assets/sounds/correct.wav',
      concat([tone(660, 80), tone(880, 150)]));

  // Wrong answer: soft descending womp.
  writeWav('assets/sounds/wrong.wav', sweep(240, 140, 220, vol: 0.45));

  // Combo blip — pitched up at playback time as the combo grows.
  writeWav('assets/sounds/combo.wav', tone(980, 110, vol: 0.45));

  // Simon-pad tone — pitched per pad at playback time.
  writeWav('assets/sounds/pad.wav', tone(440, 240, vol: 0.5, harmonics: 2));

  // Chest / reward sparkle: rising arpeggio (C E G C).
  writeWav(
      'assets/sounds/chest.wav',
      concat([
        tone(523, 70, vol: 0.45),
        tone(659, 70, vol: 0.45),
        tone(784, 70, vol: 0.5),
        tone(1047, 220, vol: 0.55),
      ]));

  // Session-complete fanfare.
  writeWav(
      'assets/sounds/fanfare.wav',
      concat([
        tone(523, 110, vol: 0.5, harmonics: 2),
        tone(523, 90, vol: 0.45, harmonics: 2),
        tone(659, 110, vol: 0.5, harmonics: 2),
        tone(784, 150, vol: 0.55, harmonics: 2),
        tone(1047, 380, vol: 0.6, harmonics: 2),
      ]));

  // Level-up: rising sweep into a bright ding.
  writeWav(
      'assets/sounds/levelup.wav',
      concat([
        sweep(400, 1200, 230, vol: 0.45),
        tone(1047, 300, vol: 0.55, harmonics: 2),
      ]));
}
