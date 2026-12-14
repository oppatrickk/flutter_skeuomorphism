// Golden images of every control in each preset.
//
// Pixels differ slightly between platforms and Flutter versions; these are
// generated on Windows with the Flutter version in .fvmrc. Regenerate with
//   flutter test --tags golden --update-goldens
// and skip them elsewhere with --exclude-tags golden.
@Tags(['golden'])
library;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skeuomorphism/skeuomorphism.dart';

Widget _sheet(SkeuoThemeData theme, {required bool on}) {
  return WidgetsApp(
    color: const Color(0xFF000000),
    debugShowCheckedModeBanner: false,
    builder: (context, _) => SkeuoTheme(
      data: theme,
      child: SkeuoPanel(
        padding: const EdgeInsets.all(24),
        child: Wrap(
          spacing: 24,
          runSpacing: 24,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            SkeuoKnob(
              value: on ? 0.8 : 0.2,
              onChanged: (_) {},
              indicator: SkeuoKnobIndicator.led,
              color: const Color(0xFF3B3C3F),
            ),
            SkeuoKnob(value: on ? 0.8 : 0.2, onChanged: (_) {}),
            SkeuoKnob(
              value: on ? 0.8 : 0.2,
              onChanged: (_) {},
              style: SkeuoKnobStyle.knurled,
              indicator: SkeuoKnobIndicator.dot,
              scale: const SkeuoKnobScale(ticks: 11, extent: 12),
            ),
            SkeuoKnob(
              value: on ? 1 : -1,
              min: -1,
              max: 1,
              divisions: 2,
              sweepAngle: 1.4,
              onChanged: (_) {},
              style: SkeuoKnobStyle.pointer,
              scale: const SkeuoKnobScale(
                ticks: 0,
                labels: [(-1, 'A'), (0, 'B'), (1, 'C')],
              ),
            ),
            SkeuoButton.toggle(
              value: on,
              onChanged: (_) {},
              led: SkeuoLedPosition.above,
            ),
            SkeuoButton.toggle(
              value: on,
              onChanged: (_) {},
              shape: SkeuoButtonShape.stadium,
              cap: SkeuoCap.convex,
              led: SkeuoLedPosition.center,
            ),
            SkeuoButton.toggle(
              value: on,
              onChanged: (_) {},
              shape: SkeuoButtonShape.square,
              cap: SkeuoCap.flat,
              bezel: false,
              color: const Color(0xFFE2462B),
            ),
            SkeuoKeyBank<int>(
              keys: const [
                SkeuoKey(value: 0),
                SkeuoKey(value: 1),
                SkeuoKey(value: 2, color: Color(0xFFD12A2A)),
              ],
              selected: {on ? 1 : 0},
              onSelectionChanged: (_) {},
            ),
            for (final style in SkeuoSwitchStyle.values)
              SkeuoSwitch(
                value: on,
                onChanged: (_) {},
                style: style,
                showLed: true,
              ),
            SkeuoSwitch(
              value: on,
              onChanged: (_) {},
              style: SkeuoSwitchStyle.lever,
              axis: Axis.horizontal,
            ),
            SkeuoFader(value: on ? 0.9 : 0.1, onChanged: (_) {}, length: 120),
            SkeuoFader(
              value: on ? 0.9 : 0.1,
              onChanged: (_) {},
              axis: Axis.horizontal,
              length: 120,
            ),
            SkeuoLed(on: on),
            const SkeuoGrille(rings: 2),
            const SkeuoGrille.grid(rows: 3, columns: 5),
            const SkeuoSurface.raised(width: 60, height: 40),
            const SkeuoSurface.inset(width: 60, height: 40),
            const SkeuoSurface.flat(width: 60, height: 40),
            const SkeuoGlyph(SkeuoSymbol.play, size: 16),
            const SkeuoGlyph(SkeuoSymbol.record, size: 16),
            const SkeuoGlyph(SkeuoSymbol.power, size: 16),
          ],
        ),
      ),
    ),
  );
}

void main() {
  final presets = {
    'studio': SkeuoThemeData.studio(),
    'ivory': SkeuoThemeData.ivory(),
    'graphite': SkeuoThemeData.graphite(),
  };
  for (final MapEntry(key: name, value: theme) in presets.entries) {
    for (final on in [false, true]) {
      final state = on ? 'on' : 'off';
      testWidgets('$name, $state', (tester) async {
        tester.view.physicalSize = const Size(900, 560);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(_sheet(theme, on: on));
        await tester.pumpAndSettle();
        await expectLater(
          find.byType(SkeuoPanel),
          matchesGoldenFile('goldens/${name}_$state.png'),
        );
      });
    }
  }
}
