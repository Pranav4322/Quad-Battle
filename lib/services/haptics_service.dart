import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../features/settings/controller/settings_controller.dart';

/// Vibration feedback. Checks the setting every time, so toggling it in
/// Settings takes effect immediately. Never throws if a device has no haptics.
class HapticsService {
  HapticsService(this._enabled);

  final bool Function() _enabled;

  /// Menu / button feedback.
  void tap() => _run(HapticFeedback.selectionClick);

  /// A line was drawn.
  void lineDrawn() => _run(HapticFeedback.lightImpact);

  /// One or more boxes were captured.
  void boxCaptured() => _run(HapticFeedback.mediumImpact);

  /// The game finished.
  void victory() => _run(HapticFeedback.heavyImpact);

  void _run(Future<void> Function() feedback) {
    if (!_enabled()) return;
    unawaited(feedback().catchError((Object _) {}));
  }
}

final hapticsProvider = Provider<HapticsService>((ref) {
  return HapticsService(() => ref.read(settingsProvider).vibrationOn);
});