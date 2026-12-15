import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:skeuomorphism/skeuomorphism.dart';

import 'previews.dart';

/// The theme a preview URL asks for.
///
/// - `theme`: `studio` (default), `ivory` or `graphite`.
/// - `surface`, `accent`: hex colors such as `9DB4C0`. A `surface` seeds a
///   new theme with `SkeuoThemeData.fromSeed`; an `accent` alone recolors
///   the preset's LEDs.
/// - `light`: the light's direction in degrees (`-90` is straight above).
/// - `depth`: 0 (flat) to 2 (deep).
///
/// The docs page shows the Dart code for the same theme, so the two must
/// agree.
SkeuoThemeData previewTheme(Map<String, String> query) {
  var theme = switch (query['theme']) {
    'ivory' => SkeuoThemeData.ivory(),
    'graphite' => SkeuoThemeData.graphite(),
    _ => SkeuoThemeData.studio(),
  };
  final surface = _hexColor(query['surface']);
  final accent = _hexColor(query['accent']);
  if (surface != null) {
    theme = SkeuoThemeData.fromSeed(
      surface: surface,
      accent: accent ?? theme.accent,
    );
  } else if (accent != null) {
    theme = theme.copyWith(accent: accent);
  }
  final light = double.tryParse(query['light'] ?? '');
  if (light != null && light.isFinite) {
    theme = theme.copyWith(lightAngle: light * math.pi / 180);
  }
  final depth = double.tryParse(query['depth'] ?? '');
  if (depth != null && depth.isFinite) {
    theme = theme.copyWith(depth: depth.clamp(0.0, 2.0));
  }
  return theme;
}

Color? _hexColor(String? hex) {
  if (hex == null || !RegExp(r'^[0-9a-fA-F]{6}$').hasMatch(hex)) return null;
  return Color(0xFF000000 | int.parse(hex, radix: 16));
}

/// One component's preview on its own panel, filling the window.
///
/// The preview gets the window's width to wrap into, and shrinks to fit if
/// it's still too tall.
class PreviewScreen extends StatelessWidget {
  const PreviewScreen({super.key, required this.id, required this.theme});

  /// Which preview, a key of [previews].
  final String id;

  /// The theme to show it in. Changes animate.
  final SkeuoThemeData theme;

  @override
  Widget build(BuildContext context) {
    final builder = previews[id];
    return AnimatedSkeuoTheme(
      data: theme,
      child: SkeuoPanel(
        grain: 0.4,
        child: LayoutBuilder(
          builder: (context, constraints) {
            const pad = 20.0;
            final width = math.max(0.0, constraints.maxWidth - 2 * pad);
            return Padding(
              padding: const EdgeInsets.all(pad),
              child: Center(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: SizedBox(
                    width: width,
                    child: Center(
                      child: KeyedSubtree(
                        key: ValueKey(id),
                        child: builder == null
                            ? SkeuoLabel('No preview called "$id".')
                            : builder(context),
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
