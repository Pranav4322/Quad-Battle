import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/settings_repository.dart';
import '../model/app_settings.dart';

/// Overridden in main() with the real on-device repository.
final settingsRepositoryProvider = Provider<SettingsRepository>((ref) {
  return MemorySettingsRepository();
});

final settingsProvider = NotifierProvider<SettingsController, AppSettings>(
  SettingsController.new,
);

class SettingsController extends Notifier<AppSettings> {
  @override
  AppSettings build() => ref.read(settingsRepositoryProvider).load();

  void setSound(bool value) => _update(state.copyWith(soundOn: value));

  void setVibration(bool value) => _update(state.copyWith(vibrationOn: value));

  void setMusicVolume(double value) =>
      _update(state.copyWith(musicVolume: _clamp(value)));

  void setEffectsVolume(double value) =>
      _update(state.copyWith(effectsVolume: _clamp(value)));

  void setGraphics(GraphicsQuality value) =>
      _update(state.copyWith(graphics: value));

  void reset() => _update(const AppSettings());

  void _update(AppSettings next) {
    if (next == state) return;
    state = next;
    unawaited(ref.read(settingsRepositoryProvider).save(next));
  }

  static double _clamp(double v) => v.clamp(0.0, 1.0).toDouble();
}