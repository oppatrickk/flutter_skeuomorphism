import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skeuomorphism/skeuomorphism.dart';

import 'helpers.dart';

Future<HarnessState<double>> _pumpFader(
  WidgetTester tester, {
  double initial = 0.5,
  Axis axis = Axis.vertical,
  double max = 1,
  int? divisions,
  List<(double, String)> labels = const [],
}) async {
  await tester.pumpWidget(
    host(
      Harness<double>(
        initial: initial,
        builder: (value, set) => SkeuoFader(
          value: value,
          onChanged: set,
          axis: axis,
          max: max,
          divisions: divisions,
          labels: labels,
          length: 222,
          semanticLabel: 'Level',
        ),
      ),
    ),
  );
  return tester.state<HarnessState<double>>(find.byType(Harness<double>));
}

void main() {
  testWidgets('dragging the cap up raises it', (tester) async {
    final state = await _pumpFader(tester);
    // The cap is 22 high, so a 222 long fader travels 200.
    final cap = tester.getCenter(find.byType(SkeuoFader));
    await tester.dragFrom(cap, const Offset(0, -50));
    await tester.pumpAndSettle();
    expect(state.value, closeTo(0.75, 0.03));
  });

  testWidgets('tapping the track jumps there', (tester) async {
    final state = await _pumpFader(tester);
    final rect = tester.getRect(find.byType(SkeuoFader));
    // 11 + 0.9 * 200 from the bottom: the cap center at 90%.
    await tester.tapAt(Offset(rect.center.dx, rect.bottom - 11 - 180));
    await tester.pumpAndSettle();
    expect(state.value, closeTo(0.9, 0.01));
  });

  testWidgets('a horizontal fader runs left to right', (tester) async {
    final state = await _pumpFader(tester, axis: Axis.horizontal);
    final cap = tester.getCenter(find.byType(SkeuoFader));
    await tester.dragFrom(cap, const Offset(60, 0));
    await tester.pumpAndSettle();
    expect(state.value, closeTo(0.8, 0.03));
  });

  testWidgets('with divisions and labels it is a detented selector', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    final state = await _pumpFader(
      tester,
      initial: 1,
      max: 2,
      divisions: 2,
      labels: const [(0, '16'), (1, '33'), (2, '45')],
    );
    expect(find.text('33'), findsNothing, reason: 'labels are painted');
    final cap = tester.getCenter(find.byType(SkeuoFader));
    await tester.dragFrom(cap, const Offset(0, -70));
    await tester.pumpAndSettle();
    expect(state.value, 2);
    expect(
      tester.getSemantics(find.byType(SkeuoFader)),
      matchesSemantics(
        label: 'Level',
        value: '100%',
        increasedValue: '100%',
        decreasedValue: '50%',
        isSlider: true,
        hasEnabledState: true,
        isEnabled: true,
        hasDecreaseAction: true,
        isFocusable: true,
        hasFocusAction: true,
      ),
    );
    handle.dispose();
  });
}
