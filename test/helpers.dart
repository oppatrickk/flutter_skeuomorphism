import 'package:flutter/widgets.dart';
import 'package:skeuomorphism/skeuomorphism.dart';

/// Hosts [child] the way an app would: a [WidgetsApp] (for focus and the
/// default Enter / Space shortcuts), centered, under [theme].
Widget host(Widget child, {SkeuoThemeData? theme}) {
  return WidgetsApp(
    color: const Color(0xFF000000),
    debugShowCheckedModeBanner: false,
    builder: (context, _) => SkeuoTheme(
      data: theme ?? SkeuoThemeData.studio(),
      child: SkeuoPanel(child: Center(child: child)),
    ),
  );
}

/// A [StatefulBuilder] holding one value, so controls under test see their
/// own changes as an app would.
class Harness<T> extends StatefulWidget {
  const Harness({super.key, required this.initial, required this.builder});

  final T initial;
  final Widget Function(T value, ValueChanged<T> set) builder;

  @override
  State<Harness<T>> createState() => HarnessState<T>();
}

class HarnessState<T> extends State<Harness<T>> {
  late T value = widget.initial;

  @override
  Widget build(BuildContext context) =>
      widget.builder(value, (v) => setState(() => value = v));
}
