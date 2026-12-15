import 'package:flutter/widgets.dart';

import '../painting/shading.dart';
import '../theme/skeuo_theme.dart';
import '../theme/skeuo_theme_data.dart';
import 'common.dart';

/// A small indicator lamp that glows when [on].
///
/// Unlit, it shows as a dark dot in the theme's housing color, as on a real
/// panel. Switching fades the light in and out.
///
/// ```dart
/// SkeuoLed(on: isRecording, color: const Color(0xFFFF3B30))
/// ```
class SkeuoLed extends StatelessWidget {
  /// Creates an LED of diameter [size].
  const SkeuoLed({
    super.key,
    this.on = true,
    this.color,
    this.size = 8,
    this.glow = 1,
    this.duration = const Duration(milliseconds: 160),
    this.semanticLabel,
  });

  /// Whether the LED is lit.
  final bool on;

  /// The lit color. Defaults to [SkeuoThemeData.accent].
  final Color? color;

  /// The lamp's diameter in logical pixels. The glow spreads beyond it.
  final double size;

  /// The glow's strength: 0 for none, 1 by default.
  final double glow;

  /// Roughly how long the LED takes to light up or go out. Like a lamp, it
  /// comes on a little faster than this and fades out a little slower.
  final Duration duration;

  /// A description for screen readers, such as "Recording". When null the
  /// LED is decorative and hidden from them.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final theme = SkeuoTheme.of(context);
    final led = TweenAnimationBuilder<double>(
      tween: Tween<double>(end: on ? 1 : 0),
      duration: on ? duration * 0.6 : duration * 1.4,
      curve: on ? Curves.easeOut : Curves.easeIn,
      builder: (context, t, _) => CustomPaint(
        size: Size.square(size),
        painter: _LedPainter(
          on: t,
          color: color ?? theme.accent,
          offColor: shiftLightness(theme.housing, 0.06),
          glow: glow,
          light: theme.lighting,
        ),
      ),
    );
    if (semanticLabel == null) return ExcludeSemantics(child: led);
    return Semantics(
      label: semanticLabel,
      value: on ? 'on' : 'off',
      child: ExcludeSemantics(child: led),
    );
  }
}

class _LedPainter extends CustomPainter {
  _LedPainter({
    required this.on,
    required this.color,
    required this.offColor,
    required this.glow,
    required this.light,
  });

  final double on;
  final Color color;
  final Color offColor;
  final double glow;
  final Lighting light;

  @override
  void paint(Canvas canvas, Size size) {
    paintLed(
      canvas,
      size.center(Offset.zero),
      size.shortestSide / 2,
      light,
      color: color,
      offColor: offColor,
      on: on,
      glow: glow,
    );
  }

  @override
  bool shouldRepaint(_LedPainter old) =>
      old.on != on ||
      old.color != color ||
      old.offColor != offColor ||
      old.glow != glow ||
      old.light.angle != light.angle ||
      old.light.depth != light.depth;
}
