import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'previews/preview_screen.dart';
import 'screens/console_screen.dart';

/// Where the app is: the console, or one component on its own.
///
/// On the web, `#/preview/<id>` shows the preview [id] from `previews.dart`,
/// themed by the query (see [previewTheme]). The demo site's component docs
/// embed these in an iframe and change the URL to switch between them.
@immutable
class DemoRoute {
  /// The full console.
  const DemoRoute.console() : preview = null, query = const {};

  /// The preview called [preview], themed by [query].
  const DemoRoute.preview(String this.preview, this.query);

  /// The preview's id, or null for the console.
  final String? preview;

  /// The URL's query parameters.
  final Map<String, String> query;
}

/// Reads a [DemoRoute] from the URL.
class DemoRouteParser extends RouteInformationParser<DemoRoute> {
  /// Creates the parser.
  const DemoRouteParser();

  @override
  Future<DemoRoute> parseRouteInformation(RouteInformation routeInformation) {
    final uri = routeInformation.uri;
    final segments = uri.pathSegments;
    if (segments.length == 2 && segments.first == 'preview') {
      return SynchronousFuture(
        DemoRoute.preview(segments[1], uri.queryParameters),
      );
    }
    return SynchronousFuture(const DemoRoute.console());
  }
}

/// Shows the console or a preview, following the URL.
class DemoRouterDelegate extends RouterDelegate<DemoRoute> with ChangeNotifier {
  DemoRoute _route = const DemoRoute.console();

  // Null tells the Router never to write the URL: the docs page that embeds
  // a preview owns it, and the console has no URL of its own.
  @override
  DemoRoute? get currentConfiguration => null;

  @override
  Future<void> setNewRoutePath(DemoRoute configuration) {
    _route = configuration;
    notifyListeners();
    return SynchronousFuture(null);
  }

  @override
  Future<bool> popRoute() => SynchronousFuture(false);

  @override
  Widget build(BuildContext context) {
    final preview = _route.preview;
    if (preview == null) return const ConsoleHome();
    return PreviewScreen(id: preview, theme: previewTheme(_route.query));
  }
}
