import 'package:flutter/widgets.dart';

import '../painting/shading.dart';
import '../theme/skeuo_theme.dart';
import '../theme/skeuo_theme_data.dart';
import 'common.dart';
import 'surface.dart';

/// One key in a [SkeuoKeyBank].
@immutable
class SkeuoKey<T> {
  /// Creates a key that stands for [value].
  const SkeuoKey({
    required this.value,
    this.child,
    this.label,
    this.color,
    this.enabled = true,
    this.semanticLabel,
  });

  /// The value this key selects or reports.
  final T value;

  /// Content on the key's face, such as a `SkeuoGlyph`.
  final Widget? child;

  /// Content printed on the panel under the key, such as
  /// `SkeuoLabel('mono')` or a `SkeuoGlyph`.
  final Widget? label;

  /// This key's color, overriding the bank's, as for a red record key.
  final Color? color;

  /// Whether this key responds.
  final bool enabled;

  /// A description for screen readers, used when [child] and [label] have
  /// none.
  final String? semanticLabel;
}

/// A row of keys in a dark housing, like a tape deck's transport or a
/// mono/stereo selector.
///
/// **Selection** (radio or multi-select): give [selected] and
/// [onSelectionChanged]. Selected keys stay down and light their LED. The
/// rules follow Material's `SegmentedButton`: one key at a time unless
/// [multiSelect], and never none unless [emptySelectionAllowed].
///
/// **Momentary** (transport): give only [onPressed]. Keys spring back and
/// report which was pressed.
///
/// ```dart
/// SkeuoKeyBank<String>(
///   keys: const [
///     SkeuoKey(value: 'mono', label: SkeuoLabel('mono')),
///     SkeuoKey(value: 'stereo', label: SkeuoLabel('stereo')),
///   ],
///   selected: {mode},
///   onSelectionChanged: (s) => setState(() => mode = s.single),
/// )
/// ```
class SkeuoKeyBank<T> extends StatefulWidget {
  /// Creates a bank of [keys].
  const SkeuoKeyBank({
    super.key,
    required this.keys,
    this.selected = const {},
    this.onSelectionChanged,
    this.onPressed,
    this.multiSelect = false,
    this.emptySelectionAllowed = false,
    this.keySize = const Size(56, 56),
    this.gap = 3,
    this.color,
    this.housingColor,
    this.accentColor,
    this.showLed = true,
  }) : assert(keys.length > 0);

  /// The keys, left to right.
  final List<SkeuoKey<T>> keys;

  /// The values of the keys that are down, in selection mode.
  final Set<T> selected;

  /// Called with the new selection when a key is tapped. Setting it puts the
  /// bank in selection mode.
  final ValueChanged<Set<T>>? onSelectionChanged;

  /// Called with a key's value when it's tapped. Without
  /// [onSelectionChanged], keys are momentary.
  final ValueChanged<T>? onPressed;

  /// Whether several keys can be down at once.
  final bool multiSelect;

  /// Whether the last selected key can be released, leaving none down.
  final bool emptySelectionAllowed;

  /// Each key's size.
  final Size keySize;

  /// The gap between keys, where the housing shows through.
  final double gap;

  /// The key color. Defaults to [SkeuoThemeData.cap].
  final Color? color;

  /// The housing color. Defaults to [SkeuoThemeData.housing].
  final Color? housingColor;

  /// The LED and focus ring color. Defaults to [SkeuoThemeData.accent].
  final Color? accentColor;

  /// Whether selected keys light an LED in their dish (selection mode, keys
  /// without a [SkeuoKey.child]).
  final bool showLed;

  bool get _selectionMode => onSelectionChanged != null;

  @override
  State<SkeuoKeyBank<T>> createState() => _SkeuoKeyBankState<T>();
}

class _SkeuoKeyBankState<T> extends State<SkeuoKeyBank<T>> {
  void _tap(SkeuoKey<T> key) {
    widget.onPressed?.call(key.value);
    final onSelectionChanged = widget.onSelectionChanged;
    if (onSelectionChanged == null) return;
    final current = widget.selected;
    final isOn = current.contains(key.value);
    Set<T> next;
    if (widget.multiSelect) {
      next = {...current};
      if (isOn) {
        if (current.length == 1 && !widget.emptySelectionAllowed) return;
        next.remove(key.value);
      } else {
        next.add(key.value);
      }
    } else {
      if (isOn) {
        if (!widget.emptySelectionAllowed) return;
        next = <T>{};
      } else {
        next = {key.value};
      }
    }
    onSelectionChanged(next);
  }

  @override
  Widget build(BuildContext context) {
    final theme = SkeuoTheme.of(context);
    final interactive =
        widget.onSelectionChanged != null || widget.onPressed != null;
    final padding = widget.gap;
    final keys = <Widget>[];
    final labels = <Widget>[];
    for (var i = 0; i < widget.keys.length; i++) {
      final key = widget.keys[i];
      if (i > 0) {
        keys.add(SizedBox(width: widget.gap));
        labels.add(SizedBox(width: widget.gap));
      }
      final selected =
          widget._selectionMode && widget.selected.contains(key.value);
      keys.add(
        _BankKey(
          size: widget.keySize,
          color: key.color ?? widget.color ?? theme.cap,
          accent: widget.accentColor ?? theme.accent,
          selected: selected,
          showLed: widget._selectionMode && widget.showLed && key.child == null,
          selectionMode: widget._selectionMode,
          exclusive: widget._selectionMode && !widget.multiSelect,
          enabled: interactive && key.enabled,
          semanticLabel: key.semanticLabel,
          onTap: () => _tap(key),
          child: key.child,
        ),
      );
      labels.add(
        SizedBox(
          width: widget.keySize.width,
          child: key.label == null ? null : Center(child: key.label),
        ),
      );
    }
    final hasLabels = widget.keys.any((k) => k.label != null);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SkeuoSurface.inset(
          color: widget.housingColor ?? theme.housing,
          borderRadius: BorderRadius.all(
            Radius.circular(
              (widget.keySize.shortestSide * 0.09 + padding).clamp(4.0, 14.0),
            ),
          ),
          padding: EdgeInsets.all(padding),
          child: Row(mainAxisSize: MainAxisSize.min, children: keys),
        ),
        if (hasLabels) ...[
          const SizedBox(height: 8),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: padding),
            child: DefaultTextStyle.merge(
              style: theme.resolvedLabelStyle,
              child: ExcludeSemantics(
                child: Row(mainAxisSize: MainAxisSize.min, children: labels),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _BankKey extends StatefulWidget {
  const _BankKey({
    required this.size,
    required this.color,
    required this.accent,
    required this.selected,
    required this.showLed,
    required this.selectionMode,
    required this.exclusive,
    required this.enabled,
    required this.semanticLabel,
    required this.onTap,
    required this.child,
  });

  final Size size;
  final Color color;
  final Color accent;
  final bool selected;
  final bool showLed;
  final bool selectionMode;
  final bool exclusive;
  final bool enabled;
  final String? semanticLabel;
  final VoidCallback onTap;
  final Widget? child;

  @override
  State<_BankKey> createState() => _BankKeyState();
}

class _BankKeyState extends State<_BankKey> with TickerProviderStateMixin {
  late final AnimationController _travel = capTravel(this, _target);
  // Lamps come on fast and fade out more slowly.
  late final AnimationController _led = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 90),
    reverseDuration: const Duration(milliseconds: 220),
    value: widget.selected ? 1 : 0,
  );
  late final CurvedAnimation _ledLevel = CurvedAnimation(
    parent: _led,
    curve: Curves.easeOut,
    reverseCurve: Curves.easeIn,
  );
  bool _down = false;
  bool _focused = false;

  double get _target => _down ? 1 : (widget.selected ? 0.6 : 0);

  void _animate() => moveCap(_travel, _target, SkeuoTheme.of(context));

  @override
  void didUpdateWidget(_BankKey oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selected != widget.selected) {
      _animate();
      if (widget.selected) {
        _led.forward();
      } else {
        _led.reverse();
      }
    }
  }

  @override
  void dispose() {
    _travel.dispose();
    _ledLevel.dispose();
    _led.dispose();
    super.dispose();
  }

  void _setDown(bool down) {
    if (_down == down) return;
    setState(() => _down = down);
    if (down) pressFeedback(SkeuoTheme.of(context));
    _animate();
  }

  Future<void> _activateFromKeyboard() async {
    _setDown(true);
    widget.onTap();
    await Future<void>.delayed(const Duration(milliseconds: 120));
    if (mounted) _setDown(false);
  }

  @override
  Widget build(BuildContext context) {
    final theme = SkeuoTheme.of(context);
    final light = theme.lighting;
    final enabled = widget.enabled;
    Widget? content = widget.child;
    if (content != null) {
      final mark = fade(contrastingMark(widget.color), 0.75);
      content = DefaultTextStyle.merge(
        style: theme.resolvedLabelStyle.copyWith(color: mark),
        child: IconTheme.merge(
          data: IconThemeData(color: mark),
          child: content,
        ),
      );
    }
    Widget key = AnimatedBuilder(
      animation: Listenable.merge([_travel, _led]),
      child: content == null ? null : Center(child: content),
      builder: (context, child) => CustomPaint(
        size: widget.size,
        painter: _KeyPainter(
          color: widget.color,
          accent: widget.accent,
          ledOff: shiftLightness(theme.housing, 0.08),
          press: _travel.value,
          led: widget.showLed ? _ledLevel.value : -1,
          focused: _focused,
          light: light,
        ),
        child: SizedBox.fromSize(
          size: widget.size,
          child: child == null
              ? null
              : Transform.translate(
                  offset: light.away * _travel.value,
                  child: child,
                ),
        ),
      ),
    );
    key = GestureDetector(
      behavior: HitTestBehavior.opaque,
      excludeFromSemantics: true,
      onTapDown: enabled ? (_) => _setDown(true) : null,
      onTapUp: enabled ? (_) => _setDown(false) : null,
      onTapCancel: enabled ? () => _setDown(false) : null,
      onTap: enabled ? widget.onTap : null,
      child: key,
    );
    key = FocusableActionDetector(
      enabled: enabled,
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
      child: key,
    );
    key = Semantics(
      container: true,
      button: true,
      enabled: enabled,
      selected: widget.selectionMode ? widget.selected : null,
      inMutuallyExclusiveGroup: widget.exclusive ? true : null,
      label: widget.semanticLabel,
      onTap: enabled ? widget.onTap : null,
      child: key,
    );
    return dimUnlessEnabled(enabled: enabled, child: key);
  }
}

class _KeyPainter extends CustomPainter {
  _KeyPainter({
    required this.color,
    required this.accent,
    required this.ledOff,
    required this.press,
    required this.led,
    required this.focused,
    required this.light,
  });

  final Color color;
  final Color accent;
  final Color ledOff;
  final double press;

  /// LED brightness 0..1, or negative for no LED.
  final double led;
  final bool focused;
  final Lighting light;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final rrect = RRect.fromRectAndRadius(
      rect,
      Radius.circular(size.shortestSide * 0.07),
    );
    final path = Path()..addRRect(rrect);
    paintDropShadow(
      canvas,
      path,
      light,
      elevation: 1.6 * (1 - press),
      color: const Color(0x99000000),
    );
    canvas.save();
    canvas.translate(light.away.dx * press, light.away.dy * press);
    final base = shiftLightness(color, -0.05 * press);
    canvas.drawPath(
      path,
      Paint()
        ..shader = light.linear(rect, [
          shiftLightness(base, 0.035),
          shiftLightness(base, -0.035),
        ]),
    );
    paintInnerShadow(
      canvas,
      path,
      offset: light.away * 1.2,
      blur: 0.8,
      color: const Color(0x66FFFFFF),
    );
    paintInnerShadow(
      canvas,
      path,
      offset: light.toLight * 1.2,
      blur: 1,
      color: const Color(0x33000000),
    );
    final dishRadius = size.shortestSide * 0.42;
    final dish = RRect.fromRectAndRadius(
      Rect.fromCircle(center: rect.center, radius: dishRadius),
      Radius.circular(dishRadius),
    );
    paintFace(
      canvas,
      dish,
      light,
      color: base,
      form: FaceForm.concave,
      strength: 0.6,
    );
    if (led >= 0) {
      paintLed(
        canvas,
        rect.center,
        size.shortestSide * 0.115,
        light,
        color: accent,
        offColor: ledOff,
        on: led,
      );
    }
    canvas.restore();
    if (focused) paintFocusRing(canvas, rrect, accent);
  }

  @override
  bool shouldRepaint(_KeyPainter old) =>
      old.color != color ||
      old.accent != accent ||
      old.ledOff != ledOff ||
      old.press != press ||
      old.led != led ||
      old.focused != focused ||
      old.light.angle != light.angle ||
      old.light.depth != light.depth;
}
