import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../painting/shading.dart';
import '../theme/skeuo_theme.dart';
import '../theme/skeuo_theme_data.dart';
import 'common.dart';

/// Perforations in the panel, as over a speaker or a vent. Decorative.
///
/// The default constructor drills concentric rings around a center hole:
/// `rings: 1` gives the classic seven-hole cluster, more rings a round
/// speaker. [SkeuoGrille.grid] drills rows and columns.
class SkeuoGrille extends StatelessWidget {
  /// Drills a center hole and [rings] concentric rings around it, ring `k`
  /// having `6 * k` holes.
  const SkeuoGrille({
    super.key,
    this.rings = 1,
    this.holeSize = 6,
    this.spacing = 4,
    this.color,
  }) : rows = 0,
       columns = 0,
       assert(rings >= 0);

  /// Drills a grid of [rows] by [columns] holes.
  const SkeuoGrille.grid({
    super.key,
    required this.rows,
    required this.columns,
    this.holeSize = 6,
    this.spacing = 4,
    this.color,
  }) : rings = -1,
       assert(rows > 0 && columns > 0);

  /// Concentric rings around the center hole (default constructor only).
  final int rings;

  /// Grid rows ([SkeuoGrille.grid] only).
  final int rows;

  /// Grid columns ([SkeuoGrille.grid] only).
  final int columns;

  /// Each hole's diameter in logical pixels.
  final double holeSize;

  /// The gap between neighboring holes.
  final double spacing;

  /// The color seen through the holes. Defaults to
  /// [SkeuoThemeData.housing].
  final Color? color;

  List<Offset> _centers() {
    final pitch = holeSize + spacing;
    if (rings < 0) {
      return [
        for (var r = 0; r < rows; r++)
          for (var c = 0; c < columns; c++)
            Offset(holeSize / 2 + c * pitch, holeSize / 2 + r * pitch),
      ];
    }
    final extent = rings * pitch + holeSize / 2;
    final center = Offset(extent, extent);
    return [
      center,
      for (var k = 1; k <= rings; k++)
        for (var i = 0; i < 6 * k; i++)
          center +
              Offset(
                    math.cos(-math.pi / 2 + i * 2 * math.pi / (6 * k)),
                    math.sin(-math.pi / 2 + i * 2 * math.pi / (6 * k)),
                  ) *
                  (k * pitch),
    ];
  }

  Size get _size {
    final pitch = holeSize + spacing;
    if (rings < 0) {
      return Size(columns * pitch - spacing, rows * pitch - spacing);
    }
    return Size.square(2 * rings * pitch + holeSize);
  }

  @override
  Widget build(BuildContext context) {
    final theme = SkeuoTheme.of(context);
    return ExcludeSemantics(
      child: CustomPaint(
        size: _size,
        painter: _GrillePainter(
          centers: _centers(),
          radius: holeSize / 2,
          surface: theme.surface,
          housing: color ?? theme.housing,
          light: theme.lighting,
        ),
      ),
    );
  }
}

class _GrillePainter extends CustomPainter {
  _GrillePainter({
    required this.centers,
    required this.radius,
    required this.surface,
    required this.housing,
    required this.light,
  });

  final List<Offset> centers;
  final double radius;
  final Color surface;
  final Color housing;
  final Lighting light;

  @override
  void paint(Canvas canvas, Size size) {
    for (final c in centers) {
      paintHole(canvas, c, radius, light, surface: surface, housing: housing);
    }
  }

  @override
  bool shouldRepaint(_GrillePainter old) =>
      old.radius != radius ||
      old.surface != surface ||
      old.housing != housing ||
      old.light.angle != light.angle ||
      old.light.depth != light.depth ||
      !listEquals(old.centers, centers);
}
