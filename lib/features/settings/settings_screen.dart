import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../services/haptics_service.dart';
import '../../shared/widgets/game_button.dart';
import '../../shared/widgets/glass_card.dart';
import '../../shared/widgets/screen_header.dart';
import 'controller/settings_controller.dart';
import 'model/app_settings.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final controller = ref.read(settingsProvider.notifier);

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.background),
        child: SafeArea(
          child: Column(
            children: [
              const ScreenHeader(title: 'Settings'),
              Expanded(
                child: Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 480),
                      child: Column(
                        children: [
                          _Section(
                            title: 'Audio',
                            children: [
                              SwitchListTile(
                                key: const Key('sound_switch'),
                                contentPadding: EdgeInsets.zero,
                                title: const Text('Sound'),
                                value: settings.soundOn,
                                onChanged: controller.setSound,
                              ),
                              _VolumeRow(
                                label: 'Music volume',
                                sliderKey: const Key('music_slider'),
                                value: settings.musicVolume,
                                onChanged: settings.soundOn
                                    ? controller.setMusicVolume
                                    : null,
                              ),
                              _VolumeRow(
                                label: 'Effects volume',
                                sliderKey: const Key('effects_slider'),
                                value: settings.effectsVolume,
                                onChanged: settings.soundOn
                                    ? controller.setEffectsVolume
                                    : null,
                              ),
                              const Padding(
                                padding: EdgeInsets.only(top: 4),
                                child: Text(
                                  'Your audio choices are saved. Sounds and '
                                  'music will play once audio is added in a '
                                  'later update.',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.md),
                          _Section(
                            title: 'Feedback',
                            children: [
                              SwitchListTile(
                                key: const Key('vibration_switch'),
                                contentPadding: EdgeInsets.zero,
                                title: const Text('Vibration'),
                                subtitle: const Text(
                                  'Haptic feedback when drawing lines and '
                                  'capturing boxes',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                                value: settings.vibrationOn,
                                onChanged: (value) {
                                  controller.setVibration(value);
                                  if (value) ref.read(hapticsProvider).tap();
                                },
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.md),
                          _Section(
                            title: 'Graphics',
                            children: [
                              _GraphicsPicker(
                                value: settings.graphics,
                                onChanged: controller.setGraphics,
                              ),
                              const SizedBox(height: AppSpacing.sm),
                              Text(
                                _graphicsHint(settings.graphics),
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.md),
                          const _Section(
                            title: 'General',
                            children: [
                              _SoonRow(label: 'Language', value: 'English'),
                              _SoonRow(label: 'Account & Privacy'),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          GameButton(
                            label: 'Reset to defaults',
                            icon: Icons.restore_rounded,
                            onPressed: controller.reset,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static String _graphicsHint(GraphicsQuality quality) {
    switch (quality) {
      case GraphicsQuality.low:
        return 'Best for entry-level phones. Turns off background blur.';
      case GraphicsQuality.medium:
        return 'Balanced look and performance for most phones.';
      case GraphicsQuality.high:
        return 'Strongest glass blur. Best on premium phones.';
    }
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppColors.cyan,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          ...children,
        ],
      ),
    );
  }
}

class _VolumeRow extends StatelessWidget {
  const _VolumeRow({
    required this.label,
    required this.sliderKey,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final Key sliderKey;
  final double value;
  final ValueChanged<double>? onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: AppSpacing.sm),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(label),
              Text(
                '${(value * 100).round()}%',
                style: const TextStyle(color: AppColors.textSecondary),
              ),
            ],
          ),
        ),
        Slider(key: sliderKey, value: value, onChanged: onChanged),
      ],
    );
  }
}

class _GraphicsPicker extends StatelessWidget {
  const _GraphicsPicker({required this.value, required this.onChanged});

  final GraphicsQuality value;
  final ValueChanged<GraphicsQuality> onChanged;

  static const _labels = {
    GraphicsQuality.low: 'Low',
    GraphicsQuality.medium: 'Medium',
    GraphicsQuality.high: 'High',
  };

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (final quality in GraphicsQuality.values) ...[
          Expanded(
            child: GlassCard(
              key: Key('graphics_${quality.name}'),
              radius: AppRadius.chip,
              highlight: quality == value,
              onTap: () => onChanged(quality),
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Center(
                child: Text(
                  _labels[quality]!,
                  style: const TextStyle(fontWeight: FontWeight.w500),
                ),
              ),
            ),
          ),
          if (quality != GraphicsQuality.values.last)
            const SizedBox(width: AppSpacing.sm),
        ],
      ],
    );
  }
}

class _SoonRow extends StatelessWidget {
  const _SoonRow({required this.label, this.value});

  final String label;
  final String? value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Expanded(child: Text(label)),
          Text(
            value ?? 'Soon',
            style: const TextStyle(color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }
}