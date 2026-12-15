import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../painting/shading.dart';
import '../theme/skeuo_theme.dart';
import '../theme/skeuo_theme_data.dart';
import 'button.dart';
import 'common.dart';

/// The body of a [SkeuoKnob].
enum SkeuoKnobStyle {
  /// A round cap in a raised collar.
  smooth,

  /// A cap ringed by grip ridges that turn with the knob.
  knurled,

  /// A round base with a raised bar across it, like an oven or selector
  /// knob.
  pointer,
}

/// How a [SkeuoKnob] marks its position.
enum SkeuoKnobIndicator {
  /// A printed line from the center toward the rim.
  line,

  /// A glowing line in the accent color, like a lit indicator.
  led,

  /// A printed dot near the rim.
  dot,

  /// No mark (the pointer style's bar still shows the position).
  none,
}

/// How dragging turns a [SkeuoKnob].
enum SkeuoKnobDragMode {
  /// Drag up to increase and down to decrease, as in most audio software.
  vertical,

  /// Drag around the knob's center, as if turning it.
  rotary,
}

/// Tick marks and labels printed around a [SkeuoKnob].
@immutable
class SkeuoKnobScale {
  /// Creates a scale of [ticks] evenly spaced marks and [labels].
  const SkeuoKnobScale({
    this.ticks = 11,
    this.labels = const [],
    this.color,
    this.style,
    this.extent = 22,
  }) : assert(ticks >= 0);

  /// How many tick marks to spread across the knob's sweep; 0 for none.
  final int ticks;

  /// Labels as `(value, text)` pairs, values between the knob's `min` and
  /// `max`, for example `[(-1, 'UV'), (0, '0'), (1, 'IR')]`.
  final List<(double, String)> labels;

  /// The tick and label color. Defaults to [SkeuoThemeData.ink].
  final Color? color;

  /// Merged over [SkeuoThemeData.labelStyle] for the labels.
  final TextStyle? style;

  /// The space reserved on every side of the knob for the scale.
  final double extent;

  @override
  bool operator ==(Object other) =>
      other is SkeuoKnobScale &&
      other.ticks == ticks &&
      listEquals(other.labels, labels) &&
      other.color == color &&
      other.style == style &&
      other.extent == extent;

  @override
  int get hashCode =>
      Object.hash(ticks, Object.hashAll(labels), color, style, extent);
}

/// A rotary knob for a value between [min] and [max].
///
/// Drag it (vertically by default, see [dragMode]), scroll over it, or use
/// the arrow keys, Page Up / Page Down and Home / End when it has focus. With
/// [divisions] it clicks between detents. Screen readers see it as a slider.
///
/// ```dart
/// SkeuoKnob(
///   value: volume,
///   onChanged: (v) => setState(() => volume = v),
///   indicator: SkeuoKnobIndicator.led,
///   color: const Color(0xFF3A3A3C),
/// )
/// ```
class SkeuoKnob extends StatefulWidget {
  /// Creates a knob showing [value].
  ///
  /// A null [onChanged] disables it.
  const SkeuoKnob({
    super.key,
    required this.value,
    required this.onChanged,
    this.onChangeStart,
    this.onChangeEnd,
    this.min = 0,
    this.max = 1,
    this.divisions,
    this.size = 72,
    this.style = SkeuoKnobStyle.smooth,
    this.cap,
    this.indicator = SkeuoKnobIndicator.line,
    this.color,
    this.accentColor,
    this.indicatorColor,
    this.sweepAngle = math.pi * 1.5,
    this.scale,
    this.dragMode = SkeuoKnobDragMode.vertical,
    this.sensitivity = 1,
    this.semanticLabel,
    this.semanticFormatterCallback,
    this.focusNode,
    this.autofocus = false,
  }) : assert(min < max),
       assert(divisions == null || divisions > 0),
       assert(sweepAngle > 0 && sweepAngle <= math.pi * 2),
       assert(sensitivity > 0);

  /// The current value, between [min] and [max].
  final double value;

  /// Called with each new value while the knob turns.
  final ValueChanged<double>? onChanged;

  /// Called when a turn starts.
  final ValueChanged<double>? onChangeStart;

  /// Called when a turn ends, with the final value.
  final ValueChanged<double>? onChangeEnd;

  /// The value at the knob's counter-clockwise stop.
  final double min;

  /// The value at the knob's clockwise stop.
  final double max;

  /// The number of steps between [min] and [max], or null for a smooth
  /// knob.
  final int? divisions;

  /// The knob's diameter. A [scale] adds space around it.
  final double size;

  /// Smooth, knurled or pointer.
  final SkeuoKnobStyle style;

  /// The cap's form. Defaults to concave for [SkeuoKnobStyle.smooth] and
  /// convex otherwise.
  final SkeuoCap? cap;

  /// How the position is marked.
  final SkeuoKnobIndicator indicator;

  /// The cap color. Defaults to [SkeuoThemeData.cap].
  final Color? color;

  /// The LED indicator and focus ring color. Defaults to
  /// [SkeuoThemeData.accent].
  final Color? accentColor;

  /// The printed indicator color. Defaults to a dark or light mark that
  /// reads on [color].
  final Color? indicatorColor;

  /// The angle between the two stops, in radians. 270 degrees by default,
  /// centered on the top.
  final double sweepAngle;

  /// Ticks and labels around the knob.
  final SkeuoKnobScale? scale;

  /// Vertical or rotary dragging.
  final SkeuoKnobDragMode dragMode;

  /// Vertical drag speed: at 1, a 200 pixel drag covers the full range.
  final double sensitivity;

  /// A description for screen readers, such as "Volume".
  final String? semanticLabel;

  /// Formats the value for screen readers. Defaults to a percentage.
  final String Function(double value)? semanticFormatterCallback;

  /// An optional focus node.
  final FocusNode? focusNode;

  /// Whether to take focus when first built.
  final bool autofocus;

  @override
  State<SkeuoKnob> createState() => _SkeuoKnobState();
}

class _SkeuoKnobState extends State<SkeuoKnob>
    with ValueControlMixin<SkeuoKnob> {
  bool _focused = false;
  double? _lastAngle;

  @override
  double get controlValue => widget.value;
  @override
  double get controlMin => widget.min;
  @override
  double get controlMax => widget.max;
  @override
  int? get controlDivisions => widget.divisions;
  @override
  ValueChanged<double>? get controlOnChanged => widget.onChanged;
  @override
  ValueChanged<double>? get controlOnChangeStart => widget.onChangeStart;
  @override
  ValueChanged<double>? get controlOnChangeEnd => widget.onChangeEnd;
  @override
  String Function(double value)? get controlSemanticFormatter =>
      widget.semanticFormatterCallback;
  @override
  SkeuoThemeData get controlTheme => SkeuoTheme.of(context);

  double get _extent => widget.scale?.extent ?? 0;

  double _pointerAngle(Offset local) {
    final c = Offset(widget.size / 2 + _extent, widget.size / 2 + _extent);
    final d = local - c;
    return math.atan2(d.dy, d.dx);
  }

  @override
  Widget build(BuildContext context) {
    final theme = SkeuoTheme.of(context);
    final scale = widget.scale;
    final capColor = widget.color ?? theme.cap;
    final accent = widget.accentColor ?? theme.accent;
    final total = widget.size + 2 * _extent;
    final range = widget.max - widget.min;

    Widget knob = animatedPosition(
      (shown) => CustomPaint(
        size: Size.square(total),
        painter: _KnobPainter(
          position: shown,
          sweep: widget.sweepAngle,
          diameter: widget.size,
          style: widget.style,
          form:
              FaceForm.values[(widget.cap ??
                      (widget.style == SkeuoKnobStyle.smooth
                          ? SkeuoCap.concave
                          : SkeuoCap.convex))
                  .index],
          indicator: widget.indicator,
          capColor: capColor,
          surface: theme.surface,
          shadow: theme.shadow,
          accent: accent,
          mark: widget.indicatorColor ?? contrastingMark(capColor),
          focused: _focused,
          light: theme.lighting,
          ticks: scale?.ticks ?? 0,
          labels: scale == null
              ? const []
              : [
                  for (final (value, text) in scale.labels)
                    (((value - widget.min) / range).clamp(0.0, 1.0), text),
                ],
          scaleColor: scale?.color ?? theme.ink,
          labelStyle: theme.resolvedLabelStyle
              .merge(scale?.style)
              .copyWith(color: scale?.color ?? theme.ink),
          textDirection: Directionality.maybeOf(context) ?? TextDirection.ltr,
          textScaler:
              MediaQuery.maybeTextScalerOf(context) ?? TextScaler.noScaling,
        ),
      ),
    );

    final vertical = widget.dragMode == SkeuoKnobDragMode.vertical;
    knob = GestureDetector(
      behavior: HitTestBehavior.opaque,
      excludeFromSemantics: true,
      onVerticalDragStart: enabled && vertical ? (_) => beginChange() : null,
      onVerticalDragUpdate: enabled && vertical
          ? (d) => changeBy(-d.delta.dy * widget.sensitivity / 200)
          : null,
      onVerticalDragEnd: enabled && vertical ? (_) => endChange() : null,
      onVerticalDragCancel: enabled && vertical ? endChange : null,
      onPanStart: enabled && !vertical
          ? (d) {
              _lastAngle = _pointerAngle(d.localPosition);
              beginChange();
            }
          : null,
      onPanUpdate: enabled && !vertical
          ? (d) {
              final a = _pointerAngle(d.localPosition);
              var turn = a - (_lastAngle ?? a);
              if (turn > math.pi) turn -= 2 * math.pi;
              if (turn < -math.pi) turn += 2 * math.pi;
              _lastAngle = a;
              changeBy(turn / widget.sweepAngle);
            }
          : null,
      onPanEnd: enabled && !vertical ? (_) => endChange() : null,
      onPanCancel: enabled && !vertical ? endChange : null,
      child: knob,
    );
    knob = Listener(onPointerSignal: handlePointerSignal, child: knob);
    knob = FocusableActionDetector(
      enabled: enabled,
      focusNode: widget.focusNode,
      autofocus: widget.autofocus,
      shortcuts: valueShortcuts,
      actions: valueActions,
      mouseCursor: !enabled
          ? MouseCursor.defer
          : vertical
          ? SystemMouseCursors.resizeUpDown
          : SystemMouseCursors.grab,
      onShowFocusHighlight: (v) => setState(() => _focused = v),
      child: knob,
    );
    knob = valueSemantics(label: widget.semanticLabel, child: knob);
    return dimUnlessEnabled(enabled: enabled, child: knob);
  }
}

class _KnobPainter extends CustomPainter {
  _KnobPainter({
    required this.position,
    required this.sweep,
    required this.diameter,
    required this.style,
    required this.form,
    required this.indicator,
    required this.capColor,
    required this.surface,
    required this.shadow,
    required this.accent,
    required this.mark,
    required this.focused,
    required this.light,
    required this.ticks,
    required this.labels,
    required this.scaleColor,
    required this.labelStyle,
    required this.textDirection,
    required this.textScaler,
  });

  final double position;
  final double sweep;
  final double diameter;
  final SkeuoKnobStyle style;
  final FaceForm form;
  final SkeuoKnobIndicator indicator;
  final Color capColor;
  final Color surface;
  final Color shadow;
  final Color accent;
  final Color mark;
  final bool focused;
  final Lighting light;
  final int ticks;
  final List<(double, String)> labels;
  final Color scaleColor;
  final TextStyle labelStyle;
  final TextDirection textDirection;
  final TextScaler textScaler;

  double get _start => -math.pi / 2 - sweep / 2;

  double _angleAt(double t) => _start + t * sweep;

  /// Bigger knobs stand taller and cast longer shadows.
  double get _elevation => (diameter * 0.085).clamp(3.0, 12.0);

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = diameter / 2;
    final angle = _angleAt(position);
    _paintScale(canvas, c, r);
    final outer = Rect.fromCircle(center: c, radius: r);
    final outerRRect = RRect.fromRectAndRadius(outer, Radius.circular(r));

    switch (style) {
      case SkeuoKnobStyle.smooth:
        final capR = r * 0.69;
        final cap = RRect.fromRectAndRadius(
          Rect.fromCircle(center: c, radius: capR),
          Radius.circular(capR),
        );
        paintBezel(
          canvas,
          outerRRect,
          cap,
          light,
          surface: surface,
          shadow: shadow,
          cap: capColor,
          elevation: _elevation,
        );
        paintFace(canvas, cap, light, color: capColor, form: form);
        _paintIndicator(canvas, c, capR, angle);
      case SkeuoKnobStyle.knurled:
        final capR = r * 0.76;
        paintCastShadow(
          canvas,
          Path()..addOval(outer),
          light,
          elevation: _elevation * 1.1,
          color: shadow,
        );
        paintKnurl(
          canvas,
          c,
          r,
          capR,
          light,
          color: shiftLightness(capColor, -0.1),
          rotation: angle,
          ridges: math.max(24, (r * 1.6).round()),
        );
        final cap = RRect.fromRectAndRadius(
          Rect.fromCircle(center: c, radius: capR),
          Radius.circular(capR),
        );
        paintFace(canvas, cap, light, color: capColor, form: form);
        _paintIndicator(canvas, c, capR, angle);
      case SkeuoKnobStyle.pointer:
        paintCastShadow(
          canvas,
          Path()..addOval(outer),
          light,
          elevation: _elevation * 0.7,
          color: shadow,
        );
        paintFace(canvas, outerRRect, light, color: capColor, form: form);
        _paintPointerBar(canvas, c, r, angle);
    }
    if (focused) paintFocusRing(canvas, outerRRect, accent);
  }

  void _paintPointerBar(Canvas canvas, Offset c, double r, double angle) {
    final rotation = angle + math.pi / 2;
    final local = Lighting(light.angle - rotation, light.depth);
    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.rotate(rotation);
    final length = r * 1.86;
    final width = r * 0.44;
    final bar = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset.zero, width: width, height: length),
      Radius.circular(width / 2),
    );
    final path = Path()..addRRect(bar);
    paintDropShadow(canvas, path, local, elevation: 5, color: shadow);
    // The bar's long sides are its walls: shade across its width.
    final rect = bar.outerRect;
    canvas.drawPath(
      path,
      Paint()
        ..shader = local.linear(rect, [
          shiftLightness(capColor, 0.09),
          shiftLightness(capColor, -0.01),
          shiftLightness(capColor, -0.12),
        ]),
    );
    paintInnerShadow(
      canvas,
      path,
      offset: local.away * 1.4,
      blur: 1,
      color: const Color(0x8CFFFFFF),
    );
    paintInnerShadow(
      canvas,
      path,
      offset: local.toLight * 1.6,
      blur: 1.4,
      color: const Color(0x38000000),
    );
    if (indicator != SkeuoKnobIndicator.none) {
      final from = Offset(0, -length / 2 + width * 0.45);
      final to = Offset(0, -length * 0.12);
      _paintMarkLine(canvas, from, to, r, local);
    }
    canvas.restore();
  }

  void _paintIndicator(Canvas canvas, Offset c, double capR, double angle) {
    final dir = Offset(math.cos(angle), math.sin(angle));
    switch (indicator) {
      case SkeuoKnobIndicator.line:
      case SkeuoKnobIndicator.led:
        _paintMarkLine(
          canvas,
          c + dir * capR * 0.86,
          c + dir * capR * 0.56,
          capR,
          light,
        );
      case SkeuoKnobIndicator.dot:
        final p = c + dir * capR * 0.68;
        canvas.drawCircle(
          p + light.away * 0.7,
          capR * 0.09,
          Paint()..color = const Color(0x59FFFFFF),
        );
        canvas.drawCircle(p, capR * 0.09, Paint()..color = mark);
      case SkeuoKnobIndicator.none:
        break;
    }
  }

  void _paintMarkLine(
    Canvas canvas,
    Offset from,
    Offset to,
    double r,
    Lighting light,
  ) {
    final width = math.max(2.0, r * 0.1);
    if (indicator == SkeuoKnobIndicator.led) {
      canvas.drawLine(
        from,
        to,
        Paint()
          ..color = fade(accent, 0.7)
          ..strokeWidth = width * 2.2
          ..strokeCap = StrokeCap.round
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, width * 0.9),
      );
      canvas.drawLine(
        from,
        to,
        Paint()
          ..color = Color.lerp(accent, const Color(0xFFFFFFFF), 0.3)!
          ..strokeWidth = width
          ..strokeCap = StrokeCap.round,
      );
      return;
    }
    canvas.drawLine(
      from + light.away * 0.8,
      to + light.away * 0.8,
      Paint()
        ..color = const Color(0x4DFFFFFF)
        ..strokeWidth = width
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawLine(
      from,
      to,
      Paint()
        ..color = mark
        ..strokeWidth = width
        ..strokeCap = StrokeCap.round,
    );
  }

  void _paintScale(Canvas canvas, Offset c, double r) {
    if (ticks > 0) {
      final paint = Paint()
        ..color = fade(scaleColor, 0.8)
        ..strokeWidth = 1.2
        ..strokeCap = StrokeCap.round;
      for (var i = 0; i < ticks; i++) {
        final t = ticks == 1 ? 0.5 : i / (ticks - 1);
        final a = _angleAt(t);
        final dir = Offset(math.cos(a), math.sin(a));
        canvas.drawLine(c + dir * (r + 4), c + dir * (r + 8), paint);
      }
    }
    for (final (t, text) in labels) {
      final a = _angleAt(t);
      final dir = Offset(math.cos(a), math.sin(a));
      final painter = TextPainter(
        text: TextSpan(text: text, style: labelStyle),
        textDirection: textDirection,
        textScaler: textScaler,
      )..layout();
      final half = math.max(painter.width, painter.height) / 2;
      final center = c + dir * (r + 11 + half);
      painter.paint(
        canvas,
        center - Offset(painter.width / 2, painter.height / 2),
      );
      painter.dispose();
    }
  }

  @override
  bool shouldRepaint(_KnobPainter old) =>
      old.position != position ||
      old.sweep != sweep ||
      old.diameter != diameter ||
      old.style != style ||
      old.form != form ||
      old.indicator != indicator ||
      old.capColor != capColor ||
      old.surface != surface ||
      old.shadow != shadow ||
      old.accent != accent ||
      old.mark != mark ||
      old.focused != focused ||
      old.light.angle != light.angle ||
      old.light.depth != light.depth ||
      old.ticks != ticks ||
      !listEquals(old.labels, labels) ||
      old.scaleColor != scaleColor ||
      old.labelStyle != labelStyle ||
      old.textDirection != textDirection ||
      old.textScaler != textScaler;
}
