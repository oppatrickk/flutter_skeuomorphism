import 'package:flutter/widgets.dart';
import 'package:skeuomorphism/skeuomorphism.dart';

import '../console_state.dart';
import '../widgets/module.dart';

/// [SkeuoSurface] wrapping ordinary widgets: a recessed readout of every
/// control, and the three surface styles side by side.
class DisplayModule extends StatelessWidget {
  const DisplayModule({super.key, required this.state});

  final ConsoleState state;

  static String _pct(double v) => '${(v * 100).round()}%'.padLeft(4);

  @override
  Widget build(BuildContext context) {
    final theme = SkeuoTheme.of(context);
    final lcd = TextStyle(
      color: theme.accent,
      fontSize: 13,
      height: 1.5,
      letterSpacing: 1.2,
      fontFeatures: const [FontFeature.tabularFigures()],
      shadows: [Shadow(color: theme.accent, blurRadius: 6)],
    );
    return Module(
      title: 'Surfaces',
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SkeuoSurface.inset(
            color: theme.housing,
            width: 300,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: ListenableBuilder(
              listenable: state,
              builder: (context, _) {
                final deck = state.transport.isEmpty
                    ? 'stop'
                    : state.transport.map((t) => t.name).join('+');
                return Text(
                  'GAIN ${_pct(state.gain)}   TONE ${_pct(state.tone)}\n'
                  'MODE ${state.mode.padRight(6)}  DECK $deck\n'
                  'IN   ${state.input.padRight(6)}  VOL ${_pct(state.volume)}\n'
                  'RPM  ${const ['16', '33', '45'][state.speed.round()]}'
                  '      PWR ${state.rocker ? 'on' : 'off'}',
                  style: lcd,
                );
              },
            ),
          ),
          const SizedBox(height: 24),
          const Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 20,
            children: [
              SkeuoSurface.raised(
                width: 84,
                height: 56,
                child: Center(child: SkeuoLabel('raised')),
              ),
              SkeuoSurface.inset(
                width: 84,
                height: 56,
                child: Center(child: SkeuoLabel('inset')),
              ),
              SkeuoSurface.flat(
                width: 84,
                height: 56,
                child: Center(child: SkeuoLabel('flat')),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
