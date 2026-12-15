import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skeuomorphism/skeuomorphism.dart';
import 'package:skeuomorphism_example/main.dart';
import 'package:skeuomorphism_example/previews/preview_screen.dart';
import 'package:skeuomorphism_example/previews/previews.dart';

/// Sends the URL change a browser would, as when the docs page switches
/// previews.
Future<void> pushRoute(WidgetTester tester, String location) async {
  final message = const JSONMethodCodec().encodeMethodCall(
    MethodCall('pushRouteInformation', {'location': location, 'state': null}),
  );
  await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
    'flutter/navigation',
    message,
    (_) {},
  );
  await tester.pumpAndSettle();
}

void main() {
  for (final size in const [Size(800, 300), Size(360, 480)]) {
    testWidgets('every preview fits ${size.width.round()} x '
        '${size.height.round()}', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      for (final id in previews.keys) {
        await tester.pumpWidget(
          WidgetsApp(
            color: const Color(0xFF000000),
            builder: (context, _) =>
                PreviewScreen(id: id, theme: SkeuoThemeData.studio()),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: id);
        expect(find.textContaining('No preview'), findsNothing, reason: id);
      }
    });
  }

  group('previewTheme', () {
    test('defaults to studio', () {
      expect(previewTheme(const {}), SkeuoThemeData.studio());
    });

    test('picks a preset', () {
      expect(
        previewTheme(const {'theme': 'graphite'}),
        SkeuoThemeData.graphite(),
      );
    });

    test('seeds from a surface color', () {
      expect(
        previewTheme(const {
          'theme': 'ivory',
          'surface': '9db4c0',
          'accent': 'FF5A36',
        }),
        SkeuoThemeData.fromSeed(
          surface: const Color(0xFF9DB4C0),
          accent: const Color(0xFFFF5A36),
        ),
      );
    });

    test('keeps the preset for an accent alone', () {
      expect(
        previewTheme(const {'theme': 'ivory', 'accent': '3BA4FF'}),
        SkeuoThemeData.ivory().copyWith(accent: const Color(0xFF3BA4FF)),
      );
    });

    test('reads light in degrees and clamps depth', () {
      final theme = previewTheme(const {'light': '-90', 'depth': '5'});
      expect(theme.lightAngle, closeTo(-1.5708, 1e-4));
      expect(theme.depth, 2);
    });

    test('ignores malformed values', () {
      expect(
        previewTheme(const {'surface': 'red', 'light': 'up', 'depth': ''}),
        SkeuoThemeData.studio(),
      );
    });
  });

  testWidgets('the URL switches between the console and previews', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1400, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const SkeuomorphismDemo());
    await tester.pumpAndSettle();
    expect(find.text('STUDIO'), findsOneWidget);

    await pushRoute(tester, '/preview/knob?theme=graphite');
    expect(find.text('STUDIO'), findsNothing);
    expect(find.byType(SkeuoKnob), findsNWidgets(5));
    final theme = SkeuoTheme.of(tester.element(find.byType(SkeuoKnob).first));
    expect(theme.surface, SkeuoThemeData.graphite().surface);

    await pushRoute(tester, '/preview/switch');
    expect(find.byType(SkeuoKnob), findsNothing);
    expect(find.byType(SkeuoSwitch), findsNWidgets(5));

    await pushRoute(tester, '/');
    expect(find.text('STUDIO'), findsOneWidget);
  });

  testWidgets('starts on the preview in the initial URL', (tester) async {
    tester.binding.platformDispatcher.defaultRouteNameTestValue =
        '/preview/fader?theme=ivory';
    addTearDown(
      tester.binding.platformDispatcher.clearDefaultRouteNameTestValue,
    );

    await tester.pumpWidget(const SkeuomorphismDemo());
    await tester.pumpAndSettle();
    expect(find.byType(SkeuoFader), findsNWidgets(3));
    final theme = SkeuoTheme.of(tester.element(find.byType(SkeuoFader).first));
    expect(theme.surface, SkeuoThemeData.ivory().surface);
  });
}
