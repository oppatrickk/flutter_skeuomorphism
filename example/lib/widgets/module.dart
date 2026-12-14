import 'package:flutter/widgets.dart';
import 'package:skeuomorphism/skeuomorphism.dart';

/// A raised plate on the console holding one group of controls, with an
/// engraved title.
class Module extends StatelessWidget {
  const Module({super.key, required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return SkeuoSurface.raised(
      borderRadius: const BorderRadius.all(Radius.circular(16)),
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SkeuoLabel(
            title.toUpperCase(),
            engraved: true,
            style: const TextStyle(
              fontSize: 10,
              letterSpacing: 2.4,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 20),
          child,
        ],
      ),
    );
  }
}

/// A control with a printed caption under it.
class Captioned extends StatelessWidget {
  const Captioned(this.caption, {super.key, required this.child});

  final String caption;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [child, const SizedBox(height: 10), SkeuoLabel(caption)],
    );
  }
}
