import 'package:flutter/services.dart';

/// Central haptics switch so widgets don't need provider access.
/// Kept in sync with AppSettings.hapticsOn by the settings notifier.
class AppHaptics {
  AppHaptics._();

  static bool enabled = true;

  static void light() {
    if (enabled) HapticFeedback.lightImpact();
  }

  static void medium() {
    if (enabled) HapticFeedback.mediumImpact();
  }

  static void success() {
    if (enabled) HapticFeedback.heavyImpact();
  }
}
