import 'package:flutter_test/flutter_test.dart';
import 'package:skeuomorphism/skeuomorphism.dart';

import 'helpers.dart';

const _keys = [
  SkeuoKey(value: 'a', semanticLabel: 'A'),
  SkeuoKey(value: 'b', semanticLabel: 'B'),
  SkeuoKey(value: 'c', semanticLabel: 'C'),
];

Finder _key(String label) => find.bySemanticsLabel(label);

Future<HarnessState<Set<String>>> _pumpBank(
  WidgetTester tester, {
  required Set<String> initial,
  bool multiSelect = false,
  bool emptySelectionAllowed = false,
}) async {
  await tester.pumpWidget(
    host(
      Harness<Set<String>>(
        initial: initial,
        builder: (value, set) => SkeuoKeyBank<String>(
          keys: _keys,
          selected: value,
          onSelectionChanged: set,
          multiSelect: multiSelect,
          emptySelectionAllowed: emptySelectionAllowed,
        ),
      ),
    ),
  );
  return tester.state<HarnessState<Set<String>>>(
    find.byType(Harness<Set<String>>),
  );
}

void main() {
  testWidgets('single select moves the selection', (tester) async {
    final handle = tester.ensureSemantics();
    final state = await _pumpBank(tester, initial: {'a'});
    await tester.tap(_key('B'));
    await tester.pumpAndSettle();
    expect(state.value, {'b'});
    handle.dispose();
  });

  testWidgets('the selected key stays down unless empty is allowed', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    var state = await _pumpBank(tester, initial: {'a'});
    await tester.tap(_key('A'));
    await tester.pumpAndSettle();
    expect(state.value, {'a'});

    state = await _pumpBank(
      tester,
      initial: {'a'},
      emptySelectionAllowed: true,
    );
    await tester.tap(_key('A'));
    await tester.pumpAndSettle();
    expect(state.value, isEmpty);
    handle.dispose();
  });

  testWidgets('multi select adds and removes, keeping one', (tester) async {
    final handle = tester.ensureSemantics();
    final state = await _pumpBank(tester, initial: {'a'}, multiSelect: true);
    await tester.tap(_key('C'));
    await tester.pumpAndSettle();
    expect(state.value, {'a', 'c'});
    await tester.tap(_key('A'));
    await tester.pumpAndSettle();
    expect(state.value, {'c'});
    await tester.tap(_key('C'));
    await tester.pumpAndSettle();
    expect(state.value, {'c'}, reason: 'the last key cannot be released');
    handle.dispose();
  });

  testWidgets('momentary keys report which was pressed', (tester) async {
    final handle = tester.ensureSemantics();
    final pressed = <String>[];
    await tester.pumpWidget(
      host(SkeuoKeyBank<String>(keys: _keys, onPressed: pressed.add)),
    );
    await tester.tap(_key('C'));
    await tester.tap(_key('A'));
    await tester.pumpAndSettle();
    expect(pressed, ['c', 'a']);
    handle.dispose();
  });

  testWidgets('a disabled key ignores taps', (tester) async {
    final handle = tester.ensureSemantics();
    final pressed = <String>[];
    await tester.pumpWidget(
      host(
        SkeuoKeyBank<String>(
          keys: const [
            SkeuoKey(value: 'a', semanticLabel: 'A'),
            SkeuoKey(value: 'b', semanticLabel: 'B', enabled: false),
          ],
          onPressed: pressed.add,
        ),
      ),
    );
    await tester.tap(_key('B'), warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(pressed, isEmpty);
    handle.dispose();
  });

  testWidgets('selected keys are marked selected for screen readers', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await _pumpBank(tester, initial: {'b'});
    expect(
      tester.getSemantics(_key('B')),
      matchesSemantics(
        label: 'B',
        isButton: true,
        hasEnabledState: true,
        isEnabled: true,
        hasSelectedState: true,
        isSelected: true,
        isInMutuallyExclusiveGroup: true,
        hasTapAction: true,
        isFocusable: true,
        hasFocusAction: true,
      ),
    );
    handle.dispose();
  });
}
