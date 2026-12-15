import 'package:flutter/widgets.dart';
import 'package:skeuomorphism/skeuomorphism.dart';

/// The package's design reference, built from its own widgets: knobs and
/// latching buttons, a mono/stereo bank, a grille, pill buttons and a
/// transport row with a red record key.
///
/// Laid out on an 800 x 600 panel after "Skeuomorphic Buttons" on Dribbble
/// (https://dribbble.com/shots/1479967-Skeuomorphic-Buttons), which the
/// package's look is based on.
class ShowcasePanel extends StatefulWidget {
  const ShowcasePanel({super.key});

  /// The panel's design size. Scale it to fit with a `FittedBox`.
  static const Size size = Size(800, 600);

  @override
  State<ShowcasePanel> createState() => _ShowcasePanelState();
}

class _ShowcasePanelState extends State<ShowcasePanel> {
  double gain = 0.5;
  double tone = 0.5;
  bool monitor = false;
  bool armed = true;
  bool solo = false;
  bool mute = true;
  String mode = 'mono';
  SkeuoSymbol? transport;

  static const Color _red = Color(0xFFD03030);
  static const double _knob = 128;
  static const Size _round = Size.square(128);
  static const Size _pill = Size(98, 144);
  static const Size _key = Size.square(92);
  static const double _glyph = 15;
  static const TextStyle _caption = TextStyle(fontSize: 15, letterSpacing: 0.3);

  /// Places [child], [width] wide, centered on [x] with its top at [top].
  static Widget _at(double x, double top, double width, Widget child) =>
      Positioned(left: x - width / 2, top: top, width: width, child: child);

  @override
  Widget build(BuildContext context) {
    final theme = SkeuoTheme.of(context);
    return SizedBox.fromSize(
      size: ShowcasePanel.size,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          _at(
            160,
            58,
            _knob,
            SkeuoKnob(
              value: gain,
              onChanged: (v) => setState(() => gain = v),
              size: _knob,
              color: theme.brightness == Brightness.light
                  ? const Color(0xFF4E4E4E)
                  : null,
              indicator: SkeuoKnobIndicator.led,
              semanticLabel: 'Gain',
            ),
          ),
          _at(
            317,
            58,
            _knob,
            SkeuoKnob(
              value: tone,
              onChanged: (v) => setState(() => tone = v),
              size: _knob,
              semanticLabel: 'Tone',
            ),
          ),
          _at(
            472,
            30,
            128,
            SkeuoButton.toggle(
              value: monitor,
              onChanged: (v) => setState(() => monitor = v),
              size: _round,
              led: SkeuoLedPosition.above,
              semanticLabel: 'Monitor',
            ),
          ),
          _at(
            628,
            30,
            128,
            SkeuoButton.toggle(
              value: armed,
              onChanged: (v) => setState(() => armed = v),
              size: _round,
              led: SkeuoLedPosition.above,
              semanticLabel: 'Arm',
            ),
          ),
          _at(
            203,
            259,
            199,
            SkeuoKeyBank<String>(
              keys: const [
                SkeuoKey(
                  value: 'mono',
                  label: SkeuoLabel('mono', style: _caption),
                ),
                SkeuoKey(
                  value: 'stereo',
                  label: SkeuoLabel('stereo', style: _caption),
                ),
              ],
              keySize: _key,
              gap: 5,
              color: theme.brightness == Brightness.light
                  ? const Color(0xFF5E5E5E)
                  : null,
              selected: {mode},
              onSelectionChanged: (s) => setState(() => mode = s.single),
            ),
          ),
          _at(
            370,
            288,
            60,
            const Center(child: SkeuoGrille(holeSize: 11, spacing: 5)),
          ),
          _at(
            472,
            215,
            98,
            SkeuoButton.toggle(
              value: solo,
              onChanged: (v) => setState(() => solo = v),
              shape: SkeuoButtonShape.stadium,
              size: _pill,
              led: SkeuoLedPosition.above,
              semanticLabel: 'Solo',
            ),
          ),
          _at(
            628,
            215,
            98,
            SkeuoButton.toggle(
              value: mute,
              onChanged: (v) => setState(() => mute = v),
              shape: SkeuoButtonShape.stadium,
              size: _pill,
              led: SkeuoLedPosition.above,
              semanticLabel: 'Mute',
            ),
          ),
          _at(
            399,
            437,
            587,
            SkeuoKeyBank<SkeuoSymbol>(
              keys: const [
                SkeuoKey(
                  value: SkeuoSymbol.pause,
                  label: SkeuoGlyph(SkeuoSymbol.pause, size: _glyph),
                ),
                SkeuoKey(
                  value: SkeuoSymbol.play,
                  label: SkeuoGlyph(SkeuoSymbol.play, size: _glyph),
                ),
                SkeuoKey(
                  value: SkeuoSymbol.rewind,
                  label: SkeuoGlyph(SkeuoSymbol.rewind, size: _glyph),
                ),
                SkeuoKey(
                  value: SkeuoSymbol.fastForward,
                  label: SkeuoGlyph(SkeuoSymbol.fastForward, size: _glyph),
                ),
                SkeuoKey(
                  value: SkeuoSymbol.stop,
                  label: SkeuoGlyph(SkeuoSymbol.stop, size: _glyph),
                ),
                SkeuoKey(
                  value: SkeuoSymbol.record,
                  color: _red,
                  label: SkeuoGlyph(
                    SkeuoSymbol.record,
                    size: _glyph,
                    color: _red,
                  ),
                ),
              ],
              keySize: _key,
              gap: 5,
              onPressed: (key) => setState(() => transport = key),
            ),
          ),
        ],
      ),
    );
  }
}
