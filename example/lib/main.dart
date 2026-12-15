import 'package:flutter/widgets.dart';
import 'package:skeuomorphism/skeuomorphism.dart';

import 'router.dart';

void main() => runApp(const SkeuomorphismDemo());

/// The demo app: the console of every control or, at `#/preview/<id>` on the
/// web, one component on its own for the demo site's docs.
///
/// Built on [WidgetsApp], with no Material or Cupertino: the package needs
/// neither, and the demo shows it.
class SkeuomorphismDemo extends StatefulWidget {
  const SkeuomorphismDemo({super.key});

  @override
  State<SkeuomorphismDemo> createState() => _SkeuomorphismDemoState();
}

class _SkeuomorphismDemoState extends State<SkeuomorphismDemo> {
  final DemoRouterDelegate _routerDelegate = DemoRouterDelegate();

  @override
  void dispose() {
    _routerDelegate.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return WidgetsApp.router(
      title: 'flutter_skeuomorphism',
      color: SkeuoThemeData.defaultAccent,
      debugShowCheckedModeBanner: false,
      textStyle: const TextStyle(fontSize: 14),
      routeInformationParser: const DemoRouteParser(),
      routerDelegate: _routerDelegate,
    );
  }
}
