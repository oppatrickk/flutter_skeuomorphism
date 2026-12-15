import 'package:flutter/widgets.dart';
import 'package:skeuomorphism/skeuomorphism.dart';
import 'package:url_launcher/link.dart';

import '../console_state.dart';
import '../modules/display_module.dart';
import '../modules/hifi_module.dart';
import '../modules/studio_module.dart';
import '../modules/theme_deck.dart';
import '../previews/showcase_panel.dart';

final Uri repositoryUrl = Uri.parse(
  'https://github.com/oppatrickk/flutter_skeuomorphism',
);

/// The package on pub.dev.
final Uri pubUrl = Uri.parse('https://pub.dev/packages/skeuomorphism');

// The demo site's build passes these with --dart-define. They're empty when
// you run the example yourself, since the package then comes from your
// checkout and has no single version to show.
const String packageVersion = String.fromEnvironment('SKEUOMORPHISM_VERSION');
const String packageCommit = String.fromEnvironment('SKEUOMORPHISM_COMMIT');
const String siteHomeUrl = String.fromEnvironment('SITE_HOME_URL');

/// The console with the theme the theme deck edits.
class ConsoleHome extends StatefulWidget {
  const ConsoleHome({super.key});

  @override
  State<ConsoleHome> createState() => _ConsoleHomeState();
}

class _ConsoleHomeState extends State<ConsoleHome> {
  SkeuoThemeData _theme = SkeuoThemeData.studio();

  @override
  Widget build(BuildContext context) {
    return AnimatedSkeuoTheme(
      data: _theme,
      child: ConsoleScreen(
        theme: _theme,
        onThemeChanged: (theme) => setState(() => _theme = theme),
      ),
    );
  }
}

/// The whole console: a header and four modules on one panel.
class ConsoleScreen extends StatefulWidget {
  const ConsoleScreen({
    super.key,
    required this.theme,
    required this.onThemeChanged,
  });

  final SkeuoThemeData theme;
  final ValueChanged<SkeuoThemeData> onThemeChanged;

  @override
  State<ConsoleScreen> createState() => _ConsoleScreenState();
}

class _ConsoleScreenState extends State<ConsoleScreen> {
  final ConsoleState _state = ConsoleState();

  @override
  void dispose() {
    _state.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final modules = [
      StudioModule(state: _state),
      HifiModule(state: _state),
      ThemeDeck(theme: widget.theme, onChanged: widget.onThemeChanged),
      DisplayModule(state: _state),
    ];
    return SkeuoPanel(
      grain: 0.4,
      child: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final narrow = constraints.maxWidth < 600;
            final pad = narrow ? 14.0 : 32.0;
            return SingleChildScrollView(
              padding: EdgeInsets.all(pad),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1240),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const _Header(),
                      SizedBox(height: narrow ? 20 : 32),
                      // The design reference, rebuilt from the package.
                      const FittedBox(
                        fit: BoxFit.scaleDown,
                        child: ShowcasePanel(),
                      ),
                      SizedBox(height: narrow ? 20 : 32),
                      Wrap(
                        spacing: 28,
                        runSpacing: 28,
                        alignment: WrapAlignment.center,
                        children: [
                          for (final module in modules)
                            ConstrainedBox(
                              constraints: BoxConstraints(
                                maxWidth: constraints.maxWidth - 2 * pad,
                              ),
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: module,
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    final version = [
      if (packageVersion.isNotEmpty) 'v$packageVersion',
      if (packageCommit.length >= 7) packageCommit.substring(0, 7),
    ].join(' · ');
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      runSpacing: 16,
      spacing: 16,
      children: [
        // The name has no spaces to wrap at: shrink it on a phone instead.
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: AlignmentDirectional.centerStart,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 12,
            children: [
              const SkeuoLed(on: true, size: 9, semanticLabel: 'Power'),
              const SkeuoLabel(
                'flutter_skeuomorphism',
                engraved: true,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1,
                ),
              ),
              if (version.isNotEmpty) SkeuoLabel(version),
            ],
          ),
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 14,
          children: [
            if (siteHomeUrl.isNotEmpty)
              _LinkButton(label: 'Home', uri: Uri.parse(siteHomeUrl)),
            _LinkButton(label: 'pub.dev', uri: pubUrl),
            _LinkButton(label: 'GitHub', uri: repositoryUrl),
          ],
        ),
      ],
    );
  }
}

class _LinkButton extends StatelessWidget {
  const _LinkButton({required this.label, required this.uri});

  final String label;
  final Uri uri;

  @override
  Widget build(BuildContext context) {
    return Link(
      uri: uri,
      target: LinkTarget.blank,
      builder: (context, followLink) => SkeuoButton(
        onPressed: followLink,
        shape: SkeuoButtonShape.stadium,
        cap: SkeuoCap.flat,
        size: const Size(96, 38),
        child: Text(label, style: const TextStyle(fontSize: 12)),
      ),
    );
  }
}
