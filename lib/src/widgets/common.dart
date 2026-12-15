// Internal helpers shared by the widgets: lighting from the theme, haptics,
// keyboard intents and the value logic behind knobs and faders. Not exported.

import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../painting/shading.dart';
import '../theme/skeuo_theme_data.dart';

/// Opacity of a control whose callback is null.
const double disabledOpacity = 0.45;

/// The theme's light, for painters.
extension SkeuoThemeLighting on SkeuoThemeData {
  /// The light source every painter shades against.
  Lighting get lighting => Lighting(lightAngle, depth);
}

/// Dims [child] when [enabled] is false.
Widget dimUnlessEnabled({required bool enabled, required Widget child}) =>
    enabled ? child : Opacity(opacity: disabledOpacity, child: child);

/// A light tap felt when a cap goes down.
void pressFeedback(SkeuoThemeData theme) {
  if (theme.enableFeedback) HapticFeedback.lightImpact();
}

/// A click felt when a detented control lands on a new position, or a
/// latching cap catches or lets go.
void detentFeedback(SkeuoThemeData theme) {
  if (theme.enableFeedback) HapticFeedback.selectionClick();
}

// Motion. Every control times itself from the theme's pressDuration, so a
// panel moves like one piece of hardware and one setting speeds it all up.

/// A cap returning on its spring: it rises about 7% past rest, then settles.
const Curve springBack = _SpringBack();

/// A toggle going over center: it accelerates into its stop and rebounds
/// off it a little.
const Curve overCenter = _OverCenter();

class _SpringBack extends Curve {
  const _SpringBack();

  // A damped spring (damping ratio 0.65) that has settled by t = 1.
  @override
  double transformInternal(double t) =>
      1 - math.exp(-6 * t) * (math.cos(7 * t) + 6 / 7 * math.sin(7 * t));
}

class _OverCenter extends Curve {
  const _OverCenter();

  static const double _hit = 0.6;

  @override
  double transformInternal(double t) {
    if (t < _hit) {
      final u = t / _hit;
      return u * u;
    }
    final u = (t - _hit) / (1 - _hit);
    return 1 - 0.08 * math.sin(math.pi * u) * (1 - u);
  }
}

/// Moves a cap's [travel] (0 up, 1 fully down) toward [target]: down fast,
/// ending hard against its stop; back up on its spring, which takes longer
/// and pops a little past rest. [travel] must allow values a little outside
/// 0 to 1 for the pop.
void moveCap(AnimationController travel, double target, SkeuoThemeData theme) {
  if (target >= travel.value) {
    travel.animateTo(
      target,
      duration: theme.pressDuration,
      curve: Curves.easeOutCubic,
    );
  } else {
    travel.animateTo(
      target,
      duration: theme.pressDuration * 3.2,
      curve: springBack,
    );
  }
}

/// A cap travel controller with room for [springBack]'s overshoot.
AnimationController capTravel(TickerProvider vsync, double value) =>
    AnimationController(
      vsync: vsync,
      value: value,
      lowerBound: -0.25,
      upperBound: 1.25,
    );

/// Moves a value control one step up (`direction` 1) or down (-1).
class AdjustValueIntent extends Intent {
  /// A step in [direction]; [large] for Page Up / Page Down.
  const AdjustValueIntent(this.direction, {this.large = false});

  /// 1 to increase, -1 to decrease.
  final int direction;

  /// Whether this is a large (page) step.
  final bool large;
}

/// Moves a value control to its minimum or maximum.
class ExtremeValueIntent extends Intent {
  /// Jump to the maximum when [toMax], else the minimum.
  const ExtremeValueIntent({required this.toMax});

  /// Whether to jump to the maximum.
  final bool toMax;
}

/// Keyboard bindings for knobs and faders.
const Map<ShortcutActivator, Intent> valueShortcuts = {
  SingleActivator(LogicalKeyboardKey.arrowUp): AdjustValueIntent(1),
  SingleActivator(LogicalKeyboardKey.arrowRight): AdjustValueIntent(1),
  SingleActivator(LogicalKeyboardKey.arrowDown): AdjustValueIntent(-1),
  SingleActivator(LogicalKeyboardKey.arrowLeft): AdjustValueIntent(-1),
  SingleActivator(LogicalKeyboardKey.pageUp): AdjustValueIntent(1, large: true),
  SingleActivator(LogicalKeyboardKey.pageDown): AdjustValueIntent(
    -1,
    large: true,
  ),
  SingleActivator(LogicalKeyboardKey.home): ExtremeValueIntent(toMax: false),
  SingleActivator(LogicalKeyboardKey.end): ExtremeValueIntent(toMax: true),
};

/// The default spoken value of a control at position [t] (0 to 1).
String percentLabel(double t) => '${(t * 100).round()}%';

/// Value handling shared by knobs and faders: mapping to 0..1, detents,
/// drags, keyboard steps, mouse wheel and semantics.
mixin ValueControlMixin<W extends StatefulWidget> on State<W> {
  /// The widget's current value.
  double get controlValue;

  /// The widget's minimum.
  double get controlMin;

  /// The widget's maximum.
  double get controlMax;

  /// The widget's detent count, or null for continuous.
  int? get controlDivisions;

  /// Called with each new value; null disables the control.
  ValueChanged<double>? get controlOnChanged;

  /// Called when a change starts.
  ValueChanged<double>? get controlOnChangeStart;

  /// Called when a change ends.
  ValueChanged<double>? get controlOnChangeEnd;

  /// Formats a value for screen readers, or null for a percentage.
  String Function(double value)? get controlSemanticFormatter;

  /// The theme in effect, for haptics.
  SkeuoThemeData get controlTheme;

  double? _dragT;
  double? _lastEmitted;

  // A value already reported to onChanged that the widget may not show yet:
  // key repeats and wheel ticks can arrive several times before the parent
  // rebuilds, and each must build on the last. Cleared after the next frame.
  double? _pending;

  double get _current => _pending ?? controlValue;

  void _setPending(double value) {
    final firstThisFrame = _pending == null;
    _pending = value;
    if (firstThisFrame) {
      SchedulerBinding.instance.addPostFrameCallback((_) => _pending = null);
      SchedulerBinding.instance.ensureVisualUpdate();
    }
  }

  /// Whether the control accepts input.
  bool get enabled => controlOnChanged != null;

  double get _range => controlMax - controlMin;

  /// The current value as a position from 0 to 1.
  double get position =>
      _range == 0 ? 0 : ((_current - controlMin) / _range).clamp(0.0, 1.0);

  /// One keyboard step, as a fraction of the range.
  double get step {
    final d = controlDivisions;
    return d != null && d > 0 ? 1 / d : 0.05;
  }

  double get _largeStep => math.max(step, 0.2);

  double _valueAt(double t) => controlMin + t.clamp(0.0, 1.0) * _range;

  double _snap(double t) {
    final d = controlDivisions;
    final c = t.clamp(0.0, 1.0);
    return d != null && d > 0 ? (c * d).round() / d : c;
  }

  /// Begins a drag or other continuous change.
  void beginChange() {
    _dragT = position;
    _lastEmitted = _current;
    controlOnChangeStart?.call(_current);
  }

  /// Moves to position [t] (unsnapped), emitting the snapped value.
  void changeTo(double t) {
    final onChanged = controlOnChanged;
    if (onChanged == null) return;
    _dragT = t.clamp(0.0, 1.0);
    final next = _valueAt(_snap(_dragT!));
    if (next != (_lastEmitted ?? _current)) {
      if (controlDivisions != null) detentFeedback(controlTheme);
      _lastEmitted = next;
      _setPending(next);
      onChanged(next);
    }
  }

  /// Moves by [dt] from where the current change has got to.
  void changeBy(double dt) => changeTo((_dragT ?? position) + dt);

  /// Ends the current change.
  void endChange() {
    final value = _lastEmitted ?? _current;
    _dragT = null;
    _lastEmitted = null;
    controlOnChangeEnd?.call(value);
  }

  /// A one-off change by [dt] from the current (snapped) position.
  void nudge(double dt) {
    if (!enabled) return;
    beginChange();
    changeTo(_snap(position + dt));
    endChange();
  }

  /// Keyboard and semantic actions.
  late final Map<Type, Action<Intent>> valueActions = {
    AdjustValueIntent: CallbackAction<AdjustValueIntent>(
      onInvoke: (intent) =>
          nudge(intent.direction * (intent.large ? _largeStep : step)),
    ),
    ExtremeValueIntent: CallbackAction<ExtremeValueIntent>(
      onInvoke: (intent) => nudge(intent.toMax ? 1 : -1),
    ),
  };

  /// Mouse wheel and trackpad scrolling over the control.
  void handlePointerSignal(PointerSignalEvent event) {
    if (!enabled || event is! PointerScrollEvent) return;
    GestureBinding.instance.pointerSignalResolver.register(event, (resolved) {
      final scroll = resolved as PointerScrollEvent;
      final delta = scroll.scrollDelta.dy != 0
          ? scroll.scrollDelta.dy
          : -scroll.scrollDelta.dx;
      if (delta == 0) return;
      nudge(controlDivisions != null ? -delta.sign * step : -delta / 1000);
    });
  }

  String _format(double value) {
    final formatter = controlSemanticFormatter;
    if (formatter != null) return formatter(value);
    return percentLabel(_range == 0 ? 0 : (value - controlMin) / _range);
  }

  /// Builds the control's painted part at the position to show: it follows
  /// a free drag exactly, clicks quickly from detent to detent, and glides
  /// over jumps from keys, the wheel or a new value from the parent.
  Widget animatedPosition(Widget Function(double position) builder) {
    final theme = controlTheme;
    final Duration duration;
    if (_dragT != null) {
      duration = controlDivisions == null ? Duration.zero : theme.pressDuration;
    } else {
      duration = theme.pressDuration * 2;
    }
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(end: position),
      duration: duration,
      curve: Curves.easeOutCubic,
      builder: (context, t, _) => builder(t),
    );
  }

  /// Wraps [child] in slider semantics.
  Widget valueSemantics({required String? label, required Widget child}) {
    final current = position;
    return Semantics(
      slider: true,
      enabled: enabled,
      label: label,
      value: _format(controlValue),
      increasedValue: _format(_valueAt(_snap(current + step))),
      decreasedValue: _format(_valueAt(_snap(current - step))),
      onIncrease: enabled && current < 1 ? () => nudge(step) : null,
      onDecrease: enabled && current > 0 ? () => nudge(-step) : null,
      child: child,
    );
  }
}
