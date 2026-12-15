import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skeuomorphism/skeuomorphism.dart';
import 'package:skeuomorphism_example/main.dart';

void main() {
  testWidgets('console builds every module', (tester) async {
    tester.view.physicalSize = const Size(1400, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const SkeuomorphismDemo());
    await tester.pumpAndSettle();

    expect(find.text('flutter_skeuomorphism'), findsOneWidget);
    for (final title in ['STUDIO', 'HI-FI', 'THEME', 'SURFACES']) {
      expect(find.text(title), findsOneWidget);
    }
    expect(find.byType(SkeuoKnob), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a theme preset key recolors the console', (tester) async {
    tester.view.physicalSize = const Size(1400, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const SkeuomorphismDemo());
    await tester.pumpAndSettle();

    // Preset labels are printed under their keys: tap the key above.
    final label = tester.getCenter(find.text('graphite'));
    await tester.tapAt(label - const Offset(0, 36));
    await tester.pumpAndSettle();

    final theme = SkeuoTheme.of(tester.element(find.text('STUDIO')));
    expect(theme.surface, SkeuoThemeData.graphite().surface);
    expect(theme.accent, SkeuoThemeData.graphite().accent);
  });

  testWidgets('fits a phone screen without overflowing', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const SkeuomorphismDemo());
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    for (final title in ['STUDIO', 'HI-FI']) {
      final rect = tester.getRect(find.text(title));
      expect(rect.left, greaterThanOrEqualTo(0));
      expect(rect.right, lessThanOrEqualTo(390));
    }
  });
}
