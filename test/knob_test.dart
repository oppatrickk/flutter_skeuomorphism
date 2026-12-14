import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skeuomorphism/skeuomorphism.dart';

import 'helpers.dart';

Future<HarnessState<double>> _pumpKnob(
  WidgetTester tester, {
  double initial = 0.5,
  int? divisions,
  FocusNode? focusNode,
  SkeuoKnobDragMode dragMode = SkeuoKnobDragMode.vertical,
  ValueChanged<double>? onChangeStart,
  ValueChanged<double>? onChangeEnd,
}) async {
  await tester.pumpWidget(
    host(
      Harness<double>(
        initial: initial,
        builder: (value, set) => SkeuoKnob(
          value: value,
          onChanged: set,
          divisions: divisions,
          focusNode: focusNode,
          dragMode: dragMode,
          onChangeStart: onChangeStart,
          onChangeEnd: onChangeEnd,
          semanticLabel: 'Volume',
        ),
      ),
    ),
  );
  return tester.state<HarnessState<double>>(find.byType(Harness<double>));
}

void main() {
  testWidgets('dragging up turns it up, and it stops at max', (tester) async {
    final state = await _pumpKnob(tester);
    await tester.drag(find.byType(SkeuoKnob), const Offset(0, -50));
    await tester.pumpAndSettle();
    expect(state.value, closeTo(0.75, 0.02));
    await tester.drag(find.byType(SkeuoKnob), const Offset(0, -400));
    await tester.pumpAndSettle();
    expect(state.value, 1);
  });

  testWidgets('divisions snap the value', (tester) async {
    final state = await _pumpKnob(tester, divisions: 4);
    await tester.drag(find.byType(SkeuoKnob), const Offset(0, 37));
    await tester.pumpAndSettle();
    expect(state.value, 0.25);
  });

  testWidgets('onChangeStart and onChangeEnd bracket a drag', (tester) async {
    final starts = <double>[];
    final ends = <double>[];
    final state = await _pumpKnob(
      tester,
      onChangeStart: starts.add,
      onChangeEnd: ends.add,
    );
    await tester.drag(find.byType(SkeuoKnob), const Offset(0, -40));
    await tester.pumpAndSettle();
    expect(starts, [0.5]);
    expect(ends, [state.value]);
  });

  testWidgets('arrow keys step, Home and End jump', (tester) async {
    final focus = FocusNode();
    addTearDown(focus.dispose);
    final state = await _pumpKnob(tester, focusNode: focus);
    focus.requestFocus();
    await tester.pump();

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    await tester.pump();
    expect(state.value, closeTo(0.55, 1e-9));
    await tester.sendKeyEvent(LogicalKeyboardKey.end);
    await tester.pump();
    expect(state.value, 1);
    await tester.sendKeyEvent(LogicalKeyboardKey.home);
    await tester.pump();
    expect(state.value, 0);
  });

  testWidgets('key presses before a rebuild each count', (tester) async {
    final focus = FocusNode();
    addTearDown(focus.dispose);
    final state = await _pumpKnob(tester, focusNode: focus, initial: 1);
    focus.requestFocus();
    await tester.pump();

    // No pump between presses: the parent hasn't rebuilt the knob yet.
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pump();
    expect(state.value, closeTo(0.85, 1e-9));
  });

  testWidgets('scrolling over it turns it', (tester) async {
    final state = await _pumpKnob(tester, divisions: 10);
    final center = tester.getCenter(find.byType(SkeuoKnob));
    final pointer = TestPointer(1, PointerDeviceKind.mouse);
    await tester.sendEventToBinding(pointer.hover(center));
    await tester.sendEventToBinding(pointer.scroll(const Offset(0, -100)));
    await tester.pump();
    expect(state.value, closeTo(0.6, 1e-9));
  });

  testWidgets('rotary drag follows the pointer around', (tester) async {
    final state = await _pumpKnob(
      tester,
      initial: 0,
      dragMode: SkeuoKnobDragMode.rotary,
    );
    final center = tester.getCenter(find.byType(SkeuoKnob));
    // From the 9 o'clock position clockwise to 12 o'clock: a quarter turn.
    final gesture = await tester.startGesture(center + const Offset(-30, 0));
    for (var i = 1; i <= 10; i++) {
      final a = math.pi + i * (math.pi / 2) / 10;
      await gesture.moveTo(center + Offset(math.cos(a), math.sin(a)) * 30);
    }
    await gesture.up();
    await tester.pumpAndSettle();
    // A quarter turn of a 270 degree knob is a third of its range.
    expect(state.value, closeTo(1 / 3, 0.05));
  });

  testWidgets('screen readers see a slider', (tester) async {
    final handle = tester.ensureSemantics();
    final state = await _pumpKnob(tester, divisions: 4);
    expect(
      tester.getSemantics(find.byType(SkeuoKnob)),
      matchesSemantics(
        label: 'Volume',
        value: '50%',
        increasedValue: '75%',
        decreasedValue: '25%',
        isSlider: true,
        hasEnabledState: true,
        isEnabled: true,
        hasIncreaseAction: true,
        hasDecreaseAction: true,
        isFocusable: true,
        hasFocusAction: true,
      ),
    );
    final node = tester.getSemantics(find.byType(SkeuoKnob));
    node.owner!.performAction(node.id, SemanticsAction.increase);
    await tester.pump();
    expect(state.value, 0.75);
    handle.dispose();
  });

  testWidgets('a null onChanged disables it', (tester) async {
    await tester.pumpWidget(host(const SkeuoKnob(value: 0.3, onChanged: null)));
    await tester.drag(find.byType(SkeuoKnob), const Offset(0, -80));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.byType(Opacity), findsOneWidget);
  });

  testWidgets('every style, indicator and a scale build', (tester) async {
    await tester.pumpWidget(
      host(
        Wrap(
          children: [
            for (final style in SkeuoKnobStyle.values)
              for (final indicator in SkeuoKnobIndicator.values)
                SkeuoKnob(
                  value: 0.3,
                  onChanged: (_) {},
                  style: style,
                  indicator: indicator,
                  size: 48,
                  scale: const SkeuoKnobScale(labels: [(0, 'min'), (1, 'max')]),
                ),
          ],
        ),
      ),
    );
    expect(tester.takeException(), isNull);
  });
}
