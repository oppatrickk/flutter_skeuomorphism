import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skeuomorphism/skeuomorphism.dart';

double _lightness(Color c) => HSLColor.fromColor(c).lightness;

void main() {
  group('SkeuoThemeData.fromSeed', () {
    test('derives darker housing and ink on a light panel', () {
      final theme = SkeuoThemeData.fromSeed(surface: const Color(0xFFC8C8C8));
      expect(theme.brightness, Brightness.light);
      expect(_lightness(theme.housing), lessThan(_lightness(theme.surface)));
      expect(_lightness(theme.ink), lessThan(_lightness(theme.surface)));
      // Caps sit a shade darker than a light panel, as on the hardware.
      expect(_lightness(theme.cap), lessThan(_lightness(theme.surface)));
      expect(
        _lightness(theme.cap),
        greaterThan(_lightness(theme.surface) - 0.1),
      );
      expect(theme.accent, SkeuoThemeData.defaultAccent);
    });

    test('derives light ink on a dark panel', () {
      final theme = SkeuoThemeData.fromSeed(surface: const Color(0xFF26272B));
      expect(theme.brightness, Brightness.dark);
      expect(_lightness(theme.ink), greaterThan(_lightness(theme.surface)));
      expect(_lightness(theme.housing), lessThan(_lightness(theme.surface)));
      expect(_lightness(theme.cap), greaterThan(_lightness(theme.surface)));
    });

    test('keeps every color it is given', () {
      const surface = Color(0xFF9DB4C0);
      const accent = Color(0xFFFF5A36);
      const cap = Color(0xFFEEEEEE);
      const housing = Color(0xFF111111);
      const ink = Color(0xFF222222);
      const shadow = Color(0x80000000);
      final theme = SkeuoThemeData.fromSeed(
        surface: surface,
        accent: accent,
        cap: cap,
        housing: housing,
        ink: ink,
        shadow: shadow,
        depth: 1.5,
        lightAngle: -1,
      );
      expect(theme.surface, surface);
      expect(theme.accent, accent);
      expect(theme.cap, cap);
      expect(theme.housing, housing);
      expect(theme.ink, ink);
      expect(theme.shadow, shadow);
      expect(theme.depth, 1.5);
      expect(theme.lightAngle, -1);
    });
  });

  test('presets differ and match their brightness', () {
    final studio = SkeuoThemeData.studio();
    final ivory = SkeuoThemeData.ivory();
    final graphite = SkeuoThemeData.graphite();
    expect({studio, ivory, graphite}, hasLength(3));
    expect(studio.brightness, Brightness.light);
    expect(ivory.brightness, Brightness.light);
    expect(graphite.brightness, Brightness.dark);
    expect(SkeuoThemeData.studio(), studio, reason: 'value equality');
    expect(SkeuoThemeData.studio().hashCode, studio.hashCode);
  });

  test('copyWith replaces only the given fields', () {
    final base = SkeuoThemeData.studio();
    final copy = base.copyWith(accent: const Color(0xFFFF0000), depth: 0.5);
    expect(copy.accent, const Color(0xFFFF0000));
    expect(copy.depth, 0.5);
    expect(copy.surface, base.surface);
    expect(copy.lightAngle, base.lightAngle);
    expect(copy.copyWith(), copy);
  });

  test('resolvedLabelStyle fills in the ink color', () {
    final theme = SkeuoThemeData.studio();
    expect(theme.resolvedLabelStyle.color, theme.ink);
    final colored = theme.copyWith(
      labelStyle: const TextStyle(color: Color(0xFF123456)),
    );
    expect(colored.resolvedLabelStyle.color, const Color(0xFF123456));
  });

  group('lerp', () {
    final a = SkeuoThemeData.studio();
    final b = SkeuoThemeData.graphite().copyWith(depth: 2);

    test('returns the endpoints', () {
      expect(SkeuoThemeData.lerp(a, b, 0), a);
      expect(SkeuoThemeData.lerp(a, b, 1), b);
    });

    test('blends colors and depth', () {
      final mid = SkeuoThemeData.lerp(a, b, 0.5);
      expect(mid.surface, Color.lerp(a.surface, b.surface, 0.5));
      expect(mid.depth, closeTo((a.depth + b.depth) / 2, 1e-9));
    });

    test('turns the light the short way round', () {
      final left = a.copyWith(lightAngle: math.pi - 0.2);
      final right = a.copyWith(lightAngle: -math.pi + 0.2);
      final mid = SkeuoThemeData.lerp(left, right, 0.5);
      // Through pi (the left), not through 0 (the right).
      expect(math.cos(mid.lightAngle), closeTo(-1, 1e-9));
    });
  });

  group('SkeuoTheme', () {
    testWidgets('defaults to studio without an ancestor', (tester) async {
      late SkeuoThemeData seen;
      await tester.pumpWidget(
        Builder(
          builder: (context) {
            seen = SkeuoTheme.of(context);
            return const SizedBox();
          },
        ),
      );
      expect(seen, SkeuoThemeData.studio());
    });

    testWidgets('the nearest theme wins', (tester) async {
      late SkeuoThemeData seen;
      await tester.pumpWidget(
        SkeuoTheme(
          data: SkeuoThemeData.ivory(),
          child: SkeuoTheme(
            data: SkeuoThemeData.graphite(),
            child: Builder(
              builder: (context) {
                seen = SkeuoTheme.of(context);
                return const SizedBox();
              },
            ),
          ),
        ),
      );
      expect(seen, SkeuoThemeData.graphite());
    });

    testWidgets('AnimatedSkeuoTheme animates between themes', (tester) async {
      late SkeuoThemeData seen;
      Widget build(SkeuoThemeData data) => AnimatedSkeuoTheme(
        data: data,
        duration: const Duration(milliseconds: 200),
        curve: Curves.linear,
        child: Builder(
          builder: (context) {
            seen = SkeuoTheme.of(context);
            return const SizedBox();
          },
        ),
      );
      final a = SkeuoThemeData.studio();
      final b = SkeuoThemeData.graphite();
      await tester.pumpWidget(build(a));
      await tester.pumpWidget(build(b));
      await tester.pump(const Duration(milliseconds: 100));
      expect(seen.surface, SkeuoThemeData.lerp(a, b, 0.5).surface);
      await tester.pumpAndSettle();
      expect(seen, b);
    });
  });
}
