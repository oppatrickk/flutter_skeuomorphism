# Changelog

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
