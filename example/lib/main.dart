import 'package:flutter/widgets.dart';
import 'package:skeuomorphism/skeuomorphism.dart';

import 'screens/console_screen.dart';

void main() => runApp(const SkeuomorphismDemo());

/// The demo app. Holds the theme the theme deck edits.
///
/// Built on [WidgetsApp], with no Material or Cupertino: the package needs
/// neither, and the demo shows it.
class SkeuomorphismDemo extends StatefulWidget {
  const SkeuomorphismDemo({super.key});

  @override
  State<SkeuomorphismDemo> createState() => _SkeuomorphismDemoState();
}

class _SkeuomorphismDemoState extends State<SkeuomorphismDemo> {
  SkeuoThemeData _theme = SkeuoThemeData.studio();

  @override
  Widget build(BuildContext context) {
    return WidgetsApp(
      title: 'skeuomorphism',
      color: _theme.accent,
      debugShowCheckedModeBanner: false,
      textStyle: const TextStyle(fontSize: 14),
      builder: (context, _) => AnimatedSkeuoTheme(
        data: _theme,
        child: ConsoleScreen(
          theme: _theme,
          onThemeChanged: (theme) => setState(() => _theme = theme),
        ),
      ),
    );
  }
}
