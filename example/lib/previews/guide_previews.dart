import 'package:flutter/widgets.dart';
import 'package:skeuomorphism/skeuomorphism.dart';

import '../widgets/module.dart';

/// The README's quick start `MixerStrip`, without its `SkeuoTheme` and
/// `SkeuoPanel`: the preview's own stand in for them.
class QuickStartPreview extends StatefulWidget {
  const QuickStartPreview({super.key});

  @override
  State<QuickStartPreview> createState() => _QuickStartPreviewState();
}

class _QuickStartPreviewState extends State<QuickStartPreview> {
  double gain = 0.6;
  bool solo = false;
  bool power = true;

  @override
  Widget build(BuildContext context) {
    return FittedBox(
      fit: BoxFit.scaleDown,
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
    );
  }
}

/// A small console of every kind of control, for recoloring.
class ThemingPreview extends StatefulWidget {
  const ThemingPreview({super.key});

  @override
  State<ThemingPreview> createState() => _ThemingPreviewState();
}

class _ThemingPreviewState extends State<ThemingPreview> {
  String mode = 'stereo';
  double volume = 0.55;
  double tone = 0.4;
  double level = 0.7;
  bool monitor = true;
  bool power = true;
  bool lever = true;

  @override
  Widget build(BuildContext context) {
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Module(
        title: 'Console',
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 28,
              children: [
                SkeuoKeyBank<String>(
                  keys: const [
                    SkeuoKey(value: 'mono', label: SkeuoLabel('mono')),
                    SkeuoKey(value: 'stereo', label: SkeuoLabel('stereo')),
                  ],
                  keySize: const Size(50, 50),
                  selected: {mode},
                  onSelectionChanged: (s) => setState(() => mode = s.single),
                ),
                SkeuoKnob(
                  value: volume,
                  onChanged: (v) => setState(() => volume = v),
                  style: SkeuoKnobStyle.knurled,
                  indicator: SkeuoKnobIndicator.dot,
                  scale: const SkeuoKnobScale(ticks: 21, extent: 12),
                  semanticLabel: 'Volume',
                ),
                SkeuoKnob(
                  value: tone,
                  onChanged: (v) => setState(() => tone = v),
                  indicator: SkeuoKnobIndicator.led,
                  size: 56,
                  semanticLabel: 'Tone',
                ),
                const SkeuoGrille(rings: 2),
              ],
            ),
            const SizedBox(height: 26),
            Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.end,
              spacing: 28,
              children: [
                SkeuoButton.toggle(
                  value: monitor,
                  onChanged: (v) => setState(() => monitor = v),
                  shape: SkeuoButtonShape.stadium,
                  led: SkeuoLedPosition.above,
                  semanticLabel: 'Monitor',
                ),
                SkeuoSwitch(
                  value: power,
                  onChanged: (v) => setState(() => power = v),
                  showLed: true,
                  semanticLabel: 'Power',
                ),
                SkeuoSwitch(
                  value: lever,
                  onChanged: (v) => setState(() => lever = v),
                  style: SkeuoSwitchStyle.lever,
                  onLabel: '1',
                  offLabel: '0',
                  semanticLabel: 'Output',
                ),
                SkeuoFader(
                  value: level,
                  onChanged: (v) => setState(() => level = v),
                  length: 120,
                  semanticLabel: 'Level',
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 12,
                  children: [
                    for (final on in [true, power, monitor, false])
                      SkeuoLed(on: on, size: 9),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
