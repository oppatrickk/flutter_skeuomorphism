import 'package:flutter/widgets.dart';

import 'control_previews.dart';
import 'guide_previews.dart';
import 'part_previews.dart';
import 'showcase_panel.dart';

/// Every preview the demo site's component docs embed, by id
/// (`#/preview/<id>`). Keep in step with the site's `components/index.html`.
final Map<String, WidgetBuilder> previews = {
  // A fixed 800 x 600 layout: scale it as a whole.
  'showcase': (_) => const FittedBox(child: ShowcasePanel()),
  'quick-start': (_) => const QuickStartPreview(),
  'theming': (_) => const ThemingPreview(),
  'knob': (_) => const KnobPreview(),
  'button': (_) => const ButtonPreview(),
  'key-bank': (_) => const KeyBankPreview(),
  'switch': (_) => const SwitchPreview(),
  'fader': (_) => const FaderPreview(),
  'surface': (_) => const SurfacePreview(),
  'panel': (_) => const PanelPreview(),
  'led': (_) => const LedPreview(),
  'label': (_) => const LabelPreview(),
  'glyph': (_) => const GlyphPreview(),
  'grille': (_) => const GrillePreview(),
};

/// Specimens side by side, wrapping onto more rows when the window is
/// narrow. Bottoms line up, so captions do too.
class SpecimenRow extends StatelessWidget {
  const SpecimenRow({super.key, required this.children, this.spacing = 36});

  final List<Widget> children;
  final double spacing;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.end,
      spacing: spacing,
      runSpacing: 28,
      children: children,
    );
  }
}

/// A value from 0 to 1 as a percentage.
String percent(double t) => '${(t * 100).round()}%';
