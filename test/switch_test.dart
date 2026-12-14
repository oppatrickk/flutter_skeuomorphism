import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skeuomorphism/skeuomorphism.dart';

import 'helpers.dart';

Future<HarnessState<bool>> _pumpSwitch(
  WidgetTester tester, {
  bool initial = false,
  SkeuoSwitchStyle style = SkeuoSwitchStyle.rocker,
  Axis axis = Axis.vertical,
  FocusNode? focusNode,
}) async {
  await tester.pumpWidget(
    host(
      Harness<bool>(
        initial: initial,
        builder: (value, set) => SkeuoSwitch(
          value: value,
          onChanged: set,
          style: style,
          axis: axis,
          focusNode: focusNode,
          onLabel: '1',
          offLabel: '0',
          showLed: true,
          semanticLabel: 'Power',
        ),
      ),
    ),
  );
  return tester.state<HarnessState<bool>>(find.byType(Harness<bool>));
}

Finder get _body => find.bySemanticsLabel('Power');

void main() {
  for (final style in SkeuoSwitchStyle.values) {
    testWidgets('a ${style.name} switch flips when tapped', (tester) async {
      final handle = tester.ensureSemantics();
      final state = await _pumpSwitch(tester, style: style);
      await tester.tap(_body);
      await tester.pumpAndSettle();
      expect(state.value, isTrue);
      await tester.tap(_body);
      await tester.pumpAndSettle();
      expect(state.value, isFalse);
      handle.dispose();
    });
  }

  testWidgets('dragging toward the on end turns it on', (tester) async {
    final handle = tester.ensureSemantics();
    final state = await _pumpSwitch(tester, style: SkeuoSwitchStyle.slide);
    await tester.drag(_body, const Offset(0, -40));
    await tester.pumpAndSettle();
    expect(state.value, isTrue);
    await tester.drag(_body, const Offset(0, 40));
    await tester.pumpAndSettle();
    expect(state.value, isFalse);
    handle.dispose();
  });

  testWidgets('a horizontal switch turns on to the right', (tester) async {
    final handle = tester.ensureSemantics();
    final state = await _pumpSwitch(
      tester,
      style: SkeuoSwitchStyle.lever,
      axis: Axis.horizontal,
    );
    await tester.drag(_body, const Offset(40, 0));
    await tester.pumpAndSettle();
    expect(state.value, isTrue);
    handle.dispose();
  });

  testWidgets('Space flips a focused switch', (tester) async {
    final focus = FocusNode();
    addTearDown(focus.dispose);
    final state = await _pumpSwitch(tester, focusNode: focus);
    focus.requestFocus();
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    await tester.pumpAndSettle();
    expect(state.value, isTrue);
  });

  testWidgets('screen readers see a toggle', (tester) async {
    final handle = tester.ensureSemantics();
    await _pumpSwitch(tester, initial: true);
    expect(
      tester.getSemantics(_body),
      matchesSemantics(
        label: 'Power',
        hasToggledState: true,
        isToggled: true,
        hasEnabledState: true,
        isEnabled: true,
        hasTapAction: true,
        isFocusable: true,
        hasFocusAction: true,
      ),
    );
    handle.dispose();
  });
}
