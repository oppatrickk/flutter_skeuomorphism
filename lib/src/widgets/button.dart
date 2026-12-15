import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../painting/shading.dart';
import '../theme/skeuo_theme.dart';
import '../theme/skeuo_theme_data.dart';
import 'common.dart';
import 'led.dart';

/// The outline of a [SkeuoButton].
enum SkeuoButtonShape {
  /// Round.
  circle,

  /// A pill: a rectangle with fully rounded ends.
  stadium,

  /// A rectangle with slightly rounded corners.
  square,
}

/// The form of a cap's face.
enum SkeuoCap {
  /// Dished in, like a fingertip-shaped key. Darker on the lit side.
  concave,

  /// Domed out. Catches the light and carries a specular highlight.
  convex,

  /// Level.
  flat,
}

/// Where a [SkeuoButton] shows its LED.
enum SkeuoLedPosition {
  /// No LED.
  none,

  /// On the panel above the button.
  above,

  /// In the middle of the cap.
  center,
}

/// A hardware push button: momentary, or latching with
/// [SkeuoButton.toggle].
///
/// The cap travels down while pressed, its shadow collapsing, and a latched
/// button stays part-way down. With [led] set, an LED lights while the
/// button is held (momentary) or latched (toggle).
///
/// ```dart
/// SkeuoButton(
///   onPressed: () => player.play(),
///   child: const SkeuoGlyph(SkeuoSymbol.play),
/// )
///
/// SkeuoButton.toggle(
///   value: monitorOn,
///   onChanged: (on) => setState(() => monitorOn = on),
///   shape: SkeuoButtonShape.stadium,
///   led: SkeuoLedPosition.above,
/// )
/// ```
class SkeuoButton extends StatefulWidget {
  /// Creates a momentary button that calls [onPressed] when tapped.
  ///
  /// A null [onPressed] disables it.
  const SkeuoButton({
    super.key,
    required this.onPressed,
    this.child,
    this.shape = SkeuoButtonShape.circle,
    this.cap = SkeuoCap.concave,
    this.size,
    this.color,
    this.accentColor,
    this.led = SkeuoLedPosition.none,
    this.bezel = true,
    this.semanticLabel,
    this.focusNode,
    this.autofocus = false,
  }) : value = null,
       onChanged = null;

  /// Creates a latching button that stays down while [value] is true and
  /// reports the flipped value to [onChanged] when tapped.
  ///
  /// A null [onChanged] disables it.
  const SkeuoButton.toggle({
    super.key,
    required bool this.value,
    required this.onChanged,
    this.child,
    this.shape = SkeuoButtonShape.circle,
    this.cap = SkeuoCap.concave,
    this.size,
    this.color,
    this.accentColor,
    this.led = SkeuoLedPosition.none,
    this.bezel = true,
    this.semanticLabel,
    this.focusNode,
    this.autofocus = false,
  }) : onPressed = null;

  /// Called when a momentary button is tapped.
  final VoidCallback? onPressed;

  /// Whether a latching button is down. Null for a momentary button.
  final bool? value;

  /// Called with the new state when a latching button is tapped.
  final ValueChanged<bool>? onChanged;

  /// Content printed on the cap, such as a [Text] or a `SkeuoGlyph`.
  final Widget? child;

  /// Circle, stadium (pill) or square.
  final SkeuoButtonShape shape;

  /// Concave, convex or flat cap.
  final SkeuoCap cap;

  /// The button's size including its bezel. Defaults to 64 x 64 for a
  /// circle, 48 x 80 for a stadium and 56 x 56 for a square.
  final Size? size;

  /// The cap color. Defaults to [SkeuoThemeData.cap].
  final Color? color;

  /// The LED and focus ring color. Defaults to [SkeuoThemeData.accent].
  final Color? accentColor;

  /// Where to show an LED, if anywhere.
  final SkeuoLedPosition led;

  /// Whether the cap sits in a raised collar. Without one, the cap itself
  /// stands on the panel.
  final bool bezel;

  /// A description for screen readers, used when [child] has none.
  final String? semanticLabel;

  /// An optional focus node.
  final FocusNode? focusNode;

  /// Whether to take focus when first built.
  final bool autofocus;

  bool get _isToggle => value != null;

  bool get _enabled => _isToggle ? onChanged != null : onPressed != null;

  @override
  State<SkeuoButton> createState() => _SkeuoButtonState();
}

class _SkeuoButtonState extends State<SkeuoButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _travel = capTravel(this, _target);
  bool _down = false;
  bool _focused = false;

  /// Fully down while held; a latched button stays most of the way in.
  double get _target => _down ? 1 : (widget.value ?? false ? 0.85 : 0);

  void _animate(SkeuoThemeData theme) => moveCap(_travel, _target, theme);

  @override
  void didUpdateWidget(SkeuoButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value || (!widget._enabled && _down)) {
      if (!widget._enabled) _down = false;
      _animate(SkeuoTheme.of(context));
    }
  }

  @override
  void dispose() {
    _travel.dispose();
    super.dispose();
  }

  void _setDown(bool down) {
    if (_down == down) return;
    final theme = SkeuoTheme.of(context);
    setState(() => _down = down);
    if (down) pressFeedback(theme);
    _animate(theme);
  }

  void _activate() {
    if (widget._isToggle) {
      // The latch catching or letting go.
      detentFeedback(SkeuoTheme.of(context));
      widget.onChanged?.call(!widget.value!);
    } else {
      widget.onPressed?.call();
    }
  }

  Future<void> _activateFromKeyboard() async {
    _setDown(true);
    _activate();
    await Future<void>.delayed(const Duration(milliseconds: 120));
    if (mounted) _setDown(false);
  }

  Size get _size =>
      widget.size ??
      switch (widget.shape) {
        SkeuoButtonShape.circle => const Size.square(64),
        SkeuoButtonShape.stadium => const Size(48, 80),
        SkeuoButtonShape.square => const Size.square(56),
      };

  @override
  Widget build(BuildContext context) {
    final theme = SkeuoTheme.of(context);
    final enabled = widget._enabled;
    final size = _size;
    final accent = widget.accentColor ?? theme.accent;
    final capColor = widget.color ?? theme.cap;
    final light = theme.lighting;
    final lit = _down || (widget.value ?? false);

    Widget? content = widget.child;
    if (widget.led == SkeuoLedPosition.center) {
      content = SkeuoLed(
        on: lit,
        color: accent,
        size: size.shortestSide * 0.16,
      );
    }
    if (content != null) {
      final mark = contrastingMark(capColor);
      content = DefaultTextStyle.merge(
        style: theme.resolvedLabelStyle.copyWith(color: fade(mark, 0.8)),
        child: IconTheme.merge(
          data: IconThemeData(color: fade(mark, 0.8)),
          child: content,
        ),
      );
    }

    Widget button = AnimatedBuilder(
      animation: _travel,
      child: content == null ? null : Center(child: content),
      builder: (context, child) {
        final press = _travel.value;
        return CustomPaint(
          size: size,
          painter: _ButtonPainter(
            shape: widget.shape,
            form: FaceForm.values[widget.cap.index],
            color: capColor,
            surface: theme.surface,
            shadow: theme.shadow,
            accent: accent,
            bezel: widget.bezel,
            press: press,
            focused: _focused,
            light: light,
          ),
          child: SizedBox.fromSize(
            size: size,
            child: child == null
                ? null
                : Transform.translate(
                    offset: light.away * press * 1.2,
                    child: child,
                  ),
          ),
        );
      },
    );

    button = GestureDetector(
      behavior: HitTestBehavior.opaque,
      excludeFromSemantics: true,
      onTapDown: enabled ? (_) => _setDown(true) : null,
      onTapUp: enabled ? (_) => _setDown(false) : null,
      onTapCancel: enabled ? () => _setDown(false) : null,
      onTap: enabled ? _activate : null,
      child: button,
    );

    button = FocusableActionDetector(
      enabled: enabled,
      focusNode: widget.focusNode,
      autofocus: widget.autofocus,
      mouseCursor: enabled ? SystemMouseCursors.click : MouseCursor.defer,
      onShowFocusHighlight: (v) => setState(() => _focused = v),
      actions: {
        ActivateIntent: CallbackAction<ActivateIntent>(
          onInvoke: (_) => _activateFromKeyboard(),
        ),
        ButtonActivateIntent: CallbackAction<ButtonActivateIntent>(
          onInvoke: (_) => _activateFromKeyboard(),
        ),
      },
      child: button,
    );

    button = Semantics(
      button: true,
      enabled: enabled,
      toggled: widget.value,
      label: widget.semanticLabel,
      onTap: enabled ? _activate : null,
      child: button,
    );

    if (widget.led == SkeuoLedPosition.above) {
      button = Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SkeuoLed(
            on: lit,
            color: accent,
            size: (size.shortestSide * 0.09).clamp(6.0, 11.0),
          ),
          SizedBox(height: (size.shortestSide * 0.11).clamp(8.0, 14.0)),
          button,
        ],
      );
    }
    return dimUnlessEnabled(enabled: enabled, child: button);
  }
}

/// The rounded rectangle a [shape] occupies inside [rect].
RRect buttonRRect(SkeuoButtonShape shape, Rect rect) => switch (shape) {
  SkeuoButtonShape.circle => RRect.fromRectAndRadius(
    Rect.fromCenter(
      center: rect.center,
      width: rect.shortestSide,
      height: rect.shortestSide,
    ),
    Radius.circular(rect.shortestSide / 2),
  ),
  SkeuoButtonShape.stadium => RRect.fromRectAndRadius(
    rect,
    Radius.circular(rect.shortestSide / 2),
  ),
  SkeuoButtonShape.square => RRect.fromRectAndRadius(
    rect,
    Radius.circular(rect.shortestSide * 0.16),
  ),
};

class _ButtonPainter extends CustomPainter {
  _ButtonPainter({
    required this.shape,
    required this.form,
    required this.color,
    required this.surface,
    required this.shadow,
    required this.accent,
    required this.bezel,
    required this.press,
    required this.focused,
    required this.light,
  });

  final SkeuoButtonShape shape;
  final FaceForm form;
  final Color color;
  final Color surface;
  final Color shadow;
  final Color accent;
  final bool bezel;
  final double press;
  final bool focused;
  final Lighting light;

  @override
  void paint(Canvas canvas, Size size) {
    final outer = buttonRRect(shape, Offset.zero & size);
    final side = size.shortestSide;
    // Bigger buttons stand taller and cast longer shadows.
    final elevation = (side * 0.085).clamp(3.0, 12.0);
    final travel = math.max(1.0, side * 0.018);
    RRect capRRect;
    if (bezel) {
      capRRect = outer.deflate(side * 0.155);
      paintBezel(
        canvas,
        outer,
        capRRect,
        light,
        surface: surface,
        shadow: shadow,
        cap: color,
        elevation: elevation,
        // Latched (0.85) is already fully in, as far as the collar shows.
        press: press / 0.85,
      );
    } else {
      capRRect = outer;
      paintCastShadow(
        canvas,
        Path()..addRRect(outer),
        light,
        elevation: elevation * (1 - press * 0.8),
        color: shadow,
      );
    }
    canvas.save();
    canvas.translate(
      light.away.dx * press * travel,
      light.away.dy * press * travel,
    );
    paintFace(
      canvas,
      capRRect,
      light,
      color: shiftLightness(color, -0.04 * press),
      form: form,
    );
    canvas.restore();
    if (focused) paintFocusRing(canvas, outer, accent);
  }

  @override
  bool shouldRepaint(_ButtonPainter old) =>
      old.shape != shape ||
      old.form != form ||
      old.color != color ||
      old.surface != surface ||
      old.shadow != shadow ||
      old.accent != accent ||
      old.bezel != bezel ||
      old.press != press ||
      old.focused != focused ||
      old.light.angle != light.angle ||
      old.light.depth != light.depth;
}
