import 'package:flutter/widgets.dart';

import 'skeuo_theme_data.dart';

/// Applies a [SkeuoThemeData] to every skeuomorphic widget below it.
///
/// Themes nest: a [SkeuoTheme] inside another overrides it for its subtree,
/// for example a dark sub-panel on a light console.
///
/// This is not a Material `ThemeExtension`. The package never imports
/// Material or Cupertino, so it works the same in apps built on the SDK's
/// Material library, the standalone `material_ui` / `cupertino_ui` packages,
/// or neither. To place it app-wide, wrap the app's content, for example in
/// `MaterialApp.builder` or `WidgetsApp.builder`.
class SkeuoTheme extends InheritedTheme {
  /// Applies [data] to [child] and its descendants.
  const SkeuoTheme({super.key, required this.data, required super.child});

  /// The theme for this subtree.
  final SkeuoThemeData data;

  static final SkeuoThemeData _fallback = SkeuoThemeData.studio();

  /// The nearest [SkeuoTheme]'s data, or [SkeuoThemeData.studio] when there
  /// is none.
  static SkeuoThemeData of(BuildContext context) =>
      maybeOf(context) ?? _fallback;

  /// The nearest [SkeuoTheme]'s data, or null when there is none.
  static SkeuoThemeData? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<SkeuoTheme>()?.data;

  @override
  Widget wrap(BuildContext context, Widget child) =>
      SkeuoTheme(data: data, child: child);

  @override
  bool updateShouldNotify(SkeuoTheme oldWidget) => data != oldWidget.data;
}

/// A [SkeuoTheme] that animates to a new [data] over [duration].
///
/// Switching presets or colors then fades every control's colors, shadows
/// and light direction smoothly instead of jumping.
class AnimatedSkeuoTheme extends ImplicitlyAnimatedWidget {
  /// Applies [data] to [child], animating whenever [data] changes.
  const AnimatedSkeuoTheme({
    super.key,
    required this.data,
    required this.child,
    super.curve = Curves.easeInOutCubic,
    super.duration = const Duration(milliseconds: 350),
    super.onEnd,
  });

  /// The theme to animate to.
  final SkeuoThemeData data;

  /// The subtree that receives the theme.
  final Widget child;

  @override
  AnimatedWidgetBaseState<AnimatedSkeuoTheme> createState() =>
      _AnimatedSkeuoThemeState();
}

class _AnimatedSkeuoThemeState
    extends AnimatedWidgetBaseState<AnimatedSkeuoTheme> {
  _SkeuoThemeDataTween? _data;

  @override
  void forEachTween(TweenVisitor<dynamic> visitor) {
    _data =
        visitor(
              _data,
              widget.data,
              (value) => _SkeuoThemeDataTween(begin: value as SkeuoThemeData),
            )
            as _SkeuoThemeDataTween?;
  }

  @override
  Widget build(BuildContext context) =>
      SkeuoTheme(data: _data!.evaluate(animation), child: widget.child);
}

class _SkeuoThemeDataTween extends Tween<SkeuoThemeData> {
  _SkeuoThemeDataTween({super.begin});

  @override
  SkeuoThemeData lerp(double t) => SkeuoThemeData.lerp(begin!, end!, t);
}
