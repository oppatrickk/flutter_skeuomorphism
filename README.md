# skeuomorphism

[![pub package](https://img.shields.io/pub/v/skeuomorphism.svg)](https://pub.dev/packages/skeuomorphism)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)
[![Flutter](https://img.shields.io/badge/Flutter-%3E%3D3.35-02569B?logo=flutter)](https://flutter.dev)
[![Live demo](https://img.shields.io/badge/demo-flutter--skeuomorphism.web.app-35b8a0)](https://flutter-skeuomorphism.web.app)
[![GitHub](https://img.shields.io/badge/GitHub-flutter__skeuomorphism-181717?logo=github)](https://github.com/oppatrickk/flutter_skeuomorphism)

Skeuomorphic widgets and theme for Flutter: rotary knobs, push buttons, key banks, rocker / lever / slide switches, faders, glowing LEDs and the panel they sit on. Everything is painted in code from a few theme colors and one light direction, so a whole console recolors from a single theme and stays consistently lit.

> **Early preview (0.0.x).** The widgets are usable, but names and parameters may still change between versions before 1.0. Pin the version you use, and see the [changelog](CHANGELOG.md) when you upgrade.

**[Live demo](https://flutter-skeuomorphism.web.app)** · [Component docs](https://flutter-skeuomorphism.web.app/components/) · [Playground](https://flutter-skeuomorphism.web.app/playground/) · [API reference](https://flutter-skeuomorphism.web.app/api/) · [GitHub](https://github.com/oppatrickk/flutter_skeuomorphism)

![Knobs, latching buttons, a mono / stereo key bank, a speaker grille and a transport row, all drawn by the package on the studio preset](https://raw.githubusercontent.com/oppatrickk/flutter_skeuomorphism/v0.0.2/screenshots/showcase.webp)

![The controls in use: buttons press and spring back or latch, keys light their LEDs, switches snap over and a detented fader clicks between positions](https://raw.githubusercontent.com/oppatrickk/flutter_skeuomorphism/v0.0.2/screenshots/motion.webp)

![The same panel in the ivory and graphite presets](https://raw.githubusercontent.com/oppatrickk/flutter_skeuomorphism/v0.0.2/screenshots/presets.webp)

---

## Features

- **Hardware controls**: `SkeuoKnob` (smooth, knurled, pointer), `SkeuoButton` (momentary or latching; circle, pill or square; concave, convex or flat cap), `SkeuoKeyBank` (radio, multi-select or momentary rows of keys), `SkeuoSwitch` (rocker, bat lever, slide) and `SkeuoFader` (smooth or detented).
- **Panel parts**: `SkeuoLed`, `SkeuoGrille`, `SkeuoLabel` (printed or engraved), `SkeuoGlyph` (play, pause, record and other panel symbols) and `SkeuoPanel`.
- **Skeuomorphism for any widget**: `SkeuoSurface.raised` / `.inset` / `.flat` puts any child, Material or not, on a raised plate or in a recessed well.
- **One theme, any color**: `SkeuoThemeData.fromSeed(surface: …)` derives caps, housings, ink and shadows from one color. Three presets (`studio`, `ivory`, `graphite`), per-widget `color` / `accentColor` overrides, and `AnimatedSkeuoTheme` for smooth theme changes.
- **One light source**: `lightAngle` moves every highlight and shadow together; `depth` makes the whole panel flatter or deeper.
- **Feels like hardware**: caps snap down hard and spring back up just past rest, latching buttons stay pressed in, switches snap over center and bounce off their stop, knobs and faders glide over key and wheel steps and click from detent to detent (with haptics), and LEDs light fast and fade out slower. One theme setting, `pressDuration`, times all of it.
- **Accessible**: every control is focusable, works from the keyboard (Enter / Space, arrows, Page Up / Down, Home / End), shows a focus ring and reports itself to screen readers as a button, toggle or slider.
- **No design library**: imports only `package:flutter/widgets.dart`, so it works the same with the SDK's Material, the standalone `material_ui` / `cupertino_ui` packages, or neither ([details](#material-material_ui-and-cupertino)).
- **No assets**: no images, shaders or fonts; pure `CustomPainter`, on every platform and renderer.

## Install

```sh
flutter pub add skeuomorphism
```

or add it to `pubspec.yaml` yourself:

```yaml
dependencies:
  skeuomorphism: ^0.0.2
```

```dart
import 'package:skeuomorphism/skeuomorphism.dart';
```

## Quick start

```dart
class MixerStrip extends StatefulWidget {
  const MixerStrip({super.key});

  @override
  State<MixerStrip> createState() => _MixerStripState();
}

class _MixerStripState extends State<MixerStrip> {
  double gain = 0.6;
  bool solo = false;
  bool power = true;

  @override
  Widget build(BuildContext context) {
    return SkeuoTheme(
      data: SkeuoThemeData.studio(),
      child: SkeuoPanel(
        padding: const EdgeInsets.all(24),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 24,
          children: [
            SkeuoKnob(
              value: gain,
              onChanged: (v) => setState(() => gain = v),
              indicator: SkeuoKnobIndicator.led,
              semanticLabel: 'Gain',
            ),
            SkeuoButton.toggle(
              value: solo,
              onChanged: (v) => setState(() => solo = v),
              led: SkeuoLedPosition.above,
              semanticLabel: 'Solo',
            ),
            SkeuoSwitch(
              value: power,
              onChanged: (v) => setState(() => power = v),
              style: SkeuoSwitchStyle.lever,
              onLabel: '1',
              offLabel: '0',
              semanticLabel: 'Power',
            ),
          ],
        ),
      ),
    );
  }
}
```

A null callback (`onChanged: null`, `onPressed: null`) disables a control: it dims and ignores input, like Material's widgets.

## Theming and recoloring

Every widget reads the nearest `SkeuoTheme`. Without one, it uses `SkeuoThemeData.studio()`.

```dart
// A preset
SkeuoTheme(data: SkeuoThemeData.ivory(), child: ...)

// Your own colors: everything else is derived from the panel color
SkeuoTheme(
  data: SkeuoThemeData.fromSeed(
    surface: const Color(0xFF9DB4C0),
    accent: const Color(0xFFFF5A36),
  ),
  child: ...,
)

// Light from the upper right, deeper shadows
SkeuoTheme(
  data: SkeuoThemeData.studio().copyWith(lightAngle: -pi / 4, depth: 1.5),
  child: ...,
)

// Animate theme changes
AnimatedSkeuoTheme(data: isDark ? dark : light, child: ...)
```

| Field | What it colors |
|---|---|
| `surface` | The panel, bezels and the collars around caps |
| `cap` | Button, key, knob and fader caps |
| `housing` | Recessed wells: key bank housings, switch slots, fader tracks, grille holes, unlit LEDs |
| `accent` | Lit LEDs, LED indicators, focus rings |
| `ink` | Printed labels, glyphs and scale ticks |
| `shadow` | Drop and inner shadows (its alpha sets their strength) |
| `lightAngle` | Where the light comes from, in radians (`-pi / 2` is straight above) |
| `depth` | Shadow and bevel strength: 0 flat, 1 default, 2 deep |

Themes nest, so a dark sub-panel inside a light console is a `SkeuoTheme` around that part. Individual widgets take `color` (the cap, key or thumb) and, where they have one, `accentColor`. Those override the theme for that widget only.

## Widgets

### Knob

```dart
SkeuoKnob(
  value: volume,                        // between min and max (0..1 by default)
  onChanged: (v) => setState(() => volume = v),
  style: SkeuoKnobStyle.knurled,        // smooth, knurled, pointer
  indicator: SkeuoKnobIndicator.dot,    // line, led, dot, none
  divisions: 10,                        // detents; null for smooth
  scale: const SkeuoKnobScale(ticks: 11),
)

// A three-position selector with printed labels
SkeuoKnob(
  value: filter,
  min: -1,
  max: 1,
  divisions: 2,
  sweepAngle: 1.4,
  style: SkeuoKnobStyle.pointer,
  scale: const SkeuoKnobScale(ticks: 0, labels: [(-1, 'UV'), (0, '0'), (1, 'IR')]),
  onChanged: (v) => setState(() => filter = v),
)
```

Drag vertically (or `dragMode: SkeuoKnobDragMode.rotary` to turn it around its center), scroll over it, or use the keyboard. `onChangeStart` / `onChangeEnd` bracket each change.

### Button

```dart
SkeuoButton(onPressed: play, child: const SkeuoGlyph(SkeuoSymbol.play))

SkeuoButton.toggle(
  value: armed,
  onChanged: (v) => setState(() => armed = v),
  shape: SkeuoButtonShape.stadium,      // circle, stadium, square
  cap: SkeuoCap.convex,                 // concave, convex, flat
  led: SkeuoLedPosition.above,          // none, above, center
  color: const Color(0xFFE2462B),
)
```

### Key bank

```dart
// Radio row, like mono / stereo
SkeuoKeyBank<String>(
  keys: const [
    SkeuoKey(value: 'mono', label: SkeuoLabel('mono')),
    SkeuoKey(value: 'stereo', label: SkeuoLabel('stereo')),
  ],
  selected: {mode},
  onSelectionChanged: (s) => setState(() => mode = s.single),
)

// Momentary transport row with a red record key
SkeuoKeyBank<Transport>(
  keys: const [
    SkeuoKey(value: Transport.play, label: SkeuoGlyph(SkeuoSymbol.play)),
    SkeuoKey(value: Transport.stop, label: SkeuoGlyph(SkeuoSymbol.stop)),
    SkeuoKey(value: Transport.record, color: Color(0xFFD12A2A)),
  ],
  onPressed: (key) => deck.handle(key),
)
```

Selection follows Material's `SegmentedButton`: one key at a time unless `multiSelect`, and never none unless `emptySelectionAllowed`.

### Switch

```dart
SkeuoSwitch(
  value: power,
  onChanged: (v) => setState(() => power = v),
  style: SkeuoSwitchStyle.rocker,       // rocker, lever, slide
  axis: Axis.vertical,                  // on is up; horizontal: on is right
  showLed: true,
)
```

### Fader

```dart
SkeuoFader(value: level, onChanged: (v) => setState(() => level = v))

// A detented selector
SkeuoFader(
  value: speed,
  max: 2,
  divisions: 2,
  labels: const [(0, '16'), (1, '33'), (2, '45')],
  length: 96,
  onChanged: (v) => setState(() => speed = v),
)
```

### Panel parts

```dart
SkeuoPanel(grain: 0.4, child: ...)             // the faceplate
SkeuoLed(on: recording)                       // indicator lamp
const SkeuoGrille(rings: 1)                    // seven-hole cluster
const SkeuoGrille.grid(rows: 4, columns: 8)    // vent
const SkeuoLabel('volume', engraved: true)     // panel lettering
const SkeuoGlyph(SkeuoSymbol.record)           // printed symbol
```

### Any widget on a skeuomorphic surface

```dart
SkeuoSurface.inset(                             // a recessed well
  padding: const EdgeInsets.all(12),
  child: TextField(controller: controller),
)

SkeuoSurface.raised(child: myChart)             // a raised plate
```

## Material, material_ui and Cupertino

Flutter is moving its design libraries out of the SDK. `package:flutter/material.dart` still ships with Flutter, but the official [`material_ui`](https://pub.dev/packages/material_ui) and [`cupertino_ui`](https://pub.dev/packages/cupertino_ui) packages now exist as well, and `material_ui`'s `ThemeData` is a different class from the SDK's.

This package imports neither. It uses only `package:flutter/widgets.dart` and the layers below it, and keeps its own `SkeuoTheme` rather than a Material `ThemeExtension`. So it works unchanged however your app is built, and a test keeps it that way. To theme the whole app, wrap its content:

```dart
MaterialApp(                       // from material.dart or material_ui
  builder: (context, child) => SkeuoTheme(
    data: SkeuoThemeData.fromSeed(
      surface: Theme.of(context).colorScheme.surfaceContainerHighest,
      accent: Theme.of(context).colorScheme.primary,
    ),
    child: child!,
  ),
  home: const MyHome(),
)
```

The [example app](example/) uses plain `WidgetsApp`, with no design library at all.

## Example

[`example/`](example/) is a console of every control: the reference panel above, a studio strip, a hi-fi amplifier, a theme deck that recolors everything with the package's own knobs, and a readout on an inset surface. It runs live at [flutter-skeuomorphism.web.app/playground](https://flutter-skeuomorphism.web.app/playground/), next to [component docs](https://flutter-skeuomorphism.web.app/components/) with a live preview of each widget.

```sh
cd example
flutter run -d chrome
```

## Credits

The look follows [“Skeuomorphic Buttons”](https://dribbble.com/shots/1479967-Skeuomorphic-Buttons) on Dribbble, a design for a grey hardware panel of knobs, latching buttons, key banks and a speaker grille. The showcase panel at the top of this page rebuilds that layout from the package's own widgets. The package doesn't include any of the design's artwork: everything is drawn in code.

## License

MIT. See [LICENSE](LICENSE).
