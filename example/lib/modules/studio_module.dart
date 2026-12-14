import 'package:flutter/widgets.dart';
import 'package:skeuomorphism/skeuomorphism.dart';

import '../console_state.dart';
import '../widgets/module.dart';

/// Knobs, latching buttons, a mono/stereo selector, a grille and a
/// transport row: a studio mixer strip.
class StudioModule extends StatelessWidget {
  const StudioModule({super.key, required this.state});

  final ConsoleState state;

  static const _red = Color(0xFFD12A2A);

  @override
  Widget build(BuildContext context) {
    return Module(
      title: 'Studio',
      child: ListenableBuilder(
        listenable: state,
        builder: (context, _) => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.end,
              spacing: 28,
              children: [
                Captioned(
                  'gain',
                  child: SkeuoKnob(
                    value: state.gain,
                    onChanged: (v) => state.update(() => state.gain = v),
                    indicator: SkeuoKnobIndicator.led,
                    color: const Color(0xFF3B3C3F),
                    semanticLabel: 'Gain',
                  ),
                ),
                Captioned(
                  'tone',
                  child: SkeuoKnob(
                    value: state.tone,
                    onChanged: (v) => state.update(() => state.tone = v),
                    semanticLabel: 'Tone',
                  ),
                ),
                Captioned(
                  '48 V',
                  child: SkeuoButton.toggle(
                    value: state.phantom,
                    onChanged: (v) => state.update(() => state.phantom = v),
                    led: SkeuoLedPosition.above,
                    semanticLabel: 'Phantom power',
                  ),
                ),
                Captioned(
                  'monitor',
                  child: SkeuoButton.toggle(
                    value: state.monitor,
                    onChanged: (v) => state.update(() => state.monitor = v),
                    led: SkeuoLedPosition.above,
                    semanticLabel: 'Monitor',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 28),
            Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              spacing: 28,
              children: [
                SkeuoKeyBank<String>(
                  keys: const [
                    SkeuoKey(
                      value: 'mono',
                      label: SkeuoLabel('mono'),
                      color: Color(0xFF6F7072),
                    ),
                    SkeuoKey(
                      value: 'stereo',
                      label: SkeuoLabel('stereo'),
                      color: Color(0xFF6F7072),
                    ),
                  ],
                  selected: {state.mode},
                  onSelectionChanged: (s) =>
                      state.update(() => state.mode = s.single),
                ),
                const SkeuoGrille(rings: 1, holeSize: 7, spacing: 3),
                SkeuoButton.toggle(
                  value: state.padA,
                  onChanged: (v) => state.update(() => state.padA = v),
                  shape: SkeuoButtonShape.stadium,
                  led: SkeuoLedPosition.above,
                  semanticLabel: 'Pad A',
                ),
                SkeuoButton.toggle(
                  value: state.padB,
                  onChanged: (v) => state.update(() => state.padB = v),
                  shape: SkeuoButtonShape.stadium,
                  led: SkeuoLedPosition.above,
                  semanticLabel: 'Pad B',
                ),
              ],
            ),
            const SizedBox(height: 28),
            SkeuoKeyBank<Transport>(
              keys: const [
                SkeuoKey(
                  value: Transport.pause,
                  label: SkeuoGlyph(SkeuoSymbol.pause, size: 9),
                  semanticLabel: 'Pause',
                ),
                SkeuoKey(
                  value: Transport.play,
                  label: SkeuoGlyph(SkeuoSymbol.play, size: 9),
                  semanticLabel: 'Play',
                ),
                SkeuoKey(
                  value: Transport.rewind,
                  label: SkeuoGlyph(SkeuoSymbol.rewind, size: 10),
                  semanticLabel: 'Rewind',
                ),
                SkeuoKey(
                  value: Transport.fastForward,
                  label: SkeuoGlyph(SkeuoSymbol.fastForward, size: 10),
                  semanticLabel: 'Fast forward',
                ),
                SkeuoKey(
                  value: Transport.stop,
                  label: SkeuoGlyph(SkeuoSymbol.stop, size: 8),
                  semanticLabel: 'Stop',
                ),
                SkeuoKey(
                  value: Transport.record,
                  color: _red,
                  label: SkeuoGlyph(SkeuoSymbol.record, size: 8, color: _red),
                  semanticLabel: 'Record',
                ),
              ],
              selected: state.transport,
              multiSelect: true,
              emptySelectionAllowed: true,
              showLed: false,
              onSelectionChanged: (next) => state.update(() {
                final added = next.difference(state.transport);
                if (added.contains(Transport.stop)) {
                  state.transport = {};
                } else if (added.isNotEmpty) {
                  // Record latches alongside play; the others replace.
                  final key = added.single;
                  state.transport = switch (key) {
                    Transport.record => {...next},
                    Transport.play => {
                      Transport.play,
                      if (next.contains(Transport.record)) Transport.record,
                    },
                    _ => {key},
                  };
                } else {
                  state.transport = next;
                }
              }),
            ),
          ],
        ),
      ),
    );
  }
}
