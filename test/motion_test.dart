import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skeuomorphism/skeuomorphism.dart';
import 'package:skeuomorphism/src/widgets/common.dart';

import 'helpers.dart';

/// Reads a public field off the private painter inside [of].
dynamic _painted(WidgetTester tester, Type of, String field) {
  final paint = tester.widget<CustomPaint>(
    find
        .descendant(of: find.byType(of), matching: find.byType(CustomPaint))
        .first,
  );
  final painter = paint.painter! as dynamic;
  return switch (field) {
    'press' => painter.press,
    'position' => painter.position,
    't' => painter.t,
    _ => throw ArgumentError(field),
  };
}

/// Samples [field] every frame for [frames] frames.
Future<List<double>> _sample(
  WidgetTester tester,
  Type of,
  String field, {
  int frames = 30,
  int everyMs = 16,
}) async {
  final values = <double>[];
  for (var i = 0; i < frames; i++) {
    await tester.pump(Duration(milliseconds: everyMs));
    values.add(_painted(tester, of, field) as double);
  }
  return values;
}

void main() {
  group('curves', () {
    test('springBack pops about 7% past rest and settles', () {
      expect(springBack.transform(0), 0);
      expect(springBack.transform(1), 1);
      var peak = 0.0;
      for (var i = 0; i <= 100; i++) {
        final y = springBack.transform(i / 100);
        if (y > peak) peak = y;
      }
      expect(peak, closeTo(1.068, 0.01));
      expect(springBack.transform(0.95), closeTo(1, 0.01));
    });

    test('overCenter hits its stop, rebounds and stays in range', () {
      expect(overCenter.transform(0), 0);
      expect(overCenter.transform(1), 1);
      expect(overCenter.transform(0.6), closeTo(1, 1e-9));
      var dip = 1.0;
      for (var i = 0; i <= 100; i++) {
        final y = overCenter.transform(i / 100);
        expect(y, inInclusiveRange(0, 1));
        if (i >= 60 && y < dip) dip = y;
      }
      expect(dip, lessThan(0.97));
    });
  });

  group('buttons', () {
    testWidgets('go down within pressDuration, then spring back past rest', (
      tester,
    ) async {
      await tester.pumpWidget(host(SkeuoButton(onPressed: () {})));
      final gesture = await tester.startGesture(
        tester.getCenter(find.byType(SkeuoButton)),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 70));
      expect(_painted(tester, SkeuoButton, 'press'), closeTo(1, 1e-6));

      await gesture.up();
      final release = await _sample(tester, SkeuoButton, 'press');
      final lowest = release.reduce((a, b) => a < b ? a : b);
      expect(lowest, lessThan(-0.03), reason: 'the cap pops past rest');
      expect(lowest, greaterThan(-0.12));
      await tester.pumpAndSettle();
      expect(_painted(tester, SkeuoButton, 'press'), 0);
    });

    testWidgets('a latched toggle stays most of the way in', (tester) async {
      await tester.pumpWidget(
        host(
          Harness<bool>(
            initial: false,
            builder: (value, set) =>
                SkeuoButton.toggle(value: value, onChanged: set),
          ),
        ),
      );
      await tester.tap(find.byType(SkeuoButton));
      await tester.pumpAndSettle();
      expect(_painted(tester, SkeuoButton, 'press'), closeTo(0.85, 1e-6));
      await tester.tap(find.byType(SkeuoButton));
      await tester.pumpAndSettle();
      expect(_painted(tester, SkeuoButton, 'press'), 0);
    });

    testWidgets('a toggle clicks as its latch catches', (tester) async {
      final haptics = <String>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'HapticFeedback.vibrate') {
            haptics.add(call.arguments as String);
          }
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );
      await tester.pumpWidget(
        host(
          Harness<bool>(
            initial: false,
            builder: (value, set) =>
                SkeuoButton.toggle(value: value, onChanged: set),
          ),
        ),
      );
      await tester.tap(find.byType(SkeuoButton));
      await tester.pumpAndSettle();
      expect(haptics, [
        'HapticFeedbackType.lightImpact',
        'HapticFeedbackType.selectionClick',
      ]);
    });

    testWidgets('a zero pressDuration jumps', (tester) async {
      await tester.pumpWidget(
        host(
          SkeuoButton(onPressed: () {}),
          theme: SkeuoThemeData.studio().copyWith(pressDuration: Duration.zero),
        ),
      );
      final gesture = await tester.startGesture(
        tester.getCenter(find.byType(SkeuoButton)),
      );
      await tester.pump();
      expect(_painted(tester, SkeuoButton, 'press'), 1);
      await gesture.up();
      await tester.pump();
      expect(_painted(tester, SkeuoButton, 'press'), 0);
    });
  });

  testWidgets('a switch snaps into its stop and rebounds off it', (
    tester,
  ) async {
    await tester.pumpWidget(
      host(
        Harness<bool>(
          initial: false,
          builder: (value, set) => SkeuoSwitch(value: value, onChanged: set),
        ),
      ),
    );
    await tester.tap(find.byType(SkeuoSwitch));
    final throw_ = await _sample(
      tester,
      SkeuoSwitch,
      't',
      frames: 40,
      everyMs: 4,
    );
    expect(
      throw_.indexWhere((t) => t > 0.99),
      inInclusiveRange(0, 24),
      reason: 'the throw lands within about 100 ms',
    );
    var peak = 0.0;
    var rebound = 0.0;
    for (final t in throw_) {
      expect(t, inInclusiveRange(0, 1));
      if (t > peak) peak = t;
      if (peak - t > rebound) rebound = peak - t;
    }
    expect(rebound, greaterThan(0.01), reason: 'it bounces off the stop');
    await tester.pumpAndSettle();
    expect(_painted(tester, SkeuoSwitch, 't'), 1);
  });

  testWidgets('a knob glides over a key step instead of jumping', (
    tester,
  ) async {
    final focus = FocusNode();
    addTearDown(focus.dispose);
    await tester.pumpWidget(
      host(
        Harness<double>(
          initial: 0.5,
          builder: (value, set) =>
              SkeuoKnob(value: value, onChanged: set, focusNode: focus),
        ),
      ),
    );
    focus.requestFocus();
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 30));
    final midway = _painted(tester, SkeuoKnob, 'position') as double;
    expect(midway, greaterThan(0.5));
    expect(midway, lessThan(0.55));
    await tester.pumpAndSettle();
    expect(_painted(tester, SkeuoKnob, 'position'), closeTo(0.55, 1e-9));
  });

  testWidgets('a knob follows a free drag exactly', (tester) async {
    await tester.pumpWidget(
      host(
        Harness<double>(
          initial: 0.5,
          builder: (value, set) => SkeuoKnob(value: value, onChanged: set),
        ),
      ),
    );
    final state = tester.state<HarnessState<double>>(
      find.byType(Harness<double>),
    );
    final gesture = await tester.startGesture(
      tester.getCenter(find.byType(SkeuoKnob)),
    );
    await gesture.moveBy(const Offset(0, -30));
    await gesture.moveBy(const Offset(0, -10));
    await tester.pump();
    expect(_painted(tester, SkeuoKnob, 'position'), closeTo(state.value, 1e-9));
    await gesture.up();
  });
}
