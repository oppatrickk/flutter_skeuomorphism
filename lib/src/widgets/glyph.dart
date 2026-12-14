import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../theme/skeuo_theme.dart';
import '../theme/skeuo_theme_data.dart';

/// A symbol printed on a panel or key.
enum SkeuoSymbol {
  /// A right-pointing triangle.
  play,

  /// Two vertical bars.
  pause,

  /// A square.
  stop,

  /// A filled circle.
  record,

  /// Two left-pointing triangles.
  rewind,

  /// Two right-pointing triangles.
  fastForward,

  /// A bar and a left-pointing triangle.
  previous,

  /// A right-pointing triangle and a bar.
  next,

  /// The IEC power symbol: a broken circle with a vertical line.
  power,

  /// A triangle over a bar.
  eject,
}

/// A printed panel symbol such as play, pause or record.
///
/// The package draws its own symbols instead of using Material `Icons`, so it
/// doesn't depend on any design library. Any other widget, including an
/// `Icon`, works wherever a control takes a `child` or `label`.
///
/// ```dart
/// const SkeuoGlyph(SkeuoSymbol.record, color: Color(0xFFD7262B))
/// ```
class SkeuoGlyph extends StatelessWidget {
  /// Creates a [symbol] glyph [size] pixels square.
  const SkeuoGlyph(
    this.symbol, {
    super.key,
    this.size = 10,
    this.color,
    this.semanticLabel,
  });

  /// Which symbol to draw.
  final SkeuoSymbol symbol;

  /// The glyph's width and height in logical pixels.
  final double size;

  /// The glyph color. Defaults to the ambient `IconTheme` color when one is
  /// set, else [SkeuoThemeData.ink].
  final Color? color;

  /// A description for screen readers. When null the glyph is decorative.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final resolved =
        color ?? IconTheme.of(context).color ?? SkeuoTheme.of(context).ink;
    final glyph = CustomPaint(
      size: Size.square(size),
      painter: _GlyphPainter(symbol, resolved),
    );
    if (semanticLabel == null) return ExcludeSemantics(child: glyph);
    return Semantics(
      label: semanticLabel,
      child: ExcludeSemantics(child: glyph),
    );
  }
}

class _GlyphPainter extends CustomPainter {
  _GlyphPainter(this.symbol, this.color);

  final SkeuoSymbol symbol;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    canvas.save();
    canvas.translate((size.width - s) / 2, (size.height - s) / 2);
    canvas.scale(s);
    final fill = Paint()..color = color;
    Path tri(Offset a, Offset b, Offset c) => Path()
      ..moveTo(a.dx, a.dy)
      ..lineTo(b.dx, b.dy)
      ..lineTo(c.dx, c.dy)
      ..close();
    switch (symbol) {
      case SkeuoSymbol.play:
        canvas.drawPath(
          tri(
            const Offset(0.2, 0.1),
            const Offset(0.9, 0.5),
            const Offset(0.2, 0.9),
          ),
          fill,
        );
      case SkeuoSymbol.pause:
        canvas.drawRect(const Rect.fromLTRB(0.18, 0.12, 0.4, 0.88), fill);
        canvas.drawRect(const Rect.fromLTRB(0.6, 0.12, 0.82, 0.88), fill);
      case SkeuoSymbol.stop:
        canvas.drawRect(const Rect.fromLTRB(0.16, 0.16, 0.84, 0.84), fill);
      case SkeuoSymbol.record:
        canvas.drawCircle(const Offset(0.5, 0.5), 0.38, fill);
      case SkeuoSymbol.rewind:
        canvas.drawPath(
          tri(
            const Offset(0.5, 0.18),
            const Offset(0.04, 0.5),
            const Offset(0.5, 0.82),
          ),
          fill,
        );
        canvas.drawPath(
          tri(
            const Offset(0.96, 0.18),
            const Offset(0.5, 0.5),
            const Offset(0.96, 0.82),
          ),
          fill,
        );
      case SkeuoSymbol.fastForward:
        canvas.drawPath(
          tri(
            const Offset(0.04, 0.18),
            const Offset(0.5, 0.5),
            const Offset(0.04, 0.82),
          ),
          fill,
        );
        canvas.drawPath(
          tri(
            const Offset(0.5, 0.18),
            const Offset(0.96, 0.5),
            const Offset(0.5, 0.82),
          ),
          fill,
        );
      case SkeuoSymbol.previous:
        canvas.drawRect(const Rect.fromLTRB(0.12, 0.16, 0.24, 0.84), fill);
        canvas.drawPath(
          tri(
            const Offset(0.88, 0.16),
            const Offset(0.26, 0.5),
            const Offset(0.88, 0.84),
          ),
          fill,
        );
      case SkeuoSymbol.next:
        canvas.drawPath(
          tri(
            const Offset(0.12, 0.16),
            const Offset(0.74, 0.5),
            const Offset(0.12, 0.84),
          ),
          fill,
        );
        canvas.drawRect(const Rect.fromLTRB(0.76, 0.16, 0.88, 0.84), fill);
      case SkeuoSymbol.power:
        final stroke = Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.12
          ..strokeCap = StrokeCap.round;
        canvas.drawArc(
          Rect.fromCircle(center: const Offset(0.5, 0.56), radius: 0.34),
          -math.pi / 2 + 0.7,
          2 * math.pi - 1.4,
          false,
          stroke,
        );
        canvas.drawLine(const Offset(0.5, 0.1), const Offset(0.5, 0.5), stroke);
      case SkeuoSymbol.eject:
        canvas.drawPath(
          tri(
            const Offset(0.5, 0.12),
            const Offset(0.9, 0.6),
            const Offset(0.1, 0.6),
          ),
          fill,
        );
        canvas.drawRect(const Rect.fromLTRB(0.1, 0.72, 0.9, 0.86), fill);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_GlyphPainter old) =>
      old.symbol != symbol || old.color != color;
}
