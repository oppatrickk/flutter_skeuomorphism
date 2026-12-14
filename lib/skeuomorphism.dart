/// Skeuomorphic widgets and a theme for Flutter: knobs, push buttons, key
/// banks, switches, faders, LEDs and the panel they sit on.
///
/// Everything is painted in code from a few theme colors and one light
/// direction, so a whole panel recolors from a single [SkeuoThemeData] and
/// stays consistently lit.
///
/// ## Quick start
///
/// 1. **Theme a subtree** (optional; [SkeuoThemeData.studio] is the
///    default):
///    ```dart
///    SkeuoTheme(
///      data: SkeuoThemeData.ivory(),
///      child: const SkeuoPanel(child: MyControls()),
///    )
///    ```
///
/// 2. **Add controls**:
///    ```dart
///    SkeuoKnob(
///      value: volume,
///      onChanged: (v) => setState(() => volume = v),
///    )
///    SkeuoButton.toggle(
///      value: armed,
///      onChanged: (v) => setState(() => armed = v),
///      led: SkeuoLedPosition.above,
///    )
///    SkeuoSwitch(
///      value: power,
///      onChanged: (v) => setState(() => power = v),
///      style: SkeuoSwitchStyle.lever,
///    )
///    ```
///
/// 3. **Recolor** with [SkeuoThemeData.fromSeed], or per widget with
///    `color:` and `accentColor:`.
///
/// ## Design-library independence
///
/// This library imports only `package:flutter/widgets.dart` and the layers
/// below it, never Material or Cupertino. It works the same in apps that use
/// the SDK's `material.dart`, the standalone `material_ui` / `cupertino_ui`
/// packages, or no design library at all.
library;

// For the doc comment references above.
import 'src/theme/skeuo_theme_data.dart';

export 'src/theme/skeuo_theme.dart' show AnimatedSkeuoTheme, SkeuoTheme;
export 'src/theme/skeuo_theme_data.dart' show SkeuoThemeData;
export 'src/widgets/button.dart'
    show SkeuoButton, SkeuoButtonShape, SkeuoCap, SkeuoLedPosition;
export 'src/widgets/fader.dart' show SkeuoFader;
export 'src/widgets/glyph.dart' show SkeuoGlyph, SkeuoSymbol;
export 'src/widgets/grille.dart' show SkeuoGrille;
export 'src/widgets/key_bank.dart' show SkeuoKey, SkeuoKeyBank;
export 'src/widgets/knob.dart'
    show
        SkeuoKnob,
        SkeuoKnobDragMode,
        SkeuoKnobIndicator,
        SkeuoKnobScale,
        SkeuoKnobStyle;
export 'src/widgets/label.dart' show SkeuoLabel;
export 'src/widgets/led.dart' show SkeuoLed;
export 'src/widgets/surface.dart'
    show SkeuoPanel, SkeuoSurface, SkeuoSurfaceStyle;
export 'src/widgets/switch.dart' show SkeuoSwitch, SkeuoSwitchStyle;
