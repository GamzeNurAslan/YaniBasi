/// Nefes egzersizinin bir aşaması.
enum BreathingPhase {
  inhale('Nefes al'),
  hold('Tut'),
  exhale('Nefes ver');

  const BreathingPhase(this.label);

  final String label;
}

/// Sabit 4-4-6 saniyelik döngü: 4 sn al, 4 sn tut, 6 sn ver.
class BreathingPattern {
  const BreathingPattern._();

  static const inhale = Duration(seconds: 4);
  static const hold = Duration(seconds: 4);
  static const exhale = Duration(seconds: 6);
  static const cycle = Duration(seconds: 14);

  /// Döngünün [elapsed] anındaki aşaması.
  static BreathingPhase phaseAt(Duration elapsed) {
    final ms = elapsed.inMilliseconds % cycle.inMilliseconds;
    if (ms < inhale.inMilliseconds) return BreathingPhase.inhale;
    if (ms < inhale.inMilliseconds + hold.inMilliseconds) {
      return BreathingPhase.hold;
    }
    return BreathingPhase.exhale;
  }

  /// Dairenin büyüklüğü, 0 (küçük) ile 1 (büyük) arası.
  static double scaleAt(Duration elapsed) {
    final ms = (elapsed.inMilliseconds % cycle.inMilliseconds).toDouble();
    final inhaleMs = inhale.inMilliseconds.toDouble();
    final holdMs = hold.inMilliseconds.toDouble();
    final exhaleMs = exhale.inMilliseconds.toDouble();
    if (ms < inhaleMs) return ms / inhaleMs;
    if (ms < inhaleMs + holdMs) return 1;
    return 1 - (ms - inhaleMs - holdMs) / exhaleMs;
  }
}
