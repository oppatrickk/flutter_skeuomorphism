import 'package:flutter/widgets.dart';
import 'package:skeuomorphism/skeuomorphism.dart';

import '../console_state.dart';
import '../widgets/module.dart';

/// An input selector, a knurled volume knob, domed buttons, a pointer knob
/// with a scale, switches and a detented speed selector: a hi-fi amplifier.
class HifiModule extends StatelessWidget {
  const HifiModule({super.key, required this.state});

  final ConsoleState state;

  static const _red = Color(0xFFE2462B);
  static const _green = Color(0xFF465F3F);

  @override
  Widget build(BuildContext context) {
    final theme = SkeuoTheme.of(context);
    return Module(
      title: 'Hi-fi',
      child: ListenableBuilder(
        listenable: state,
        builder: (context, _) => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              spacing: 32,
              children: [
                SkeuoKeyBank<String>(
                  keys: const [
                    SkeuoKey(value: 'phono', label: SkeuoLabel('phono')),
                    SkeuoKey(value: 'tuner', label: SkeuoLabel('tuner')),
                    SkeuoKey(value: 'tape', label: SkeuoLabel('tape')),
                    SkeuoKey(value: 'aux', label: SkeuoLabel('aux')),
                  ],
                  keySize: const Size(50, 50),
                  selected: {state.input},
                  onSelectionChanged: (s) =>
                      state.update(() => state.input = s.single),
                ),
                SkeuoKnob(
                  value: state.volume,
                  onChanged: (v) => state.update(() => state.volume = v),
                  style: SkeuoKnobStyle.knurled,
                  indicator: SkeuoKnobIndicator.dot,
                  size: 84,
                  scale: const SkeuoKnobScale(ticks: 21, extent: 12),
                  semanticLabel: 'Volume',
                ),
              ],
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              spacing: 22,
              children: [
                SkeuoButton.toggle(
                  value: state.loudness,
                  onChanged: (v) => state.update(() => state.loudness = v),
                  cap: SkeuoCap.convex,
                  color: _green,
                  size: const Size.square(52),
                  semanticLabel: 'Loudness',
                ),
                SkeuoButton.toggle(
                  value: state.mute,
                  onChanged: (v) => state.update(() => state.mute = v),
                  cap: SkeuoCap.convex,
                  size: const Size.square(52),
                  semanticLabel: 'Mute',
                ),
                SkeuoButton.toggle(
                  value: state.scan,
                  onChanged: (v) => state.update(() => state.scan = v),
                  cap: SkeuoCap.convex,
                  size: const Size.square(52),
                  semanticLabel: 'Scan',
                ),
                const SizedBox(width: 6),
                SkeuoKnob(
                  value: state.filter,
                  min: -1,
                  max: 1,
                  divisions: 2,
                  sweepAngle: 1.4,
                  onChanged: (v) => state.update(() => state.filter = v),
                  style: SkeuoKnobStyle.pointer,
                  indicatorColor: _red,
                  size: 68,
                  scale: const SkeuoKnobScale(
                    ticks: 0,
                    labels: [(-1, 'UV'), (0, '0'), (1, 'IR')],
                    color: _red,
                    extent: 20,
                  ),
                  semanticLabel: 'Filter',
                  semanticFormatterCallback: (v) => switch (v) {
                    < 0 => 'UV',
                    > 0 => 'IR',
                    _ => 'off',
                  },
                ),
              ],
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.end,
              spacing: 30,
              children: [
                SkeuoSwitch(
                  value: state.slide,
                  onChanged: (v) => state.update(() => state.slide = v),
                  style: SkeuoSwitchStyle.slide,
                  onLabel: '1',
                  offLabel: '0',
                  semanticLabel: 'Filter bypass',
                ),
                SkeuoSwitch(
                  value: state.lever,
                  onChanged: (v) => state.update(() => state.lever = v),
                  style: SkeuoSwitchStyle.lever,
                  onLabel: '1',
                  offLabel: '0',
                  semanticLabel: 'Speakers',
                ),
                SkeuoButton.toggle(
                  value: state.rec,
                  onChanged: (v) => state.update(() => state.rec = v),
                  cap: SkeuoCap.convex,
                  color: _red,
                  bezel: false,
                  size: const Size.square(44),
                  led: SkeuoLedPosition.above,
                  accentColor: theme.accent,
                  semanticLabel: 'Record',
                ),
                SkeuoSwitch(
                  value: state.rocker,
                  onChanged: (v) => state.update(() => state.rocker = v),
                  color: _red,
                  showLed: true,
                  semanticLabel: 'Power',
                ),
                SkeuoFader(
                  value: state.speed,
                  max: 2,
                  divisions: 2,
                  onChanged: (v) => state.update(() => state.speed = v),
                  length: 84,
                  capSize: const Size(26, 14),
                  labels: const [(0, '16'), (1, '33'), (2, '45')],
                  semanticLabel: 'Speed',
                  semanticFormatterCallback: (v) =>
                      '${const ['16', '33', '45'][v.round()]} rpm',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
