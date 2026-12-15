// Internal lighting and painting helpers shared by every widget's painter.
//
// Not exported. Everything here works from a base color and one light
// direction, so a whole panel recolors from a theme and stays consistently
// lit. Only Canvas, Path, gradients and blur mask filters are used: no
// images, shaders or assets, so painting works on every renderer.

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

const Color _white = Color(0xFFFFFFFF);
const Color _black = Color(0xFF000000);

/// Moves [color]'s HSL lightness by [amount] (-1 to 1), keeping its hue,
/// saturation and alpha.
Color shiftLightness(Color color, double amount) {
  if (amount == 0) return color;
  final hsl = HSLColor.fromColor(color);
  return hsl.withLightness((hsl.lightness + amount).clamp(0.0, 1.0)).toColor();
}

/// Whether [color] reads as light or dark, using the same luminance threshold
/// as Material's `ThemeData.estimateBrightnessForColor`.
Brightness brightnessOf(Color color) {
  final luminance = color.computeLuminance();
  return (luminance + 0.05) * (luminance + 0.05) > 0.15
      ? Brightness.light
      : Brightness.dark;
}

/// A mark color (indicator line, printed glyph) that reads on [background].
Color contrastingMark(Color background) =>
    brightnessOf(background) == Brightness.light
    ? const Color(0xFF1C1C1E)
    : const Color(0xFFF2F2F0);

/// [color] with its alpha multiplied by [factor].
Color fade(Color color, double factor) =>
    color.withValues(alpha: (color.a * factor).clamp(0.0, 1.0));

/// One light source for a whole panel.
@immutable
class Lighting {
  /// Light coming from [angle] (radians, screen coordinates: `-pi / 2` is
  /// straight above), with shadows scaled by [depth].
  const Lighting(this.angle, this.depth);

  /// Direction toward the light, in radians.
  final double angle;

  /// Shadow and bevel strength multiplier; 0 is flat.
  final double depth;

  /// Unit vector pointing toward the light.
  Offset get toLight => Offset(math.cos(angle), math.sin(angle));

  /// Unit vector pointing away from the light (where shadows fall).
  Offset get away => Offset(-math.cos(angle), -math.sin(angle));

  /// Gradient alignment on the lit side of a shape.
  Alignment get lit => Alignment(math.cos(angle), math.sin(angle));

  /// Gradient alignment on the shaded side of a shape.
  Alignment get shaded => Alignment(-math.cos(angle), -math.sin(angle));

  /// How directly a surface whose outward normal points at [normalAngle]
  /// faces the light: 1 facing it, -1 facing away.
  double facing(double normalAngle) => math.cos(normalAngle - angle);

  /// A linear gradient across [rect], [colors] running from the lit side to
  /// the shaded side.
  Shader linear(Rect rect, List<Color> colors, [List<double>? stops]) =>
      LinearGradient(
        begin: lit,
        end: shaded,
        colors: colors,
        stops: stops,
      ).createShader(rect);
}

/// A drop shadow under [path]: a soft ambient layer plus a tight contact
/// layer, both falling away from the light.
void paintDropShadow(
  Canvas canvas,
  Path path,
  Lighting light, {
  required double elevation,
  required Color color,
}) {
  final e = elevation * light.depth;
  if (e <= 0.01 || color.a == 0) return;
  canvas.drawPath(
    path.shift(light.away * e * 0.75),
    Paint()
      ..color = fade(color, 0.55)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, e * 0.95 + 0.5),
  );
  canvas.drawPath(
    path.shift(light.away * e * 0.22),
    Paint()
      ..color = fade(color, 0.85)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, e * 0.28 + 0.4),
  );
}

/// The long, soft shadow cast by a part standing [elevation] proud of the
/// panel, such as a knob or a raised button: dark where it leaves the part's
/// edge and fading well beyond it.
void paintCastShadow(
  Canvas canvas,
  Path path,
  Lighting light, {
  required double elevation,
  required Color color,
}) {
  final e = elevation * light.depth;
  if (e <= 0.01 || color.a == 0) return;
  canvas.drawPath(
    path.shift(light.away * e * 1.4),
    Paint()
      ..color = fade(color, 1.27)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, e * 0.6 + 0.5),
  );
  canvas.drawPath(
    path.shift(light.away * e * 0.25),
    Paint()
      ..color = fade(color, 0.6)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, e * 0.25 + 0.4),
  );
}

/// A shadow (or, with a light [color], a highlight) painted inside [path].
///
/// The band appears on the side opposite to [offset]: an offset away from the
/// light darkens the lit inner edge, as on a recess.
void paintInnerShadow(
  Canvas canvas,
  Path path, {
  required Offset offset,
  required double blur,
  required Color color,
}) {
  if (color.a == 0) return;
  final bounds = path.getBounds().inflate(blur * 3 + offset.distance + 2);
  final ring = Path()
    ..fillType = PathFillType.evenOdd
    ..addRect(bounds)
    ..addPath(path, offset);
  canvas.save();
  canvas.clipPath(path);
  canvas.drawPath(
    ring,
    Paint()
      ..color = color
      ..maskFilter = blur > 0 ? MaskFilter.blur(BlurStyle.normal, blur) : null,
  );
  canvas.restore();
}

/// The face of a button, key dish or knob cap.
///
/// [concave] dishes are darker on the lit side (their near wall shades the
/// face) and brighten toward the far wall, which faces the light; [convex]
/// domes catch the light on the lit side and carry a specular spot.
/// [strength] scales the shading, for shallow dishes such as key tops.
void paintFace(
  Canvas canvas,
  RRect rrect,
  Lighting light, {
  required Color color,
  required FaceForm form,
  double strength = 1,
}) {
  final rect = rrect.outerRect;
  final path = Path()..addRRect(rrect);
  final size = rect.shortestSide;
  final d = light.depth.clamp(0.0, 2.0);
  switch (form) {
    case FaceForm.concave:
      final s = d * strength;
      final a = s.clamp(0.0, 1.0);
      canvas.drawPath(
        path,
        Paint()
          ..shader = light.linear(
            rect,
            [
              shiftLightness(color, -0.2 * s),
              shiftLightness(color, 0.01 * s),
              shiftLightness(color, 0.26 * s),
            ],
            const [0.04, 0.5, 0.96],
          ),
      );
      // The near wall hides the light from the top of the dish.
      paintInnerShadow(
        canvas,
        path,
        offset: light.away * size * 0.05 * d,
        blur: size * 0.06 + 0.5,
        color: Color.fromRGBO(0, 0, 0, 0.22 * a),
      );
      // The far wall faces the light.
      paintInnerShadow(
        canvas,
        path,
        offset: light.toLight * size * 0.02 * d,
        blur: size * 0.02 + 0.3,
        color: Color.fromRGBO(255, 255, 255, 0.3 * a),
      );
      // A fine bright lip where the rim turns down into the dish.
      paintInnerShadow(
        canvas,
        path,
        offset: light.away * math.max(0.8, size * 0.014),
        blur: 0.5,
        color: Color.fromRGBO(255, 255, 255, 0.3 * a),
      );
    case FaceForm.convex:
      canvas.drawPath(
        path,
        Paint()
          ..shader = light.linear(rect, [
            shiftLightness(color, 0.10 * d),
            color,
            shiftLightness(color, -0.13 * d),
          ]),
      );
      canvas.save();
      canvas.clipPath(path);
      final spot = rect.center + light.toLight * size * 0.22;
      canvas.drawCircle(
        spot,
        size * 0.45,
        Paint()
          ..shader = RadialGradient(
            colors: [
              Color.fromRGBO(255, 255, 255, 0.38 * d.clamp(0.0, 1.0)),
              const Color(0x00FFFFFF),
            ],
          ).createShader(Rect.fromCircle(center: spot, radius: size * 0.45)),
      );
      canvas.restore();
      paintInnerShadow(
        canvas,
        path,
        offset: light.toLight * size * 0.03 * d,
        blur: size * 0.04 + 0.4,
        color: Color.fromRGBO(0, 0, 0, 0.22 * d.clamp(0.0, 1.0)),
      );
      paintInnerShadow(
        canvas,
        path,
        offset: light.away * size * 0.02 * d,
        blur: size * 0.015 + 0.3,
        color: Color.fromRGBO(255, 255, 255, 0.5 * d.clamp(0.0, 1.0)),
      );
    case FaceForm.flat:
      canvas.drawPath(
        path,
        Paint()
          ..shader = light.linear(rect, [
            shiftLightness(color, 0.04 * d),
            shiftLightness(color, -0.04 * d),
          ]),
      );
      paintInnerShadow(
        canvas,
        path,
        offset: light.away * 1.2,
        blur: 0.8,
        color: Color.fromRGBO(255, 255, 255, 0.4 * d.clamp(0.0, 1.0)),
      );
  }
}

/// Internal mirror of the public `SkeuoCap` so painting doesn't depend on
/// widget files.
enum FaceForm {
  /// Dished in.
  concave,

  /// Domed out.
  convex,

  /// Level.
  flat,
}

/// The collar ring around a cap, like the bezel of a panel button, and the
/// cap's wall standing up inside it, shaded from [cap].
///
/// Raised ([press] 0), the collar's far side turns away from the light and
/// the whole part casts a shadow of [elevation]. Pressed in ([press] 1), the
/// shadow is gone and the collar's far lip catches the light instead. The
/// cap's face, [inner], is left for the caller to paint.
void paintBezel(
  Canvas canvas,
  RRect outer,
  RRect inner,
  Lighting light, {
  required Color surface,
  required Color shadow,
  Color? cap,
  double elevation = 5,
  double press = 0,
}) {
  final outerPath = Path()..addRRect(outer);
  final d = light.depth.clamp(0.0, 2.0);
  final p = press.clamp(0.0, 1.0);
  // A cap springing back pops a little past rest: let its shadow follow.
  paintCastShadow(
    canvas,
    outerPath,
    light,
    elevation: elevation * (1 - press).clamp(0.0, 1.3),
    color: shadow,
  );
  canvas.drawPath(
    outerPath,
    Paint()
      ..shader = light.linear(
        outer.outerRect,
        [
          shiftLightness(surface, -0.12 * d),
          shiftLightness(surface, 0.01 * d),
          Color.lerp(
            shiftLightness(surface, -0.32 * d),
            shiftLightness(surface, 0.15 * d),
            p,
          )!,
        ],
        const [0.02, 0.5, 0.98],
      ),
  );
  // The cap's wall, standing up inside the collar: a band of the cap's
  // color, darkest where it hides from the light, with a lit crest.
  final wallColor = cap ?? surface;
  final wallWidth = math.max(1.5, outer.outerRect.shortestSide * 0.065);
  final wall = inner.inflate(wallWidth);
  final w = d.clamp(0.5, 1.5);
  canvas.drawRRect(
    wall,
    Paint()
      ..shader = light.linear(wall.outerRect, [
        shiftLightness(wallColor, -0.14 * w),
        shiftLightness(wallColor, -0.06 * w),
      ]),
  );
  final crest = wall.deflate(wallWidth * 0.42);
  canvas.drawRRect(
    crest,
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(1.0, wallWidth * 0.14)
      ..shader = light.linear(
        crest.outerRect,
        [
          Color.fromRGBO(255, 255, 255, 0.4 * d.clamp(0.0, 1.0)),
          const Color(0x00FFFFFF),
          const Color(0x00FFFFFF),
        ],
        const [0, 0.55, 1],
      ),
  );
  // The dark gap where the cap face meets its wall.
  canvas.drawRRect(
    inner.inflate(math.max(0.8, wallWidth * 0.12)),
    Paint()..color = shiftLightness(wallColor, -0.27 * w),
  );
}

/// A glowing LED of [radius] at [center].
///
/// [on] runs from 0 (unlit, [offColor]) to 1 (fully lit [color]).
void paintLed(
  Canvas canvas,
  Offset center,
  double radius,
  Lighting light, {
  required Color color,
  required Color offColor,
  required double on,
  double glow = 1,
}) {
  final t = on.clamp(0.0, 1.0);
  final rect = Rect.fromCircle(center: center, radius: radius);
  // The lamp sits in a hole: the hole's far lip catches the light.
  canvas.drawCircle(
    center + light.away * math.max(0.6, radius * 0.16),
    radius,
    Paint()..color = fade(_white, 0.24),
  );
  if (t > 0 && glow > 0) {
    canvas.drawCircle(
      center,
      radius * 1.7,
      Paint()
        ..color = fade(color, 0.5 * t * glow)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, radius * 1.1),
    );
  }
  final body = Color.lerp(offColor, color, t)!;
  canvas.drawCircle(
    center,
    radius,
    Paint()
      ..shader = RadialGradient(
        center: light.lit * 0.25,
        radius: 0.9,
        colors: [
          Color.lerp(
            shiftLightness(offColor, 0.03),
            shiftLightness(color, 0.05),
            t,
          )!,
          body,
          Color.lerp(shiftLightness(offColor, -0.03), color, t)!,
        ],
        stops: const [0, 0.55, 1],
      ).createShader(rect),
  );
  if (t < 1) {
    // Unlit, the lamp is shaded by the hole's near wall.
    paintInnerShadow(
      canvas,
      Path()..addOval(rect),
      offset: light.away * radius * 0.25,
      blur: radius * 0.2 + 0.2,
      color: Color.fromRGBO(0, 0, 0, 0.35 * (1 - t)),
    );
  }
  canvas.drawCircle(
    center + light.toLight * radius * 0.38,
    radius * 0.28,
    Paint()
      ..color = fade(_white, 0.05 + 0.12 * t)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, radius * 0.18 + 0.1),
  );
}

/// A drilled hole, as in a speaker grille: dark inside, shaded on the lit
/// inner wall, with a highlight on the plate's lip below it.
void paintHole(
  Canvas canvas,
  Offset center,
  double radius,
  Lighting light, {
  required Color surface,
  required Color housing,
}) {
  canvas.drawCircle(
    center + light.away * math.max(0.7, radius * 0.16),
    radius,
    Paint()..color = fade(shiftLightness(surface, 0.12), 0.85),
  );
  final path = Path()..addOval(Rect.fromCircle(center: center, radius: radius));
  canvas.drawPath(path, Paint()..color = shiftLightness(housing, 0.16));
  paintInnerShadow(
    canvas,
    path,
    offset: light.away * radius * 0.4,
    blur: radius * 0.25,
    color: const Color(0xB3000000),
  );
}

/// Grip ridges around a knob rim between [innerRadius] and [outerRadius],
/// turned by [rotation]. Each ridge is shaded by how it faces the light.
void paintKnurl(
  Canvas canvas,
  Offset center,
  double outerRadius,
  double innerRadius,
  Lighting light, {
  required Color color,
  required double rotation,
  int ridges = 60,
}) {
  final ring = Path()
    ..fillType = PathFillType.evenOdd
    ..addOval(Rect.fromCircle(center: center, radius: outerRadius))
    ..addOval(Rect.fromCircle(center: center, radius: innerRadius));
  final rect = Rect.fromCircle(center: center, radius: outerRadius);
  canvas.drawPath(
    ring,
    Paint()
      ..shader = light.linear(rect, [
        shiftLightness(color, 0.12),
        color,
        shiftLightness(color, -0.14),
      ]),
  );
  final pitch = 2 * math.pi / ridges;
  final groove = Paint()
    ..strokeWidth = math.max(0.8, outerRadius * pitch * 0.32)
    ..strokeCap = StrokeCap.butt;
  final shine = Paint()
    ..strokeWidth = math.max(0.6, outerRadius * pitch * 0.22)
    ..strokeCap = StrokeCap.butt;
  for (var i = 0; i < ridges; i++) {
    final a = rotation + i * pitch;
    final dir = Offset(math.cos(a), math.sin(a));
    final facing = light.facing(a);
    groove.color = Color.fromRGBO(0, 0, 0, 0.30 + 0.18 * (1 - facing) / 2);
    canvas.drawLine(
      center + dir * (innerRadius + 0.5),
      center + dir * (outerRadius - 0.5),
      groove,
    );
    final b = a + pitch * 0.5;
    final dirB = Offset(math.cos(b), math.sin(b));
    shine.color = Color.fromRGBO(
      255,
      255,
      255,
      0.10 + 0.35 * math.max(0, light.facing(b)),
    );
    canvas.drawLine(
      center + dirB * (innerRadius + 0.5),
      center + dirB * (outerRadius - 0.5),
      shine,
    );
  }
  canvas.drawCircle(
    center,
    innerRadius,
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = fade(_black, 0.35),
  );
}

/// The keyboard-focus ring around [rrect].
void paintFocusRing(Canvas canvas, RRect rrect, Color color) {
  canvas.drawRRect(
    rrect.inflate(3.5),
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..color = fade(color, 0.9),
  );
}

/// A rounded rectangle centered at [center], [along] long on the control's
/// axis ([vertical] or horizontal) and [across] wide.
RRect axisRRect(
  Offset center,
  double along,
  double across, {
  required bool vertical,
  required double radius,
}) {
  final rect = Rect.fromCenter(
    center: center,
    width: vertical ? across : along,
    height: vertical ? along : across,
  );
  return RRect.fromRectAndRadius(rect, Radius.circular(radius));
}
