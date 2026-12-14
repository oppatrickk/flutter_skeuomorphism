import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skeuomorphism/skeuomorphism.dart';

import 'helpers.dart';

void main() {
  testWidgets('a momentary button calls onPressed', (tester) async {
    var presses = 0;
    await tester.pumpWidget(host(SkeuoButton(onPressed: () => presses++)));
    await tester.tap(find.byType(SkeuoButton));
    await tester.pumpAndSettle();
    expect(presses, 1);
  });

  testWidgets('a toggle button reports the flipped value', (tester) async {
    await tester.pumpWidget(
      host(
        Harness<bool>(
          initial: false,
          builder: (value, set) =>
              SkeuoButton.toggle(value: value, onChanged: set),
        ),
      ),
    );
    final state = tester.state<HarnessState<bool>>(find.byType(Harness<bool>));
    await tester.tap(find.byType(SkeuoButton));
    await tester.pumpAndSettle();
    expect(state.value, isTrue);
    await tester.tap(find.byType(SkeuoButton));
    await tester.pumpAndSettle();
    expect(state.value, isFalse);
  });

  testWidgets('a null callback disables the button', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      host(const SkeuoButton(onPressed: null, semanticLabel: 'Play')),
    );
    await tester.tap(find.byType(SkeuoButton), warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(
      tester.getSemantics(find.byType(SkeuoButton)),
      matchesSemantics(
        label: 'Play',
        isButton: true,
        hasEnabledState: true,
        isEnabled: false,
      ),
    );
    handle.dispose();
  });

  testWidgets('Enter activates a focused button', (tester) async {
    final focus = FocusNode();
    addTearDown(focus.dispose);
    var presses = 0;
    await tester.pumpWidget(
      host(SkeuoButton(onPressed: () => presses++, focusNode: focus)),
    );
    focus.requestFocus();
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(presses, 1);
  });

  testWidgets('a toggle button exposes its state to screen readers', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      host(
        SkeuoButton.toggle(
          value: true,
          onChanged: (_) {},
          semanticLabel: 'Monitor',
        ),
      ),
    );
    expect(
      tester.getSemantics(find.byType(SkeuoButton)),
      matchesSemantics(
        label: 'Monitor',
        isButton: true,
        hasEnabledState: true,
        isEnabled: true,
        hasToggledState: true,
        isToggled: true,
        hasTapAction: true,
        isFocusable: true,
        hasFocusAction: true,
      ),
    );
    handle.dispose();
  });

  testWidgets('every shape, cap and LED position builds', (tester) async {
    await tester.pumpWidget(
      host(
        Wrap(
          children: [
            for (final shape in SkeuoButtonShape.values)
              for (final cap in SkeuoCap.values)
                for (final led in SkeuoLedPosition.values)
                  SkeuoButton(
                    onPressed: () {},
                    shape: shape,
                    cap: cap,
                    led: led,
                    size: const Size(40, 40),
                  ),
          ],
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    expect(find.byType(SkeuoButton), findsNWidgets(27));
  });
}
