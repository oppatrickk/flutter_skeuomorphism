# skeuomorphism example

A console of every control in the
[skeuomorphism](https://github.com/oppatrickk/flutter_skeuomorphism) package:

- **Studio**: knobs with LED and printed indicators, latching buttons with
  LEDs, a mono/stereo key bank, a grille and a transport row with a red
  record key.
- **Hi-fi**: an input selector, a knurled volume knob with a scale, domed
  buttons, a UV/0/IR pointer knob, slide, lever and rocker switches and a
  16/33/45 speed selector.
- **Theme**: recolors the whole console with the package's own controls:
  preset keys, knobs for the panel's hue, tint and shade and the accent's hue,
  a knob that points where the light comes from, and a depth fader.
- **Surfaces**: a recessed readout of every control's value, and the raised,
  inset and flat surface styles.

The app is built on `WidgetsApp` with no Material or Cupertino, since the
package needs neither.

```sh
flutter run -d chrome
```

## Previews

On the web, `#/preview/<id>` shows one component on its own instead of the
console, for example `#/preview/knob?theme=graphite`. The demo site's
component docs embed these. The ids are in
[`lib/previews/previews.dart`](lib/previews/previews.dart), and the query can
set `theme` (`studio`, `ivory`, `graphite`), `surface` and `accent` (hex
colors), `light` (degrees, `-90` is straight above) and `depth` (0 to 2).
