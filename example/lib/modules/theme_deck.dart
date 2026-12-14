import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:skeuomorphism/skeuomorphism.dart';

import '../widgets/module.dart';

/// Recolors the whole console with the package's own controls: preset keys,
/// knobs for the panel's hue, tint and lightness and the accent's hue, a
/// knob that points where the light comes from, and a depth fader.
class ThemeDeck extends StatelessWidget {
  const ThemeDeck({super.key, required this.theme, required this.onChanged});

  final SkeuoThemeData theme;
  final ValueChanged<SkeuoThemeData> onChanged;

  static final Map<String, SkeuoThemeData> presets = {
    'studio': SkeuoThemeData.studio(),
    'ivory': SkeuoThemeData.ivory(),
    'graphite': SkeuoThemeData.graphite(),
  };

  // The light knob points where the light comes from: its angle is the
  // value. A full-turn knob's stops are at the bottom, so its range runs
  // from -3/2 pi to 1/2 pi.
  static const double _lightMin = -math.pi * 1.5;
  static const double _lightMax = math.pi * 0.5;

  static double _wrapLight(double angle) {
    var a = angle;
    while (a < _lightMin) {
      a += 2 * math.pi;
    }
    while (a > _lightMax) {
      a -= 2 * math.pi;
    }
    return a;
  }

  /// Rebuilds the theme from seed colors, keeping light and depth.
  void _reseed({HSLColor? surface, HSLColor? accent}) {
    onChanged(
      SkeuoThemeData.fromSeed(
        surface: (surface ?? HSLColor.fromColor(theme.surface)).toColor(),
        accent: (accent ?? HSLColor.fromColor(theme.accent)).toColor(),
        lightAngle: theme.lightAngle,
        depth: theme.depth,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final surface = HSLColor.fromColor(theme.surface);
    final accent = HSLColor.fromColor(theme.accent);
    final preset = presets.entries
        .where(
          (e) =>
              e.value.copyWith(
                lightAngle: theme.lightAngle,
                depth: theme.depth,
              ) ==
              theme,
        )
        .map((e) => e.key)
        .toSet();

    return Module(
      title: 'Theme',
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SkeuoKeyBank<String>(
            keys: [
              for (final name in presets.keys)
                SkeuoKey(value: name, label: SkeuoLabel(name)),
            ],
            keySize: const Size(52, 44),
            selected: preset,
            emptySelectionAllowed: true,
            onSelectionChanged: (s) {
              if (s.isEmpty) return;
              onChanged(
                presets[s.single]!.copyWith(
                  lightAngle: theme.lightAngle,
                  depth: theme.depth,
                ),
              );
            },
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 20,
            children: [
              Captioned(
                'hue',
                child: SkeuoKnob(
                  value: surface.hue,
                  max: 360,
                  size: 52,
                  onChanged: (v) => _reseed(surface: surface.withHue(v)),
                  semanticLabel: 'Panel hue',
                  semanticFormatterCallback: (v) => '${v.round()} degrees',
                ),
              ),
              Captioned(
                'tint',
                child: SkeuoKnob(
                  value: surface.saturation.clamp(0, 0.6),
                  max: 0.6,
                  size: 52,
                  onChanged: (v) => _reseed(surface: surface.withSaturation(v)),
                  semanticLabel: 'Panel tint',
                ),
              ),
              Captioned(
                'shade',
                child: SkeuoKnob(
                  value: surface.lightness.clamp(0.08, 0.95),
                  min: 0.08,
                  max: 0.95,
                  size: 52,
                  onChanged: (v) => _reseed(surface: surface.withLightness(v)),
                  semanticLabel: 'Panel lightness',
                ),
              ),
              Captioned(
                'accent',
                child: SkeuoKnob(
                  value: accent.hue,
                  max: 360,
                  size: 52,
                  indicator: SkeuoKnobIndicator.led,
                  onChanged: (v) => _reseed(accent: accent.withHue(v)),
                  semanticLabel: 'Accent hue',
                  semanticFormatterCallback: (v) => '${v.round()} degrees',
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.end,
            spacing: 28,
            children: [
              Captioned(
                'light',
                child: SkeuoKnob(
                  value: _wrapLight(theme.lightAngle),
                  min: _lightMin,
                  max: _lightMax,
                  sweepAngle: 2 * math.pi,
                  dragMode: SkeuoKnobDragMode.rotary,
                  style: SkeuoKnobStyle.pointer,
                  indicatorColor: theme.accent,
                  size: 56,
                  onChanged: (v) => onChanged(theme.copyWith(lightAngle: v)),
                  semanticLabel: 'Light direction',
                  semanticFormatterCallback: (v) =>
                      '${((v * 180 / math.pi + 450) % 360).round()} degrees',
                ),
              ),
              Captioned(
                'depth',
                child: SkeuoFader(
                  value: theme.depth,
                  max: 2,
                  axis: Axis.horizontal,
                  length: 150,
                  capSize: const Size(30, 18),
                  ticks: 9,
                  onChanged: (v) => onChanged(theme.copyWith(depth: v)),
                  semanticLabel: 'Depth',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
