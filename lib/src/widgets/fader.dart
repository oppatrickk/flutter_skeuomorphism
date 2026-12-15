import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../painting/shading.dart';
import '../theme/skeuo_theme.dart';
import '../theme/skeuo_theme_data.dart';
import 'common.dart';

/// A linear fader, as on a mixing desk, for a value between [min] and
/// [max].
///
/// Drag the cap or tap the track; scroll over it; or use the arrow keys,
/// Page Up / Page Down and Home / End when it has focus. A vertical fader
/// has [min] at the bottom; a horizontal one has it on the left.
///
/// With [divisions] and [labels] it becomes a detented selector:
///
/// ```dart
/// SkeuoFader(
///   value: speed,
///   onChanged: (v) => setState(() => speed = v),
///   max: 2,
///   divisions: 2,
///   labels: const [(0, '16'), (1, '33'), (2, '45')],
///   length: 96,
/// )
/// ```
class SkeuoFader extends StatefulWidget {
  /// Creates a fader showing [value].
  ///
  /// A null [onChanged] disables it.
  const SkeuoFader({
    super.key,
    required this.value,
    required this.onChanged,
    this.onChangeStart,
    this.onChangeEnd,
    this.min = 0,
    this.max = 1,
    this.divisions,
    this.axis = Axis.vertical,
    this.length = 160,
    this.capSize = const Size(40, 22),
    this.ticks,
    this.labels = const [],
    this.color,
    this.accentColor,
    this.semanticLabel,
    this.semanticFormatterCallback,
    this.focusNode,
    this.autofocus = false,
  }) : assert(min < max),
       assert(divisions == null || divisions > 0),
       assert(ticks == null || ticks >= 0);

  /// The current value, between [min] and [max].
  final double value;

  /// Called with each new value while the cap moves.
  final ValueChanged<double>? onChanged;

  /// Called when a move starts.
  final ValueChanged<double>? onChangeStart;

  /// Called when a move ends, with the final value.
  final ValueChanged<double>? onChangeEnd;

  /// The value at the bottom (vertical) or left (horizontal) end.
  final double min;

  /// The value at the top (vertical) or right (horizontal) end.
  final double max;

  /// The number of steps between [min] and [max], or null for a smooth
  /// fader.
  final int? divisions;

  /// Vertical or horizontal.
  final Axis axis;

  /// The fader's length along its axis, including the cap's travel margins.
  final double length;

  /// The cap's size, across the track by along it (for a vertical fader:
  /// width by height).
  final Size capSize;

  /// How many tick marks to print beside the track. Defaults to one per
  /// detent, or 11 for a smooth fader; 0 for none.
  final int? ticks;

  /// Labels as `(value, text)` pairs, printed beside the track, for example
  /// `[(0, '-inf'), (0.75, '0 dB'), (1, '+6')]`.
  final List<(double, String)> labels;

  /// The cap color. Defaults to [SkeuoThemeData.cap].
  final Color? color;

  /// The focus ring color. Defaults to [SkeuoThemeData.accent].
  final Color? accentColor;

  /// A description for screen readers, such as "Channel 1 level".
  final String? semanticLabel;

  /// Formats the value for screen readers. Defaults to a percentage.
  final String Function(double value)? semanticFormatterCallback;

  /// An optional focus node.
  final FocusNode? focusNode;

  /// Whether to take focus when first built.
  final bool autofocus;

  @override
  State<SkeuoFader> createState() => _SkeuoFaderState();
}

/// Where everything sits along and across a fader.
class _FaderLayout {
  _FaderLayout({
    required this.vertical,
    required this.length,
    required this.capSize,
    required this.labelExtent,
  });

  final bool vertical;
  final double length;
  final Size capSize;
  final double labelExtent;

  static const double tickGap = 4;
  static const double tickLength = 6;

  double get capAlong => capSize.height;
  double get capAcross => capSize.width;
  double get travel => length - capAlong;
  double get trackCross => capAcross / 2 + tickGap + tickLength + 2;
  double get across =>
      capAcross +
      2 * (tickGap + tickLength + 2) +
      (labelExtent > 0 ? labelExtent + 4 : 0);

  Size get size => vertical ? Size(across, length) : Size(length, across);

  /// Position 0..1 to the cap center's coordinate along the axis.
  double alongAt(double t) =>
      vertical ? capAlong / 2 + (1 - t) * travel : capAlong / 2 + t * travel;

  /// A coordinate along the axis to a position 0..1.
  double positionAt(double along) {
    final t = (along - capAlong / 2) / travel;
    return (vertical ? 1 - t : t).clamp(0.0, 1.0);
  }

  Offset point(double along, double cross) =>
      vertical ? Offset(cross, along) : Offset(along, cross);
}

class _SkeuoFaderState extends State<SkeuoFader>
    with ValueControlMixin<SkeuoFader> {
  bool _focused = false;
  double _grab = 0;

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

  bool get _vertical => widget.axis == Axis.vertical;

  double _alongOf(Offset local) => _vertical ? local.dy : local.dx;

  void _start(_FaderLayout layout, Offset local) {
    final along = _alongOf(local);
    final capAt = layout.alongAt(position);
    final onCap = (along - capAt).abs() <= layout.capAlong / 2;
    _grab = onCap ? along - capAt : 0;
    beginChange();
    if (!onCap) changeTo(layout.positionAt(along));
  }

  void _update(_FaderLayout layout, Offset local) {
    changeTo(layout.positionAt(_alongOf(local) - _grab));
  }

  @override
  Widget build(BuildContext context) {
    final theme = SkeuoTheme.of(context);
    final labelStyle = theme.resolvedLabelStyle;
    final textDirection = Directionality.maybeOf(context) ?? TextDirection.ltr;
    final textScaler =
        MediaQuery.maybeTextScalerOf(context) ?? TextScaler.noScaling;
    var labelExtent = 0.0;
    for (final (_, text) in widget.labels) {
      final painter = TextPainter(
        text: TextSpan(text: text, style: labelStyle),
        textDirection: textDirection,
        textScaler: textScaler,
      )..layout();
      labelExtent = math.max(
        labelExtent,
        _vertical ? painter.width : painter.height,
      );
      painter.dispose();
    }
    final layout = _FaderLayout(
      vertical: _vertical,
      length: widget.length,
      capSize: widget.capSize,
      labelExtent: labelExtent,
    );
    final range = widget.max - widget.min;
    final ticks = widget.ticks ?? (widget.divisions ?? 10) + 1;

    Widget fader = animatedPosition(
      (shown) => CustomPaint(
        size: layout.size,
        painter: _FaderPainter(
          layout: layout,
          position: shown,
          ticks: ticks,
          labels: [
            for (final (value, text) in widget.labels)
              (((value - widget.min) / range).clamp(0.0, 1.0), text),
          ],
          color: widget.color ?? theme.cap,
          surface: theme.surface,
          housing: theme.housing,
          shadow: theme.shadow,
          ink: theme.ink,
          accent: widget.accentColor ?? theme.accent,
          labelStyle: labelStyle,
          textDirection: textDirection,
          textScaler: textScaler,
          focused: _focused,
          light: theme.lighting,
        ),
      ),
    );

    fader = GestureDetector(
      behavior: HitTestBehavior.opaque,
      excludeFromSemantics: true,
      onTapUp: enabled
          ? (d) {
              beginChange();
              changeTo(layout.positionAt(_alongOf(d.localPosition)));
              endChange();
            }
          : null,
      onVerticalDragStart: enabled && _vertical
          ? (d) => _start(layout, d.localPosition)
          : null,
      onVerticalDragUpdate: enabled && _vertical
          ? (d) => _update(layout, d.localPosition)
          : null,
      onVerticalDragEnd: enabled && _vertical ? (_) => endChange() : null,
      onVerticalDragCancel: enabled && _vertical ? endChange : null,
      onHorizontalDragStart: enabled && !_vertical
          ? (d) => _start(layout, d.localPosition)
          : null,
      onHorizontalDragUpdate: enabled && !_vertical
          ? (d) => _update(layout, d.localPosition)
          : null,
      onHorizontalDragEnd: enabled && !_vertical ? (_) => endChange() : null,
      onHorizontalDragCancel: enabled && !_vertical ? endChange : null,
      child: fader,
    );
    fader = Listener(onPointerSignal: handlePointerSignal, child: fader);
    fader = FocusableActionDetector(
      enabled: enabled,
      focusNode: widget.focusNode,
      autofocus: widget.autofocus,
      shortcuts: valueShortcuts,
      actions: valueActions,
      mouseCursor: !enabled
          ? MouseCursor.defer
          : _vertical
          ? SystemMouseCursors.resizeUpDown
          : SystemMouseCursors.resizeLeftRight,
      onShowFocusHighlight: (v) => setState(() => _focused = v),
      child: fader,
    );
    fader = valueSemantics(label: widget.semanticLabel, child: fader);
    return dimUnlessEnabled(enabled: enabled, child: fader);
  }
}

class _FaderPainter extends CustomPainter {
  _FaderPainter({
    required this.layout,
    required this.position,
    required this.ticks,
    required this.labels,
    required this.color,
    required this.surface,
    required this.housing,
    required this.shadow,
    required this.ink,
    required this.accent,
    required this.labelStyle,
    required this.textDirection,
    required this.textScaler,
    required this.focused,
    required this.light,
  });

  final _FaderLayout layout;
  final double position;
  final int ticks;
  final List<(double, String)> labels;
  final Color color;
  final Color surface;
  final Color housing;
  final Color shadow;
  final Color ink;
  final Color accent;
  final TextStyle labelStyle;
  final TextDirection textDirection;
  final TextScaler textScaler;
  final bool focused;
  final Lighting light;

  @override
  void paint(Canvas canvas, Size size) {
    final vertical = layout.vertical;
    final cross = layout.trackCross;
    final start = layout.capAlong / 2 - 3;
    final end = layout.length - layout.capAlong / 2 + 3;

    // Ticks on both sides of the track.
    final tick = Paint()
      ..color = fade(ink, 0.75)
      ..strokeWidth = 1.2;
    final near = layout.capAcross / 2 + _FaderLayout.tickGap;
    for (var i = 0; i < ticks; i++) {
      final t = ticks == 1 ? 0.5 : i / (ticks - 1);
      final along = layout.alongAt(t);
      for (final side in const [-1, 1]) {
        canvas.drawLine(
          layout.point(along, cross + side * near),
          layout.point(along, cross + side * (near + _FaderLayout.tickLength)),
          tick,
        );
      }
    }

    // Labels beyond the far ticks.
    for (final (t, text) in labels) {
      final painter = TextPainter(
        text: TextSpan(text: text, style: labelStyle),
        textDirection: textDirection,
        textScaler: textScaler,
      )..layout();
      final along = layout.alongAt(t);
      final labelCross = cross + near + _FaderLayout.tickLength + 4;
      final offset = vertical
          ? Offset(labelCross, along - painter.height / 2)
          : Offset(along - painter.width / 2, labelCross);
      painter.paint(canvas, offset);
      painter.dispose();
    }

    // The slot.
    final slotRect = vertical
        ? Rect.fromLTRB(cross - 3, start, cross + 3, end)
        : Rect.fromLTRB(start, cross - 3, end, cross + 3);
    final slot = RRect.fromRectAndRadius(slotRect, const Radius.circular(3));
    final slotPath = Path()..addRRect(slot);
    canvas.drawPath(
      slotPath.shift(light.away * 1.1),
      Paint()..color = fade(shiftLightness(surface, 0.16), 0.9),
    );
    canvas.drawPath(slotPath, Paint()..color = housing);
    paintInnerShadow(
      canvas,
      slotPath,
      offset: light.away * 2,
      blur: 1.5,
      color: const Color(0xCC000000),
    );

    // The cap.
    final center = layout.point(layout.alongAt(position), cross);
    final capRect = Rect.fromCenter(
      center: center,
      width: vertical ? layout.capAcross : layout.capAlong,
      height: vertical ? layout.capAlong : layout.capAcross,
    );
    final cap = RRect.fromRectAndRadius(capRect, const Radius.circular(3.5));
    final capPath = Path()..addRRect(cap);
    paintDropShadow(canvas, capPath, light, elevation: 6, color: shadow);
    // A fader cap is two slopes meeting at a center line: shade each half
    // by how it faces the light.
    final towardMin = vertical ? const Offset(0, 1) : const Offset(-1, 0);
    final halfAngleMin = math.atan2(towardMin.dy, towardMin.dx);
    final facingMin = light.facing(halfAngleMin);
    final facingMax = -facingMin;
    final minEnd = Alignment(towardMin.dx, towardMin.dy);
    canvas.drawPath(
      capPath,
      Paint()
        ..shader = LinearGradient(
          begin: minEnd,
          end: -minEnd,
          colors: [
            shiftLightness(color, 0.06 * facingMin - 0.02),
            shiftLightness(color, 0.10 * facingMin),
            shiftLightness(color, -0.06),
            shiftLightness(color, 0.10 * facingMax),
            shiftLightness(color, 0.06 * facingMax - 0.02),
          ],
          stops: const [0, 0.42, 0.5, 0.58, 1],
        ).createShader(capRect),
    );
    paintInnerShadow(
      canvas,
      capPath,
      offset: light.away * 1.2,
      blur: 0.8,
      color: const Color(0x80FFFFFF),
    );
    paintInnerShadow(
      canvas,
      capPath,
      offset: light.toLight * 1.2,
      blur: 1,
      color: const Color(0x40000000),
    );
    // Center line.
    final mark = contrastingMark(color);
    final half = layout.capAcross / 2 - 3;
    canvas.drawLine(
      layout.point(layout.alongAt(position), cross - half),
      layout.point(layout.alongAt(position), cross + half),
      Paint()
        ..color = fade(mark, 0.85)
        ..strokeWidth = 1.6,
    );
    if (focused) paintFocusRing(canvas, cap, accent);
  }

  @override
  bool shouldRepaint(_FaderPainter old) =>
      old.layout.vertical != layout.vertical ||
      old.layout.length != layout.length ||
      old.layout.capSize != layout.capSize ||
      old.layout.labelExtent != layout.labelExtent ||
      old.position != position ||
      old.ticks != ticks ||
      !listEquals(old.labels, labels) ||
      old.color != color ||
      old.surface != surface ||
      old.housing != housing ||
      old.shadow != shadow ||
      old.ink != ink ||
      old.accent != accent ||
      old.labelStyle != labelStyle ||
      old.textDirection != textDirection ||
      old.textScaler != textScaler ||
      old.focused != focused ||
      old.light.angle != light.angle ||
      old.light.depth != light.depth;
}
