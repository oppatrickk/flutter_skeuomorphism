import 'package:flutter/widgets.dart';

import '../painting/shading.dart';
import '../theme/skeuo_theme.dart';
import '../theme/skeuo_theme_data.dart';
import 'common.dart';

/// Panel lettering, such as "mono" under a key or "volume" over a knob.
///
/// Printed by default, in [SkeuoThemeData.ink]. Set [engraved] for letters
/// cut into the panel: a light edge on the side away from the light makes
/// them read as recessed.
class SkeuoLabel extends StatelessWidget {
  /// Creates a label showing [text].
  const SkeuoLabel(
    this.text, {
    super.key,
    this.style,
    this.color,
    this.engraved = false,
    this.textAlign,
  });

  /// The text to show.
  final String text;

  /// Merged over [SkeuoThemeData.labelStyle].
  final TextStyle? style;

  /// The letter color. Defaults to [SkeuoThemeData.ink].
  final Color? color;

  /// Whether the letters look cut into the panel rather than printed on it.
  final bool engraved;

  /// How to align the text.
  final TextAlign? textAlign;

  @override
  Widget build(BuildContext context) {
    final theme = SkeuoTheme.of(context);
    var resolved = theme.resolvedLabelStyle.merge(style);
    if (color != null) resolved = resolved.copyWith(color: color);
    if (engraved) {
      final away = theme.lighting.away;
      resolved = resolved.copyWith(
        shadows: [
          Shadow(
            offset: away,
            color: fade(shiftLightness(theme.surface, 0.18), 0.9),
          ),
          Shadow(
            offset: -away * 0.6,
            color: fade(theme.shadow, 0.6),
            blurRadius: 0.5,
          ),
        ],
      );
    }
    return Text(text, style: resolved, textAlign: textAlign);
  }
}
