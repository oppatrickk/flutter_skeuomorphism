import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../painting/shading.dart';
import '../theme/skeuo_theme.dart';
import '../theme/skeuo_theme_data.dart';
import 'common.dart';
import 'label.dart';
import 'led.dart';

/// The kind of hardware switch a [SkeuoSwitch] draws.
enum SkeuoSwitchStyle {
  /// A rocker: press one end in to switch.
  rocker,

  /// A bat-handle toggle lever on a round nut.
  lever,

  /// A thumb that slides along a slot.
  slide,
}

/// A two-position hardware switch: rocker, toggle lever or slide.
///
/// Tap to flip it, drag it toward either end, or press Enter / Space when it
/// has focus. On is up for a vertical switch and right for a horizontal one.
///
/// ```dart
/// SkeuoSwitch(
///   value: power,
///   onChanged: (on) => setState(() => power = on),
///   style: SkeuoSwitchStyle.lever,
///   onLabel: '1',
///   offLabel: '0',
/// )
/// ```
class SkeuoSwitch extends StatefulWidget {
  /// Creates a switch showing [value].
  ///
  /// A null [onChanged] disables it.
  const SkeuoSwitch({
    super.key,
    required this.value,
    required this.onChanged,
    this.style = SkeuoSwitchStyle.rocker,
    this.axis = Axis.vertical,
    this.size,
    this.color,
    this.accentColor,
    this.onLabel,
    this.offLabel,
    this.showLed = false,
    this.semanticLabel,
    this.focusNode,
    this.autofocus = false,
  });

  /// Whether the switch is on.
  final bool value;

  /// Called with the new state when the switch is flipped.
  final ValueChanged<bool>? onChanged;

  /// Rocker, lever or slide.
  final SkeuoSwitchStyle style;

  /// Vertical (on is up) or horizontal (on is right).
  final Axis axis;

  /// The switch body's size, given for the vertical axis (it's turned for a
  /// horizontal one). Defaults to 34 x 54 for a rocker, 30 x 64 for a lever
  /// and 24 x 60 for a slide.
  final Size? size;

  /// The rocker cap, lever or slide thumb color. Defaults to
  /// [SkeuoThemeData.cap]; a lever defaults to [SkeuoThemeData.housing] on
  /// light panels and a light metal on dark ones.
  final Color? color;

  /// The LED and focus ring color. Defaults to [SkeuoThemeData.accent].
  final Color? accentColor;

  /// Text printed at the on end, such as `'1'` or `'ON'`.
  final String? onLabel;

  /// Text printed at the off end, such as `'0'` or `'OFF'`.
  final String? offLabel;

  /// Whether an LED above the switch lights while it's on.
  final bool showLed;

  /// A description for screen readers, such as "Power".
  final String? semanticLabel;

  /// An optional focus node.
  final FocusNode? focusNode;

  /// Whether to take focus when first built.
  final bool autofocus;

  @override
  State<SkeuoSwitch> createState() => _SkeuoSwitchState();
}

class _SkeuoSwitchState extends State<SkeuoSwitch>
    with SingleTickerProviderStateMixin {
  late final AnimationController _position = AnimationController(
    vsync: this,
    value: widget.value ? 1 : 0,
  );
  bool _focused = false;

  bool get _enabled => widget.onChanged != null;
  bool get _vertical => widget.axis == Axis.vertical;

  @override
  void didUpdateWidget(SkeuoSwitch oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value) _settle();
  }

  @override
  void dispose() {
    _position.dispose();
    super.dispose();
  }

  /// Snaps to the current value: over center, into the stop, and off it.
  void _settle() {
    final theme = SkeuoTheme.of(context);
    final target = widget.value ? 1.0 : 0.0;
    // A full throw takes twice a button press; a part-dragged one less.
    final distance = (target - _position.value).abs();
    _position.animateTo(
      target,
      duration: theme.pressDuration * (2 * math.max(0.4, distance)),
      curve: overCenter,
    );
  }

  void _flip([bool? to]) {
    final next = to ?? !widget.value;
    if (next == widget.value) {
      _settle();
      return;
    }
    final theme = SkeuoTheme.of(context);
    pressFeedback(theme);
    widget.onChanged?.call(next);
  }

  Size get _bodySize {
    final s =
        widget.size ??
        switch (widget.style) {
          SkeuoSwitchStyle.rocker => const Size(34, 54),
          SkeuoSwitchStyle.lever => const Size(30, 64),
          SkeuoSwitchStyle.slide => const Size(24, 60),
        };
    return _vertical ? s : s.flipped;
  }

  void _dragUpdate(DragUpdateDetails d) {
    final along = _vertical ? -d.delta.dy : d.delta.dx;
    final length = _vertical ? _bodySize.height : _bodySize.width;
    _position.value = (_position.value + along / (length * 0.6)).clamp(
      0.0,
      1.0,
    );
  }

  void _dragEnd(DragEndDetails d) {
    final v = _vertical
        ? -d.velocity.pixelsPerSecond.dy
        : d.velocity.pixelsPerSecond.dx;
    final on = v.abs() > 300 ? v > 0 : _position.value >= 0.5;
    _flip(on);
    if (on == widget.value) _settle();
  }

  @override
  Widget build(BuildContext context) {
    final theme = SkeuoTheme.of(context);
    final enabled = _enabled;
    final size = _bodySize;
    final accent = widget.accentColor ?? theme.accent;
    final color =
        widget.color ??
        (widget.style == SkeuoSwitchStyle.lever
            ? (theme.brightness == Brightness.light
                  ? theme.housing
                  : shiftLightness(theme.cap, 0.32))
            : theme.cap);

    Widget body = AnimatedBuilder(
      animation: _position,
      builder: (context, _) => CustomPaint(
        size: size,
        painter: _SwitchPainter(
          style: widget.style,
          vertical: _vertical,
          t: _position.value,
          color: color,
          surface: theme.surface,
          housing: theme.housing,
          shadow: theme.shadow,
          accent: accent,
          focused: _focused,
          light: theme.lighting,
        ),
      ),
    );

    body = GestureDetector(
      behavior: HitTestBehavior.opaque,
      excludeFromSemantics: true,
      onTap: enabled ? _flip : null,
      onVerticalDragUpdate: enabled && _vertical ? _dragUpdate : null,
      onVerticalDragEnd: enabled && _vertical ? _dragEnd : null,
      onHorizontalDragUpdate: enabled && !_vertical ? _dragUpdate : null,
      onHorizontalDragEnd: enabled && !_vertical ? _dragEnd : null,
      child: body,
    );
    body = FocusableActionDetector(
      enabled: enabled,
      focusNode: widget.focusNode,
      autofocus: widget.autofocus,
      mouseCursor: enabled ? SystemMouseCursors.click : MouseCursor.defer,
      onShowFocusHighlight: (v) => setState(() => _focused = v),
      actions: {
        ActivateIntent: CallbackAction<ActivateIntent>(
          onInvoke: (_) => _flip(),
        ),
        ButtonActivateIntent: CallbackAction<ButtonActivateIntent>(
          onInvoke: (_) => _flip(),
        ),
      },
      child: body,
    );
    body = Semantics(
      container: true,
      toggled: widget.value,
      enabled: enabled,
      label: widget.semanticLabel,
      onTap: enabled ? _flip : null,
      child: body,
    );

    Widget result = body;
    final on = widget.onLabel;
    final off = widget.offLabel;
    if (on != null || off != null) {
      final ends = ExcludeSemantics(
        child: _vertical
            ? SizedBox(
                height: size.height,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [SkeuoLabel(on ?? ''), SkeuoLabel(off ?? '')],
                ),
              )
            : SizedBox(
                width: size.width,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [SkeuoLabel(off ?? ''), SkeuoLabel(on ?? '')],
                ),
              ),
      );
      result = _vertical
          ? Row(
              mainAxisSize: MainAxisSize.min,
              children: [ends, const SizedBox(width: 8), body],
            )
          : Column(
              mainAxisSize: MainAxisSize.min,
              children: [ends, const SizedBox(height: 6), body],
            );
    }
    if (widget.showLed) {
      result = Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: _vertical && (on != null || off != null)
            ? CrossAxisAlignment.end
            : CrossAxisAlignment.center,
        children: [
          Padding(
            padding: EdgeInsets.only(
              right: _vertical && (on != null || off != null)
                  ? size.width / 2 - 3.5
                  : 0,
            ),
            child: SkeuoLed(on: widget.value, color: accent, size: 7),
          ),
          const SizedBox(height: 10),
          result,
        ],
      );
    }
    return dimUnlessEnabled(enabled: enabled, child: result);
  }
}

class _SwitchPainter extends CustomPainter {
  _SwitchPainter({
    required this.style,
    required this.vertical,
    required this.t,
    required this.color,
    required this.surface,
    required this.housing,
    required this.shadow,
    required this.accent,
    required this.focused,
    required this.light,
  });

  final SkeuoSwitchStyle style;
  final bool vertical;

  /// 0 off, 1 on.
  final double t;
  final Color color;
  final Color surface;
  final Color housing;
  final Color shadow;
  final Color accent;
  final bool focused;
  final Lighting light;

  /// Unit vector from the center toward the on end.
  Offset get _onDir => vertical ? const Offset(0, -1) : const Offset(1, 0);

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    switch (style) {
      case SkeuoSwitchStyle.rocker:
        _paintRocker(canvas, rect);
      case SkeuoSwitchStyle.lever:
        _paintLever(canvas, rect);
      case SkeuoSwitchStyle.slide:
        _paintSlide(canvas, rect);
    }
    if (focused) {
      paintFocusRing(
        canvas,
        RRect.fromRectAndRadius(rect, const Radius.circular(6)),
        accent,
      );
    }
  }

  void _paintRocker(Canvas canvas, Rect rect) {
    final frame = RRect.fromRectAndRadius(rect, const Radius.circular(5));
    final framePath = Path()..addRRect(frame);
    paintDropShadow(canvas, framePath, light, elevation: 4, color: shadow);
    canvas.drawPath(
      framePath,
      Paint()
        ..shader = light.linear(rect, [shiftLightness(housing, 0.10), housing]),
    );
    paintInnerShadow(
      canvas,
      framePath,
      offset: light.away * 1,
      blur: 0.6,
      color: const Color(0x40FFFFFF),
    );
    final capRect = rect.deflate(3);
    final cap = RRect.fromRectAndRadius(capRect, const Radius.circular(3));
    final capPath = Path()..addRRect(cap);

    // Split the cap into its on half and off half. The half that's pressed
    // in is darker and in the shadow of the raised half.
    final mid = capRect.center;
    final onHalf = vertical
        ? Rect.fromLTRB(capRect.left, capRect.top, capRect.right, mid.dy)
        : Rect.fromLTRB(mid.dx, capRect.top, capRect.right, capRect.bottom);
    final offHalf = vertical
        ? Rect.fromLTRB(capRect.left, mid.dy, capRect.right, capRect.bottom)
        : Rect.fromLTRB(capRect.left, capRect.top, mid.dx, capRect.bottom);
    canvas.save();
    canvas.clipPath(capPath);
    // Raised amounts: the on half is pressed in when on.
    _paintRockerHalf(canvas, onHalf, raised: 1 - t, outward: _onDir);
    _paintRockerHalf(canvas, offHalf, raised: t, outward: -_onDir);
    // The ridge where the halves meet.
    final ridge = Paint()
      ..color = Color.fromRGBO(0, 0, 0, 0.25)
      ..strokeWidth = 1;
    if (vertical) {
      canvas.drawLine(
        Offset(capRect.left, mid.dy),
        Offset(capRect.right, mid.dy),
        ridge,
      );
    } else {
      canvas.drawLine(
        Offset(mid.dx, capRect.top),
        Offset(mid.dx, capRect.bottom),
        ridge,
      );
    }
    canvas.restore();
    paintInnerShadow(
      canvas,
      capPath,
      offset: light.toLight * 1,
      blur: 1,
      color: const Color(0x40000000),
    );
  }

  void _paintRockerHalf(
    Canvas canvas,
    Rect half, {
    required double raised,
    required Offset outward,
  }) {
    // A raised half rises toward its outer end, so it faces back toward the
    // middle; how much light it catches depends on that facing.
    final normal = math.atan2(-outward.dy, -outward.dx);
    final facing = light.facing(normal);
    final lift = raised * 0.12;
    final outerEnd = Alignment(outward.dx, outward.dy);
    final base = shiftLightness(color, -0.07 * (1 - raised));
    canvas.drawRect(
      half,
      Paint()
        ..shader = LinearGradient(
          begin: -outerEnd,
          end: outerEnd,
          colors: [
            shiftLightness(base, -0.02 + lift * facing * 0.5),
            shiftLightness(base, lift * facing + 0.04 * raised),
          ],
        ).createShader(half),
    );
    // The pressed half sits in the raised half's shadow near the ridge.
    final shade = (1 - raised) * 0.35;
    if (shade > 0.01) {
      canvas.drawRect(
        half,
        Paint()
          ..shader = LinearGradient(
            begin: -outerEnd,
            end: outerEnd,
            colors: [Color.fromRGBO(0, 0, 0, shade), const Color(0x00000000)],
            stops: const [0, 0.6],
          ).createShader(half),
      );
    }
    // Highlight along the raised half's outer edge.
    if (raised > 0.05) {
      final edge = vertical
          ? (outward.dy < 0
                ? Rect.fromLTWH(half.left, half.top, half.width, 2)
                : Rect.fromLTWH(half.left, half.bottom - 2, half.width, 2))
          : (outward.dx > 0
                ? Rect.fromLTWH(half.right - 2, half.top, 2, half.height)
                : Rect.fromLTWH(half.left, half.top, 2, half.height));
      canvas.drawRect(
        edge,
        Paint()..color = Color.fromRGBO(255, 255, 255, 0.35 * raised),
      );
    }
  }

  void _paintLever(Canvas canvas, Rect rect) {
    final c = rect.center;
    final along = vertical ? rect.height : rect.width;
    final across = vertical ? rect.width : rect.height;
    // Mounting plate.
    final plate = axisRRect(
      c,
      along * 0.62,
      across * 0.62,
      vertical: vertical,
      radius: across * 0.16,
    );
    paintDropShadow(
      canvas,
      Path()..addRRect(plate),
      light,
      elevation: 2,
      color: shadow,
    );
    canvas.drawRRect(
      plate,
      Paint()
        ..shader = light.linear(plate.outerRect, [
          shiftLightness(surface, 0.10),
          shiftLightness(surface, -0.10),
        ]),
    );
    // Threaded nut the lever pivots in.
    final nutR = across * 0.3;
    canvas.drawCircle(
      c,
      nutR,
      Paint()
        ..shader = SweepGradient(
          colors: const [
            Color(0xFFE8E8E8),
            Color(0xFF8C8C8C),
            Color(0xFFDADADA),
            Color(0xFF7A7A7A),
            Color(0xFFE8E8E8),
          ],
          transform: GradientRotation(light.angle),
        ).createShader(Rect.fromCircle(center: c, radius: nutR)),
    );
    canvas.drawCircle(c, nutR * 0.55, Paint()..color = const Color(0xFF2A2A2A));

    // The bat: from the pivot toward the on or off end, foreshortened
    // as it swings through the middle.
    final swing = (t * 2 - 1);
    final reach = along * 0.4;
    final tip = c + _onDir * (swing * reach);
    final width = across * 0.34;
    final tipR = across * 0.25;
    final shaft = Path()
      ..moveTo(c.dx, c.dy)
      ..lineTo(tip.dx, tip.dy);
    final shadowOffset = light.away * (3 + (1 - swing.abs()) * 2) * light.depth;
    final shadowPaint = Paint()
      ..color = fade(shadow, 0.9)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, 2.2)
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    canvas.drawPath(shaft.shift(shadowOffset), shadowPaint);
    canvas.drawCircle(
      tip + shadowOffset,
      tipR,
      Paint()
        ..color = fade(shadow, 0.9)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.2),
    );
    final shaftRect = Rect.fromPoints(c, tip).inflate(width);
    canvas.drawPath(
      shaft,
      Paint()
        ..shader = light.linear(shaftRect, [
          shiftLightness(color, 0.22),
          color,
          shiftLightness(color, -0.05),
        ])
        ..strokeWidth = width
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke,
    );
    final tipRRect = RRect.fromRectAndRadius(
      Rect.fromCircle(center: tip, radius: tipR),
      Radius.circular(tipR),
    );
    paintFace(
      canvas,
      tipRRect,
      light,
      color: shiftLightness(color, 0.04),
      form: FaceForm.convex,
    );
  }

  void _paintSlide(Canvas canvas, Rect rect) {
    final c = rect.center;
    final along = vertical ? rect.height : rect.width;
    final across = vertical ? rect.width : rect.height;
    final slot = axisRRect(
      c,
      along,
      across * 0.5,
      vertical: vertical,
      radius: across * 0.12,
    );
    final slotPath = Path()..addRRect(slot);
    canvas.drawPath(
      slotPath.shift(light.away * 1.2),
      Paint()..color = fade(shiftLightness(surface, 0.16), 0.9),
    );
    canvas.drawPath(slotPath, Paint()..color = housing);
    paintInnerShadow(
      canvas,
      slotPath,
      offset: light.away * 3,
      blur: 2.5,
      color: const Color(0xCC000000),
    );
    final thumbAlong = along * 0.42;
    final travel = (along - thumbAlong) / 2 - 2;
    final center = c + _onDir * ((t * 2 - 1) * travel);
    final thumb = axisRRect(
      center,
      thumbAlong,
      across * 0.92,
      vertical: vertical,
      radius: 3,
    );
    final thumbPath = Path()..addRRect(thumb);
    paintDropShadow(canvas, thumbPath, light, elevation: 4, color: shadow);
    paintFace(canvas, thumb, light, color: color, form: FaceForm.flat);
    final grip = Paint()..strokeWidth = 1;
    for (var i = -1; i <= 1; i++) {
      final o = _onDir * (i * thumbAlong * 0.16);
      final half = (vertical
          ? Offset(across * 0.28, 0)
          : Offset(0, across * 0.28));
      grip.color = const Color(0x40000000);
      canvas.drawLine(center + o - half, center + o + half, grip);
      grip.color = const Color(0x66FFFFFF);
      canvas.drawLine(
        center + o - half + light.away,
        center + o + half + light.away,
        grip,
      );
    }
  }

  @override
  bool shouldRepaint(_SwitchPainter old) =>
      old.style != style ||
      old.vertical != vertical ||
      old.t != t ||
      old.color != color ||
      old.surface != surface ||
      old.housing != housing ||
      old.shadow != shadow ||
      old.accent != accent ||
      old.focused != focused ||
      old.light.angle != light.angle ||
      old.light.depth != light.depth;
}
