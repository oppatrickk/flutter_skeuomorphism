# Changelog

## 0.0.2 — Closer to the hardware

The controls now match the design reference much more closely, and every
movement is smoother and more mechanical. Nothing in the API was removed or
renamed, but most controls look different: update your golden images.

- **Look:**
  - Buttons and smooth knobs sit in a collar ring around a darker cap
    wall, with a lit crest.
  - Concave caps shade much more strongly, from dark under the near rim to
    bright at the far wall.
  - Raised parts cast a long, soft shadow sized to the part. When a button
    goes in, its shadow disappears and the collar's lower lip catches the
    light.
- **Key banks:** larger dishes and LEDs, and housing padding that follows
  `gap`.
- **LEDs:** an LED is now a flat, saturated lamp sitting in a hole, and an
  unlit one is a matte dark dot.
- **Grille:** the seven-hole grille is laid out in rows of 2, 3 and 2.
- **Theme:**
  - On light panels, caps are now a shade darker than the panel, and
    housings are darker.
  - The `studio` panel is `#AFAFAD`, and the default accent is a brighter
    mint, `#0EF4D4`.
  - LEDs above buttons and the knob indicators scale with the control's
    size.
- **Motion:**
  - Caps snap down and spring back up just past rest.
  - A latched `SkeuoButton.toggle` stays most of the way in.
  - Switches snap over center and bounce off their stop.
  - Knobs and faders glide over key, wheel and semantic steps and click from
    detent to detent, while still following a free drag exactly.
  - LEDs light quickly and fade out more slowly, and `AnimatedSkeuoTheme`
    eases with `easeInOutCubic`.
  - Everything is timed from `SkeuoThemeData.pressDuration`, now 70 ms by
    default. `Duration.zero` makes controls jump.
- **Haptics:** a latching toggle gives a second click as its latch catches
  or lets go.
- **Example:** the playground opens with a rebuild of the design reference,
  [“Skeuomorphic Buttons”](https://dribbble.com/shots/1479967-Skeuomorphic-Buttons)
  on Dribbble.
- **Docs:** the README links the live demo and shows screenshots, which
  pub.dev also lists.

## 0.0.1 — First preview

An early release to try the widgets out. The API may still change before
1.0.

- **Controls:** `SkeuoKnob` (smooth, knurled and pointer styles; line, LED
  and dot indicators; detents; tick and label scales; vertical or rotary
  drag), `SkeuoButton` and `SkeuoButton.toggle` (circle, stadium and square;
  concave, convex and flat caps; LED above or in the cap), `SkeuoKeyBank`
  (single select, multi select or momentary), `SkeuoSwitch` (rocker, lever
  and slide, vertical or horizontal) and `SkeuoFader` (smooth or detented,
  with tick labels).
- **Panel parts:** `SkeuoPanel`, `SkeuoSurface` (raised, inset and flat,
  around any child), `SkeuoLed`, `SkeuoGrille`, `SkeuoLabel` and
  `SkeuoGlyph`.
- **Theme:** `SkeuoThemeData` with `fromSeed`, the `studio`, `ivory` and
  `graphite` presets, `copyWith` and `lerp`; `SkeuoTheme` and
  `AnimatedSkeuoTheme`. One `lightAngle` and `depth` drive every highlight
  and shadow.
- **Input and accessibility:** every control is focusable and keyboard
  operable, shows a focus ring, gives haptic feedback, and reports itself to
  screen readers as a button, toggle or slider. Knobs and faders also take
  the mouse wheel.
- **No design library:** `lib/` imports only `package:flutter/widgets.dart`
  and the layers below it, enforced by a test, so the package works with the
  SDK's Material, the standalone `material_ui` / `cupertino_ui` packages, or
  neither.
- Example console app (built on `WidgetsApp`), widget tests and golden
  tests.
