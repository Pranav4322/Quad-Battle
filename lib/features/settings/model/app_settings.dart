/// How much visual work the app does. Low is meant for entry-level phones.
enum GraphicsQuality { low, medium, high }

/// User settings. Immutable; use [copyWith] to change a value.
class AppSettings {
  const AppSettings({
    this.soundOn = true,
    this.vibrationOn = true,
    this.musicVolume = 0.7,
    this.effectsVolume = 0.8,
    this.graphics = GraphicsQuality.medium,
  });

  final bool soundOn;
  final bool vibrationOn;

  /// 0..1
  final double musicVolume;

  /// 0..1
  final double effectsVolume;
  final GraphicsQuality graphics;

  /// Background blur strength for glass cards. 0 means no blur at all.
  double get blurSigma {
    switch (graphics) {
      case GraphicsQuality.low:
        return 0;
      case GraphicsQuality.medium:
        return 8;
      case GraphicsQuality.high:
        return 14;
    }
  }

  AppSettings copyWith({
    bool? soundOn,
    bool? vibrationOn,
    double? musicVolume,
    double? effectsVolume,
    GraphicsQuality? graphics,
  }) {
    return AppSettings(
      soundOn: soundOn ?? this.soundOn,
      vibrationOn: vibrationOn ?? this.vibrationOn,
      musicVolume: musicVolume ?? this.musicVolume,
      effectsVolume: effectsVolume ?? this.effectsVolume,
      graphics: graphics ?? this.graphics,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is AppSettings &&
      other.soundOn == soundOn &&
      other.vibrationOn == vibrationOn &&
      other.musicVolume == musicVolume &&
      other.effectsVolume == effectsVolume &&
      other.graphics == graphics;

  @override
  int get hashCode =>
      Object.hash(soundOn, vibrationOn, musicVolume, effectsVolume, graphics);
}