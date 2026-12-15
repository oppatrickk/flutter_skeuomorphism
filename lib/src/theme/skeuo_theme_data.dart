import 'dart:math' as math;
import 'dart:ui' show Brightness, lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

import '../painting/shading.dart';
import 'skeuo_theme.dart';

/// Colors, lighting and motion shared by every skeuomorphic widget.
///
/// Give one to a subtree with [SkeuoTheme] (or [AnimatedSkeuoTheme] to
/// animate changes). Widgets without a [SkeuoTheme] ancestor use
/// [SkeuoThemeData.studio].
///
/// The quickest way to recolor everything is [SkeuoThemeData.fromSeed], which
/// derives the cap, housing, ink and shadow colors from one [surface] color:
///
/// ```dart
/// SkeuoTheme(
///   data: SkeuoThemeData.fromSeed(
///     surface: const Color(0xFF9DB4C0),
///     accent: const Color(0xFFFF5A36),
///   ),
///   child: const MyPanel(),
/// )
/// ```
///
/// Every widget also takes its own `color` (and, where it has one,
/// `accentColor`), which win over the theme.
@immutable
class SkeuoThemeData with Diagnosticable {
  /// Creates a theme from explicit colors.
  ///
  /// Prefer [SkeuoThemeData.fromSeed], which derives matching values.
  const SkeuoThemeData({
    required this.surface,
    required this.cap,
    required this.housing,
    required this.accent,
    required this.ink,
    required this.shadow,
    this.labelStyle = defaultLabelStyle,
    this.lightAngle = defaultLightAngle,
    this.depth = 1.0,
    this.pressDuration = const Duration(milliseconds: 70),
    this.enableFeedback = true,
  });

  /// Derives a full theme from a [surface] (panel) color.
  ///
  /// Any color you pass is used as is; the rest are derived from [surface]:
  /// caps a shade darker than a light panel (or lighter than a dark one),
  /// a near-black [housing] in the panel's hue, readable [ink] and a
  /// [shadow] that suits the panel's brightness. [brightness] is estimated from [surface] when omitted.
  factory SkeuoThemeData.fromSeed({
    required Color surface,
    Color? accent,
    Color? cap,
    Color? housing,
    Color? ink,
    Color? shadow,
    Brightness? brightness,
    TextStyle labelStyle = defaultLabelStyle,
    double lightAngle = defaultLightAngle,
    double depth = 1.0,
    Duration pressDuration = const Duration(milliseconds: 70),
    bool enableFeedback = true,
  }) {
    final isLight = (brightness ?? brightnessOf(surface)) == Brightness.light;
    final hsl = HSLColor.fromColor(surface);
    return SkeuoThemeData(
      surface: surface,
      cap: cap ?? shiftLightness(surface, isLight ? -0.05 : 0.08),
      housing:
          housing ??
          hsl
              .withSaturation(hsl.saturation * 0.35)
              .withLightness(isLight ? 0.13 : 0.08)
              .toColor(),
      accent: accent ?? defaultAccent,
      ink:
          ink ??
          hsl
              .withSaturation(hsl.saturation * 0.4)
              .withLightness(isLight ? 0.28 : 0.76)
              .toColor(),
      shadow:
          shadow ??
          (isLight
              ? hsl
                    .withSaturation(hsl.saturation * 0.5)
                    .withLightness(0.10)
                    .toColor()
                    .withValues(alpha: 0.55)
              : const Color(0xBF000000)),
      labelStyle: labelStyle,
      lightAngle: lightAngle,
      depth: depth,
      pressDuration: pressDuration,
      enableFeedback: enableFeedback,
    );
  }

  /// Light grey panel with mint LEDs, like a studio mixer. The default.
  factory SkeuoThemeData.studio() => SkeuoThemeData.fromSeed(
    surface: const Color(0xFFAFAFAD),
    accent: defaultAccent,
  );

  /// Warm off-white panel with an orange accent, like 1960s hi-fi.
  factory SkeuoThemeData.ivory() => SkeuoThemeData.fromSeed(
    surface: const Color(0xFFECEAE4),
    cap: const Color(0xFFF3F1EA),
    accent: const Color(0xFFF2552C),
  );

  /// Dark charcoal panel with amber LEDs.
  factory SkeuoThemeData.graphite() => SkeuoThemeData.fromSeed(
    surface: const Color(0xFF2F3034),
    accent: const Color(0xFFFFAE3B),
  );

  /// The default [accent]: mint LED green.
  static const Color defaultAccent = Color(0xFF0EF4D4);

  /// The default [lightAngle]: from above, slightly to the left.
  static const double defaultLightAngle = -math.pi * 7 / 12;

  /// The default [labelStyle]: small, lightly tracked panel lettering.
  static const TextStyle defaultLabelStyle = TextStyle(
    fontSize: 11,
    letterSpacing: 0.6,
    height: 1.2,
  );

  /// The panel (faceplate) color, used by `SkeuoPanel`, bezels and the
  /// collar around caps.
  final Color surface;

  /// The face color of buttons, keys, knobs and fader caps.
  final Color cap;

  /// The dark color of recessed wells: key bank housings, switch slots,
  /// fader tracks, grille holes and unlit LEDs.
  final Color housing;

  /// The color of lit LEDs, knob LED indicators and focus rings.
  final Color accent;

  /// The color of printed labels, glyphs and scale ticks.
  final Color ink;

  /// The color of drop shadows and inner shadows. Its alpha sets their
  /// strength.
  final Color shadow;

  /// The base style for labels (`SkeuoLabel`, knob scales, fader labels).
  /// Its color, when null, is [ink].
  final TextStyle labelStyle;

  /// The direction the light comes from, in radians in screen coordinates:
  /// `-pi / 2` is straight above, `0` is from the right. Every highlight and
  /// shadow follows it.
  final double lightAngle;

  /// Shadow and bevel strength: 0 is flat, 1 is the default, 2 is deep.
  final double depth;

  /// How long a cap takes to go down when pressed. Every other movement is
  /// timed from it: caps spring back up in about three times as long,
  /// switches snap over in twice as long, and knobs and faders glide over
  /// key and wheel steps in twice as long. Raise it to slow the whole
  /// panel down, or set it to [Duration.zero] for controls that jump
  /// straight to their new position.
  final Duration pressDuration;

  /// Whether controls give haptic feedback (press, detent clicks).
  final bool enableFeedback;

  /// [labelStyle] with its color filled in from [ink].
  TextStyle get resolvedLabelStyle =>
      labelStyle.color == null ? labelStyle.copyWith(color: ink) : labelStyle;

  /// Whether the panel reads as light or dark.
  Brightness get brightness => brightnessOf(surface);

  /// Returns a copy of this theme with the given fields replaced.
  SkeuoThemeData copyWith({
    Color? surface,
    Color? cap,
    Color? housing,
    Color? accent,
    Color? ink,
    Color? shadow,
    TextStyle? labelStyle,
    double? lightAngle,
    double? depth,
    Duration? pressDuration,
    bool? enableFeedback,
  }) {
    return SkeuoThemeData(
      surface: surface ?? this.surface,
      cap: cap ?? this.cap,
      housing: housing ?? this.housing,
      accent: accent ?? this.accent,
      ink: ink ?? this.ink,
      shadow: shadow ?? this.shadow,
      labelStyle: labelStyle ?? this.labelStyle,
      lightAngle: lightAngle ?? this.lightAngle,
      depth: depth ?? this.depth,
      pressDuration: pressDuration ?? this.pressDuration,
      enableFeedback: enableFeedback ?? this.enableFeedback,
    );
  }

  /// Linearly interpolates between two themes.
  ///
  /// [lightAngle] turns the short way round; [pressDuration] and
  /// [enableFeedback] switch at the midpoint.
  static SkeuoThemeData lerp(SkeuoThemeData a, SkeuoThemeData b, double t) {
    if (identical(a, b)) return a;
    var turn = (b.lightAngle - a.lightAngle) % (2 * math.pi);
    if (turn > math.pi) turn -= 2 * math.pi;
    return SkeuoThemeData(
      surface: Color.lerp(a.surface, b.surface, t)!,
      cap: Color.lerp(a.cap, b.cap, t)!,
      housing: Color.lerp(a.housing, b.housing, t)!,
      accent: Color.lerp(a.accent, b.accent, t)!,
      ink: Color.lerp(a.ink, b.ink, t)!,
      shadow: Color.lerp(a.shadow, b.shadow, t)!,
      labelStyle: TextStyle.lerp(a.labelStyle, b.labelStyle, t)!,
      lightAngle: t == 1 ? b.lightAngle : a.lightAngle + turn * t,
      depth: lerpDouble(a.depth, b.depth, t)!,
      pressDuration: t < 0.5 ? a.pressDuration : b.pressDuration,
      enableFeedback: t < 0.5 ? a.enableFeedback : b.enableFeedback,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is SkeuoThemeData &&
        other.surface == surface &&
        other.cap == cap &&
        other.housing == housing &&
        other.accent == accent &&
        other.ink == ink &&
        other.shadow == shadow &&
        other.labelStyle == labelStyle &&
        other.lightAngle == lightAngle &&
        other.depth == depth &&
        other.pressDuration == pressDuration &&
        other.enableFeedback == enableFeedback;
  }

  @override
  int get hashCode => Object.hash(
    surface,
    cap,
    housing,
    accent,
    ink,
    shadow,
    labelStyle,
    lightAngle,
    depth,
    pressDuration,
    enableFeedback,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ColorProperty('surface', surface))
      ..add(ColorProperty('cap', cap))
      ..add(ColorProperty('housing', housing))
      ..add(ColorProperty('accent', accent))
      ..add(ColorProperty('ink', ink))
      ..add(ColorProperty('shadow', shadow))
      ..add(DiagnosticsProperty<TextStyle>('labelStyle', labelStyle))
      ..add(DoubleProperty('lightAngle', lightAngle))
      ..add(DoubleProperty('depth', depth))
      ..add(DiagnosticsProperty<Duration>('pressDuration', pressDuration))
      ..add(
        FlagProperty(
          'enableFeedback',
          value: enableFeedback,
          ifFalse: 'feedback disabled',
        ),
      );
  }
}
