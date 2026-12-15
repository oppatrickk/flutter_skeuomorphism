// Renders the README and pub.dev screenshots: the showcase panel in each
// preset, and the frames of a short clip of controls moving.
//
// Skipped by default (see dart_test.yaml). The repo's
// scripts/screenshots.py runs it and packs the output into
// screenshots/*.webp:
//
//   flutter test --tags screenshots --run-skipped
//
// It writes PNGs to build/screenshots/ and never compares anything, so it
// can't fail on a machine whose rendering differs slightly.
@Tags(['screenshots'])
library;

import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skeuomorphism/skeuomorphism.dart';
import 'package:skeuomorphism_example/previews/showcase_panel.dart';

final Directory _out = Directory('build/screenshots');
const Duration _frame = Duration(microseconds: 33333); // 30 fps
const Key _stage = Key('stage');

/// Real text for the captures: Roboto from the Flutter SDK's own cache, so
/// this works the same on any machine with Flutter.
Future<void> _loadRoboto() async {
  final root =
      Platform.environment['FLUTTER_ROOT'] ??
      File(
        Platform.resolvedExecutable,
      ).parent.parent.parent.parent.parent.parent.path;
  final fonts = '$root/bin/cache/artifacts/material_fonts';
  final loader = FontLoader('Roboto');
  for (final name in ['roboto-regular.ttf', 'roboto-medium.ttf']) {
    final file = File('$fonts/$name');
    if (file.existsSync()) {
      loader.addFont(
        Future.value(ByteData.sublistView(file.readAsBytesSync())),
      );
    }
  }
  await loader.load();
}

Widget _host(SkeuoThemeData theme, Size size, Widget child) {
  return WidgetsApp(
    color: const Color(0xFF000000),
    debugShowCheckedModeBanner: false,
    builder: (context, _) => DefaultTextStyle(
      style: const TextStyle(fontFamily: 'Roboto'),
      child: SkeuoTheme(
        data: theme,
        child: Center(
          child: RepaintBoundary(
            key: _stage,
            child: SkeuoPanel(
              child: SizedBox.fromSize(
                size: size,
                child: Center(child: child),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

Future<void> _capture(
  WidgetTester tester,
  String name, {
  double pixelRatio = 1,
}) async {
  final boundary = tester.renderObject<RenderRepaintBoundary>(
    find.byKey(_stage),
  );
  final bytes = await tester.runAsync(() async {
    final image = await boundary.toImage(pixelRatio: pixelRatio);
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    return data!.buffer.asUint8List();
  });
  final file = File('${_out.path}/$name.png');
  file.parent.createSync(recursive: true);
  file.writeAsBytesSync(bytes!);
}

/// Records [frames] frames of a clip into `build/screenshots/<clip>/`.
class _Recorder {
  _Recorder(this.tester, this.clip, {this.pixelRatio = 1});

  final WidgetTester tester;
  final String clip;
  final double pixelRatio;
  int _count = 0;

  Future<void> frames(int frames) async {
    for (var i = 0; i < frames; i++) {
      await tester.pump(_frame);
      await _capture(
        tester,
        '$clip/${(_count++).toString().padLeft(4, '0')}',
        pixelRatio: pixelRatio,
      );
    }
  }

  /// Presses at [at] for [hold] frames, then lets go and records [after].
  Future<void> press(Offset at, {int hold = 3, int after = 11}) async {
    final gesture = await tester.startGesture(at);
    await frames(hold);
    await gesture.up();
    await frames(after);
  }

  /// Drags from [from] by [by] over [steps] frames.
  Future<void> drag(Offset from, Offset by, {int steps = 16}) async {
    final gesture = await tester.startGesture(from);
    await frames(1);
    // Past the touch slop first, so the drag is recognized.
    await gesture.moveBy(by / steps.toDouble() * 2);
    for (var i = 1; i < steps; i++) {
      await gesture.moveBy(by / steps.toDouble());
      await frames(1);
    }
    await gesture.up();
    await frames(6);
  }
}

void main() {
  setUpAll(() async {
    await _loadRoboto();
    if (_out.existsSync()) _out.deleteSync(recursive: true);
  });

  for (final (name, theme) in [
    ('studio', SkeuoThemeData.studio()),
    ('ivory', SkeuoThemeData.ivory()),
    ('graphite', SkeuoThemeData.graphite()),
  ]) {
    testWidgets('showcase in $name', (tester) async {
      tester.view.physicalSize = const Size(900, 700);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        _host(theme, ShowcasePanel.size, const ShowcasePanel()),
      );
      await tester.pumpAndSettle();
      await _capture(tester, 'showcase_$name', pixelRatio: 2);
    });
  }

  testWidgets('clip: the showcase in use', (tester) async {
    tester.view.physicalSize = const Size(900, 700);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      _host(SkeuoThemeData.studio(), ShowcasePanel.size, const ShowcasePanel()),
    );
    await tester.pumpAndSettle();
    final origin = tester.getTopLeft(find.byType(ShowcasePanel));
    Offset at(double x, double y) => origin + Offset(x, y);
    final rec = _Recorder(tester, 'clip_showcase');

    await rec.frames(8);
    await rec.drag(at(160, 122), const Offset(0, -70)); // turn the gain knob
    await rec.press(at(472, 122)); // latch monitor
    await rec.press(at(628, 122)); // release arm
    await rec.press(at(252, 305)); // stereo
    await rec.press(at(472, 289)); // latch solo
    await rec.press(at(204, 483), after: 10); // play
    await rec.press(at(301, 483), after: 10); // rewind
    await rec.press(at(642, 483)); // record
    await rec.press(at(155, 305)); // mono
    await rec.drag(at(160, 122), const Offset(0, 70)); // gain back
    await rec.press(at(472, 289)); // solo off
    await rec.press(at(472, 122)); // monitor off
    await rec.press(at(628, 122), after: 20); // arm on
  });

  testWidgets('clip: switches and a fader', (tester) async {
    tester.view.physicalSize = const Size(500, 400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      _host(SkeuoThemeData.studio(), const Size(400, 300), const _Switches()),
    );
    await tester.pumpAndSettle();
    final rec = _Recorder(tester, 'clip_switches', pixelRatio: 2);
    Future<void> flip(String label) =>
        rec.press(tester.getCenter(find.bySemanticsLabel(label)), hold: 2);

    await rec.frames(8);
    await flip('Rocker');
    await flip('Lever');
    await flip('Slide');
    await rec.press(tester.getCenter(find.byType(SkeuoButton)), hold: 3);
    final fader = tester.getRect(find.byType(SkeuoFader));
    await rec.drag(
      fader.centerLeft + const Offset(26, 0),
      const Offset(200, 0),
      steps: 30,
    );
    await flip('Slide');
    await flip('Lever');
    await flip('Rocker');
    await rec.press(tester.getCenter(find.byType(SkeuoButton)), hold: 3);
    await rec.drag(
      fader.centerRight - const Offset(26, 0),
      const Offset(-200, 0),
      steps: 30,
    );
    await rec.frames(12);
  });
}

/// Every switch style, a latching button and a detented fader.
class _Switches extends StatefulWidget {
  const _Switches();

  @override
  State<_Switches> createState() => _SwitchesState();
}

class _SwitchesState extends State<_Switches> {
  bool rocker = false;
  bool lever = false;
  bool slide = false;
  bool power = false;
  double level = 0;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 34,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.end,
          spacing: 40,
          children: [
            SkeuoSwitch(
              value: rocker,
              onChanged: (v) => setState(() => rocker = v),
              showLed: true,
              semanticLabel: 'Rocker',
            ),
            SkeuoSwitch(
              value: lever,
              onChanged: (v) => setState(() => lever = v),
              style: SkeuoSwitchStyle.lever,
              showLed: true,
              semanticLabel: 'Lever',
            ),
            SkeuoSwitch(
              value: slide,
              onChanged: (v) => setState(() => slide = v),
              style: SkeuoSwitchStyle.slide,
              showLed: true,
              semanticLabel: 'Slide',
            ),
            SkeuoButton.toggle(
              value: power,
              onChanged: (v) => setState(() => power = v),
              led: SkeuoLedPosition.above,
              semanticLabel: 'Power',
            ),
          ],
        ),
        SkeuoFader(
          value: level,
          onChanged: (v) => setState(() => level = v),
          axis: Axis.horizontal,
          length: 252,
          divisions: 4,
          semanticLabel: 'Level',
        ),
      ],
    );
  }
}
