import 'package:shared_preferences/shared_preferences.dart';

import '../model/app_settings.dart';

/// Where settings are stored. Keeps storage out of the UI and easy to test.
abstract class SettingsRepository {
  AppSettings load();
  Future<void> save(AppSettings settings);
}

/// Keeps settings in memory only. Used as the default and in tests.
class MemorySettingsRepository implements SettingsRepository {
  MemorySettingsRepository([this.current = const AppSettings()]);

  AppSettings current;

  @override
  AppSettings load() => current;

  @override
  Future<void> save(AppSettings settings) async => current = settings;
}

/// Stores settings on the device with shared_preferences (works offline).
class PrefsSettingsRepository implements SettingsRepository {
  PrefsSettingsRepository(this._prefs);

  static Future<PrefsSettingsRepository> create() async =>
      PrefsSettingsRepository(await SharedPreferences.getInstance());

  static const _sound = 'settings.sound';
  static const _vibration = 'settings.vibration';
  static const _music = 'settings.musicVolume';
  static const _effects = 'settings.effectsVolume';
  static const _graphics = 'settings.graphics';

  final SharedPreferences _prefs;

  @override
  AppSettings load() {
    const defaults = AppSettings();
    final graphicsIndex = (_prefs.getInt(_graphics) ??
            defaults.graphics.index)
        .clamp(0, GraphicsQuality.values.length - 1);

    return AppSettings(
      soundOn: _prefs.getBool(_sound) ?? defaults.soundOn,
      vibrationOn: _prefs.getBool(_vibration) ?? defaults.vibrationOn,
      musicVolume: (_prefs.getDouble(_music) ?? defaults.musicVolume)
          .clamp(0.0, 1.0)
          .toDouble(),
      effectsVolume: (_prefs.getDouble(_effects) ?? defaults.effectsVolume)
          .clamp(0.0, 1.0)
          .toDouble(),
      graphics: GraphicsQuality.values[graphicsIndex],
    );
  }

  @override
  Future<void> save(AppSettings settings) async {
    await _prefs.setBool(_sound, settings.soundOn);
    await _prefs.setBool(_vibration, settings.vibrationOn);
    await _prefs.setDouble(_music, settings.musicVolume);
    await _prefs.setDouble(_effects, settings.effectsVolume);
    await _prefs.setInt(_graphics, settings.graphics.index);
  }
}