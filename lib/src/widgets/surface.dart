import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../painting/shading.dart';
import '../theme/skeuo_theme.dart';
import '../theme/skeuo_theme_data.dart';
import 'common.dart';

/// How a [SkeuoSurface] sits relative to the panel.
enum SkeuoSurfaceStyle {
  /// Stands proud of the panel, lit on top and casting a shadow.
  raised,

  /// Sunk into the panel, shaded inside its lit edge.
  inset,

  /// Level with the panel: a plate with a fine edge.
  flat,
}

/// Wraps any widget in a raised plate, a recessed well or a flat plate.
///
/// This is how to give existing widgets, Material or not, a skeuomorphic
/// body: a text field in an inset well, a list on a raised card, a chart on
/// a flat plate.
///
/// ```dart
/// SkeuoSurface.inset(
///   padding: const EdgeInsets.all(12),
///   child: TextField(controller: controller),
/// )
/// ```
class SkeuoSurface extends StatelessWidget {
  /// Creates a surface in the given [style].
  const SkeuoSurface({
    super.key,
    this.style = SkeuoSurfaceStyle.raised,
    this.child,
    this.color,
    this.borderRadius = const BorderRadius.all(Radius.circular(10)),
    this.shape = BoxShape.rectangle,
    this.depth = 1,
    this.padding,
    this.width,
    this.height,
    this.clipBehavior = Clip.none,
  });

  /// Creates a [SkeuoSurfaceStyle.raised] surface.
  const SkeuoSurface.raised({
    super.key,
    this.child,
    this.color,
    this.borderRadius = const BorderRadius.all(Radius.circular(10)),
    this.shape = BoxShape.rectangle,
    this.depth = 1,
    this.padding,
    this.width,
    this.height,
    this.clipBehavior = Clip.none,
  }) : style = SkeuoSurfaceStyle.raised;

  /// Creates a [SkeuoSurfaceStyle.inset] surface (a recessed well).
  const SkeuoSurface.inset({
    super.key,
    this.child,
    this.color,
    this.borderRadius = const BorderRadius.all(Radius.circular(10)),
    this.shape = BoxShape.rectangle,
    this.depth = 1,
    this.padding,
    this.width,
    this.height,
    this.clipBehavior = Clip.none,
  }) : style = SkeuoSurfaceStyle.inset;

  /// Creates a [SkeuoSurfaceStyle.flat] surface.
  const SkeuoSurface.flat({
    super.key,
    this.child,
    this.color,
    this.borderRadius = const BorderRadius.all(Radius.circular(10)),
    this.shape = BoxShape.rectangle,
    this.depth = 1,
    this.padding,
    this.width,
    this.height,
    this.clipBehavior = Clip.none,
  }) : style = SkeuoSurfaceStyle.flat;

  /// Raised, inset or flat.
  final SkeuoSurfaceStyle style;

  /// The content.
  final Widget? child;

  /// The surface color. Defaults to [SkeuoThemeData.surface] (slightly
  /// darker for an inset well).
  final Color? color;

  /// The corner radii when [shape] is a rectangle.
  final BorderRadius borderRadius;

  /// A rectangle, or a circle filling the shorter side.
  final BoxShape shape;

  /// Multiplies the theme's depth for this surface.
  final double depth;

  /// Space between the edge and [child].
  final EdgeInsetsGeometry? padding;

  /// A fixed width, or null to fit the child.
  final double? width;

  /// A fixed height, or null to fit the child.
  final double? height;

  /// Whether to clip [child] to the surface's shape.
  final Clip clipBehavior;

  @override
  Widget build(BuildContext context) {
    final theme = SkeuoTheme.of(context);
    final base =
        color ??
        (style == SkeuoSurfaceStyle.inset
            ? shiftLightness(theme.surface, -0.04)
            : theme.surface);
    Widget? content = child;
    if (padding != null) content = Padding(padding: padding!, child: content);
    if (clipBehavior != Clip.none && content != null) {
      content = shape == BoxShape.circle
          ? ClipOval(clipBehavior: clipBehavior, child: content)
          : ClipRRect(
              borderRadius: borderRadius,
              clipBehavior: clipBehavior,
              child: content,
            );
    }
    return SizedBox(
      width: width,
      height: height,
      child: CustomPaint(
        painter: _SurfacePainter(
          style: style,
          color: base,
          surface: theme.surface,
          shadow: theme.shadow,
          borderRadius: borderRadius,
          circle: shape == BoxShape.circle,
          light: Lighting(theme.lightAngle, theme.depth * depth),
        ),
        child: content,
      ),
    );
  }
}

class _SurfacePainter extends CustomPainter {
  _SurfacePainter({
    required this.style,
    required this.color,
    required this.surface,
    required this.shadow,
    required this.borderRadius,
    required this.circle,
    required this.light,
  });

  final SkeuoSurfaceStyle style;
  final Color color;
  final Color surface;
  final Color shadow;
  final BorderRadius borderRadius;
  final bool circle;
  final Lighting light;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final rrect = circle
        ? RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: rect.center,
              width: size.shortestSide,
              height: size.shortestSide,
            ),
            Radius.circular(size.shortestSide / 2),
          )
        : borderRadius.toRRect(rect);
    final path = Path()..addRRect(rrect);
    final d = light.depth.clamp(0.0, 2.0);
    switch (style) {
      case SkeuoSurfaceStyle.raised:
        paintDropShadow(canvas, path, light, elevation: 7, color: shadow);
        canvas.drawPath(
          path,
          Paint()
            ..shader = light.linear(rect, [
              shiftLightness(color, 0.05 * d),
              shiftLightness(color, -0.04 * d),
            ]),
        );
        paintInnerShadow(
          canvas,
          path,
          offset: light.away * 1.5,
          blur: 1,
          color: Color.fromRGBO(255, 255, 255, 0.5 * math.min(d, 1)),
        );
        paintInnerShadow(
          canvas,
          path,
          offset: light.toLight * 1.5,
          blur: 1.5,
          color: fade(shadow, 0.45 * math.min(d, 1)),
        );
      case SkeuoSurfaceStyle.inset:
        // The panel's lip catches the light along the far edge.
        canvas.drawPath(
          path.shift(light.away * 1.2),
          Paint()..color = fade(shiftLightness(surface, 0.16), 0.9),
        );
        canvas.drawPath(
          path,
          Paint()
            ..shader = light.linear(rect, [
              shiftLightness(color, -0.03 * d),
              shiftLightness(color, 0.02 * d),
            ]),
        );
        paintInnerShadow(
          canvas,
          path,
          offset: light.away * 3.5 * d,
          blur: 3.5 * d + 0.5,
          color: shadow,
        );
      case SkeuoSurfaceStyle.flat:
        canvas.drawPath(path, Paint()..color = color);
        canvas.drawPath(
          path,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1
            ..color = fade(shiftLightness(color, -0.18), 0.8),
        );
        paintInnerShadow(
          canvas,
          path,
          offset: light.away * 1.2,
          blur: 0.6,
          color: Color.fromRGBO(255, 255, 255, 0.35 * math.min(d, 1)),
        );
    }
  }

  @override
  bool shouldRepaint(_SurfacePainter old) =>
      old.style != style ||
      old.color != color ||
      old.surface != surface ||
      old.shadow != shadow ||
      old.borderRadius != borderRadius ||
      old.circle != circle ||
      old.light.angle != light.angle ||
      old.light.depth != light.depth;
}

/// The faceplate a control panel is built on.
///
/// Fills its area with [SkeuoThemeData.surface], with a gentle sheen from the
/// light, and sets the default text and icon colors to the theme's ink so
/// plain `Text` and `Icon` widgets look printed on it. Set [grain] for a
/// fine powder-coat texture.
class SkeuoPanel extends StatelessWidget {
  /// Creates a panel behind [child].
  const SkeuoPanel({
    super.key,
    this.child,
    this.color,
    this.grain = 0,
    this.padding,
    this.borderRadius = BorderRadius.zero,
  }) : assert(grain >= 0 && grain <= 1);

  /// The controls on the panel.
  final Widget? child;

  /// The panel color. Defaults to [SkeuoThemeData.surface].
  final Color? color;

  /// Texture strength from 0 (smooth) to 1.
  final double grain;

  /// Space between the panel's edge and [child].
  final EdgeInsetsGeometry? padding;

  /// The panel's corner radii.
  final BorderRadius borderRadius;

  @override
  Widget build(BuildContext context) {
    final theme = SkeuoTheme.of(context);
    final ink = theme.resolvedLabelStyle;
    Widget? content = child;
    if (padding != null) content = Padding(padding: padding!, child: content);
    if (content != null) {
      content = DefaultTextStyle.merge(
        style: ink,
        child: IconTheme.merge(
          data: IconThemeData(color: theme.ink),
          child: content,
        ),
      );
    }
    return CustomPaint(
      painter: _PanelPainter(
        color: color ?? theme.surface,
        grain: grain,
        borderRadius: borderRadius,
        light: theme.lighting,
      ),
      child: content,
    );
  }
}

class _PanelPainter extends CustomPainter {
  _PanelPainter({
    required this.color,
    required this.grain,
    required this.borderRadius,
    required this.light,
  });

  final Color color;
  final double grain;
  final BorderRadius borderRadius;
  final Lighting light;

  static final Map<int, Float32List> _grainCache = {};

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final rrect = borderRadius.toRRect(rect);
    canvas.save();
    canvas.clipRRect(rrect);
    canvas.drawRect(
      rect,
      Paint()
        ..shader = light.linear(rect, [
          shiftLightness(color, 0.025),
          color,
          shiftLightness(color, -0.03),
        ]),
    );
    if (grain > 0) _paintGrain(canvas, size);
    canvas.restore();
  }

  void _paintGrain(Canvas canvas, Size size) {
    final w = size.width.ceil();
    final h = size.height.ceil();
    final key = w * 100003 + h;
    final points = _grainCache[key] ??= _grainPoints(w, h);
    if (_grainCache.length > 8) {
      _grainCache.remove(_grainCache.keys.first);
    }
    final half = points.length ~/ 2;
    final light = Paint()
      ..color = Color.fromRGBO(255, 255, 255, 0.10 * grain)
      ..strokeWidth = 1;
    final dark = Paint()
      ..color = Color.fromRGBO(0, 0, 0, 0.10 * grain)
      ..strokeWidth = 1;
    canvas.drawRawPoints(
      ui.PointMode.points,
      Float32List.sublistView(points, 0, half),
      light,
    );
    canvas.drawRawPoints(
      ui.PointMode.points,
      Float32List.sublistView(points, half),
      dark,
    );
  }

  static Float32List _grainPoints(int w, int h) {
    final count = math.min(60000, (w * h / 24).round()) * 2;
    final random = math.Random(7);
    final points = Float32List(count * 2);
    for (var i = 0; i < count; i++) {
      points[i * 2] = random.nextDouble() * w;
      points[i * 2 + 1] = random.nextDouble() * h;
    }
    return points;
  }

  @override
  bool shouldRepaint(_PanelPainter old) =>
      old.color != color ||
      old.grain != grain ||
      old.borderRadius != borderRadius ||
      old.light.angle != light.angle ||
      old.light.depth != light.depth;
}
