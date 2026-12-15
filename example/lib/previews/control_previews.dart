import 'package:flutter/widgets.dart';
import 'package:skeuomorphism/skeuomorphism.dart';

import '../widgets/module.dart';
import 'previews.dart';

const Color _red = Color(0xFFE2462B);

/// Knob styles, indicators, a scale, detents and rotary dragging.
class KnobPreview extends StatefulWidget {
  const KnobPreview({super.key});

  @override
  State<KnobPreview> createState() => _KnobPreviewState();
}

class _KnobPreviewState extends State<KnobPreview> {
  double line = 0.62;
  double led = 0.35;
  double knurled = 0.5;
  double filter = 0;
  double rotary = 0.8;

  @override
  Widget build(BuildContext context) {
    return SpecimenRow(
      children: [
        Captioned(
          'line · ${percent(line)}',
          child: SkeuoKnob(
            value: line,
            onChanged: (v) => setState(() => line = v),
            semanticLabel: 'Line knob',
          ),
        ),
        Captioned(
          'led · ${percent(led)}',
          child: SkeuoKnob(
            value: led,
            onChanged: (v) => setState(() => led = v),
            indicator: SkeuoKnobIndicator.led,
            semanticLabel: 'LED knob',
          ),
        ),
        Captioned(
          'knurled · ${(knurled * 10).round()}',
          child: SkeuoKnob(
            value: knurled,
            onChanged: (v) => setState(() => knurled = v),
            style: SkeuoKnobStyle.knurled,
            indicator: SkeuoKnobIndicator.dot,
            divisions: 10,
            scale: const SkeuoKnobScale(ticks: 11, extent: 14),
            semanticLabel: 'Knurled knob',
          ),
        ),
        Captioned(
          'pointer · detents',
          child: SkeuoKnob(
            value: filter,
            min: -1,
            max: 1,
            divisions: 2,
            sweepAngle: 1.4,
            onChanged: (v) => setState(() => filter = v),
            style: SkeuoKnobStyle.pointer,
            indicatorColor: _red,
            size: 64,
            scale: const SkeuoKnobScale(
              ticks: 0,
              labels: [(-1, 'UV'), (0, '0'), (1, 'IR')],
              extent: 20,
            ),
            semanticLabel: 'Filter',
          ),
        ),
        Captioned(
          'rotary drag',
          child: SkeuoKnob(
            value: rotary,
            onChanged: (v) => setState(() => rotary = v),
            style: SkeuoKnobStyle.knurled,
            dragMode: SkeuoKnobDragMode.rotary,
            semanticLabel: 'Rotary knob',
          ),
        ),
      ],
    );
  }
}

/// Momentary and latching buttons in every shape, cap and LED position.
class ButtonPreview extends StatefulWidget {
  const ButtonPreview({super.key});

  @override
  State<ButtonPreview> createState() => _ButtonPreviewState();
}

class _ButtonPreviewState extends State<ButtonPreview> {
  int presses = 0;
  bool armed = true;
  bool square = false;
  bool record = false;

  @override
  Widget build(BuildContext context) {
    return SpecimenRow(
      spacing: 32,
      children: [
        Captioned(
          'momentary · $presses',
          child: SkeuoButton(
            onPressed: () => setState(() => presses++),
            semanticLabel: 'Play',
            child: const SkeuoGlyph(SkeuoSymbol.play, size: 14),
          ),
        ),
        Captioned(
          'toggle · LED above',
          child: SkeuoButton.toggle(
            value: armed,
            onChanged: (v) => setState(() => armed = v),
            shape: SkeuoButtonShape.stadium,
            led: SkeuoLedPosition.above,
            semanticLabel: 'Arm',
          ),
        ),
        Captioned(
          'square · LED center',
          child: SkeuoButton.toggle(
            value: square,
            onChanged: (v) => setState(() => square = v),
            shape: SkeuoButtonShape.square,
            cap: SkeuoCap.convex,
            led: SkeuoLedPosition.center,
            semanticLabel: 'Square',
          ),
        ),
        Captioned(
          'domed · no bezel',
          child: SkeuoButton.toggle(
            value: record,
            onChanged: (v) => setState(() => record = v),
            cap: SkeuoCap.convex,
            color: _red,
            bezel: false,
            size: const Size.square(48),
            led: SkeuoLedPosition.above,
            semanticLabel: 'Record',
          ),
        ),
        Captioned(
          'flat cap',
          child: SkeuoButton(
            onPressed: () => setState(() => presses++),
            shape: SkeuoButtonShape.stadium,
            cap: SkeuoCap.flat,
            size: const Size(96, 38),
            child: const Text(
              'PRESS',
              style: TextStyle(fontSize: 11, letterSpacing: 1.2),
            ),
          ),
        ),
        const Captioned(
          'disabled',
          child: SkeuoButton(
            onPressed: null,
            semanticLabel: 'Stop',
            child: SkeuoGlyph(SkeuoSymbol.stop, size: 12),
          ),
        ),
      ],
    );
  }
}

/// A radio row, a multi-select row and a momentary transport row.
class KeyBankPreview extends StatefulWidget {
  const KeyBankPreview({super.key});

  @override
  State<KeyBankPreview> createState() => _KeyBankPreviewState();
}

class _KeyBankPreviewState extends State<KeyBankPreview> {
  String mode = 'stereo';
  Set<String> bands = {'lo', 'hi'};
  String? pressed;

  @override
  Widget build(BuildContext context) {
    return SpecimenRow(
      spacing: 44,
      children: [
        Captioned(
          'one at a time',
          child: SkeuoKeyBank<String>(
            keys: const [
              SkeuoKey(value: 'mono', label: SkeuoLabel('mono')),
              SkeuoKey(value: 'stereo', label: SkeuoLabel('stereo')),
            ],
            selected: {mode},
            onSelectionChanged: (s) => setState(() => mode = s.single),
          ),
        ),
        Captioned(
          'multiSelect',
          child: SkeuoKeyBank<String>(
            keys: const [
              SkeuoKey(value: 'lo', label: SkeuoLabel('lo')),
              SkeuoKey(value: 'mid', label: SkeuoLabel('mid')),
              SkeuoKey(value: 'hi', label: SkeuoLabel('hi')),
            ],
            selected: bands,
            multiSelect: true,
            emptySelectionAllowed: true,
            onSelectionChanged: (s) => setState(() => bands = s),
          ),
        ),
        Captioned(
          pressed == null ? 'momentary' : 'pressed $pressed',
          child: SkeuoKeyBank<SkeuoSymbol>(
            keys: const [
              SkeuoKey(
                value: SkeuoSymbol.rewind,
                label: SkeuoGlyph(SkeuoSymbol.rewind),
              ),
              SkeuoKey(
                value: SkeuoSymbol.play,
                label: SkeuoGlyph(SkeuoSymbol.play),
              ),
              SkeuoKey(
                value: SkeuoSymbol.stop,
                label: SkeuoGlyph(SkeuoSymbol.stop),
              ),
              SkeuoKey(
                value: SkeuoSymbol.fastForward,
                label: SkeuoGlyph(SkeuoSymbol.fastForward),
              ),
              SkeuoKey(
                value: SkeuoSymbol.record,
                color: _red,
                label: SkeuoGlyph(SkeuoSymbol.record, color: _red),
              ),
            ],
            keySize: const Size(48, 48),
            onPressed: (key) => setState(() => pressed = key.name),
          ),
        ),
      ],
    );
  }
}

/// Rocker, lever and slide switches, vertical and horizontal.
class SwitchPreview extends StatefulWidget {
  const SwitchPreview({super.key});

  @override
  State<SwitchPreview> createState() => _SwitchPreviewState();
}

class _SwitchPreviewState extends State<SwitchPreview> {
  bool rocker = true;
  bool lever = false;
  bool slide = true;
  bool horizontal = false;
  bool red = true;

  static String _state(bool on) => on ? 'on' : 'off';

  @override
  Widget build(BuildContext context) {
    return SpecimenRow(
      spacing: 40,
      children: [
        Captioned(
          'rocker · ${_state(rocker)}',
          child: SkeuoSwitch(
            value: rocker,
            onChanged: (v) => setState(() => rocker = v),
            showLed: true,
            semanticLabel: 'Rocker',
          ),
        ),
        Captioned(
          'lever · ${_state(lever)}',
          child: SkeuoSwitch(
            value: lever,
            onChanged: (v) => setState(() => lever = v),
            style: SkeuoSwitchStyle.lever,
            onLabel: '1',
            offLabel: '0',
            semanticLabel: 'Lever',
          ),
        ),
        Captioned(
          'slide · ${_state(slide)}',
          child: SkeuoSwitch(
            value: slide,
            onChanged: (v) => setState(() => slide = v),
            style: SkeuoSwitchStyle.slide,
            onLabel: 'ON',
            offLabel: 'OFF',
            semanticLabel: 'Slide',
          ),
        ),
        Captioned(
          'horizontal · ${_state(horizontal)}',
          child: SkeuoSwitch(
            value: horizontal,
            onChanged: (v) => setState(() => horizontal = v),
            style: SkeuoSwitchStyle.slide,
            axis: Axis.horizontal,
            semanticLabel: 'Horizontal slide',
          ),
        ),
        Captioned(
          'color',
          child: SkeuoSwitch(
            value: red,
            onChanged: (v) => setState(() => red = v),
            color: _red,
            axis: Axis.horizontal,
            semanticLabel: 'Red rocker',
          ),
        ),
      ],
    );
  }
}

/// A level fader with labels, a horizontal fader and a detented selector.
class FaderPreview extends StatefulWidget {
  const FaderPreview({super.key});

  @override
  State<FaderPreview> createState() => _FaderPreviewState();
}

class _FaderPreviewState extends State<FaderPreview> {
  double level = 0.75;
  double pan = 0.5;
  double speed = 1;

  static const _speeds = ['16', '33', '45'];

  @override
  Widget build(BuildContext context) {
    return SpecimenRow(
      spacing: 48,
      children: [
        Captioned(
          'level · ${percent(level)}',
          child: SkeuoFader(
            value: level,
            onChanged: (v) => setState(() => level = v),
            labels: const [(0, '-40'), (0.75, '0'), (1, '+6')],
            semanticLabel: 'Level',
          ),
        ),
        Captioned(
          'horizontal · ${percent(pan)}',
          child: SkeuoFader(
            value: pan,
            onChanged: (v) => setState(() => pan = v),
            axis: Axis.horizontal,
            length: 180,
            ticks: 9,
            semanticLabel: 'Pan',
          ),
        ),
        Captioned(
          'detents · ${_speeds[speed.round()]} rpm',
          child: SkeuoFader(
            value: speed,
            max: 2,
            divisions: 2,
            onChanged: (v) => setState(() => speed = v),
            length: 96,
            capSize: const Size(26, 14),
            labels: const [(0, '16'), (1, '33'), (2, '45')],
            semanticLabel: 'Speed',
            semanticFormatterCallback: (v) => '${_speeds[v.round()]} rpm',
          ),
        ),
      ],
    );
  }
}
