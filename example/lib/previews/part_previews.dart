import 'package:flutter/widgets.dart';
import 'package:skeuomorphism/skeuomorphism.dart';

import '../widgets/module.dart';
import 'previews.dart';

const Color _red = Color(0xFFE2462B);

/// Raised, inset and flat surfaces, round and deep ones.
class SurfacePreview extends StatelessWidget {
  const SurfacePreview({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = SkeuoTheme.of(context);
    return SpecimenRow(
      spacing: 32,
      children: [
        const Captioned(
          'raised',
          child: SkeuoSurface.raised(
            width: 120,
            height: 80,
            child: Center(child: SkeuoLabel('plate', engraved: true)),
          ),
        ),
        Captioned(
          'inset',
          child: SkeuoSurface.inset(
            color: theme.housing,
            width: 120,
            height: 80,
            child: Center(
              child: Text(
                '12:45',
                style: TextStyle(
                  color: theme.accent,
                  fontSize: 28,
                  letterSpacing: 2,
                  fontFeatures: const [FontFeature.tabularFigures()],
                  shadows: [
                    Shadow(
                      color: theme.accent.withValues(alpha: 0.6),
                      blurRadius: 8,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        const Captioned(
          'flat',
          child: SkeuoSurface.flat(
            width: 120,
            height: 80,
            child: Center(child: SkeuoLabel('flat')),
          ),
        ),
        const Captioned(
          'circle',
          child: SkeuoSurface.raised(
            shape: BoxShape.circle,
            width: 80,
            height: 80,
            child: Center(child: SkeuoGlyph(SkeuoSymbol.power, size: 22)),
          ),
        ),
        const Captioned(
          'inset · depth 2',
          child: SkeuoSurface.inset(
            depth: 2,
            width: 120,
            height: 80,
            child: Center(child: SkeuoLed(size: 10)),
          ),
        ),
      ],
    );
  }
}

/// Panel grain and color, and a nested dark sub-panel.
class PanelPreview extends StatefulWidget {
  const PanelPreview({super.key});

  @override
  State<PanelPreview> createState() => _PanelPreviewState();
}

class _PanelPreviewState extends State<PanelPreview> {
  double gain = 0.7;

  static const _radius = BorderRadius.all(Radius.circular(12));

  static Widget _mounted(Widget panel) => SkeuoSurface.raised(
    borderRadius: _radius,
    clipBehavior: Clip.antiAlias,
    child: panel,
  );

  @override
  Widget build(BuildContext context) {
    const size = Size(120, 80);
    return SpecimenRow(
      spacing: 28,
      children: [
        for (final grain in [0.0, 0.4, 1.0])
          Captioned(
            'grain ${grain == 0.4 ? '0.4' : grain.round()}',
            child: _mounted(
              SkeuoPanel(
                grain: grain,
                borderRadius: _radius,
                child: SizedBox.fromSize(size: size),
              ),
            ),
          ),
        Captioned(
          'color',
          child: _mounted(
            SkeuoPanel(
              color: const Color(0xFF9DB4C0),
              grain: 0.4,
              borderRadius: _radius,
              child: SizedBox.fromSize(size: size),
            ),
          ),
        ),
        Captioned(
          'nested theme',
          child: SkeuoTheme(
            data: SkeuoThemeData.graphite(),
            child: _mounted(
              SkeuoPanel(
                grain: 0.4,
                borderRadius: _radius,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: SizedBox(
                  height: size.height,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    spacing: 16,
                    children: [
                      SkeuoKnob(
                        value: gain,
                        onChanged: (v) => setState(() => gain = v),
                        indicator: SkeuoKnobIndicator.led,
                        size: 48,
                        semanticLabel: 'Gain',
                      ),
                      SkeuoLed(on: gain > 0.5, size: 9),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// LED colors, sizes and glow, switched by a power button.
class LedPreview extends StatefulWidget {
  const LedPreview({super.key});

  @override
  State<LedPreview> createState() => _LedPreviewState();
}

class _LedPreviewState extends State<LedPreview> {
  bool on = true;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SpecimenRow(
          spacing: 34,
          children: [
            Captioned('accent', child: SkeuoLed(on: on, size: 10)),
            Captioned(
              'red',
              child: SkeuoLed(on: on, size: 10, color: const Color(0xFFFF3B30)),
            ),
            Captioned(
              'amber',
              child: SkeuoLed(on: on, size: 10, color: const Color(0xFFFFAE3B)),
            ),
            Captioned(
              'blue',
              child: SkeuoLed(on: on, size: 10, color: const Color(0xFF3BA4FF)),
            ),
            Captioned('size 16', child: SkeuoLed(on: on, size: 16)),
            Captioned('glow 0', child: SkeuoLed(on: on, size: 12, glow: 0)),
            Captioned('glow 2', child: SkeuoLed(on: on, size: 12, glow: 2)),
          ],
        ),
        const SizedBox(height: 30),
        Captioned(
          on ? 'power · on' : 'power · off',
          child: SkeuoButton.toggle(
            value: on,
            onChanged: (v) => setState(() => on = v),
            size: const Size.square(52),
            semanticLabel: 'LEDs',
            child: const SkeuoGlyph(SkeuoSymbol.power, size: 14),
          ),
        ),
      ],
    );
  }
}

/// Printed and engraved lettering in a few styles.
class LabelPreview extends StatelessWidget {
  const LabelPreview({super.key});

  static Widget _sample(String caption, Widget label) => Captioned(
    caption,
    child: SkeuoSurface.flat(
      width: 150,
      height: 72,
      child: Center(child: label),
    ),
  );

  @override
  Widget build(BuildContext context) {
    return SpecimenRow(
      spacing: 28,
      children: [
        _sample('printed', const SkeuoLabel('stereo')),
        _sample(
          'engraved',
          const SkeuoLabel(
            'VOLUME',
            engraved: true,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              letterSpacing: 2,
            ),
          ),
        ),
        _sample(
          'tracked caps',
          const SkeuoLabel(
            'INPUT SELECT',
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              letterSpacing: 2.4,
            ),
          ),
        ),
        _sample(
          'color',
          const SkeuoLabel(
            'REC',
            color: _red,
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
          ),
        ),
      ],
    );
  }
}

/// Every panel symbol, and symbols on controls.
class GlyphPreview extends StatelessWidget {
  const GlyphPreview({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SpecimenRow(
          spacing: 30,
          children: [
            for (final symbol in SkeuoSymbol.values)
              Captioned(
                symbol.name,
                child: SkeuoGlyph(
                  symbol,
                  size: 18,
                  color: symbol == SkeuoSymbol.record ? _red : null,
                ),
              ),
          ],
        ),
        const SizedBox(height: 30),
        SpecimenRow(
          spacing: 24,
          children: [
            SkeuoButton(
              onPressed: () {},
              semanticLabel: 'Previous',
              child: const SkeuoGlyph(SkeuoSymbol.previous, size: 14),
            ),
            SkeuoButton(
              onPressed: () {},
              semanticLabel: 'Play',
              child: const SkeuoGlyph(SkeuoSymbol.play, size: 14),
            ),
            SkeuoButton(
              onPressed: () {},
              semanticLabel: 'Next',
              child: const SkeuoGlyph(SkeuoSymbol.next, size: 14),
            ),
            SkeuoButton(
              onPressed: () {},
              shape: SkeuoButtonShape.square,
              cap: SkeuoCap.convex,
              semanticLabel: 'Eject',
              child: const SkeuoGlyph(SkeuoSymbol.eject, size: 14),
            ),
          ],
        ),
      ],
    );
  }
}

/// Ring clusters and a grid vent.
class GrillePreview extends StatelessWidget {
  const GrillePreview({super.key});

  @override
  Widget build(BuildContext context) {
    return const SpecimenRow(
      spacing: 44,
      children: [
        Captioned('rings 1', child: SkeuoGrille()),
        Captioned('rings 2', child: SkeuoGrille(rings: 2)),
        Captioned(
          'rings 3 · small holes',
          child: SkeuoGrille(rings: 3, holeSize: 4, spacing: 3),
        ),
        Captioned('grid 4 × 8', child: SkeuoGrille.grid(rows: 4, columns: 8)),
      ],
    );
  }
}
